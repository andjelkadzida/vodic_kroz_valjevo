import 'dart:async';

import 'package:fluent_tts/fluent_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/main.dart' show appLocalizationsDelegates;
import 'package:vodic_kroz_valjevo/text_to_speech/speech_controls.dart';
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
    TextToSpeechConfig.instance.setLanguage('de');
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
    expect(find.byTooltip(messages.pauseReading), findsOneWidget);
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

  testWidgets('an unavailable voice is reported', (tester) async {
    TextToSpeechConfig.instance.setLanguage('unavailable');
    await _pumpControls(tester);
    await tester.tap(find.byTooltip('Read description'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    final context = tester.element(find.byType(SpeechControls));
    expect(
      find.text(AppLocalizations.of(context)!.speechUnavailable),
      findsOneWidget,
    );
    expect(tts.requests, isEmpty);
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
