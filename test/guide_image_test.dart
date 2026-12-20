import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/core/widgets/photo_widget.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';

import 'support/test_app.dart';

void main() {
  testWidgets('a failed guide photo shows a localized error', (tester) async {
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) => Scaffold(
            body: photoWidgetErrorBuilder(context, StateError('offline'), null),
          ),
        ),
        locale: const Locale('de'),
      ),
    );
    final context = tester.element(find.byType(Scaffold));
    final message = AppLocalizations.of(context)!.errorLoadingData;
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    expect(find.byTooltip(message), findsOneWidget);
  });
}
