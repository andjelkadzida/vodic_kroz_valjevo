import 'dart:async';

import 'package:fluent_tts/fluent_tts.dart';
import 'package:flutter/services.dart';

class FakeTtsPlatform extends TtsPlatform {
  final _events = StreamController<PlatformEvent>.broadcast(sync: true);
  final calls = <MethodCall>[];
  final requests = <SpeechRequest>[];
  SpeechRequest? current;
  bool autoStart = true;
  bool failSpeak = false;
  bool pauseResult = true;
  bool resumeResult = true;
  bool emitPauseEvent = true;
  bool emitResumeEvent = true;
  Completer<void>? configureCompleter;
  Completer<void>? stopCompleter;
  Completer<bool>? pauseCompleter;
  Completer<bool>? resumeCompleter;
  AudioConfig? audioConfig;
  List<Voice> installedVoices = const [
    Voice(id: 'en', name: 'English', locale: 'en'),
    Voice(id: 'de', name: 'German', locale: 'de'),
    Voice(id: 'sr', name: 'Serbian', locale: 'sr'),
  ];

  @override
  Stream<PlatformEvent> get events => _events.stream;

  void emit(PlatformEventType type, {String? id, String? message}) {
    final eventId = id ?? current?.id;
    if (eventId != null) {
      _events.add(PlatformEvent(type, eventId, message: message));
    }
  }

  @override
  Future<void> speak(SpeechRequest request) async {
    calls.add(
      MethodCall('speak', {
        'text': request.text,
        'language': request.options.language,
      }),
    );
    requests.add(request);
    current = request;
    if (failSpeak) throw const TtsException('test', 'Speech failed');
    if (autoStart) {
      scheduleMicrotask(() => emit(PlatformEventType.started, id: request.id));
    }
  }

  @override
  Future<void> stop() async {
    calls.add(const MethodCall('stop'));
    if (stopCompleter != null) await stopCompleter!.future;
    current = null;
  }

  @override
  Future<bool> pause() async {
    calls.add(const MethodCall('pause'));
    final result = await (pauseCompleter?.future ?? Future.value(pauseResult));
    if (result && emitPauseEvent) emit(PlatformEventType.paused);
    return result;
  }

  @override
  Future<bool> resume() async {
    calls.add(const MethodCall('resume'));
    final result =
        await (resumeCompleter?.future ?? Future.value(resumeResult));
    if (result && emitResumeEvent) emit(PlatformEventType.resumed);
    return result;
  }

  @override
  Future<List<Voice>> voices({bool refresh = false}) async => installedVoices;

  @override
  Future<void> configureAudio(AudioConfig config) async {
    audioConfig = config;
    if (configureCompleter != null) await configureCompleter!.future;
  }

  @override
  Future<double?> outputVolume() async => 1;

  @override
  Future<void> synthesizeToFile(SpeechRequest request, String path) async {
    throw const TtsException('unsupported', 'Not used by this test');
  }
}
