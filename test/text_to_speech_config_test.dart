import 'dart:async';

import 'package:fluent_tts/fluent_tts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/text_to_speech/text_to_speech_config.dart';

import 'support/fake_tts_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeTtsPlatform platform;
  late TextToSpeechConfig speech;

  setUp(() {
    FluentTts.resetForTesting();
    platform = FakeTtsPlatform();
    TtsPlatform.instance = platform;
    speech = TextToSpeechConfig.forTesting(FluentTts(), false);
  });

  tearDown(() {
    speech.dispose();
    FluentTts.resetForTesting();
  });

  test('speech uses selected language and follows utterance events', () async {
    speech.setLanguage('sr');
    await speech.speak('Hello');
    await _settle();
    expect(platform.requests.single.options.language, 'sr');
    expect(platform.audioConfig!.otherAudio, OtherAudio.mix);
    expect(platform.audioConfig!.showVolumePanelWhenMuted, isFalse);
    expect(speech.state, SpeechState.playing);

    await speech.pauseSpeaking();
    expect(speech.state, SpeechState.paused);
    await speech.resumeSpeaking();
    expect(speech.state, SpeechState.playing);
    expect(platform.requests, hasLength(1));
    expect(
      platform.calls.map((call) => call.method),
      containsAllInOrder(['speak', 'pause', 'resume']),
    );

    platform.emit(PlatformEventType.completed);
    await _settle();
    expect(speech.state, SpeechState.stopped);
    expect(speech.currentText, isNull);
  });

  test('iOS preserves playback category, mixing and voice prompt', () async {
    speech.dispose();
    speech = TextToSpeechConfig.forTesting(FluentTts(), true);
    await speech.speak('Hello');
    expect(
      platform.audioConfig!.iosSession,
      const IosAudioSession(
        category: IosAudioCategory.playback,
        options: {IosAudioOption.mixWithOthers},
        mode: IosAudioMode.voicePrompt,
      ),
    );
  });

  test('replacement ignores events from the previous utterance', () async {
    await speech.speak('First');
    await _settle();
    final oldId = platform.current!.id;
    await speech.speak('Second');
    await _settle();
    platform.emit(PlatformEventType.completed, id: oldId);
    await _settle();
    expect(speech.currentText, 'Second');
    expect(speech.isPlaying, isTrue);
  });

  test('pausing during preparation resumes once after preparation', () async {
    speech.dispose();
    speech = TextToSpeechConfig.forTesting(FluentTts(), true);
    platform.configureCompleter = Completer<void>();
    final first = speech.speak('Hello');
    await speech.pauseSpeaking();
    expect(speech.isPaused, isTrue);
    final resume = speech.resumeSpeaking();
    platform.configureCompleter!.complete();
    await Future.wait([first, resume]);
    await _settle();
    expect(platform.requests, hasLength(1));
    expect(speech.isPlaying, isTrue);
  });

  test(
    'pausing before native start cancels and then restarts speech',
    () async {
      platform.autoStart = false;
      await speech.speak('Hello');
      await _settle();
      final oldId = platform.current!.id;
      await speech.pauseSpeaking();
      expect(speech.isPaused, isTrue);
      platform.autoStart = true;
      await speech.resumeSpeaking();
      await _settle();
      platform.emit(PlatformEventType.started, id: oldId);
      await _settle();
      expect(platform.requests, hasLength(2));
      expect(speech.isPlaying, isTrue);
    },
  );

  test('resume waits for an in-flight stop before restarting', () async {
    platform.autoStart = false;
    await speech.speak('Hello');
    await _settle();
    platform.stopCompleter = Completer<void>();
    final pause = speech.pauseSpeaking();
    final resume = speech.resumeSpeaking();
    await _settle();
    expect(platform.requests, hasLength(1));
    platform.autoStart = true;
    platform.stopCompleter!.complete();
    await Future.wait([pause, resume]);
    await _settle();
    expect(platform.requests, hasLength(2));
    expect(speech.isPlaying, isTrue);
  });

  test('system pause and resume update the controls', () async {
    await speech.speak('Hello');
    await _settle();
    platform.emit(PlatformEventType.paused);
    await _settle();
    expect(speech.isPaused, isTrue);
    platform.emit(PlatformEventType.resumed);
    await _settle();
    expect(speech.isPlaying, isTrue);
  });

  test('stop wins over a delayed pause', () async {
    await speech.speak('Hello');
    await _settle();
    platform.pauseCompleter = Completer<bool>();
    final pause = speech.pauseSpeaking();
    await speech.stopSpeaking();
    platform.pauseCompleter!.complete(true);
    await pause;
    expect(speech.state, SpeechState.stopped);
  });

  test('stop wins over a delayed resume', () async {
    await speech.speak('Hello');
    await _settle();
    await speech.pauseSpeaking();
    platform.resumeCompleter = Completer<bool>();
    final resume = speech.resumeSpeaking();
    await speech.stopSpeaking();
    platform.resumeCompleter!.complete(true);
    await resume;
    expect(speech.state, SpeechState.stopped);
  });

  test('new speech waits for all pending stops', () async {
    await speech.speak('First');
    await _settle();
    platform.stopCompleter = Completer<void>();
    final firstStop = speech.stopSpeaking();
    final secondStop = speech.stopSpeaking();
    final start = speech.speak('Second');
    await _settle();
    expect(platform.requests, hasLength(1));
    platform.stopCompleter!.complete();
    await Future.wait([firstStop, secondStop, start]);
    await _settle();
    expect(platform.requests, hasLength(2));
    expect(speech.currentText, 'Second');
    expect(speech.isPlaying, isTrue);
  });

  test('rejected pause and resume retain the prior state', () async {
    await speech.speak('Hello');
    await _settle();
    platform.pauseResult = false;
    await expectLater(
      speech.pauseSpeaking(),
      throwsA(isA<SpeechUnavailableException>()),
    );
    expect(speech.isPlaying, isTrue);
    platform.pauseResult = true;
    await speech.pauseSpeaking();
    platform.resumeResult = false;
    await expectLater(
      speech.resumeSpeaking(),
      throwsA(isA<SpeechUnavailableException>()),
    );
    expect(speech.isPaused, isTrue);
  });

  test('native failure resets state and reports the owning text', () async {
    await speech.speak('Hello');
    await _settle();
    platform.emit(PlatformEventType.failed, message: 'native failure');
    await _settle();
    expect(speech.state, SpeechState.stopped);
    expect(speech.playbackErrorRevision, 1);
    expect(speech.playbackErrorText, 'Hello');
  });

  test(
    'missing voice is reported instead of speaking another language',
    () async {
      speech.setLanguage('unavailable');
      await speech.speak('Hello');
      await _settle();
      expect(platform.requests, isEmpty);
      expect(speech.state, SpeechState.stopped);
      expect(speech.playbackErrorRevision, 1);
    },
  );

  test('Serbian falls back to Croatian and transliterates Cyrillic', () async {
    platform.installedVoices = const [
      Voice(id: 'hr', name: 'Croatian', locale: 'hr'),
    ];
    speech.setLanguage('sr');
    await speech.speak('Добар дан');
    await _settle();
    expect(platform.requests.single.text, 'Dobar dan');
    expect(platform.requests.single.options.voice?.id, 'hr');
  });

  test('audio setup failures are returned and reset playback', () async {
    speech.dispose();
    speech = TextToSpeechConfig.forTesting(FluentTts(), true);
    platform.configureCompleter = Completer<void>();
    final start = speech.speak('Hello');
    platform.configureCompleter!.completeError(
      const TtsException('audio', 'Audio setup failed'),
    );
    await expectLater(start, throwsA(isA<TtsException>()));
    expect(speech.state, SpeechState.stopped);
    expect(platform.requests, isEmpty);
  });

  test('stop during preparation prevents speech from starting', () async {
    speech.dispose();
    speech = TextToSpeechConfig.forTesting(FluentTts(), true);
    platform.configureCompleter = Completer<void>();
    final start = speech.speak('Hello');
    await speech.stopSpeaking();
    platform.configureCompleter!.complete();
    await start;
    expect(platform.requests, isEmpty);
    expect(speech.state, SpeechState.stopped);
  });
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);
