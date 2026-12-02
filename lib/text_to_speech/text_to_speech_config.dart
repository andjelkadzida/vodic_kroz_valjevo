import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum SpeechState { stopped, starting, playing, paused }

/// Jedna, deljena instanca za citanje teksta.
///
/// Nasledjuje ChangeNotifier: svaki SpeechControls na bilo kojoj stranici
/// slusa promene i sam se osvezava kada citanje pocne, pauzira se, zaustavi
/// se ili se zavrsi.
class TextToSpeechConfig extends ChangeNotifier {
  static final TextToSpeechConfig _instance = TextToSpeechConfig._internal();
  final FlutterTts flutterTts;
  final bool _isIOS;
  String? _requestedLanguage;
  String? _configuredLanguage;

  SpeechState _state = SpeechState.stopped;
  String? _currentText;
  int _operationRevision = 0;
  int? _pendingStartRevision;
  int? _pendingStartOperation;
  int? _pendingPauseRevision;
  int? _pendingPauseOperation;
  bool _pausedBeforeStart = false;
  bool _replacingPrevious = false;
  bool _currentStartedNatively = false;
  final Map<int, int> _inheritedOperationRevisions = {};
  final Map<int, Completer<void>> _pendingActionErrors = {};
  int _playbackErrorRevision = 0;
  String? _playbackErrorText;

  TextToSpeechConfig._internal()
      : flutterTts = FlutterTts(),
        _isIOS = Platform.isIOS {
    _registerHandlers();
  }

  @visibleForTesting
  TextToSpeechConfig.forTesting({
    required this.flutterTts,
    required bool isIOS,
  }) : _isIOS = isIOS {
    _registerHandlers();
  }

  static TextToSpeechConfig get instance => _instance;

  SpeechState get state => _state;

  /// Text that is starting, being read, or paused (null if nothing is active).
  String? get currentText => _currentText;

  bool get isPlaying => _state == SpeechState.playing;
  bool get isPaused => _state == SpeechState.paused;
  bool get isStarting => _state == SpeechState.starting;

  /// Something is starting, being read, or paused.
  bool get isActive => _state != SpeechState.stopped;

  /// Revision and owner of the latest native error without a pending action.
  int get playbackErrorRevision => _playbackErrorRevision;
  String? get playbackErrorText => _playbackErrorText;

  /// Whether this text is the one starting, being read, or paused.
  bool isCurrent(String text) => isActive && _currentText == text;

  void _registerHandlers() {
    flutterTts.setStartHandler(_handlePlaybackStarted);
    flutterTts.setContinueHandler(_handlePlaybackStarted);
    flutterTts.setPauseHandler(_handlePlaybackPaused);
    flutterTts.setCompletionHandler(_handlePlaybackEnded);
    flutterTts.setErrorHandler(_handlePlaybackError);
  }

  void _handlePlaybackStarted() {
    _acceptPlaybackStarted(true);
  }

  void _acceptPlaybackStarted(bool startedNatively) {
    if (!isStarting || _pendingStartRevision != _operationRevision) return;
    _pendingStartRevision = null;
    _pendingStartOperation = null;
    _replacingPrevious = false;
    _currentStartedNatively = startedNatively;
    _update(SpeechState.playing, _currentText);
  }

  void _handlePlaybackPaused() {
    if ((!isPlaying && !isStarting) ||
        _pendingPauseRevision != _operationRevision) {
      return;
    }
    _pendingStartRevision = null;
    _pendingStartOperation = null;
    _pendingPauseRevision = null;
    _pendingPauseOperation = null;
    _replacingPrevious = false;
    _update(SpeechState.paused, _currentText);
  }

  void _handlePlaybackEnded() {
    // A previous utterance can finish while its replacement is being prepared.
    if (_pausedBeforeStart ||
        isPaused ||
        _pendingPauseRevision == _operationRevision ||
        (isStarting && (_pendingStartRevision == null || _replacingPrevious))) {
      _replacingPrevious = false;
      return;
    }
    _resetPlayback();
  }

