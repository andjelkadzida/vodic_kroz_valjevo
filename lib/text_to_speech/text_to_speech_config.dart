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
  Utterance? _utterance;
  StreamSubscription<SpeechEvent>? _subscription;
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
    _forgetUtterance();
    _update(SpeechState.starting, text);

    try {
      final utterance = _tts.speak(text);
      _utterance = utterance;
      _subscription = utterance.events.listen(
        (event) => _onEvent(utterance, event),
      );
    } catch (_) {
      _reset();
      rethrow;
    }
  }

  void _onEvent(Utterance utterance, SpeechEvent event) {
    if (!identical(_utterance, utterance)) return;
    if (event is SpeechStarted || event is SpeechResumed) {
      if (event is SpeechResumed || !isPaused) {
        _update(SpeechState.playing, _currentText);
      }
    } else if (event is SpeechPaused) {
      _update(SpeechState.paused, _currentText);
    } else if (event is SpeechFailed) {
      debugPrint('Text-to-speech playback failed: ${event.error}');
      _playbackErrorText = _currentText;
      _playbackErrorRevision++;
      _reset();
      notifyListeners();
    } else if (event is SpeechCompleted || event is SpeechCancelled) {
      _reset();
    }
  }

  Future<void> stopSpeaking() async {
    _forgetUtterance();
    _update(SpeechState.stopped, null);
    await _tts.stop();
  }

  Future<void> pauseSpeaking() async {
    if (!isPlaying && !isStarting) return;
    final utterance = _utterance;
    if (utterance == null) return;
    final paused = await _tts.pause();
    if (!identical(_utterance, utterance)) return;
    if (paused) _update(SpeechState.paused, _currentText);
  }

  Future<void> resumeSpeaking() async {
    final text = _currentText;
    if (!isPaused || text == null) return;
    final utterance = _utterance;
    if (utterance == null) return;
    _update(SpeechState.starting, text);
    try {
      final resumed = await _tts.resume();
      if (!identical(_utterance, utterance)) return;
      _update(resumed ? SpeechState.playing : SpeechState.paused, text);
    } catch (_) {
      if (identical(_utterance, utterance)) {
        _update(SpeechState.paused, text);
      }
      rethrow;
    }
  }

  void _reset() {
    _forgetUtterance();
    _update(SpeechState.stopped, null);
  }

  void _update(SpeechState state, String? text) {
    if (_state == state && _currentText == text) return;
    _state = state;
    _currentText = text;
    notifyListeners();
  }

  void _forgetUtterance() {
    _utterance = null;
    _subscription?.cancel();
    _subscription = null;
  }

  @override
  void dispose() {
    _forgetUtterance();
    super.dispose();
  }
}
