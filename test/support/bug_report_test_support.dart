import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_device_info.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_page.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';

import 'test_app.dart';

/// Opens the bug report form with a test phone, or with the given
/// [sender], [deviceInfoLoader] and [filePicker].
Future<void> pumpBugReportForm(
  WidgetTester tester, {
  BugReportSender? sender,
  BugReportDeviceInfoLoader? deviceInfoLoader,
  BugReportFilePicker? filePicker,
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    testApp(
      BugReportPage(
        sender: sender ?? sendBugReport,
        deviceInfoLoader:
            deviceInfoLoader ??
            () async => const BugReportDeviceInfo(
              deviceModel: 'Test phone',
              operatingSystemVersion: '15',
            ),
        filePicker: filePicker ?? () => FilePicker.platform.pickFiles(),
      ),
      locale: locale,
      textScale: textScale,
    ),
  );
  await tester.pump();
}

/// Types a title and a description into the form.
Future<void> fillBugReportForm(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(TextFormField).at(0));
  await tester.pump();
  await tester.enterText(find.byType(TextFormField).at(0), 'A title');
  await tester.ensureVisible(find.byType(TextFormField).at(1));
  await tester.pump();
  await tester.enterText(find.byType(TextFormField).at(1), 'A description');
  await tester.pumpAndSettle();
}

/// Scrolls to the submit button and taps it.
Future<void> submitBugReport(WidgetTester tester) async {
  final context = tester.element(find.byType(BugReportPage));
  final submit = find.text(AppLocalizations.of(context)!.submit);
  await tester.ensureVisible(submit);
  await tester.pump();
  await tester.tap(submit);
  await tester.pump();
}

/// The text currently in the title field.
String bugReportTitleText(WidgetTester tester) => tester
    .widget<EditableText>(find.byType(EditableText).first)
    .controller
    .text;

/// The text currently in the form field at [index].
String bugReportFieldText(WidgetTester tester, int index) => tester
    .widget<TextFormField>(find.byType(TextFormField).at(index))
    .controller!
    .text;
