import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/core/links/external_link.dart';
import 'package:vodic_kroz_valjevo/core/layout/responsive_layout.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/main.dart' show appLocalizationsDelegates;

const _url = 'https://example.com/hotels/a-long-hotel-name-with-many-words';

Future<AppLocalizations> _pumpLink(
  WidgetTester tester,
  Future<bool> Function(String url) open, {
  Locale locale = const Locale('en'),
  double textScale = 1,
  Size? size,
  List<DisplayFeature> displayFeatures = const [],
  ThemeMode themeMode = ThemeMode.light,
}) async {
  if (size != null) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }
  tester.view.displayFeatures = displayFeatures;
  addTearDown(tester.view.resetDisplayFeatures);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(brightness: Brightness.light),
      darkTheme: ThemeData(brightness: Brightness.dark),
      themeMode: themeMode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: FoldableLayout(child: child!),
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => openExternalLink(context, _url, open: open),
              child: const Text('Website'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Website'));
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
}

// The AlertDialog widget itself fills the screen to centre its card, so
// sizes and positions are measured on the card: its first Material.
Finder _dialogSurface() => find
    .descendant(of: find.byType(AlertDialog), matching: find.byType(Material))
    .first;

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(TextButton));

Future<void> _expectReachable(WidgetTester tester, String label) async {
  final button = _button(label);
  await tester.ensureVisible(button);
  await tester.pump();
  expect(button.hitTestable(), findsOneWidget, reason: label);
  final size = tester.getSize(button);
  expect(size.width, greaterThanOrEqualTo(48), reason: label);
  expect(size.height, greaterThanOrEqualTo(48), reason: label);
}

void main() {
  testWidgets('asks before leaving the app and shows where the link goes', (
    tester,
  ) async {
    final opened = <String>[];
    final messages = await _pumpLink(tester, (url) async {
      opened.add(url);
      return true;
    });
    expect(find.text(messages.openInBrowserTitle), findsOneWidget);
    expect(find.text(messages.openInBrowserMessage), findsOneWidget);
    expect(find.text(_url), findsOneWidget);
    expect(opened, isEmpty);

    await tester.tap(find.text(messages.openLink));
    await tester.pumpAndSettle();
    expect(opened, [_url]);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('cancel stays in the app', (tester) async {
    final opened = <String>[];
    final messages = await _pumpLink(tester, (url) async {
      opened.add(url);
      return true;
    });
    final material = MaterialLocalizations.of(
      tester.element(find.byType(AlertDialog)),
    );
    await tester.tap(find.text(material.cancelButtonLabel));
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    expect(find.text(messages.openInBrowserTitle), findsNothing);
  });

  testWidgets('tapping outside the dialog stays in the app', (tester) async {
    final opened = <String>[];
    await _pumpLink(tester, (url) async {
      opened.add(url);
      return true;
    });
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Escape stays in the app', (tester) async {
    final opened = <String>[];
    await _pumpLink(tester, (url) async {
      opened.add(url);
      return true;
    });
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Cancel is focused first, and the keyboard reaches Open', (
    tester,
  ) async {
    final opened = <String>[];
    final messages = await _pumpLink(tester, (url) async {
      opened.add(url);
      return true;
    });
    final material = MaterialLocalizations.of(
      tester.element(find.byType(AlertDialog)),
    );
    expect(
      tester.widget<TextButton>(_button(material.cancelButtonLabel)).autofocus,
      isTrue,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final openFocus = Focus.of(tester.element(find.text(messages.openLink)));
    expect(openFocus.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(opened, [_url]);
  });

  testWidgets('screen readers hear the question as a heading', (tester) async {
    final semantics = tester.ensureSemantics();
    final messages = await _pumpLink(tester, (_) async => true);
    expect(
      tester.getSemantics(find.text(messages.openInBrowserTitle)),
      isSemantics(label: messages.openInBrowserTitle, isHeader: true),
    );
    expect(find.bySemanticsLabel(_url), findsOneWidget);
    semantics.dispose();
  });

  for (final failure in ['returns false', 'throws']) {
    testWidgets('offers to copy the link when the browser $failure', (
      tester,
    ) async {
      final messages = await _pumpLink(tester, (url) async {
        if (failure == 'throws') {
          throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
        }
        return false;
      });
      await tester.tap(find.text(messages.openLink));
      await tester.pumpAndSettle();
      expect(find.text(messages.legalPageUnavailable), findsOneWidget);
      await _expectReachable(tester, messages.copyLink);
      await _expectReachable(tester, messages.ok);
    });
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a small phone at 3x text in $locale', (tester) async {
      final messages = await _pumpLink(
        tester,
        (_) async => true,
        locale: locale,
        textScale: 3,
        size: const Size(320, 480),
      );
      expect(tester.takeException(), isNull);
      final dialog = tester.getRect(_dialogSurface());
      expect(dialog.left, greaterThanOrEqualTo(0));
      expect(dialog.right, lessThanOrEqualTo(320));
      expect(dialog.top, greaterThanOrEqualTo(0));
      expect(dialog.bottom, lessThanOrEqualTo(480));
      final material = MaterialLocalizations.of(
        tester.element(find.byType(AlertDialog)),
      );
      await _expectReachable(tester, material.cancelButtonLabel);
      await _expectReachable(tester, messages.openLink);
    });
  }

  testWidgets('stays in one half of a folding screen', (tester) async {
    final messages = await _pumpLink(
      tester,
      (_) async => true,
      size: const Size(840, 800),
      displayFeatures: const [
        DisplayFeature(
          bounds: Rect.fromLTRB(410, 0, 430, 800),
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.postureFlat,
        ),
      ],
    );
    final dialog = tester.getRect(_dialogSurface());
    expect(dialog.right, lessThanOrEqualTo(410));
    await _expectReachable(tester, messages.openLink);
    expect(tester.takeException(), isNull);
  });

  testWidgets('is at most 480 px wide on a tablet', (tester) async {
    await _pumpLink(tester, (_) async => true, size: const Size(1280, 800));
    expect(
      tester.getSize(_dialogSurface()).width,
      lessThanOrEqualTo(480),
    );
  });

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('meets accessibility guidelines in ${themeMode.name} mode', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pumpLink(tester, (_) async => true, themeMode: themeMode);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }
}
