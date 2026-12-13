import 'dart:async';

import 'package:fluent_tts/fluent_tts.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/main.dart' show appLocalizationsDelegates;
import 'package:vodic_kroz_valjevo/text_to_speech/missing_voice_texts_de.dart';
import 'package:vodic_kroz_valjevo/text_to_speech/speech_controls.dart';
import 'package:vodic_kroz_valjevo/text_to_speech/speech_language_scope.dart';
import 'package:vodic_kroz_valjevo/text_to_speech/text_to_speech_config.dart';

import 'support/fake_tts_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final tts = FakeTtsPlatform();

  setUpAll(() {
    TtsPlatform.instance = tts;
  });

  setUp(() async {
    TextToSpeechConfig.resetForTesting();
    FluentTts.resetForTesting();
    tts.autoStart = true;
    tts.failSpeak = false;
    tts.pauseResult = true;
    tts.resumeResult = true;
    tts.emitPauseEvent = true;
    tts.emitResumeEvent = true;
    tts.stopCompleter = null;
    tts.pauseCompleter = null;
    tts.resumeCompleter = null;
    await TextToSpeechConfig.instance.stop();
    FluentTts().language = 'de';
    tts.calls.clear();
    tts.requests.clear();
  });

  testWidgets('reading, pause, resume and stop are labeled', (tester) async {
    await _pumpControls(tester);
    final context = tester.element(find.byType(SpeechControls));
    final messages = AppLocalizations.of(context)!;
    await tester.tap(find.byTooltip('Read description'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(tts.calls.map((call) => call.method), contains('speak'));
    expect(find.byTooltip(messages.pauseReading), findsOneWidget);
    expect(find.byTooltip(messages.stopReading), findsOneWidget);

    await tester.tap(find.byTooltip(messages.pauseReading));
    await tester.pump();
    expect(find.byTooltip(messages.resumeReading), findsOneWidget);
    await tester.tap(find.byTooltip(messages.resumeReading));
    await tester.pump();
    expect(tts.calls.map((call) => call.method), contains('resume'));
    expect(find.byTooltip(messages.pauseReading), findsOneWidget);

    await tester.tap(find.byTooltip(messages.stopReading));
    await tester.pump();
    expect(tts.calls.map((call) => call.method), contains('stop'));
    expect(find.byTooltip('Read description'), findsOneWidget);
  });

  testWidgets('controls follow native completion', (tester) async {
    await _pumpControls(tester);
    final context = tester.element(find.byType(SpeechControls));
    final messages = AppLocalizations.of(context)!;
    await tester.tap(find.byTooltip('Read description'));
    await tester.pump(const Duration(milliseconds: 350));
    tts.emit(PlatformEventType.completed);
    await tester.pump();
    expect(find.byTooltip('Read description'), findsOneWidget);
    expect(find.byTooltip(messages.stopReading), findsNothing);
  });

  testWidgets('starting can be stopped and retains primary focus', (
    tester,
  ) async {
    tts.autoStart = false;
    await _pumpControls(tester);
    final context = tester.element(find.byType(SpeechControls));
    final messages = AppLocalizations.of(context)!;
    await tester.tap(find.byTooltip('Read description'));
    await tester.pump(const Duration(milliseconds: 350));
    final oldId = tts.current!.id;
    final pause = find.ancestor(
      of: find.byTooltip(messages.pauseReading),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(pause).onPressed, isNotNull);
    await tester.tap(find.byTooltip(messages.stopReading));
    await tester.pump();
    tts.emit(PlatformEventType.started, id: oldId);
    await tester.pump();
    expect(find.byTooltip('Read description'), findsOneWidget);
    final primary = find.ancestor(
      of: find.byTooltip('Read description'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(primary).focusNode!.hasFocus, isTrue);
  });

  testWidgets('Pause can hold speech before it starts and retains focus', (
    tester,
  ) async {
    tts.autoStart = false;
    await _pumpControls(tester);
    final context = tester.element(find.byType(SpeechControls));
    final messages = AppLocalizations.of(context)!;
    final primary = find.byType(IconButton).first;
    tester.widget<IconButton>(primary).focusNode!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.byTooltip(messages.pauseReading), findsOneWidget);
    expect(tester.widget<IconButton>(primary).onPressed, isNotNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump();
    expect(find.byTooltip(messages.resumeReading), findsOneWidget);
    expect(tester.widget<IconButton>(primary).onPressed, isNotNull);
    expect(tester.widget<IconButton>(primary).focusNode!.hasFocus, isTrue);
  });

  testWidgets('stopping moves focus from Stop to the primary action', (
    tester,
  ) async {
    await _pumpControls(tester);
    final context = tester.element(find.byType(SpeechControls));
    final messages = AppLocalizations.of(context)!;
    await tester.tap(find.byTooltip('Read description'));
    await tester.pump(const Duration(milliseconds: 350));
    final stop = find.byTooltip(messages.stopReading);
    final stopIcon = find.descendant(
      of: stop,
      matching: find.byIcon(Icons.stop),
    );
    Focus.of(tester.element(stopIcon)).requestFocus();
    await tester.pump();
    tts.stopCompleter = Completer<void>();
    await tester.tap(stop);
    await tester.pump();
    final primary = find.ancestor(
      of: find.byTooltip('Read description'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(primary).focusNode!.hasFocus, isTrue);
    tts.stopCompleter!.complete();
    await tester.pumpAndSettle();
  });

  for (final focusTarget in ['fallback', 'stop', 'other fact']) {
    testWidgets('replacement preserves focus on $focusTarget', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: Column(
              children: [
                SpeechControls(text: 'First', readLabel: 'Read first'),
                SpeechControls(text: 'Second', readLabel: 'Read second'),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Read first'));
      await tester.pump(const Duration(milliseconds: 350));
      final second = find.byType(SpeechControls).last;
      final primary = find.descendant(
        of: second,
        matching: find.byType(IconButton),
      ).first;
      final primaryFocus = tester.widget<IconButton>(primary).focusNode!;
      primaryFocus.requestFocus();
      await tester.pump();
      tts.stopCompleter = Completer<void>();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(tester.widget<IconButton>(primary).onPressed, isNull);

      FocusNode? target;
      if (focusTarget == 'stop') {
        final stopIcon = find.descendant(
          of: second,
          matching: find.byIcon(Icons.stop),
        );
        target = Focus.of(tester.element(stopIcon));
      } else if (focusTarget == 'other fact') {
        final firstPrimary = find.descendant(
          of: find.byType(SpeechControls).first,
          matching: find.byType(IconButton),
        ).first;
        target = tester.widget<IconButton>(firstPrimary).focusNode!;
      }
      if (target != null) {
        target.requestFocus();
        await tester.pump();
        expect(target.hasPrimaryFocus, isTrue);
      }

      tts.stopCompleter!.complete();
      await tester.pumpAndSettle();
      expect(
        (target ?? primaryFocus).hasPrimaryFocus,
        isTrue,
      );
    });
  }

  testWidgets('native failures are reported in the selected language', (
    tester,
  ) async {
    await _pumpControls(tester, accessibleNavigation: true);
    final context = tester.element(find.byType(SpeechControls));
    final messages = AppLocalizations.of(context)!;
    await tester.tap(find.byTooltip('Read description'));
    await tester.pump(const Duration(milliseconds: 350));
    tts.emit(PlatformEventType.failed, message: 'native playback failure');
    await tester.pump();
    await tester.pump();
    expect(find.text(messages.speechUnavailable), findsOneWidget);
    expect(find.text(messages.ok), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    expect(find.text(messages.speechUnavailable), findsOneWidget);
    await tester.tap(find.text(messages.ok));
    await tester.pumpAndSettle();
  });

  testWidgets('a rejected pause shows the localized failure', (tester) async {
    await _pumpControls(tester);
    final context = tester.element(find.byType(SpeechControls));
    final messages = AppLocalizations.of(context)!;
    await tester.tap(find.byTooltip('Read description'));
    await tester.pump(const Duration(milliseconds: 350));
    tts.pauseResult = false;
    await tester.tap(find.byTooltip(messages.pauseReading));
    await tester.pump();
    expect(find.text(messages.speechUnavailable), findsOneWidget);
    expect(find.byTooltip(messages.pauseReading), findsOneWidget);
  });

  testWidgets('changing the app language stops speech', (tester) async {
    Widget app(Locale locale) => MaterialApp(
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => SpeechLanguageScope(child: child!),
          home: const Scaffold(
            body: SpeechControls(text: 'Example', readLabel: 'Read'),
          ),
        );
    final speech = TextToSpeechConfig.instance;
    await tester.pumpWidget(app(const Locale('en')));
    await tester.tap(find.byTooltip('Read'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(speech.isPlaying, isTrue);

    await tester.pumpWidget(app(const Locale('en')));
    expect(speech.isPlaying, isTrue);

    await tester.pumpWidget(app(const Locale('de')));
    await tester.pump();
    expect(speech.isActive, isFalse);
    expect(tts.calls.map((call) => call.method), contains('stop'));
    expect(FluentTts().language, 'de');
  });

  testWidgets('resuming refreshes installed voices before reading again', (
    tester,
  ) async {
    final originalVoices = tts.installedVoices;
    addTearDown(() => tts.installedVoices = originalVoices);
    tts.installedVoices = originalVoices.where((v) => v.locale != 'de').toList();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => SpeechLanguageScope(child: child!),
        home: const Scaffold(
          body: SpeechControls(text: 'Example', readLabel: 'Read'),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Read'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    expect(find.text(germanMissingVoiceTexts.title), findsOneWidget);
    expect(tts.requests, isEmpty);
    await tester.tap(find.text(germanMissingVoiceTexts.cancel));
    await tester.pumpAndSettle();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tts.installedVoices = originalVoices;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.tap(find.byTooltip('Read'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(tts.requests, hasLength(1));
    expect(find.text(germanMissingVoiceTexts.title), findsNothing);
  });

  testWidgets('an unavailable voice shows the localized voice dialog', (
    tester,
  ) async {
    FluentTts().language = 'unavailable';
    await _pumpControls(tester);
    await tester.tap(find.byTooltip('Read description'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    final context = tester.element(find.byType(SpeechControls));
    expect(find.text(germanMissingVoiceTexts.title), findsOneWidget);
    expect(
      find.text(AppLocalizations.of(context)!.speechUnavailable),
      findsNothing,
    );
    expect(tts.requests, isEmpty);
    await tester.tap(find.text(germanMissingVoiceTexts.cancel));
    await tester.pumpAndSettle();
  });
}

Future<void> _pumpControls(
  WidgetTester tester, {
  bool accessibleNavigation = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(accessibleNavigation: accessibleNavigation),
        child: child!,
      ),
      home: const Scaffold(
        body: SpeechControls(text: 'Example', readLabel: 'Read description'),
      ),
    ),
  );
}
