import 'dart:async';
import 'dart:io';

import 'package:fluent_tts/fluent_tts.dart';
import 'package:flutter/foundation.dart';

enum SpeechState { stopped, starting, playing, paused }

class TextToSpeechConfig extends ChangeNotifier {
  static TextToSpeechConfig? _instance;

  TextToSpeechConfig._internal() : _tts = FluentTts(), _isIOS = Platform.isIOS;

  @visibleForTesting
  TextToSpeechConfig.forTesting(this._tts, this._isIOS);

  static TextToSpeechConfig get instance =>
      _instance ??= TextToSpeechConfig._internal();

  @visibleForTesting
  static void resetForTesting() {
    _instance?.dispose();
    _instance = null;
  }

  final FluentTts _tts;
  final bool _isIOS;
  SpeechState _state = SpeechState.stopped;
  String? _currentText;
  Utterance? _currentUtterance;
  StreamSubscription<SpeechEvent>? _utteranceSubscription;
  Object? _pendingStart;
  Future<void>? _pendingStop;
  // Keep requests distinct until the package confirms their state.
  Object? _pendingPause;
  Object? _pendingResume;
  int _playbackErrorRevision = 0;
  String? _playbackErrorText;

  SpeechState get state => _state;
  String? get currentText => _currentText;
  bool get isPlaying => _state == SpeechState.playing;
  bool get isPaused => _state == SpeechState.paused;
  bool get isStarting => _state == SpeechState.starting;
  bool get isActive => _state != SpeechState.stopped;
  int get playbackErrorRevision => _playbackErrorRevision;
  String? get playbackErrorText => _playbackErrorText;

  bool isCurrent(String text) => isActive && _currentText == text;

  Future<void> initialize() async {
    if (Platform.isAndroid) {
      final engines = await _tts.engines();
      if (engines.any((engine) => engine.id == 'com.google.android.tts')) {
        await _tts.setEngine('com.google.android.tts');
      }
    }
    await _tts.configureAudio(
      otherAudio: OtherAudio.mix,
      showVolumePanelWhenMuted: false,
      iosSession: _isIOS
          ? const IosAudioSession(
              category: IosAudioCategory.playback,
              options: {IosAudioOption.mixWithOthers},
              mode: IosAudioMode.voicePrompt,
            )
          : null,
    );
  }

  void setLanguage(String languageCode) {
    _tts.language = languageCode;
  }

  Future<void> speak(String text) async {
    if (isStarting && _currentText == text) return;
    final needsStop = _currentUtterance != null;
    _detachUtterance();
    final action = Object();
    _pendingStart = action;

    try {
      final stopping = needsStop ? _stopEngine() : _pendingStop;
      _setPlaybackState(SpeechState.starting, text);
      if (stopping != null) await stopping;
      if (!identical(_pendingStart, action)) return;
      final utterance = _tts.speak(text);
      _currentUtterance = utterance;
      _utteranceSubscription = utterance.events.listen(
        (event) => _handleUtteranceEvent(utterance, event),
      );
      _pendingStart = null;
    } catch (_) {
      if (identical(_pendingStart, action)) _resetPlayback();
      rethrow;
    }
  }

  void _handleUtteranceEvent(Utterance utterance, SpeechEvent event) {
    if (!identical(_currentUtterance, utterance)) return;
    if (event is SpeechStarted) {
      if (!isPaused) _setPlaybackState(SpeechState.playing, _currentText);
    } else if (event is SpeechResumed) {
      _pendingResume = null;
      _setPlaybackState(SpeechState.playing, _currentText);
    } else if (event is SpeechPaused) {
      _pendingPause = null;
      _setPlaybackState(SpeechState.paused, _currentText);
    } else if (event is SpeechFailed) {
      debugPrint('Text-to-speech playback failed: ${event.error}');
      _playbackErrorText = _currentText;
      _playbackErrorRevision++;
      _resetPlayback();
    } else if (event is SpeechCompleted || event is SpeechCancelled) {
      _resetPlayback();
    }
  }

  Future<void> stop() {
    try {
      // Issue the stop before listeners can start a replacement.
      return _stopEngine();
    } finally {
      _resetPlayback();
    }
  }

  Future<void> _stopEngine() {
    final pending = _pendingStop;
    if (pending != null) return pending;
    final stopping = _tts.stop();
    _pendingStop = stopping;
    return stopping.whenComplete(() {
      if (identical(_pendingStop, stopping)) _pendingStop = null;
    });
  }

  Future<void> pause() async {
    if ((!isPlaying && !isStarting) || _pendingPause != null) return;
    final utterance = _currentUtterance;
    if (utterance == null) {
      throw const TtsException('pause_failed', 'Speech is not ready to pause.');
    }
    final action = Object();
    _pendingPause = action;
    try {
      final paused = await _tts.pause();
      if (!identical(_pendingPause, action) ||
          !identical(_currentUtterance, utterance) ||
          utterance.isFinished) {
        return;
      }
      if (!paused && !_tts.isPaused) {
        throw const TtsException('pause_failed', 'Speech could not be paused.');
      }
      if (_tts.isPaused) {
        _pendingPause = null;
        _setPlaybackState(SpeechState.paused, _currentText);
      }
    } catch (_) {
      if (identical(_pendingPause, action)) _pendingPause = null;
      rethrow;
    }
  }

  Future<void> resume() async {
    final utterance = _currentUtterance;
    if (!isPaused || utterance == null || _pendingResume != null) {
      return;
    }
    final action = Object();
    _pendingResume = action;
    try {
      final resumed = await _tts.resume();
      if (!identical(_pendingResume, action) ||
          !identical(_currentUtterance, utterance) ||
          utterance.isFinished) {
        return;
      }
      if (!resumed && _tts.isPaused) {
        throw const TtsException(
          'resume_failed',
          'Speech could not be resumed.',
        );
      }
      if (!_tts.isPaused) {
        _pendingResume = null;
        _setPlaybackState(SpeechState.playing, _currentText);
      }
    } catch (_) {
      if (identical(_pendingResume, action)) _pendingResume = null;
      rethrow;
    }
  }

  void _resetPlayback() {
    _detachUtterance();
    _setPlaybackState(SpeechState.stopped, null);
  }

  void _setPlaybackState(SpeechState state, String? text) {
    if (_state == state && _currentText == text) return;
    _state = state;
    _currentText = text;
    notifyListeners();
  }

  void _detachUtterance() {
    _currentUtterance = null;
    _pendingStart = null;
    _pendingPause = null;
    _pendingResume = null;
    _utteranceSubscription?.cancel();
    _utteranceSubscription = null;
  }

  @override
  void dispose() {
    _detachUtterance();
    super.dispose();
  }
}
