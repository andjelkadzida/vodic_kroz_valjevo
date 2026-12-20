import 'dart:ui' show SemanticsAction;

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_page.dart';

import 'support/bug_report_test_support.dart';
import 'support/platform_mocks.dart';

void main() {
  setUp(() => mockConnectivity());

  testWidgets('a failed file selection says the file was not attached', (
    tester,
  ) async {
    await pumpBugReportForm(
      tester,
      filePicker: () async {
        throw PlatformException(code: 'picker_failed');
      },
    );
    final messages = AppLocalizations.of(
      tester.element(find.byType(BugReportPage)),
    )!;
    final upload = find.text(messages.uploadFile);
    await tester.ensureVisible(upload);
    await tester.pump();
    await tester.tap(upload);
    await tester.pump();
    await tester.pump();
    expect(find.text(messages.fileSelectionFailed), findsOneWidget);
    expect(find.text(messages.submissionFailed), findsNothing);
    expect(find.text(messages.noFileSelected), findsOneWidget);
  });

  testWidgets('selected attachments can be removed before submitting', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final file = PlatformFile(name: 'report.txt', size: 3, path: 'report.txt');
    PlatformFile? sentFile;
    var submissions = 0;
    try {
      await pumpBugReportForm(
        tester,
        filePicker: () async => FilePickerResult([file]),
        sender:
            (
              _,
              __,
              ___,
              file, {
              required deviceModel,
              required operatingSystemVersion,
            }) async {
              submissions++;
              sentFile = file;
            },
      );
      final context = tester.element(find.byType(BugReportPage));
      final messages = AppLocalizations.of(context)!;
      final upload = find.text(messages.uploadFile);
      await tester.ensureVisible(upload);
      await tester.pump();
      final uploadButton = find.ancestor(
        of: upload,
        matching: find.byType(OutlinedButton),
      );
      final uploadNode = tester.getSemantics(uploadButton);
      expect(uploadNode.label, contains(messages.fileUploadLabel));
      expect(
        uploadNode.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
      );
      await tester.tap(upload);
      await tester.pump();
      expect(find.text('report.txt'), findsOneWidget);

      final remove = find.text(messages.removeAttachment);
      await tester.ensureVisible(remove);
      await tester.pump();
      expect(remove.hitTestable(), findsOneWidget);
      expect(
        tester.getSemantics(remove).label,
        contains(messages.removeAttachment),
      );
      await tester.tap(remove);
      await tester.pump();
      expect(find.text(messages.noFileSelected), findsOneWidget);
      expect(find.text('report.txt'), findsNothing);
      await fillBugReportForm(tester);
      await submitBugReport(tester);
      await tester.pump();
      expect(submissions, 1);
      expect(sentFile, isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('selected attachment is sent and cleared on success', (
    tester,
  ) async {
    final file = PlatformFile(name: 'report.txt', size: 3, path: 'report.txt');
    PlatformFile? sentFile;
    await pumpBugReportForm(
      tester,
      filePicker: () async => FilePickerResult([file]),
      sender:
          (
            _,
            __,
            ___,
            file, {
            required deviceModel,
            required operatingSystemVersion,
          }) async {
            sentFile = file;
          },
    );
    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    final upload = find.text(messages.uploadFile);
    await tester.ensureVisible(upload);
    await tester.pump();
    await tester.tap(upload);
    await tester.pump();
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    await tester.pump();
    expect(sentFile, same(file));
    expect(find.text('report.txt'), findsNothing);
    expect(find.text(messages.noFileSelected), findsOneWidget);
  });

  testWidgets('attachment survives picker cancellation and failed submission', (
    tester,
  ) async {
    final file = PlatformFile(name: 'report.txt', size: 3, path: 'report.txt');
    var pickerCalls = 0;
    await pumpBugReportForm(
      tester,
      filePicker: () async =>
          pickerCalls++ == 0 ? FilePickerResult([file]) : null,
      sender:
          (
            _,
            __,
            ___,
            ____, {
            required deviceModel,
            required operatingSystemVersion,
          }) async {
            throw StateError('failed');
          },
    );
    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    final upload = find.text(messages.uploadFile);
    await tester.ensureVisible(upload);
    await tester.pump();
    await tester.tap(upload);
    await tester.pump();
    await tester.tap(upload);
    await tester.pump();
    expect(find.text('report.txt'), findsOneWidget);
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    await tester.pump();
    expect(find.text('report.txt'), findsOneWidget);
    expect(find.text(messages.removeAttachment), findsOneWidget);
    expect(find.text(messages.submissionFailed), findsOneWidget);
  });

  test('rejects attachments without a local path', () async {
    final file = PlatformFile(name: 'report.png', size: 1);
    await expectLater(
      sendBugReport(
        'title',
        'description',
        'Android',
        file,
        deviceModel: 'Test phone',
        operatingSystemVersion: '15',
      ),
      throwsFormatException,
    );
  });
}
