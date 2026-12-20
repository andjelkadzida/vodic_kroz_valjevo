import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodic_kroz_valjevo/core/network/connection_problem_view.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';

import 'support/offline_test_support.dart';
import 'support/platform_mocks.dart';
import 'support/test_app.dart';

void main() {
  const settingsChannel = MethodChannel('com.spencerccf.app_settings/methods');
  late List<MethodCall> settingsCalls;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    settingsCalls = mockAppSettings();
    mockConnectivity(online: false);
  });

  testWidgets(
    'offline settings and retry work with keyboard and screen readers',
    (tester) async {
      final semantics = tester.ensureSemantics();
      var retries = 0;
      try {
        await tester.pumpWidget(
          offlineApp(
            ConnectionProblemView(disconnected: true, onRetry: () => retries++),
          ),
        );
        final context = tester.element(find.byType(ConnectionProblemView));
        final messages = AppLocalizations.of(context)!;
        final settingsButton = find.text(messages.openSettings);
        Focus.of(tester.element(settingsButton)).requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(settingsCalls, hasLength(1));

        final retry = find.text(messages.retryConnection);
        final retryNode = tester.getSemantics(retry);
        tester.semantics.tap(find.semantics.byLabel(retryNode.label));
        await tester.pump();
        expect(retries, 1);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('failed settings launch is reported in the selected language', (
    tester,
  ) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(settingsChannel, (_) async {
          throw PlatformException(code: 'unavailable');
        });
    await tester.pumpWidget(
      offlineApp(
        const ConnectionProblemView(disconnected: true),
        locale: const Locale('de'),
      ),
    );
    final context = tester.element(find.byType(ConnectionProblemView));
    final messages = AppLocalizations.of(context)!;
    await tester.tap(find.text(messages.openSettings));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text(messages.networkSettingsFailed), findsOneWidget);
    expect(find.text(messages.ok), findsOneWidget);
  });

  testWidgets('settings errors after leaving the screen do not open a dialog', (
    tester,
  ) async {
    final request = Completer<Object?>();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(settingsChannel, (_) => request.future);
    await tester.pumpWidget(
      offlineApp(const ConnectionProblemView(disconnected: true)),
    );
    final context = tester.element(find.byType(ConnectionProblemView));
    final messages = AppLocalizations.of(context)!;
    await tester.tap(find.text(messages.openSettings));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    request.completeError(PlatformException(code: 'unavailable'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings failure remains visible at large iOS text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(settingsChannel, (_) async {
          throw PlatformException(code: 'unavailable');
        });
    try {
      setTestViewport(tester, const Size(320, 480));
      await tester.pumpWidget(
        offlineApp(
          const ConnectionProblemView(disconnected: true),
          locale: const Locale('de'),
          textScale: 3,
        ),
      );
      final context = tester.element(find.byType(ConnectionProblemView));
      final messages = AppLocalizations.of(context)!;
      final settingsButton = find.text(messages.openSettings);
      await tester.ensureVisible(settingsButton);
      await tester.pump();
      await tester.tap(settingsButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      expect(
        find.descendant(
          of: dialog,
          matching: find.text(messages.networkSettingsFailed),
        ),
        findsOneWidget,
      );
      final close = find.descendant(
        of: dialog,
        matching: find.text(messages.ok),
      );
      await tester.ensureVisible(close);
      await tester.pump();
      expect(close.hitTestable(), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
      semantics.dispose();
    }
  });

  testWidgets('iOS guidance and actions remain accessible at large text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      setTestViewport(tester, const Size(320, 480));
      await tester.pumpWidget(
        offlineApp(
          ConnectionProblemView(disconnected: true, onRetry: () {}),
          locale: const Locale('de'),
          textScale: 3,
        ),
      );
      await tester.pump();
      final context = tester.element(find.byType(ConnectionProblemView));
      final messages = AppLocalizations.of(context)!;
      expect(find.text(messages.networkSettingsIosHint), findsOneWidget);
      final settings = find.text(messages.openSettings);
      await tester.ensureVisible(settings);
      await tester.pump();
      expect(settings.hitTestable(), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
      semantics.dispose();
    }
  });

  const locales = <_OfflineLocale>[
    _OfflineLocale(
      Locale('en'),
      'No Internet Connection!',
      'Open Settings',
      'Try again',
    ),
    _OfflineLocale(
      Locale('de'),
      'Keine Internetverbindung!',
      'Einstellungen öffnen',
      'Erneut versuchen',
    ),
    _OfflineLocale(
      Locale('sr'),
      'Nema internet konekcije!',
      'Otvori podešavanja',
      'Pokušaj ponovo',
    ),
    _OfflineLocale(
      Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn'),
      'Nema internet konekcije!',
      'Otvori podešavanja',
      'Pokušaj ponovo',
    ),
    _OfflineLocale(
      Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Cyrl'),
      'Нема интернет конекције!',
      'Отвори подешавања',
      'Покушај поново',
    ),
  ];

  for (final locale in locales) {
    testWidgets('offline controls are localized for ${locale.locale}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          offlineApp(
            ConnectionProblemView(disconnected: true, onRetry: () {}),
            locale: locale.locale,
          ),
        );
        await tester.pump();
        expect(find.text(locale.message), findsOneWidget);
        final settingsButton = find.text(locale.settings);
        final retryButton = find.text(locale.retry);
        expect(settingsButton, findsOneWidget);
        expect(retryButton, findsOneWidget);
        final settingsNode = tester.getSemantics(settingsButton);
        final retryNode = tester.getSemantics(retryButton);
        expect(
          settingsNode.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
        );
        expect(
          retryNode.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      } finally {
        semantics.dispose();
      }
    });
  }
}

class _OfflineLocale {
  const _OfflineLocale(this.locale, this.message, this.settings, this.retry);

  final Locale locale;
  final String message;
  final String settings;
  final String retry;
}
