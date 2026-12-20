import 'dart:ui' show DisplayFeature;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/core/layout/responsive_layout.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/main.dart' show appLocalizationsDelegates;

/// The app shell for widget tests: [home] inside a MaterialApp with the app's
/// translations, in [locale].
///
/// - [textScale]: the user's text size, as in the phone's settings.
/// - [disableAnimations]: the phone's "remove animations" setting.
/// - [foldable]: wraps the app in FoldableLayout, as the real app does, so
///   pages stay inside one half of a folding screen.
/// - [theme], [darkTheme], [themeMode]: for light and dark mode tests. Left
///   out, the app uses Flutter's default light theme.
///
/// Settings left out keep the test's own values, so a test can still turn
/// them on for the whole phone, for example with
/// `tester.platformDispatcher.accessibilityFeaturesTestValue`.
Widget testApp(
  Widget home, {
  Locale locale = const Locale('en'),
  double? textScale,
  bool? disableAnimations,
  bool foldable = false,
  ThemeData? theme,
  ThemeData? darkTheme,
  ThemeMode? themeMode,
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: theme,
    darkTheme: darkTheme,
    themeMode: themeMode,
    builder: (context, child) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          textScaler: textScale == null
              ? media.textScaler
              : TextScaler.linear(textScale),
          disableAnimations: disableAnimations ?? media.disableAnimations,
        ),
        child: foldable ? FoldableLayout(child: child!) : child!,
      );
    },
    home: home,
  );
}

/// Sets the test screen to [size] logical pixels, optionally with a hinge or
/// fold ([displayFeatures]), and restores the default after the test.
void setTestViewport(
  WidgetTester tester,
  Size size, {
  double devicePixelRatio = 1,
  List<DisplayFeature> displayFeatures = const [],
}) {
  tester.view.devicePixelRatio = devicePixelRatio;
  tester.view.physicalSize = size * devicePixelRatio;
  tester.view.displayFeatures = displayFeatures;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDisplayFeatures);
}
