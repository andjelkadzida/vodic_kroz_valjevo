import 'dart:async';
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_device_info.dart';
import 'package:vodic_kroz_valjevo/core/layout/responsive_layout.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/localization/language.dart';
import 'package:vodic_kroz_valjevo/main.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_page.dart';
import 'package:vodic_kroz_valjevo/features/menu/menu_page.dart';

void main() {
  const verticalHinge = DisplayFeature(
    bounds: Rect.fromLTRB(410, 0, 430, 800),
    type: DisplayFeatureType.hinge,
    state: DisplayFeatureState.unknown,
  );
  const horizontalFold = DisplayFeature(
    bounds: Rect.fromLTRB(0, 400, 840, 400),
    type: DisplayFeatureType.fold,
    state: DisplayFeatureState.postureHalfOpened,
  );

  testWidgets('uses the largest pane and translates its media information', (
    tester,
  ) async {
    _setViewport(tester, const Size(900, 800), pixelRatio: 2);
    tester.view.displayFeatures = const [
      DisplayFeature(
        bounds: Rect.fromLTRB(300, 0, 320, 800),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      ),
      DisplayFeature(
        bounds: Rect.fromLTRB(850, 0, 880, 20),
        type: DisplayFeatureType.cutout,
        state: DisplayFeatureState.unknown,
      ),
    ];
    tester.view.padding = const FakeViewPadding(left: 40, top: 48, right: 20);
    tester.view.viewPadding = const FakeViewPadding(
      left: 40,
      top: 48,
      right: 20,
      bottom: 40,
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 400);
    tester.view.systemGestureInsets = const FakeViewPadding(
      left: 40,
      right: 20,
      bottom: 40,
    );

    await tester.pumpWidget(_testApp());
    final scaffold = find.byKey(const Key('probe'));
    expect(tester.getRect(scaffold), const Rect.fromLTWH(320, 0, 580, 800));
    final media = MediaQuery.of(tester.element(scaffold));
    expect(media.size, const Size(580, 800));
    expect(media.padding, const EdgeInsets.only(top: 24, right: 10));
    expect(
      media.viewPadding,
      const EdgeInsets.only(top: 24, right: 10, bottom: 20),
    );
    expect(media.viewInsets.bottom, 200);
    expect(
      media.systemGestureInsets,
      const EdgeInsets.only(right: 10, bottom: 20),
    );
    expect(
      media.displayFeatures.single.bounds,
      const Rect.fromLTRB(530, 0, 560, 20),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('flat folds use the full window; half-open folds split it', (
    tester,
  ) async {
    _setViewport(tester, const Size(840, 800));
    tester.view.displayFeatures = const [
      DisplayFeature(
        bounds: Rect.fromLTRB(0, 400, 840, 400),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureFlat,
      ),
    ];
    await tester.pumpWidget(_testApp());
    final scaffold = find.byKey(const Key('probe'));
    expect(tester.getRect(scaffold), const Rect.fromLTWH(0, 0, 840, 800));

    tester.view.displayFeatures = const [horizontalFold];
    await tester.pump();
    expect(tester.getRect(scaffold), const Rect.fromLTWH(0, 0, 840, 400));
    expect(MediaQuery.of(tester.element(scaffold)).size, const Size(840, 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard insets are adjusted for a horizontal fold', (
    tester,
  ) async {
    _setViewport(tester, const Size(840, 800));
    tester.view.displayFeatures = const [
      DisplayFeature(
        bounds: Rect.fromLTRB(0, 500, 840, 500),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureHalfOpened,
      ),
    ];
    tester.view.viewInsets = const FakeViewPadding(bottom: 380);
    await tester.pumpWidget(_testApp());
    final scaffold = find.byKey(const Key('probe'));
    final media = MediaQuery.of(tester.element(scaffold));
    expect(media.size, const Size(840, 500));
    expect(media.viewInsets.bottom, 80);
    expect(tester.takeException(), isNull);
  });

  testWidgets('startup splash avoids the hinge', (tester) async {
    _setViewport(tester, const Size(840, 800));
    tester.view.displayFeatures = const [verticalHinge];
    final initialization = Completer<bool>();
    await tester.pumpWidget(
      ApplicationBootstrap(initialize: () => initialization.future),
    );
    await tester.pump();
    expect(
      tester.getRect(find.byType(Scaffold)),
      const Rect.fromLTWH(0, 0, 410, 800),
    );
    expect(
      tester.getRect(find.byType(CircularProgressIndicator)).right,
      lessThanOrEqualTo(410),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'a focused report draft survives folding with the keyboard open',
    (tester) async {
      _setViewport(tester, const Size(840, 800));
      tester.view.displayFeatures = const [verticalHinge];
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => FoldableLayout(child: child!),
          home: BugReportPage(
            deviceInfoLoader: () async => const BugReportDeviceInfo(
              deviceModel: 'Test',
              operatingSystemVersion: '1',
            ),
          ),
        ),
      );
      await tester.pump();
      final title = find.byType(TextFormField).first;
      await tester.ensureVisible(title);
      await tester.enterText(title, 'Unsent report');
      await tester.pump();

      tester.view.displayFeatures = const [horizontalFold];
      tester.view.viewInsets = const FakeViewPadding(bottom: 500);
      await tester.pump();
      await tester.ensureVisible(title);
      await tester.pump();
      expect(
        tester.widget<TextFormField>(title).controller!.text,
        'Unsent report',
      );
      final editable = find.descendant(
        of: title,
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(editable).focusNode.hasFocus, isTrue);
      expect(title.hitTestable(), findsOneWidget);
      expect(tester.getRect(title).bottom, lessThanOrEqualTo(300));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      semantics.dispose();
    },
  );

  testWidgets('narrow foldable navigation keeps accessible tap targets', (
    tester,
  ) async {
    _setViewport(tester, const Size(460, 800));
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.displayFeatures = const [
      DisplayFeature(
        bounds: Rect.fromLTRB(220, 0, 240, 800),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        builder: (context, child) => FoldableLayout(child: child!),
        home: const MenuPage(),
      ),
    );
    await tester.pump();
    final messages = AppLocalizations.of(
      tester.element(find.byType(MenuPage)),
    )!;
    final menu = find.byType(PopupMenuButton<int>);
    expect(tester.getSize(menu).shortestSide, greaterThanOrEqualTo(48));
    Focus.of(tester.element(find.byIcon(Icons.more_horiz))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final semantics = tester.ensureSemantics();
    for (final label in [
      messages.homePage,
      messages.mapPage,
      messages.menu,
      messages.languageMenu,
      messages.bugReport,
    ]) {
      final target = find.ancestor(
        of: find.text(label).last,
        matching: find.byType(PopupMenuItem<int>),
      );
      await tester.ensureVisible(target);
      await tester.pump();
      expect(
        tester.getSize(target).shortestSide,
        greaterThanOrEqualTo(48),
        reason: '$label must have a 48dp tap target',
      );
      expect(target.hitTestable(), findsOneWidget);
    }
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    tester.view.displayFeatures = const [];
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuButton<int>), findsOneWidget);
    await tester.tap(find.text(messages.languageMenu).last);
    await tester.pumpAndSettle();
    expect(find.byType(LanguageButton), findsNWidgets(4));
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('navigation and language sheet survive posture changes', (
    tester,
  ) async {
    _setViewport(tester, const Size(840, 800));
    tester.view.displayFeatures = const [verticalHinge];
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    SharedPreferences.setMockInitialValues({'isFirstRun': false});
    await tester.pumpWidget(const VodicKrozValjevo(isFirstRun: false));
    await tester.pump();
    expect(
      tester.getRect(find.byType(Scaffold)),
      const Rect.fromLTWH(0, 0, 410, 800),
    );
    await tester.tap(find.byType(ElevatedButton).first);
    await tester.pumpAndSettle();
    expect(find.byType(MenuPage), findsOneWidget);

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    expect(find.byType(LanguageButton), findsNWidgets(4));
    expect(
      tester.getRect(find.byType(LanguageButton).first).right,
      lessThanOrEqualTo(410),
    );

    tester.view.displayFeatures = const [];
    await tester.pumpAndSettle();
    expect(find.byType(LanguageButton), findsNWidgets(4));
    expect(
      MediaQuery.of(tester.element(find.byType(LanguageButton).first)).size,
      const Size(840, 800),
    );

    tester.view.displayFeatures = const [horizontalFold];
    await tester.pumpAndSettle();
    expect(find.byType(LanguageButton), findsNWidgets(4));
    expect(
      tester.getRect(find.byType(LanguageButton).first).bottom,
      lessThanOrEqualTo(400),
    );
    Navigator.of(tester.element(find.byType(LanguageButton).first)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(MenuPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _setViewport(WidgetTester tester, Size size, {double pixelRatio = 1}) {
  tester.view.devicePixelRatio = pixelRatio;
  tester.view.physicalSize = size * pixelRatio;
  addTearDown(tester.view.reset);
}

Widget _testApp() {
  return MaterialApp(
    builder: (context, child) => FoldableLayout(child: child!),
    home: const Scaffold(key: Key('probe'), body: TextField()),
  );
}
