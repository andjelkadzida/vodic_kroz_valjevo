import 'dart:io';
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodic_kroz_valjevo/data/tour_data_service.dart';
import 'package:vodic_kroz_valjevo/core/layout/responsive_layout.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/features/map/map_page.dart';
import 'package:vodic_kroz_valjevo/features/about_city/about_city_page.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_page.dart';
import 'package:vodic_kroz_valjevo/features/home/home_page.dart';
import 'package:vodic_kroz_valjevo/features/hospitality/hotel_details_page.dart';
import 'package:vodic_kroz_valjevo/features/hospitality/hotels_page.dart';
import 'package:vodic_kroz_valjevo/features/hospitality/hospitality_page.dart';
import 'package:vodic_kroz_valjevo/features/menu/menu_page.dart';
import 'package:vodic_kroz_valjevo/features/recreation/park_details_page.dart';
import 'package:vodic_kroz_valjevo/features/hospitality/restaurant_details_page.dart';
import 'package:vodic_kroz_valjevo/features/hospitality/restaurants_page.dart';
import 'package:vodic_kroz_valjevo/features/sights/sight_details_page.dart';
import 'package:vodic_kroz_valjevo/features/sights/sights_page.dart';
import 'package:vodic_kroz_valjevo/features/recreation/recreation_page.dart';
import 'package:vodic_kroz_valjevo/features/recreation/sport_details_page.dart';

import 'support/fake_parse_client.dart';
import 'support/tour_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeParseClient client;
  const connectivity = MethodChannel('dev.fluttercommunity.plus/connectivity');
  const events = MethodChannel('dev.fluttercommunity.plus/connectivity_status');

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
      clientCreator: ({
        required bool sendSessionId,
        SecurityContext? securityContext,
      }) => client,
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
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(connectivity, null);
    messenger.setMockMethodCallHandler(events, null);
  });

  final screens = <_Screen>[
    _Screen('home', () => const HomePage()),
    _Screen('menu', () => const MenuPage()),
    _Screen('sights', () => SightsPage()),
    _Screen('recreation', () => const RecreationPage()),
    _Screen('about city', () => const AboutCityPage()),
    _Screen('hotel and restaurant menu', () => const HospitalityPage()),
    _Screen('hotels', () => const HotelsPage()),
    _Screen('restaurants', () => const RestaurantsPage()),
    _Screen('map', () => const MapPage()),
    _Screen('sight details', () => const SightDetailsPage(sightId: 'Sights1')),
    _Screen('park details', () => const ParkDetailsPage(parkId: 'Parks1')),
    _Screen('sport details', () => const SportDetailsPage(sportId: 'Sports1')),
    _Screen('hotel details', () => const HotelDetailsPage(hotelId: 'Hotels1')),
    _Screen(
      'restaurant details',
      () => const RestaurantDetailsPage(restaurantId: 'Restaurants1'),
    ),
    _Screen('bug report', () => const BugReportPage()),
  ];

  const scenarios = [
    _Scenario('phone', Size(390, 844), 1.5),
    _Scenario('foldable book', Size(720, 840), 3, [
      DisplayFeature(
        bounds: Rect.fromLTRB(350, 0, 370, 840),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      ),
    ]),
    _Scenario('foldable tabletop', Size(840, 800), 3, [
      DisplayFeature(
        bounds: Rect.fromLTRB(0, 400, 840, 400),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureHalfOpened,
      ),
    ]),
    _Scenario('foldable narrow pane', Size(460, 800), 3, [
      DisplayFeature(
        bounds: Rect.fromLTRB(220, 0, 240, 800),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      ),
    ]),
  ];

  for (final screen in screens) {
    for (final scenario in scenarios) {
      testWidgets(
        '${screen.name} exposes labeled, usable controls on ${scenario.name}',
        (tester) async {
          final semantics = tester.ensureSemantics();
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = scenario.size;
          tester.view.displayFeatures = scenario.features;
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDisplayFeatures);
          try {
            await tester.pumpWidget(
              MaterialApp(
                locale: const Locale('en'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(scenario.textScale),
                    disableAnimations: true,
                  ),
                  child: FoldableLayout(child: child!),
                ),
                home: screen.build(),
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
            await tester.pump();
            expect(tester.takeException(), isNull);
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();
            semantics.dispose();
          }
        },
      );
    }
  }
}

class _Scenario {
  const _Scenario(
    this.name,
    this.size,
    this.textScale, [
    this.features = const [],
  ]);

  final String name;
  final Size size;
  final double textScale;
  final List<DisplayFeature> features;
}

class _Screen {
  const _Screen(this.name, this.build);

  final String name;
  final Widget Function() build;
}
