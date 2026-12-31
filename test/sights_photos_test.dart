import 'dart:convert';
import 'dart:io';
import 'dart:ui' show SemanticsAction;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodic_kroz_valjevo/core/widgets/photo_widget.dart';
import 'package:vodic_kroz_valjevo/data/place_repository.dart';
import 'package:vodic_kroz_valjevo/features/sights/sight_details_page.dart';
import 'package:vodic_kroz_valjevo/features/sights/sights_page.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/text_to_speech/speech_controls.dart';

import 'support/fake_parse_client.dart';
import 'support/network_image_test_support.dart';
import 'support/place_fixtures.dart';
import 'support/platform_mocks.dart';
import 'support/test_app.dart';
import 'support/test_parse.dart';

/// 4 pixels wide and 2 tall.
final _landscapePng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAQAAAACCAIAAADwyuo0AAAAFElEQVR4XmPUiFrAAANMcBYDAwMAGwYBJkJU59sAAAAASUVORK5CYII=',
);

/// 2 pixels wide and 4 tall.
final _portraitPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAIAAAAECAIAAAArjXluAAAAFElEQVR4XmPUiFrAwMDAxAAGqBQAHYgBKolccMkAAAAASUVORK5CYII=',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixtures = makePlaceFixtures();
  final fakeParseClient = FakeParseClient(fixtures);

  setUpAll(() => initTestParse(fakeParseClient));

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    resetPlaceData();
    mockConnectivity(online: false);
  });

  testWidgets('a photo reports its shape once it is loaded', (tester) async {
    expect(await _reportedAspectRatio(tester, _landscapePng), 2);
    expect(await _reportedAspectRatio(tester, _portraitPng), 0.5);
  });

  for (final (screen, columns) in const [
    (Size(360, 800), 1),
    (Size(390, 844), 1),
    (Size(600, 844), 1),
    (Size(800, 360), 2),
    (Size(1280, 800), 2),
  ]) {
    testWidgets('$columns sights per row at ${screen.width} wide', (
      tester,
    ) async {
      await _openSights(tester, screen, () {
        final cards = [
          for (final card in find.byType(SightListItem).evaluate())
            tester.getRect(find.byWidget(card.widget)),
        ];
        final firstRow = cards.where((card) => card.top == cards.first.top);
        expect(firstRow, hasLength(columns));
        expect(firstRow.map((card) => card.height).toSet(), hasLength(1));
      });
    });
  }

  testWidgets('narrow screens use larger photos and keep sight names', (
    tester,
  ) async {
    await _openSights(tester, const Size(360, 800), () {
      final card = find.byType(SightListItem).first;
      final photo = find.descendant(
        of: card,
        matching: find.byType(PhotoWidget),
      );
      final title = find.descendant(of: card, matching: find.byType(Text));

      expect(tester.getSize(photo).width, greaterThanOrEqualTo(300));
      expect(
        tester.widget<Text>(title).data,
        fixtures[Back4AppClass.sights]!.first['title_en'],
      );
    });
  });

  testWidgets('a sight and hearing its name are separate labeled buttons', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _openSights(tester, const Size(360, 800), () {
      final title = fixtures[Back4AppClass.sights]!.first['title_en'] as String;
      final messages = AppLocalizations.of(
        tester.element(find.byType(SightsPage)),
      )!;
      for (final label in [title, '${messages.tapToHearSightName}: $title']) {
        final button = find.bySemanticsLabel(label);
        expect(button, findsOneWidget);
        final data = tester.getSemantics(button).getSemanticsData();
        expect(data.hasAction(SemanticsAction.tap), isTrue);
        expect(data.flagsCollection.isButton, isTrue);
      }
    });
    semantics.dispose();
  });

  for (final (language, locale, title) in const [
    (
      'English',
      Locale('en'),
      'A very long name for a famous sight that wraps into several lines',
    ),
    (
      'German',
      Locale('de'),
      'Ein langer und wichtiger Name für einen bekannten Ort mit vielen Worten',
    ),
    (
      'Serbian Latin',
      Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn'),
      'Veoma dugo i važno ime poznatog mesta koje se prelama u mnogo redova',
    ),
    (
      'Serbian Cyrillic',
      Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Cyrl'),
      'Веома дуго и важно име познатог места које се прелама у много редова',
    ),
  ]) {
    testWidgets('play follows its wording in $language', (tester) async {
      final records = fakeParseClient.records['Sights']!;
      final localeName = locale.scriptCode == null
          ? locale.languageCode
          : '${locale.languageCode}_${locale.scriptCode}';
      final firstKey = 'title_$localeName';
      final originalFirst = records[0][firstKey];
      final originalSecond = records[1][firstKey];
      addTearDown(() {
        records[0][firstKey] = originalFirst;
        records[1][firstKey] = originalSecond;
      });
      records[0][firstKey] = title;
      records[1][firstKey] = 'Short title';

      await _openSights(tester, const Size(600, 844), () {
        final card = find.ancestor(
          of: find.text('Short title'),
          matching: find.byType(SightListItem),
        );
        final controls = find.descendant(
          of: card,
          matching: find.byType(SpeechControls),
        );
        final wordingBottom = tester.getRect(find.text('Short title')).bottom;
        final playTop = tester.getRect(controls).top;

        expect(playTop - wordingBottom, lessThanOrEqualTo(16));
      }, locale: locale);
    });
  }

  testWidgets('large text can wrap full sight names', (tester) async {
    final records = fakeParseClient.records['Sights']!;
    final originalTitle = records[0]['title_en'];
    const title = 'A very long sight name that should remain readable';
    records[0]['title_en'] = title;
    addTearDown(() => records[0]['title_en'] = originalTitle);

    await _openSights(tester, const Size(360, 800), () {
      final titleWidget = find.descendant(
        of: find.byType(SightListItem).first,
        matching: find.text(title),
      );
      expect(tester.widget<Text>(titleWidget).maxLines, isNull);
      expect(tester.getSize(titleWidget).height, greaterThan(40));
    }, textScale: 1.5);
  });

  testWidgets('the page of a sight has a labeled directions button', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(const SightDetailsPage(sightId: 'Sights1')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final messages = AppLocalizations.of(
      tester.element(find.byType(SightDetailsPage)),
    )!;

    final button = find.ancestor(
      of: find.text(messages.startNavigation),
      matching: find.bySubtype<FilledButton>(),
    );
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

/// Opens the sights page on a [screen] of this size and runs [check].
Future<void> _openSights(
  WidgetTester tester,
  Size screen,
  void Function() check, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  setTestViewport(tester, screen);
  try {
    await tester.pumpWidget(
      testApp(const SightsPage(), locale: locale, textScale: textScale),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    check();
    expect(tester.takeException(), isNull);
  } finally {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  }
}

/// Loads [photo] from a local server into a [PhotoWidget] and returns the aspect
/// ratio that it reports.
Future<double?> _reportedAspectRatio(
  WidgetTester tester,
  List<int> photo,
) async {
  double? reported;
  final server = (await tester.runAsync(() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      request.response.headers.contentType = ContentType('image', 'png');
      request.response.add(photo);
      await request.response.close();
    });
    return server;
  }))!;
  final httpClient = HttpOverrides.runWithHttpOverrides(
    HttpClient.new,
    RealHttpOverrides(),
  )..findProxy = (_) => 'DIRECT';
  final originalProvider = debugNetworkImageHttpClientProvider;
  debugNetworkImageHttpClientProvider = () => httpClient;
  try {
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: PhotoWidget(
            image: 'http://127.0.0.1:${server.port}/photo.png',
            onAspectRatio: (aspectRatio) => reported = aspectRatio,
          ),
        ),
      ),
    );
    await waitForWidgetCondition(tester, () => reported != null);
    return reported;
  } finally {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    debugNetworkImageHttpClientProvider = originalProvider;
    httpClient.close(force: true);
    await tester.runAsync(() => server.close(force: true));
  }
}
