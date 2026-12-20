import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_device_info.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_page.dart';

import 'support/bug_report_test_support.dart';
import 'support/platform_mocks.dart';
import 'support/test_app.dart';

void main() {
  setUp(() => mockConnectivity());

  testWidgets('can scroll to validation and submit with the keyboard open', (
    tester,
  ) async {
    setTestViewport(tester, const Size(640, 360));
    tester.view.viewInsets = const FakeViewPadding(bottom: 120);
    addTearDown(tester.view.resetViewInsets);
    await pumpBugReportForm(tester, textScale: 2);
    await submitBugReport(tester);
    await tester.pump();
    expect(tester.takeException(), isNull);
    final context = tester.element(find.byType(BugReportPage));
    final titleError = find.text(AppLocalizations.of(context)!.enterTitle);
    await tester.ensureVisible(titleError);
    await tester.pump();
    expect(titleError.hitTestable(), findsOneWidget);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).first)
          .focusNode
          .hasFocus,
      isTrue,
    );
  });

  const largeTextLocales = [
    Locale('en'),
    Locale('de'),
    Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn'),
    Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Cyrl'),
  ];

  for (final locale in largeTextLocales) {
    testWidgets(
      'read-only device details remain accessible with large text in $locale',
      (tester) async {
        final semantics = tester.ensureSemantics();
        setTestViewport(tester, const Size(320, 480));
        try {
          await pumpBugReportForm(
            tester,
            locale: locale,
            textScale: 3,
            deviceInfoLoader: () async =>
                throw PlatformException(code: 'missing'),
            filePicker: () async => FilePickerResult([
              PlatformFile(
                name: 'a-comprehensive-screenshot-of-the-issue.png',
                size: 1,
                path: 'report.png',
              ),
            ]),
          );
          await submitBugReport(tester);
          final context = tester.element(find.byType(BugReportPage));
          final messages = AppLocalizations.of(context)!;
          for (final message in [
            messages.bugReportIntro,
            messages.deviceInfoUnavailable,
            messages.enterTitle,
            messages.enterDescription,
          ]) {
            final text = find.text(message);
            await tester.ensureVisible(text);
            await tester.pump();
            expect(
              tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
              isFalse,
              reason: message,
            );
          }
          for (final title in [
            messages.bugReportDetails,
            messages.bugReportDeviceDetails,
            messages.bugReportAttachment,
          ]) {
            final heading = find.text(title);
            await tester.ensureVisible(heading);
            await tester.pump();
            expect(
              tester.renderObject<RenderParagraph>(heading).didExceedMaxLines,
              isFalse,
            );
            expect(
              tester
                  .getSemantics(heading)
                  .getSemanticsData()
                  .flagsCollection
                  .isHeader,
              isTrue,
            );
          }
          final unavailable = find.text(messages.deviceInfoNotAvailable);
          expect(unavailable, findsNWidgets(2));
          for (var index = 0; index < 2; index++) {
            final text = unavailable.at(index);
            await tester.ensureVisible(text);
            await tester.pump();
            expect(
              tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
              isFalse,
            );
          }
          for (final entry in {
            2: messages.operatingSystem,
            3: messages.deviceModel,
            4: messages.osVersion,
          }.entries) {
            final field = find.byType(TextFormField).at(entry.key);
            await tester.ensureVisible(field);
            await tester.pump();
            expect(field.hitTestable(), findsOneWidget);
            final node = tester.getSemantics(field);
            expect(node.label, contains(entry.value));
            expect(node.getSemanticsData().flagsCollection.isReadOnly, isTrue);
            if (entry.key != 2) {
              final data = node.getSemanticsData();
              expect(
                '${data.label} ${data.value} ${data.hint}',
                contains(messages.deviceInfoNotAvailable),
              );
            }
          }
          final upload = find.text(messages.uploadFile);
          await tester.ensureVisible(upload);
          await tester.pump();
          expect(
            tester.renderObject<RenderParagraph>(upload).didExceedMaxLines,
            isFalse,
          );
          expect(upload.hitTestable(), findsOneWidget);
          await tester.tap(upload);
          await tester.pump();
          final filename = find.text(
            'a-comprehensive-screenshot-of-the-issue.png',
          );
          await tester.ensureVisible(filename);
          await tester.pump();
          expect(
            tester.renderObject<RenderParagraph>(filename).didExceedMaxLines,
            isFalse,
          );
          final remove = find.text(messages.removeAttachment);
          await tester.ensureVisible(remove);
          await tester.pump();
          expect(
            tester.renderObject<RenderParagraph>(remove).didExceedMaxLines,
            isFalse,
          );
          expect(remove.hitTestable(), findsOneWidget);
          final removeButton = find.ancestor(
            of: remove,
            matching: find.byType(TextButton),
          );
          expect(
            tester.getSize(removeButton).shortestSide,
            greaterThanOrEqualTo(48),
          );
          await tester.tap(remove);
          await tester.pump();
          expect(find.text(messages.noFileSelected), findsOneWidget);
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          expect(tester.takeException(), isNull);
        } finally {
          semantics.dispose();
        }
      },
    );
  }

  testWidgets('long detected values wrap at large text sizes', (tester) async {
    final semantics = tester.ensureSemantics();
    setTestViewport(tester, const Size(320, 480));
    const model = 'Example manufacturer flagship phone with a long model name';
    const version = 'Version 18.1 with a long security patch description';
    try {
      await pumpBugReportForm(
        tester,
        textScale: 3,
        deviceInfoLoader: () async => const BugReportDeviceInfo(
          deviceModel: model,
          operatingSystemVersion: version,
        ),
      );
      for (final entry in {3: model, 4: version}.entries) {
        final field = find.byType(TextFormField).at(entry.key);
        await tester.ensureVisible(field);
        await tester.pump();
        final editable = find.descendant(
          of: field,
          matching: find.byType(EditableText),
        );
        final render = tester.state<EditableTextState>(editable).renderEditable;
        expect(
          render.size.height,
          greaterThan(render.preferredLineHeight * 1.5),
        );
        expect(tester.getSemantics(field).value, contains(entry.value));
      }
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
}
