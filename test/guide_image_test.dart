import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/helper/images_loader_helper.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/main.dart' show appLocalizationsDelegates;

void main() {
  testWidgets('a failed guide photo shows a localized error', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: tourImageErrorBuilder(context, StateError('offline'), null),
          ),
        ),
      ),
    );
    final context = tester.element(find.byType(Scaffold));
    final message = AppLocalizations.of(context)!.errorLoadingData;
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    expect(find.byTooltip(message), findsOneWidget);
  });
}
