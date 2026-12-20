import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodic_kroz_valjevo/core/preference_keys.dart';
import 'package:vodic_kroz_valjevo/localization/language.dart';
import 'package:vodic_kroz_valjevo/main.dart';
import 'package:vodic_kroz_valjevo/features/home/home_page.dart';
import 'package:vodic_kroz_valjevo/features/menu/menu_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VodicKrozValjevo', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('uses Serbian Cyrillic when no language is saved', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const VodicKrozValjevo(isFirstRun: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final locale = tester
          .widget<MaterialApp>(find.byType(MaterialApp))
          .locale;
      expect(locale?.languageCode, 'sr');
      expect(locale?.scriptCode, 'Cyrl');
    });

    testWidgets('language selection updates the app and preferences', (
      tester,
    ) async {
      await tester.pumpWidget(const VodicKrozValjevo(isFirstRun: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byType(ElevatedButton).first);
      await tester.pumpAndSettle();
      final german = find.byWidgetPredicate(
        (widget) =>
            widget is LanguageButton &&
            widget.language.locale.languageCode == 'de',
      );
      await tester.ensureVisible(german);
      await tester.tap(german);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      final locale = tester
          .widget<MaterialApp>(find.byType(MaterialApp))
          .locale;
      expect(locale?.languageCode, 'de');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('scriptCode'), 'de');
      expect(prefs.getBool(PreferenceKeys.isFirstRun), isFalse);

      // The sheet closes and the menu opens, so Back does not return to it.
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      expect(find.byType(LanguageButton), findsNothing);
      expect(find.byType(MenuPage), findsOneWidget);
    });

    testWidgets('dismissing the language sheet stays on the home page', (
      tester,
    ) async {
      await tester.pumpWidget(const VodicKrozValjevo(isFirstRun: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byType(ElevatedButton).first);
      await tester.pumpAndSettle();
      expect(find.byType(LanguageButton), findsNWidgets(4));

      // Closing the sheet without choosing a language, like a swipe down.
      Navigator.of(tester.element(find.byType(LanguageButton).first)).pop();
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      expect(find.byType(LanguageButton), findsNothing);
      expect(find.byType(MenuPage), findsNothing);
      expect(find.byType(HomePage), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(PreferenceKeys.isFirstRun) ?? true, isTrue);
    });
  });
}
