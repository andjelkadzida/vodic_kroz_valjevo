import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/core/navigation/app_routes.dart';
import 'package:vodic_kroz_valjevo/core/navigation/navigation_helper.dart';

void main() {
  for (final reduced in [false, true]) {
    for (final details in [false, true]) {
      testWidgets('navigation reduced=$reduced details=$details', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
              child: child!,
            ),
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: TextButton(
                    onPressed: () {
                      const destination = Scaffold(body: Text('Destination'));
                      if (details) {
                        showDetailsPage(context, destination);
                      } else {
                        navigateTo(context, destination, route: '/destination');
                      }
                    },
                    child: const Text('Open'),
                  ),
                );
              },
            ),
          ),
        );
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

  testWidgets('bottom-bar destinations do not pile up pages', (tester) async {
    late BuildContext homeContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            homeContext = context;
            return const Scaffold(body: Text('Home'));
          },
        ),
      ),
    );
    BuildContext top() => tester.element(find.byType(Scaffold).last);

    navigateTo(homeContext, const _MenuTab(), route: AppRoutes.menu);
    await tester.pumpAndSettle();
    showDetailsPage(top(), const Scaffold(body: Text('Details')));
    await tester.pumpAndSettle();

    // Map replaces the menu and the details page above home.
    navigateToTab(top(), const _MapTab(), route: AppRoutes.map);
    await tester.pumpAndSettle();
    expect(find.text('Map'), findsOneWidget);
    navigateToTab(top(), const _MapTab(), route: AppRoutes.map);
    await tester.pumpAndSettle();
    Navigator.of(top()).pop();
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(Navigator.of(top()).canPop(), isFalse);

    navigateToTab(top(), const _MenuTab(), route: AppRoutes.menu);
    await tester.pumpAndSettle();
    showDetailsPage(top(), const Scaffold(body: Text('Details')));
    await tester.pumpAndSettle();
    navigateHome(top());
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Details'), findsNothing);
    expect(Navigator.of(top()).canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });
}

class _MenuTab extends StatelessWidget {
  const _MenuTab();

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('Menu'));
}

class _MapTab extends StatelessWidget {
  const _MapTab();

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('Map'));
}
