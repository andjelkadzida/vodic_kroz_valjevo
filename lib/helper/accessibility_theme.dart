import 'package:material_ui/material_ui.dart';

/// Link color meeting WCAG AA contrast on light surfaces.
const accessibleLinkColor = Color(0xFF0057B8);

/// Link color meeting WCAG AA contrast on dark surfaces.
const accessibleLinkColorDark = Color(0xFF99C3FF);

const photoTextScrim = Color(0xB3000000);

/// Scaffold and splash background of the dark interface.
const darkScaffoldColor = Color(0xFF121212);

/// Raised surfaces (cards, sheets, control bars) of the dark interface.
const darkSurfaceColor = Color(0xFF1E1E1E);

/// Light tint of a section accent that keeps WCAG AA contrast when used as
/// text or iconography on the dark interface surfaces.
Color darkAccentTint(Color accent) => Color.lerp(accent, Colors.white, 0.75)!;

/// The theme shared by both platforms; the dark variant backs the
/// Dark Interface accessibility feature and follows the system setting.
ThemeData appTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return ThemeData(
    brightness: brightness,
    fontFamily: 'Roboto',
    primarySwatch: Colors.blue,
    scaffoldBackgroundColor: dark ? darkScaffoldColor : null,
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: dark ? accessibleLinkColorDark : accessibleLinkColor,
      ),
    ),
    visualDensity: VisualDensity.adaptivePlatformDensity,
    canvasColor: Colors.transparent,
  );
}

bool isDarkInterface(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Background for cards, sheets and control bars.
Color surfaceColor(BuildContext context) =>
    isDarkInterface(context) ? darkSurfaceColor : Colors.white;

/// Text and icon color shown on [surfaceColor].
Color onSurfaceColor(BuildContext context) =>
    isDarkInterface(context) ? Colors.white : Colors.black;

Color linkColor(BuildContext context) =>
    isDarkInterface(context) ? accessibleLinkColorDark : accessibleLinkColor;

/// Section accent adjusted to the current brightness: the original accent on
/// light surfaces, a light tint on dark surfaces.
Color adaptiveAccentColor(BuildContext context, Color accent) =>
    isDarkInterface(context) ? darkAccentTint(accent) : accent;

/// Text and icon color shown on an [adaptiveAccentColor] background.
Color onAccentColor(BuildContext context) =>
    isDarkInterface(context) ? darkScaffoldColor : Colors.white;

/// Darkens full-screen photo backgrounds in the dark interface.
ColorFilter? photoBackgroundFilter(BuildContext context) =>
    isDarkInterface(context)
        ? const ColorFilter.mode(photoTextScrim, BlendMode.srcOver)
        : null;
