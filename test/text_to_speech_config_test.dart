import 'dart:async';

import 'package:fluent_tts/fluent_tts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/text_to_speech/text_to_speech_config.dart';

import 'support/fake_tts_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeTtsPlatform platform;
  late TextToSpeechConfig speech;

  setUp(() async {
    FluentTts.resetForTesting();
    platform = FakeTtsPlatform();
    TtsPlatform.instance = platform;
    speech = TextToSpeechConfig.forTesting(FluentTts(), false);
    await speech.initialize();
  });

  tearDown(() {
    speech.dispose();
    FluentTts.resetForTesting();
  });

  test('speech uses selected language and follows utterance events', () async {
    FluentTts().language = 'sr';
    await speech.speak('Hello');
    await _settle();
    expect(platform.requests.single.options.language, 'sr');
    expect(platform.audioConfig!.otherAudio, OtherAudio.mix);
    expect(platform.audioConfig!.showVolumePanelWhenMuted, isTrue);
    expect(speech.state, SpeechState.playing);

    await speech.pause();
    expect(speech.state, SpeechState.paused);
    await speech.resume();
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
    await speech.initialize();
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

  test('replacement waits for the previous engine stop', () async {
    await speech.speak('First');
    await _settle();
    platform.stopCompleter = Completer<void>();
    final replacement = speech.speak('Second');
    await _settle();
    expect(platform.requests, hasLength(1));
    expect(speech.isStarting, isTrue);
    await speech.pause();
    expect(platform.calls.map((call) => call.method), isNot(contains('pause')));
    platform.stopCompleter!.complete();
    await replacement;
    await _settle();
    expect(speech.currentText, 'Second');
    expect(speech.isPlaying, isTrue);
    expect(platform.current?.text, 'Second');
  });

  test('stop cancels a replacement waiting for an engine stop', () async {
    await speech.speak('First');
    await _settle();
    platform.stopCompleter = Completer<void>();
    final replacement = speech.speak('Second');
    final stop = speech.stop();
    await _settle();
    expect(platform.calls.where((call) => call.method == 'stop'), hasLength(1));
    platform.stopCompleter!.complete();
    await Future.wait([replacement, stop]);
    expect(platform.requests, hasLength(1));
    expect(speech.state, SpeechState.stopped);
  });

  test('a failed engine stop is reported and later speech can start', () async {
    await speech.speak('First');
    await _settle();
    platform.stopCompleter = Completer<void>();
    final stop = speech.stop();
    final failure = expectLater(stop, throwsA(isA<TtsException>()));
    platform.stopCompleter!.completeError(
      const TtsException('stop_failed', 'Could not stop speech.'),
    );
    await failure;
    expect(speech.state, SpeechState.stopped);

    platform.stopCompleter = null;
    await speech.speak('Second');
    await _settle();
    expect(speech.isPlaying, isTrue);
    expect(platform.current?.text, 'Second');
  });

  test('pause before native start holds the utterance until resumed', () async {
    platform.autoStart = false;
    await speech.speak('Hello');
    await _settle();
    final oldId = platform.current!.id;
    await speech.pause();
    await _settle();
    expect(speech.isPaused, isTrue);
    expect(platform.calls.map((call) => call.method), isNot(contains('pause')));
    platform.emit(PlatformEventType.started, id: oldId);
    await _settle();
    expect(speech.isPaused, isTrue);
    await speech.resume();
    await _settle();
    expect(speech.isPlaying, isTrue);
    expect(platform.requests, hasLength(2));
    expect(platform.requests.last.text, 'Hello');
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
    final pause = speech.pause();
    await speech.stop();
    platform.pauseCompleter!.complete(true);
    await pause;
    expect(speech.state, SpeechState.stopped);
  });

  test('stop wins over a delayed resume', () async {
    await speech.speak('Hello');
    await _settle();
    await speech.pause();
    platform.resumeCompleter = Completer<bool>();
    final resume = speech.resume();
    await speech.stop();
    platform.resumeCompleter!.complete(true);
    await resume;
    expect(speech.state, SpeechState.stopped);
  });

  test('pending controls wait for package state confirmation', () async {
    await speech.speak('Hello');
    await _settle();
    platform.pauseCompleter = Completer<bool>();
    platform.emitPauseEvent = false;
    final first = speech.pause();
    await speech.pause();
    expect(
      platform.calls.where((call) => call.method == 'pause'),
      hasLength(1),
    );
    platform.pauseCompleter!.complete(true);
    await first;
    expect(speech.isPlaying, isTrue);
    await speech.pause();
    expect(
      platform.calls.where((call) => call.method == 'pause'),
      hasLength(1),
    );
    platform.emit(PlatformEventType.paused);
    await _settle();
    expect(speech.isPaused, isTrue);

    platform.emitResumeEvent = false;
    await speech.resume();
    await speech.resume();
    expect(speech.isPaused, isTrue);
    expect(
      platform.calls.where((call) => call.method == 'resume'),
      hasLength(1),
    );
    platform.emit(PlatformEventType.resumed);
    await _settle();
    expect(speech.isPlaying, isTrue);
  });

  test('a late pause result does not undo a newer resume', () async {
    await speech.speak('Hello');
    await _settle();
    platform.pauseCompleter = Completer<bool>();
    platform.emitPauseEvent = false;
    final pause = speech.pause();
    platform.emit(PlatformEventType.paused);
    await _settle();
    await speech.resume();
    await _settle();
    platform.pauseCompleter!.complete(true);
    await pause;
    expect(speech.isPlaying, isTrue);
  });

  test('a late resume result does not undo a newer pause', () async {
    await speech.speak('Hello');
    await _settle();
    await speech.pause();
    await _settle();
    platform.resumeCompleter = Completer<bool>();
    platform.emitResumeEvent = false;
    final resume = speech.resume();
    platform.emit(PlatformEventType.resumed);
    await _settle();
    await speech.pause();
    await _settle();
    platform.resumeCompleter!.complete(true);
    await resume;
    expect(speech.isPaused, isTrue);
  });

  test('rejected pause and resume report errors and retain state', () async {
    await speech.speak('Hello');
    await _settle();
    platform.pauseResult = false;
    await expectLater(speech.pause(), throwsA(isA<TtsException>()));
    expect(speech.isPlaying, isTrue);
    platform.pauseResult = true;
    await speech.pause();
    platform.resumeResult = false;
    await expectLater(speech.resume(), throwsA(isA<TtsException>()));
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
      FluentTts().language = 'unavailable';
      await speech.speak('Hello');
      await _settle();
      expect(platform.requests, isEmpty);
      expect(speech.state, SpeechState.stopped);
      expect(speech.playbackErrorRevision, 1);
      expect(speech.playbackError, isA<VoiceUnavailableException>());
    },
  );

  test('Serbian falls back to Croatian and transliterates Cyrillic', () async {
    platform.installedVoices = const [
      Voice(id: 'hr', name: 'Croatian', locale: 'hr'),
    ];
    FluentTts().language = 'sr';
    await speech.speak('Добар дан');
    await _settle();
    expect(platform.requests.single.text, 'Dobar dan');
    expect(platform.requests.single.options.voice?.id, 'hr');
  });

  test('audio setup failures are returned during app initialization', () async {
    platform.configureCompleter = Completer<void>();
    platform.configureCompleter!.completeError(
      const TtsException('audio', 'Audio setup failed'),
    );
    await expectLater(speech.initialize(), throwsA(isA<TtsException>()));
    expect(speech.state, SpeechState.stopped);
    expect(platform.requests, isEmpty);
  });

  test('stop cancels the active utterance', () async {
    await speech.speak('Hello');
    await speech.stop();
    expect(platform.requests, hasLength(1));
    expect(speech.state, SpeechState.stopped);
  });

  test('stopping from a listener cancels the new utterance', () async {
    speech.addListener(() {
      if (speech.isStarting) unawaited(speech.stop());
    });
    await speech.speak('Hello');
    await _settle();
    expect(speech.state, SpeechState.stopped);
    expect(FluentTts().isBusy, isFalse);
    expect(platform.current, isNull);
  });

  test('starting from a stop listener keeps the replacement', () async {
    await speech.speak('First');
    await _settle();
    platform.stopCompleter = Completer<void>();
    var startedReplacement = false;
    speech.addListener(() {
      if (!speech.isActive && !startedReplacement) {
        startedReplacement = true;
        unawaited(speech.speak('Second'));
      }
    });
    final stop = speech.stop();
    await _settle();
    expect(platform.requests, hasLength(1));
    platform.stopCompleter!.complete();
    await stop;
    await _settle();
    expect(speech.currentText, 'Second');
    expect(speech.isPlaying, isTrue);
    expect(platform.current?.text, 'Second');
  });

  test('disposing detaches the utterance listener', () async {
    final disposable = TextToSpeechConfig.forTesting(FluentTts(), false);
    var notifications = 0;
    disposable.addListener(() => notifications++);
    await disposable.speak('Hello');
    await _settle();
    final notificationsBeforeDispose = notifications;
    disposable.dispose();
    platform.emit(PlatformEventType.completed);
    await _settle();
    expect(notifications, notificationsBeforeDispose);
  });
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);
