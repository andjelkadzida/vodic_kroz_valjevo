import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/features/about_city/about_city_page.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_page.dart';
import 'package:vodic_kroz_valjevo/features/home/home_page.dart';
import 'package:vodic_kroz_valjevo/features/hospitality/hospitality_page.dart';
import 'package:vodic_kroz_valjevo/features/hospitality/hotel_details_page.dart';
import 'package:vodic_kroz_valjevo/features/hospitality/hotels_page.dart';
import 'package:vodic_kroz_valjevo/features/hospitality/restaurant_details_page.dart';
import 'package:vodic_kroz_valjevo/features/hospitality/restaurants_page.dart';
import 'package:vodic_kroz_valjevo/features/map/map_page.dart';
import 'package:vodic_kroz_valjevo/features/menu/menu_page.dart';
import 'package:vodic_kroz_valjevo/features/recreation/park_details_page.dart';
import 'package:vodic_kroz_valjevo/features/recreation/recreation_page.dart';
import 'package:vodic_kroz_valjevo/features/recreation/sport_details_page.dart';
import 'package:vodic_kroz_valjevo/features/sights/sight_details_page.dart';
import 'package:vodic_kroz_valjevo/features/sights/sights_page.dart';

/// One screen of the app, as the screen-by-screen tests open it.
class TestScreen {
  const TestScreen(this.name, this.build, {this.loadsData = false});

  /// Shown in the test name.
  final String name;

  /// Builds a new copy of the screen.
  final Widget Function() build;

  /// Whether the screen loads its content from Back4App, so it shows the
  /// offline message without a connection.
  final bool loadsData;
}

/// Every screen of the app. Details pages open the first record of the
/// test data from `place_fixtures.dart`.
final appScreens = <TestScreen>[
  TestScreen('home', () => const HomePage()),
  TestScreen('menu', () => const MenuPage()),
  TestScreen('sights', () => const SightsPage(), loadsData: true),
  TestScreen('recreation', () => const RecreationPage(), loadsData: true),
  TestScreen('about city', () => const AboutCityPage(), loadsData: true),
  TestScreen('hotel and restaurant menu', () => const HospitalityPage()),
  TestScreen('hotels', () => const HotelsPage(), loadsData: true),
  TestScreen('restaurants', () => const RestaurantsPage(), loadsData: true),
  TestScreen('map', () => const MapPage()),
  TestScreen(
    'sight details',
    () => const SightDetailsPage(sightId: 'Sights1'),
    loadsData: true,
  ),
  TestScreen(
    'park details',
    () => const ParkDetailsPage(parkId: 'Parks1'),
    loadsData: true,
  ),
  TestScreen(
    'sport details',
    () => const SportDetailsPage(sportId: 'Sports1'),
    loadsData: true,
  ),
  TestScreen(
    'hotel details',
    () => const HotelDetailsPage(hotelId: 'Hotels1'),
    loadsData: true,
  ),
  TestScreen(
    'restaurant details',
    () => const RestaurantDetailsPage(restaurantId: 'Restaurants1'),
    loadsData: true,
  ),
  TestScreen('bug report', () => const BugReportPage()),
];

/// The screens that load from Back4App.
Iterable<TestScreen> get dataScreens =>
    appScreens.where((screen) => screen.loadsData);
