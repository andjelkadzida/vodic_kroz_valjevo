import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/app_screens.dart';
import 'support/fake_parse_client.dart';
import 'support/place_fixtures.dart';
import 'support/platform_mocks.dart';
import 'support/test_app.dart';
import 'support/test_parse.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => initTestParse(FakeParseClient(makePlaceFixtures())));

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    resetPlaceData();
    mockConnectivity(online: false);
  });

  const scenarios = [
    _Scenario('phone', Size(390, 844), 1.5),
    _Scenario('foldable book', Size(720, 840), 3, [
      DisplayFeature(
        bounds: Rect.fromLTRB(350, 0, 370, 840),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      ),
    ]),
    _Scenario('foldable tabletop', Size(840, 800), 3, [
      DisplayFeature(
        bounds: Rect.fromLTRB(0, 400, 840, 400),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureHalfOpened,
      ),
    ]),
    _Scenario('foldable narrow pane', Size(460, 800), 3, [
      DisplayFeature(
        bounds: Rect.fromLTRB(220, 0, 240, 800),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      ),
    ]),
  ];

  for (final screen in appScreens) {
    for (final scenario in scenarios) {
      testWidgets(
        '${screen.name} exposes labeled, usable controls on ${scenario.name}',
        (tester) async {
          final semantics = tester.ensureSemantics();
          setTestViewport(
            tester,
            scenario.size,
            displayFeatures: scenario.features,
          );
          try {
            await tester.pumpWidget(
              testApp(
                screen.build(),
                textScale: scenario.textScale,
                disableAnimations: true,
                foldable: true,
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
            await tester.pump();
            expect(tester.takeException(), isNull);
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();
            semantics.dispose();
          }
        },
      );
    }
  }
}

class _Scenario {
  const _Scenario(
    this.name,
    this.size,
    this.textScale, [
    this.features = const [],
  ]);

  final String name;
  final Size size;
  final double textScale;
  final List<DisplayFeature> features;
}
