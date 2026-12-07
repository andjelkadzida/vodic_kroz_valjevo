import 'dart:async';
import 'dart:io';
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter_test/flutter_test.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodic_kroz_valjevo/database_config/tour_data_service.dart';
import 'package:vodic_kroz_valjevo/helper/accessibility_theme.dart';
import 'package:vodic_kroz_valjevo/helper/responsive_layout.dart';
import 'package:vodic_kroz_valjevo/helper/appearance_settings.dart';
import 'package:vodic_kroz_valjevo/helper/theme_controller.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/main.dart';
import 'package:vodic_kroz_valjevo/navigation/custom_app_bar.dart';
import 'package:vodic_kroz_valjevo/maps_navigation/map_builder.dart';
import 'package:vodic_kroz_valjevo/pages/about_city.dart';
import 'package:vodic_kroz_valjevo/pages/bug_report.dart';
import 'package:vodic_kroz_valjevo/pages/home_page.dart';
import 'package:vodic_kroz_valjevo/pages/hotels/hotel_details.dart';
import 'package:vodic_kroz_valjevo/pages/hotels/hotels.dart';
import 'package:vodic_kroz_valjevo/pages/hotels_and_restaurants.dart';
import 'package:vodic_kroz_valjevo/pages/menu/menu_page.dart';
import 'package:vodic_kroz_valjevo/pages/parks/park_details.dart';
import 'package:vodic_kroz_valjevo/pages/restaurants/restaurant_details.dart';
import 'package:vodic_kroz_valjevo/pages/restaurants/restaurants.dart';
import 'package:vodic_kroz_valjevo/pages/sights/sight_details_page.dart';
import 'package:vodic_kroz_valjevo/pages/sights/sights.dart';
import 'package:vodic_kroz_valjevo/pages/sport_and_recreation.dart';
import 'package:vodic_kroz_valjevo/pages/sports/sport_details.dart';
import 'package:vodic_kroz_valjevo/policies/terms_of_use.dart';

