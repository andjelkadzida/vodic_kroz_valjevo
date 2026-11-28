import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/navigation/navigation_helper.dart';

void main() {
  for (final reduced in [false, true]) {
    for (final details in [false, true]) {
      testWidgets('navigation reduced=$reduced details=$details',
          (tester) async {
        await tester.pumpWidget(MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: child!,
          ),
          home: Builder(builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () {
                  const destination = Scaffold(body: Text('Destination'));
                  if (details) {
                    showDetailsPage(context, destination);
                  } else {
                    navigateTo(context, destination);
                  }
                },
                child: const Text('Open'),
              ),
            );
          }),
        ));
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final context = tester.element(find.text('Destination'));
        final route = ModalRoute.of(context)!;
        if (reduced) {
          expect(route.transitionDuration, Duration.zero);
          expect(route.reverseTransitionDuration, Duration.zero);
        } else {
          expect(route, isA<CupertinoPageRoute<void>>());
          expect(route.transitionDuration, isNot(Duration.zero));
        }
        Navigator.of(context).pop();
        await tester.pumpAndSettle();
        expect(find.text('Open'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