  void _resetPlayback() {
    _operationRevision++;
    _pendingStartRevision = null;
    _pendingStartOperation = null;
    _pendingPauseRevision = null;
    _pendingPauseOperation = null;
    _pausedBeforeStart = false;
    _replacingPrevious = false;
    _currentStartedNatively = false;
    _update(SpeechState.stopped, null);
  }

  bool _isCurrentOperation(int revision) =>
      revision == _operationRevision ||
      _inheritedOperationRevisions[revision] == _operationRevision;

  /// Whether the start requested by [operation] is still awaited. A stop or
  /// pause request moves the pending start to its own revision, so the start
  /// stays valid if that request fails and is dropped once it succeeds.
  bool _isPendingStart(int operation) =>
      _pendingStartOperation == operation &&
      _pendingStartRevision != null &&
      _pendingStartRevision == _operationRevision;

  bool _ownsStart(int operation) =>
      _isCurrentOperation(operation) || _isPendingStart(operation);

  bool _isPendingPause(int operation) =>
      _pendingPauseOperation == operation &&
      _pendingPauseRevision != null &&
      _pendingPauseRevision == _operationRevision;

  bool _ownsPause(int operation) =>
      _isCurrentOperation(operation) || _isPendingPause(operation);

  _PlaybackSnapshot _snapshotPlayback() => _PlaybackSnapshot(
        state: _state,
        text: _currentText,
        revision: _operationRevision,
        pendingStartRevision: _pendingStartRevision,
        pendingStartOperation: _pendingStartOperation,
        pendingPauseRevision: _pendingPauseRevision,
        pendingPauseOperation: _pendingPauseOperation,
        pausedBeforeStart: _pausedBeforeStart,
        replacingPrevious: _replacingPrevious,
        startedNatively: _currentStartedNatively,
      );

  void _restorePlayback(_PlaybackSnapshot snapshot, int operation) {
    for (final inheritedOperation in [
      snapshot.revision,
      snapshot.pendingStartOperation,
      snapshot.pendingPauseOperation,
    ]) {
      if (inheritedOperation != null) {
        _inheritedOperationRevisions[inheritedOperation] = operation;
      }
    }
    _pendingStartRevision =
        snapshot.pendingStartRevision == null ? null : operation;
    _pendingStartOperation = snapshot.pendingStartOperation;
    _pendingPauseRevision =
        snapshot.pendingPauseRevision == null ? null : operation;
    _pendingPauseOperation = snapshot.pendingPauseOperation;
    _pausedBeforeStart = snapshot.pausedBeforeStart;
    _replacingPrevious = snapshot.replacingPrevious;
    _currentStartedNatively = snapshot.startedNatively;
    _update(snapshot.state, snapshot.text);
  }

  Completer<void>? _nativeErrorOwner() {
    final current = _pendingActionErrors[_operationRevision];
    if (current != null) return current;

    final pendingStart = _pendingStartOperation;
    if (pendingStart != null && _isPendingStart(pendingStart)) {
      return _pendingActionErrors[pendingStart];
    }

    final pendingPause = _pendingPauseOperation;
    if (pendingPause != null && _isPendingPause(pendingPause)) {
      return _pendingActionErrors[pendingPause];
    }
    return null;
  }

  void _handlePlaybackError(dynamic error) {
    debugPrint('Text-to-speech playback failed: $error');
    final owner = _nativeErrorOwner();
    final text = _currentText;
    _resetPlayback();
    if (owner != null && !owner.isCompleted) {
      owner.completeError(const SpeechUnavailableException());
      return;
    }
    _playbackErrorRevision++;
    _playbackErrorText = text;
    notifyListeners();
  }

