import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/core/navigation/app_routes.dart';
import 'package:vodic_kroz_valjevo/core/navigation/bottom_navigation.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/main.dart' show appLocalizationsDelegates;

// Bottom bar items: 0 home, 1 map, 2 menu, 3 language, 4 bug report.
const _expectedItem = <String, int>{
  AppRoutes.map: 1,
  AppRoutes.bugReport: 4,
  AppRoutes.menu: 2,
  // Pages opened from the menu belong to the menu.
  AppRoutes.aboutCity: 2,
  AppRoutes.sights: 2,
  AppRoutes.sightDetails: 2,
  AppRoutes.recreation: 2,
  AppRoutes.hospitality: 2,
  AppRoutes.hotels: 2,
  AppRoutes.restaurants: 2,
};

void main() {
  for (final entry in _expectedItem.entries) {
    testWidgets('the bottom bar highlights item ${entry.value} on '
        '${entry.key}', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          initialRoute: entry.key,
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const Scaffold(
              bottomNavigationBar: CustomBottomNavigationBar(
                unselectedColor: Colors.blue,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bar = tester.widget<BottomNavigationBar>(
        find.byType(BottomNavigationBar),
      );
      expect(bar.currentIndex, entry.value);
      expect(tester.takeException(), isNull);
    });
  }
}