import 'support/fake_parse_client.dart';
import 'support/tour_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeParseClient client;
  const connectivity = MethodChannel('dev.fluttercommunity.plus/connectivity');
  const events = MethodChannel('dev.fluttercommunity.plus/connectivity_status');
  const tts = MethodChannel('fluent_tts/methods');

  setUpAll(() async {
    client = FakeParseClient(makeTourFixtures());
    await Parse().initialize(
      'test-application',
      'https://example.test/parse',
      clientKey: 'test-client',
      appName: 'Test',
      appVersion: '1',
      appPackageName: 'test.app',
      coreStore: CoreStoreMemoryImp(),
      fileDirectory: Directory.systemTemp.path,
      restRetryIntervals: [],
      clientCreator: (
              {required bool sendSessionId,
              SecurityContext? securityContext}) =>
          client,
    );
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    for (final collection in TourCollection.values) {
      TourDataService.instance.refresh(collection);
    }
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(connectivity, (_) async => ['none']);
    messenger.setMockMethodCallHandler(events, (_) async => null);
    messenger.setMockMethodCallHandler(tts, (_) async => 1);
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(connectivity, null);
    messenger.setMockMethodCallHandler(events, null);
    messenger.setMockMethodCallHandler(tts, null);
  });

  final screens = <_Screen>[
    _Screen('home', () => const HomePage()),
    _Screen('menu', () => const MenuPage()),
    _Screen('sights', () => Sights()),
    _Screen('recreation', () => const SportsAndRecreation()),
    _Screen('about city', () => const AboutCity()),
    _Screen('hotel and restaurant menu', () => const HotelsAndRestaurants()),
    _Screen('hotels', () => const Hotels()),
    _Screen('restaurants', () => const Restaurants()),
    _Screen('map', () => const MapPage()),
    _Screen('sight details', () => const SightDetailsPage(sightId: 'Sights1')),
    _Screen('park details', () => const ParkDetailsPage(parkId: 'Parks1')),
    _Screen('sport details', () => const SportDetailsPage(sportId: 'Sports1')),
    _Screen('hotel details', () => const HotelDetailsPage(hotelId: 'Hotels1')),
    _Screen('restaurant details',
        () => const RestaurantDetailsPage(restaurantId: 'Restaurants1')),
    _Screen('bug report', () => const BugReportPage()),
  ];

  for (final screen in screens) {
    testWidgets('${screen.name} renders a readable dark interface',
        (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      try {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: appTheme(Brightness.light),
            darkTheme: appTheme(Brightness.dark),
            themeMode: ThemeMode.system,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: FoldableLayout(child: child!),
            ),
            home: screen.build(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
        expect(tester.takeException(), isNull);
        final context = tester.element(find.byType(Scaffold).first);
        expect(Theme.of(context).brightness, Brightness.dark);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        semantics.dispose();
      }
    });
  }

  testWidgets('terms of use email link uses the dark link color',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: appTheme(Brightness.dark),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showTermsOfUse(context),
              child: const Text('Open terms'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open terms'));
    await tester.pumpAndSettle();

    const email = 'andjelkadzida@gmail.com';
    final link = tester.widget<RichText>(find.byWidgetPredicate((widget) =>
        widget is RichText && widget.text.toPlainText().endsWith(email)));
    Color? color;
    link.text.visitChildren((span) {
      if (span is TextSpan && span.text == email) color = span.style?.color;
      return true;
    });
    expect(color, accessibleLinkColorDark);
  });

  testWidgets('startup splash follows the system dark setting', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final initialization = Completer<bool>();
    try {
      await tester.pumpWidget(
        ApplicationBootstrap(initialize: () => initialization.future),
      );
      await tester.pump();
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, darkScaffoldColor);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      semantics.dispose();
    }
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('appearance switches, persists and follows system on $platform',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'isFirstRun': false,
        'scriptCode': 'en',
      });
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(const VodicKrozValjevo(isFirstRun: false));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final messages =
          AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
      await tester.tap(find.text(messages.getStarted));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byTooltip(messages.aboutApp));
      await tester.pumpAndSettle();
      expect(find.text(messages.aboutAppDescription), findsOneWidget);
      expect(find.byType(AppearanceSettings), findsNothing);
      final closeAbout = find.text(MaterialLocalizations.of(
        tester.element(find.byType(Dialog)),
      ).closeButtonLabel);
      await tester.ensureVisible(closeAbout);
      await tester.tap(closeAbout);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(messages.settings));
      await tester.pumpAndSettle();
      expect(find.text(messages.settings), findsOneWidget);
      expect(find.text(messages.aboutAppDescription), findsNothing);

      Future<void> choose(String label) async {
        final option = find.text(label);
        await tester.ensureVisible(option);
        await tester.tap(option);
        await tester.pumpAndSettle();
      }

      Brightness brightness() =>
          Theme.of(tester.element(find.byType(AppearanceSettings))).brightness;

      await choose(messages.themeDark);
      expect(brightness(), Brightness.dark);
      expect((await SharedPreferences.getInstance()).getString('themeMode'),
          'dark');
      await choose(messages.themeLight);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(brightness(), Brightness.light);
      await choose(messages.themeSystem);
      expect(brightness(), Brightness.dark);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(brightness(), Brightness.light);
      await choose(messages.themeDark);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(const VodicKrozValjevo(isFirstRun: false));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
          ThemeMode.dark);
      expect(Theme.of(tester.element(find.byType(Scaffold))).brightness,
          Brightness.dark);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('saved appearance applies to the Flutter startup splash',
      (tester) async {
    SharedPreferences.setMockInitialValues({'themeMode': 'dark'});
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final initialization = Completer<bool>();
    await tester.pumpWidget(
        ApplicationBootstrap(initialize: () => initialization.future));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        darkScaffoldColor);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('appearance choices reflow at 300% text in each language',
      (tester) async {
    tester.view.physicalSize = const Size(460, 480);
    tester.view.devicePixelRatio = 1;
    tester.view.displayFeatures = const [
      DisplayFeature(
        bounds: Rect.fromLTRB(220, 0, 240, 480),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      ),
    ];
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetDisplayFeatures);
    final controller = ThemeController();
    addTearDown(controller.dispose);
    final semantics = tester.ensureSemantics();
    try {
      for (final locale in AppLocalizations.supportedLocales) {
        await tester.pumpWidget(ThemeScope(
          controller: controller,
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: appTheme(Brightness.dark),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(3),
              ),
              child: FoldableLayout(child: child!),
            ),
            home: Builder(
              builder: (context) => Scaffold(
                appBar: customAppBar(
                  context,
                  AppLocalizations.of(context)!.menu,
                  const Color.fromRGBO(11, 20, 32, 1),
                ),
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        final messages =
            AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
        final gear = find.byTooltip(messages.settings);
        expect(gear.hitTestable(), findsOneWidget);
        await tester.tap(gear);
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byType(AlertDialog)).right,
            lessThanOrEqualTo(220));
        final expectedThemeLabel = locale.languageCode == 'en'
            ? 'Theme'
            : locale.languageCode == 'de'
                ? 'Thema'
                : locale.scriptCode == 'Latn'
                    ? 'Tema'
                    : 'Тема';
        expect(messages.appearance, expectedThemeLabel);
        final themeLabel = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(messages.appearance),
        );
        expect(themeLabel, findsOneWidget);
        final settingsTitle = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(messages.settings),
        );
        expect(tester.widget<Text>(settingsTitle).textAlign, TextAlign.center);
        for (final label in [
          messages.themeSystem,
          messages.themeLight,
          messages.themeDark,
        ]) {
          final option = find.text(label);
          await Scrollable.ensureVisible(tester.element(option),
              alignment: 0.5);
          await tester.pump();
          expect(option.hitTestable(), findsOneWidget, reason: label);
        }
        final close = find.text(messages.close);
        expect(close.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tester.tap(close);
        await tester.pumpAndSettle();
      }
      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('appearance save failure is visible and retains selection',
      (tester) async {
    final controller = _FailingThemeController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(ThemeScope(
      controller: controller,
      child: const MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: AppearanceSettings()),
      ),
    ));
    final messages =
        AppLocalizations.of(tester.element(find.byType(AppearanceSettings)))!;
    await tester.tap(find.text(messages.themeDark));
    await tester.pumpAndSettle();
    expect(find.text(messages.appearanceSaveFailed), findsOneWidget);
    expect(controller.mode, ThemeMode.system);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('invalid saved appearance is reported, not silently accepted', () async {
    SharedPreferences.setMockInitialValues({'themeMode': 'invalid'});
    final controller = ThemeController();
    addTearDown(controller.dispose);
    await expectLater(controller.load(), throwsFormatException);
  });
}

class _FailingThemeController extends ThemeController {
  @override
  Future<void> select(ThemeMode mode) async =>
      throw StateError('Preferences unavailable');
}

class _Screen {
  const _Screen(this.name, this.build);

  final String name;
  final Widget Function() build;
}