  Future<void> _trackAction(
    int operation,
    Future<void> Function() action,
  ) async {
    final nativeError = Completer<void>();
    _pendingActionErrors[operation] = nativeError;
    try {
      await Future.any<void>([
        Future<void>.sync(action),
        nativeError.future,
      ]);
    } finally {
      if (identical(_pendingActionErrors[operation], nativeError)) {
        _pendingActionErrors.remove(operation);
      }
    }
  }

  void _update(SpeechState state, String? text) {
    if (_state == state && _currentText == text) return;
    _state = state;
    _currentText = text;
    notifyListeners();
  }

  Future<void> setEngine() async {
    if (Platform.isAndroid) {
      List<Object?> engines = await flutterTts.getEngines;
      if (engines.contains('com.google.android.tts')) {
        await flutterTts.setEngine('com.google.android.tts');
      }
    }
  }

  void setLanguage(String languageCode) {
    if (_requestedLanguage != languageCode) {
      _requestedLanguage = languageCode;
      _configuredLanguage = null;
    }
  }

  Future<void> _configureLanguage(String languageCode) async {
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);
    final voiceLanguage = _isIOS && languageCode == 'sr' ? 'hr' : languageCode;
    final result = await flutterTts.setLanguage(voiceLanguage);
    if (result == 0 || result == false) {
      throw const SpeechUnavailableException();
    }
  }

  /// Plays [text] from the beginning. If another text is currently being read (or paused),
  /// e.g., from the previous page, it is stopped first.
  Future<void> speak(String text) async {
    if (isStarting && _currentText == text) return;
    final wasActive = isActive;
    final previous = wasActive ? _snapshotPlayback() : null;
    final operation = ++_operationRevision;
    _pendingStartRevision = null;
    _pendingStartOperation = null;
    _pendingPauseRevision = null;
    _pendingPauseOperation = null;
    _pausedBeforeStart = false;
    _replacingPrevious = wasActive && _currentStartedNatively;
    _currentStartedNatively = false;
    _update(SpeechState.starting, text);
    await _trackAction(operation, () async {
      var restoredPrevious = false;
      try {
        if (wasActive) {
          final stopResult = await flutterTts.stop();
          if (!_isCurrentOperation(operation)) return;
          if (stopResult == 0 || stopResult == false) {
            _restorePlayback(previous!, operation);
            restoredPrevious = true;
            throw const SpeechUnavailableException();
          }
        }

        while (_requestedLanguage != null &&
            _configuredLanguage != _requestedLanguage) {
          final language = _requestedLanguage!;
          await _configureLanguage(language);
          if (!_isCurrentOperation(operation)) return;
          if (_requestedLanguage == language) _configuredLanguage = language;
        }

        if (_isIOS) {
          final Object? categoryResult = await flutterTts.setIosAudioCategory(
            IosTextToSpeechAudioCategory.playback,
            const [
              IosTextToSpeechAudioCategoryOptions.mixWithOthers,
            ],
            IosTextToSpeechAudioMode.voicePrompt,
          );
          if (!_isCurrentOperation(operation)) return;
          if (categoryResult != 1 && categoryResult != true) {
            throw const SpeechUnavailableException();
          }
          final Object? activationResult =
              await flutterTts.setSharedInstance(true);
          if (!_isCurrentOperation(operation)) return;
          if (activationResult != 1 && activationResult != true) {
            throw const SpeechUnavailableException();
          }
        }
        await flutterTts.awaitSpeakCompletion(false);
        if (!_isCurrentOperation(operation)) return;
        _pendingStartRevision = _pendingStartOperation = operation;
        final result = await flutterTts.speak(text);
        if (!_ownsStart(operation)) return;
        if (result == 0 || result == false) {
          throw const SpeechUnavailableException();
        }
        _acceptPlaybackStarted(false);
      } catch (_) {
        if (!restoredPrevious && _ownsStart(operation)) {
          _pendingStartRevision = _pendingPauseRevision = null;
          _pendingStartOperation = _pendingPauseOperation = null;
          _replacingPrevious = false;
          _update(SpeechState.stopped, null);
        }
        rethrow;
      }
    });
  }

  Future<void> stopSpeaking() async {
    final operation = ++_operationRevision;
    if (_pendingStartRevision != null) _pendingStartRevision = operation;
    if (_pendingPauseRevision != null) _pendingPauseRevision = operation;
    await _trackAction(operation, () async {
      try {
        final result = await flutterTts.stop();
        if (!_isCurrentOperation(operation)) return;
        if (result == 0 || result == false) {
          throw const SpeechUnavailableException();
        }
        _pendingStartRevision = _pendingPauseRevision = null;
        _pendingStartOperation = _pendingPauseOperation = null;
        _pausedBeforeStart = false;
        _replacingPrevious = false;
        _currentStartedNatively = false;
        _update(SpeechState.stopped, null);
      } catch (_) {
        if (_isCurrentOperation(operation) &&
            isStarting &&
            _pendingStartRevision == null) {
          _update(SpeechState.stopped, null);
        }
        rethrow;
      }
    });
  }

  Future<void> pauseSpeaking() async {
    if ((!isPlaying && !isStarting) || _pendingPauseRevision != null) return;
    if (isStarting && _pendingStartRevision == null) {
      _operationRevision++;
      _pausedBeforeStart = true;
      _replacingPrevious = false;
      _update(SpeechState.paused, _currentText);
      return;
    }
    final operation = ++_operationRevision;
    if (_pendingStartRevision != null) _pendingStartRevision = operation;
    _pendingPauseRevision = _pendingPauseOperation = operation;
    await _trackAction(operation, () async {
      try {
        final result = await flutterTts.pause();
        if (!_ownsPause(operation)) return;
        if (result == 0 || result == false) {
          throw const SpeechUnavailableException();
        }
        _handlePlaybackPaused();
      } catch (_) {
        if (_ownsPause(operation)) {
          _pendingPauseRevision = _pendingPauseOperation = null;
        }
        rethrow;
      }
    });
  }

  /// Continues a paused utterance. flutter_tts resumes its saved native position
  /// when speak is called with the original text while paused, rather than
  /// submitting it from the beginning.
  Future<void> resumeSpeaking() async {
    final text = _currentText;
    if (!isPaused || text == null) return;
    if (_pausedBeforeStart) {
      await speak(text);
      return;
    }
    final operation = ++_operationRevision;
    _pendingStartRevision = _pendingStartOperation = operation;
    _replacingPrevious = false;
    _update(SpeechState.starting, text);
    await _trackAction(operation, () async {
      try {
        final result = await flutterTts.speak(text);
        if (!_ownsStart(operation)) return;
        if (result == 0 || result == false) {
          throw const SpeechUnavailableException();
        }
        _acceptPlaybackStarted(false);
      } catch (_) {
        if (_ownsStart(operation)) {
          _pendingStartRevision = _pendingPauseRevision = null;
          _pendingStartOperation = _pendingPauseOperation = null;
          _update(SpeechState.paused, text);
        }
        rethrow;
      }
    });
  }
}

class _PlaybackSnapshot {
  const _PlaybackSnapshot({
    required this.state,
    required this.text,
    required this.revision,
    required this.pendingStartRevision,
    required this.pendingStartOperation,
    required this.pendingPauseRevision,
    required this.pendingPauseOperation,
    required this.pausedBeforeStart,
    required this.replacingPrevious,
    required this.startedNatively,
  });

  final SpeechState state;
  final String? text;
  final int revision;
  final int? pendingStartRevision;
  final int? pendingStartOperation;
  final int? pendingPauseRevision;
  final int? pendingPauseOperation;
  final bool pausedBeforeStart;
  final bool replacingPrevious;
  final bool startedNatively;
}

class SpeechUnavailableException implements Exception {
  const SpeechUnavailableException();
}
