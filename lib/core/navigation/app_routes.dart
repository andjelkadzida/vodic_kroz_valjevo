/// Names of the app's pages, stored on each route when the page opens.
///
/// The bottom bar reads them to know which item to highlight, and navigation
/// reads them to avoid opening the page that is already shown. They are
/// fixed strings on purpose: unlike class names, they stay the same when a
/// class is renamed and in obfuscated release builds.
abstract final class AppRoutes {
  // Bottom bar destinations.
  static const String menu = '/menu';
  static const String map = '/map';
  static const String bugReport = '/bug-report';

  // Pages opened from the menu.
  static const String aboutCity = '/about-city';
  static const String sights = '/sights';
  static const String sightDetails = '/sights/details';
  static const String recreation = '/recreation';
  static const String hospitality = '/hospitality';
  static const String hotels = '/hospitality/hotels';
  static const String restaurants = '/hospitality/restaurants';
}
