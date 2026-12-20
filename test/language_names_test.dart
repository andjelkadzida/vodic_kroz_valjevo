import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/localization/language.dart';
import 'package:vodic_kroz_valjevo/localization/supported_languages.dart';
import 'package:vodic_kroz_valjevo/main.dart' show appLocalizationsDelegates;

void main() {
  const expectedNames = [
    'Srpski (latinica)',
    'Српски (ћирилица)',
    'English',
    'Deutsch',
  ];

  for (final locale in appSupportedLocales) {
    testWidgets('language menu shows native names in $locale', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showLanguageMenu(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byType(LanguageButton), findsNWidgets(4));
      for (final name in expectedNames) {
        expect(find.text(name), findsOneWidget, reason: '$name in $locale');
      }
      for (final language in Language.nativeLanguages) {
        final text = tester.widget<Text>(find.text(language.name));
        expect(text.locale, language.locale, reason: language.name);
      }
    });
  }
}
