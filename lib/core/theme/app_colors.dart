import 'package:flutter/painting.dart';

/// Brand and section colours used across the app.
/// Each colour is defined once here instead of being typed out on every page.
/// These are the light-theme colours: in dark mode, pages pass them through
/// `adaptiveAccentColor` (accessibility_theme.dart), which keeps text and
/// icons readable, so use that helper wherever a colour is shown as text or an icon.
abstract final class AppColors {
  /// The app's main colour: app bars, the bottom bar, the menu, hotels and
  /// restaurants, the map and the bug report. RGB(11, 20, 32).
  static const Color navy = Color(0xFF0B1420);

  /// Sights and their details pages. RGB(87, 19, 20).
  static const Color sights = Color(0xFF571314);

  /// Sport and recreation: the parks and sports pages. RGB(65, 89, 45).
  static const Color recreation = Color(0xFF41592D);

  /// The About the city page. RGB(219, 33, 41).
  static const Color aboutCity = Color(0xFFDB2129);

  /// Background of the city facts header on the About the city page.
  /// RGB(25, 55, 109).
  static const Color cityFactsHeader = Color(0xFF19376D);

  /// Text and icon on [cityFactsHeader].
  static const Color cityFactsHeaderText = Color(0xFFE0E6ED);

  /// The loading spinner on the splash screen. Close to [sights], but kept
  /// separate so the splash screen looks exactly as before.
  static const Color splashAccent = Color(0xFF5A1218);
}
