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

import 'support/fake_tts_platform.dart';
import 'support/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final tts = FakeTtsPlatform();

  setUpAll(() {
    TtsPlatform.instance = tts;
  });

  setUp(() async {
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
    tts.voicesCompleter = null;
    await FluentTts().stop();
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

  testWidgets('Play stays in place and Stop appears next to it on the left', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        const Scaffold(
          body: Align(
            alignment: Alignment.centerRight,
            child: SpeechControls(
              contentId: 'description',
              text: 'Description',
              readLabel: 'Read description',
            ),
          ),
        ),
        locale: const Locale('de'),
      ),
    );
    final context = tester.element(find.byType(SpeechControls));
    final messages = AppLocalizations.of(context)!;
    final play = tester.getCenter(find.byIcon(Icons.play_arrow));

    await tester.tap(find.byTooltip('Read description'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.getCenter(find.byIcon(Icons.pause)), play);
    final stop = tester.getCenter(find.byIcon(Icons.stop));
    expect(stop.dy, play.dy);
    expect(play.dx - stop.dx, greaterThanOrEqualTo(48));

    await tester.tap(find.byTooltip(messages.stopReading));
    await tester.pump();
    expect(tester.getCenter(find.byIcon(Icons.play_arrow)), play);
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

  testWidgets(
    'other content with identical text can stop but not pause speech',
    (tester) async {
      tts.autoStart = false;
      var showFirst = true;
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  if (showFirst)
                    const SpeechControls(
                      key: ValueKey('first'),
                      contentId: 'first',
                      text: 'Shared text',
                      readLabel: 'Read first',
                    ),
                  const SpeechControls(
                    key: ValueKey('second'),
                    contentId: 'second',
                    text: 'Shared text',
                    readLabel: 'Read second',
                  ),
                  TextButton(
                    onPressed: () => setState(() => showFirst = false),
                    child: const Text('Hide first'),
                  ),
                ],
              ),
            ),
          ),
          locale: const Locale('de'),
        ),
      );
      final context = tester.element(find.byType(SpeechControls).first);
      final messages = AppLocalizations.of(context)!;
      await tester.tap(find.byTooltip('Read first'));
      await tester.pump();
      expect(find.byTooltip(messages.stopReading), findsNWidgets(2));
      expect(find.byTooltip(messages.pauseReading), findsOneWidget);
      expect(find.byTooltip('Read second'), findsOneWidget);

      await tester.tap(find.text('Hide first'));
      await tester.pump();
      expect(find.byTooltip(messages.stopReading), findsOneWidget);
      expect(find.byTooltip(messages.pauseReading), findsNothing);
      await tester.tap(find.byTooltip(messages.stopReading));
      await tester.pump();
      expect(find.byTooltip(messages.stopReading), findsNothing);
      expect(tts.calls.map((call) => call.method), contains('stop'));
    },
  );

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

  testWidgets('reading another text replaces the current one and keeps focus', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        const Scaffold(
          body: Column(
            children: [
              SpeechControls(
                contentId: 'first',
                text: 'First',
                readLabel: 'Read first',
              ),
              SpeechControls(
                contentId: 'second',
                text: 'Second',
                readLabel: 'Read second',
              ),
            ],
          ),
        ),
        locale: const Locale('de'),
      ),
    );
    final context = tester.element(find.byType(SpeechControls).first);
    final messages = AppLocalizations.of(context)!;
    await tester.tap(find.byTooltip('Read first'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byTooltip(messages.stopReading), findsNWidgets(2));

    final primary = find
        .descendant(
          of: find.byType(SpeechControls).last,
          matching: find.byType(IconButton),
        )
        .first;
    final primaryFocus = tester.widget<IconButton>(primary).focusNode!;
    primaryFocus.requestFocus();
    await tester.pump();
    // The engine has not confirmed the stop of the first text yet.
    tts.stopCompleter = Completer<void>();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(tts.requests.last.text, 'Second');
    expect(find.byTooltip('Read first'), findsOneWidget);
    expect(find.byTooltip('Read second'), findsNothing);
    expect(find.byTooltip(messages.pauseReading), findsOneWidget);
    expect(tester.widget<IconButton>(primary).onPressed, isNotNull);
    expect(primaryFocus.hasPrimaryFocus, isTrue);
    tts.stopCompleter!.complete();
    await tester.pumpAndSettle();
  });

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

  testWidgets('remounted controls report a native failure', (tester) async {
    var visible = true;
    late StateSetter update;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return visible
                  ? const SpeechControls(
                      contentId: 'example',
                      text: 'Example',
                      readLabel: 'Read',
                    )
                  : const SizedBox.shrink();
            },
          ),
        ),
        locale: const Locale('de'),
      ),
    );
    final messages = AppLocalizations.of(
      tester.element(find.byType(SpeechControls)),
    )!;
    await tester.tap(find.byTooltip('Read'));
    await tester.pump(const Duration(milliseconds: 350));
    update(() => visible = false);
    await tester.pump();
    update(() => visible = true);
    await tester.pump();
    tts.emit(PlatformEventType.failed, message: 'native playback failure');
    await tester.pump();
    await tester.pump();
    expect(find.text(messages.speechUnavailable), findsOneWidget);
  });

  testWidgets('remounted controls show one missing voice dialog', (
    tester,
  ) async {
    tts.voicesCompleter = Completer<List<Voice>>();
    var visible = true;
    late StateSetter update;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return visible
                  ? const Column(
                      children: [
                        SpeechControls(
                          contentId: 'example',
                          text: 'Example',
                          readLabel: 'Read first',
                        ),
                        SpeechControls(
                          contentId: 'example',
                          text: 'Example',
                          readLabel: 'Read second',
                        ),
                      ],
                    )
                  : const SizedBox.shrink();
            },
          ),
        ),
        locale: const Locale('de'),
      ),
    );
    await tester.tap(find.byTooltip('Read first'));
    await tester.pump();
    update(() => visible = false);
    await tester.pump();
    update(() => visible = true);
    await tester.pump();
    tts.voicesCompleter!.complete(const [
      Voice(id: 'en', name: 'English', locale: 'en'),
    ]);
    await tester.pump();
    await tester.pump();
    final dialogTitle = find.text(
      germanMissingVoiceTexts.title,
      skipOffstage: false,
    );
    expect(dialogTitle, findsOneWidget);
    expect(tts.requests, isEmpty);
    await tester.tap(find.text(germanMissingVoiceTexts.cancel));
    await tester.pumpAndSettle();
    expect(dialogTitle, findsNothing);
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

  testWidgets('changing the app language stops speech, its script does not', (
    tester,
  ) async {
    Widget app(Locale locale) => MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => SpeechLanguageScope(child: child!),
      home: Scaffold(
        body: Builder(
          builder: (context) {
            final messages = AppLocalizations.of(context)!;
            return SpeechControls(
              key: ValueKey(messages.localeName),
              contentId: 'surface',
              text: messages.surface,
              readLabel: 'Read',
            );
          },
        ),
      ),
    );
    Locale serbian(String script) =>
        Locale.fromSubtags(languageCode: 'sr', scriptCode: script);
    final speech = FluentTts();
    await tester.pumpWidget(app(serbian('Latn')));
    await tester.tap(find.byTooltip('Read'));
    await tester.pump(const Duration(milliseconds: 350));
    final original = speech.current!;
    expect(original.text, 'Površina');

    await tester.pumpWidget(app(serbian('Cyrl')));
    await tester.pump();
    final controls = find.byType(SpeechControls);
    final messages = AppLocalizations.of(tester.element(controls))!;
    expect(tester.widget<SpeechControls>(controls).text, 'Површина');
    expect(speech.current, same(original));
    expect(find.byTooltip(messages.stopReading), findsOneWidget);
    expect(find.byTooltip(messages.pauseReading), findsOneWidget);
    await tester.tap(find.byTooltip(messages.pauseReading));
    await tester.pump();
    expect(find.byTooltip(messages.resumeReading), findsOneWidget);
    await tester.tap(find.byTooltip(messages.resumeReading));
    await tester.pump();
    expect(find.byTooltip(messages.pauseReading), findsOneWidget);
    expect(speech.current, same(original));

    tts.emit(PlatformEventType.failed, message: 'native playback failure');
    await tester.pump();
    await tester.pump();
    expect(find.text(messages.speechUnavailable), findsOneWidget);

    await tester.tap(find.byTooltip('Read'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(speech.current?.text, 'Површина');

    await tester.pumpWidget(app(const Locale('de')));
    await tester.pump();
    expect(speech.isBusy, isFalse);
    expect(find.byTooltip('Read'), findsOneWidget);
    expect(find.byIcon(Icons.stop), findsNothing);
    expect(tts.calls.map((call) => call.method), contains('stop'));
    expect(speech.language, 'de');
  });

  testWidgets('resuming refreshes installed voices before reading again', (
    tester,
  ) async {
    final originalVoices = tts.installedVoices;
    addTearDown(() => tts.installedVoices = originalVoices);
    tts.installedVoices = originalVoices
        .where((v) => v.locale != 'de')
        .toList();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => SpeechLanguageScope(child: child!),
        home: const Scaffold(
          body: SpeechControls(
            contentId: 'example',
            text: 'Example',
            readLabel: 'Read',
          ),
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
        body: SpeechControls(
          contentId: 'example',
          text: 'Example',
          readLabel: 'Read description',
        ),
      ),
    ),
  );
}
