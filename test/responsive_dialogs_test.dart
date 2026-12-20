import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodic_kroz_valjevo/core/layout/responsive_layout.dart';
import 'package:vodic_kroz_valjevo/core/theme/app_colors.dart';
import 'package:vodic_kroz_valjevo/core/theme/theme_controller.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/main.dart' show appLocalizationsDelegates;
import 'package:vodic_kroz_valjevo/core/navigation/custom_app_bar.dart';

void main() {
  final authors = <Locale, String>{
    const Locale('de'): 'Andjelka Dzida',
    const Locale('en'): 'Andjelka Dzida',
    const Locale('sr'): 'Anđelka Džida',
    const Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn'):
        'Anđelka Džida',
    const Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Cyrl'):
        'Анђелка Џида',
  };

  for (final entry in authors.entries) {
    test('author text uses the supplied year in ${entry.key}', () async {
      final messages = await AppLocalizations.delegate.load(entry.key);
      for (final year in [2025, 2026, 2040]) {
        expect(messages.appAuthor(year), '© $year ${entry.value}');
      }
    });

    testWidgets('about dialog shows the current year in ${entry.key}', (
      tester,
    ) async {
      final scenario = _Scenario('author', const Size(390, 844), entry.key);
      _setViewport(tester, scenario);
      await tester.pumpWidget(
        _app(
          scenario,
          Builder(
            builder: (context) {
              return Scaffold(
                appBar: customAppBar(context, 'Menu', Colors.blue),
              );
            },
          ),
        ),
      );
      final context = tester.element(find.byType(Scaffold));
      await tester.tap(find.byTooltip(AppLocalizations.of(context)!.aboutApp));
      await tester.pumpAndSettle();

      final expected = '© ${DateTime.now().year} ${entry.value}';
      expect(find.text(expected), findsOneWidget);
    });
  }

  const scenarios = [
    _Scenario('small portrait', Size(320, 480), Locale('de')),
    _Scenario(
      'small landscape',
      Size(640, 360),
      Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Cyrl'),
    ),
    _Scenario('tablet landscape', Size(1280, 800), Locale('en')),
    _Scenario(
      'foldable narrow pane',
      Size(460, 800),
      Locale('en'),
      textScale: 3,
      features: [
        DisplayFeature(
          bounds: Rect.fromLTRB(220, 0, 240, 800),
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.unknown,
        ),
      ],
    ),
    _Scenario(
      'foldable tabletop',
      Size(840, 800),
      Locale('en'),
      textScale: 3,
      features: [
        DisplayFeature(
          bounds: Rect.fromLTRB(0, 400, 840, 400),
          type: DisplayFeatureType.fold,
          state: DisplayFeatureState.postureHalfOpened,
        ),
      ],
    ),
  ];

  for (final scenario in scenarios) {
    testWidgets('about dialog fits ${scenario.name}', (tester) async {
      _setViewport(tester, scenario);
      await tester.pumpWidget(
        _app(
          scenario,
          Builder(
            builder: (context) {
              return Scaffold(
                appBar: customAppBar(
                  context,
                  AppLocalizations.of(context)!.menu,
                  Colors.blue,
                ),
              );
            },
          ),
        ),
      );
      final context = tester.element(find.byType(Scaffold));
      await tester.tap(find.byTooltip(AppLocalizations.of(context)!.aboutApp));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final dialog = find.byType(Dialog);
      expect(dialog, findsOneWidget);
      final logo = tester.widget<Image>(
        find.descendant(of: dialog, matching: find.byType(Image)),
      );
      expect(logo.image, isA<ResizeImage>());
      expect((logo.image as ResizeImage).width, 48);
      final close = find.text(
        MaterialLocalizations.of(context).closeButtonLabel,
      );
      await tester.ensureVisible(close);
      await tester.pump();
      expect(close.hitTestable(), findsOneWidget);
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
    });
  }

  testWidgets('about actions remain reachable in a narrow foldable pane', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    const urlLauncher = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final openedUrls = <String>[];
    messenger.setMockMethodCallHandler(urlLauncher, (call) async {
      if (call.method != 'launch') return null;
      openedUrls.add((call.arguments as Map)['url'] as String);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(urlLauncher, null));
    const scenario = _Scenario(
      'narrow pane',
      Size(460, 800),
      Locale('en'),
      textScale: 3,
      features: [
        DisplayFeature(
          bounds: Rect.fromLTRB(220, 0, 240, 800),
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.unknown,
        ),
      ],
    );
    _setViewport(tester, scenario);
    await tester.pumpWidget(
      _app(
        scenario,
        Builder(
          builder: (context) {
            return Scaffold(appBar: customAppBar(context, 'Menu', Colors.blue));
          },
        ),
      ),
    );
    final context = tester.element(find.byType(Scaffold));
    final messages = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    await tester.tap(find.byTooltip(messages.aboutApp));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.namesRoute == true &&
            widget.properties.label == messages.aboutApp,
      ),
      findsOneWidget,
    );

    for (final label in [messages.privacyPolicy, messages.termsOfUse]) {
      final link = find.text(label);
      await tester.ensureVisible(link);
      await tester.pump();
      expect(link.hitTestable(), findsOneWidget);
      await tester.tap(link);
      await tester.pumpAndSettle();
      // The link asks before leaving the app.
      final open = find.text(messages.openLink);
      await tester.ensureVisible(open);
      await tester.pump();
      expect(open.hitTestable(), findsOneWidget);
      await tester.tap(open);
      await tester.pumpAndSettle();
    }
    expect(openedUrls, [
      'https://andjelkadzida.github.io/vodic_kroz_valjevo/privacy',
      'https://andjelkadzida.github.io/vodic_kroz_valjevo/',
    ]);

    final licenses = find.text(material.viewLicensesButtonLabel);
    await tester.ensureVisible(licenses);
    await tester.pump();
    expect(licenses.hitTestable(), findsOneWidget);
    await tester.tap(licenses);
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
    Navigator.of(tester.element(find.byType(LicensePage))).pop();
    await tester.pumpAndSettle();
    final close = find.text(material.closeButtonLabel);
    await tester.ensureVisible(close);
    await tester.pump();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets(
    'toolbar and Settings work with a keyboard on a short foldable pane',
    (tester) async {
      const scenario = _Scenario(
        'short foldable pane',
        Size(460, 360),
        Locale('de'),
        textScale: 3,
        features: [
          DisplayFeature(
            bounds: Rect.fromLTRB(220, 0, 240, 360),
            type: DisplayFeatureType.hinge,
            state: DisplayFeatureState.unknown,
          ),
        ],
      );
      _setViewport(tester, scenario);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      SharedPreferences.setMockInitialValues({});
      final controller = ThemeController();
      addTearDown(controller.dispose);
      var refreshes = 0;
      await tester.pumpWidget(
        ThemeScope(
          controller: controller,
          child: _app(scenario, const Scaffold()),
        ),
      );
      Navigator.of(tester.element(find.byType(Scaffold))).push<void>(
        MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: customAppBar(
              context,
              AppLocalizations.of(context)!.restaurantsAndHotels,
              AppColors.navy,
              onRefresh: () => refreshes++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(AppBar));
      final messages = AppLocalizations.of(context)!;
      final refresh = find.byTooltip(
        MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      );
      final gear = find.byTooltip(messages.settings);
      final info = find.byTooltip(messages.aboutApp);
      for (final button in [find.byType(BackButton), refresh, gear, info]) {
        expect(button.hitTestable(), findsOneWidget);
        expect(tester.getSize(button).shortestSide, greaterThanOrEqualTo(48));
      }
      expect(tester.getRect(gear).right, tester.getRect(info).left);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.tap(refresh);
      expect(refreshes, 1);
      final gearFocus = Focus.of(
        tester.element(find.byIcon(Icons.settings_outlined)),
      );
      gearFocus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      final dialog = find.byType(AlertDialog);
      expect(
        ModalRoute.of(tester.element(dialog))!.animation!.isCompleted,
        isTrue,
      );
      final system = find.text(messages.themeSystem);
      await Scrollable.ensureVisible(tester.element(system), alignment: 0.5);
      Focus.of(tester.element(system)).requestFocus();
      await tester.pump();
      for (final entry in {
        ThemeMode.light: messages.themeLight,
        ThemeMode.dark: messages.themeDark,
      }.entries) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(controller.mode, entry.key);
        final option = find.text(entry.value);
        expect(Focus.of(tester.element(option)).hasPrimaryFocus, isTrue);
        expect(option.hitTestable(), findsOneWidget);
        expect(
          tester.getSemantics(option),
          isSemantics(label: entry.value, isChecked: true),
        );
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(gearFocus.hasPrimaryFocus, isTrue);

      // Wide enough for "Gaststätten" at 3x beside the buttons: the test font
      // makes every glyph one em wide, so it needs 660px of title space.
      tester.view.physicalSize = const Size(1280, 360);
      tester.view.displayFeatures = const [];
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(gear).dy,
        tester.getCenter(find.byType(BackButton)).dy,
      );
      expect(gear.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('about logo decoding follows the device pixel ratio', (
    tester,
  ) async {
    const scenario = _Scenario('high density', Size(320, 480), Locale('en'));
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = scenario.size * 3;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      _app(
        scenario,
        Builder(
          builder: (context) {
            return Scaffold(appBar: customAppBar(context, 'Menu', Colors.blue));
          },
        ),
      ),
    );
    final context = tester.element(find.byType(Scaffold));
    await tester.tap(find.byTooltip(AppLocalizations.of(context)!.aboutApp));
    await tester.pumpAndSettle();
    final logo = tester.widget<Image>(
      find.descendant(of: find.byType(Dialog), matching: find.byType(Image)),
    );
    expect(logo.image, isA<ResizeImage>());
    expect((logo.image as ResizeImage).width, 144);
  });
}

void _setViewport(WidgetTester tester, _Scenario scenario) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = scenario.size;
  tester.view.displayFeatures = scenario.features;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDisplayFeatures);
}

Widget _app(_Scenario scenario, Widget home) {
  return MaterialApp(
    locale: scenario.locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scenario.textScale)),
      child: FoldableLayout(child: child!),
    ),
    home: home,
  );
}

class _Scenario {
  const _Scenario(
    this.name,
    this.size,
    this.locale, {
    this.textScale = 2,
    this.features = const [],
  });

  final String name;
  final Size size;
  final Locale locale;
  final double textScale;
  final List<DisplayFeature> features;
}
