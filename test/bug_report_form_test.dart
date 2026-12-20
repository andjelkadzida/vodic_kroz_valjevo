import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_device_info.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_page.dart';

import 'support/bug_report_test_support.dart';
import 'support/platform_mocks.dart';

void main() {
  setUp(() => mockConnectivity());

  testWidgets('rejects a title and description of only spaces', (tester) async {
    var submissions = 0;
    await pumpBugReportForm(
      tester,
      sender:
          (
            _,
            __,
            ___,
            ____, {
            required deviceModel,
            required operatingSystemVersion,
          }) async {
            submissions++;
          },
    );
    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).at(0), '   ');
    await tester.ensureVisible(find.byType(TextFormField).at(1));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).at(1), '  ');
    await tester.pumpAndSettle();
    await submitBugReport(tester);
    await tester.pump();
    final messages = AppLocalizations.of(
      tester.element(find.byType(BugReportPage)),
    )!;
    expect(submissions, 0);
    expect(find.text(messages.enterTitle), findsOneWidget);
    expect(find.text(messages.enterDescription), findsOneWidget);
  });

  testWidgets('sends the title and description without surrounding spaces', (
    tester,
  ) async {
    String? sentTitle;
    String? sentDescription;
    await pumpBugReportForm(
      tester,
      sender:
          (
            title,
            description,
            _,
            __, {
            required deviceModel,
            required operatingSystemVersion,
          }) async {
            sentTitle = title;
            sentDescription = description;
          },
    );
    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).at(0), '  A title ');
    await tester.ensureVisible(find.byType(TextFormField).at(1));
    await tester.pump();
    await tester.enterText(
      find.byType(TextFormField).at(1),
      ' A description  ',
    );
    await tester.pumpAndSettle();
    await submitBugReport(tester);
    await tester.pump();
    await tester.pump();
    expect(sentTitle, 'A title');
    expect(sentDescription, 'A description');
  });

  testWidgets('keeps form data while sending and resets only after success', (
    tester,
  ) async {
    final request = Completer<void>();
    var submissions = 0;
    await pumpBugReportForm(
      tester,
      sender:
          (
            title,
            description,
            os,
            file, {
            required deviceModel,
            required operatingSystemVersion,
          }) {
            submissions++;
            expect(title, 'A title');
            expect(description, 'A description');
            expect(os, 'Android');
            expect(deviceModel, 'Test phone');
            expect(operatingSystemVersion, '15');
            return request.future;
          },
    );
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    expect(submissions, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(bugReportTitleText(tester), 'A title');

    request.complete();
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(bugReportTitleText(tester), isEmpty);
    expect(find.text('A description'), findsNothing);
    expect(bugReportFieldText(tester, 2), 'Android');
    expect(bugReportFieldText(tester, 3), 'Test phone');
    expect(bugReportFieldText(tester, 4), '15');
  });

  testWidgets('cancels a pending submission when the form is disposed', (
    tester,
  ) async {
    final detection = Completer<BugReportDeviceInfo>();
    var submissions = 0;
    await pumpBugReportForm(
      tester,
      deviceInfoLoader: () => detection.future,
      sender:
          (
            _,
            __,
            ___,
            ____, {
            required deviceModel,
            required operatingSystemVersion,
          }) async {
            submissions++;
          },
    );
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    detection.complete(
      const BugReportDeviceInfo(
        deviceModel: 'Test phone',
        operatingSystemVersion: '15',
      ),
    );
    await tester.pump();
    expect(submissions, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('validates existing required fields while detection is pending', (
    tester,
  ) async {
    final detection = Completer<BugReportDeviceInfo>();
    await pumpBugReportForm(tester, deviceInfoLoader: () => detection.future);
    await submitBugReport(tester);
    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    expect(find.text(messages.enterTitle), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    detection.complete(
      const BugReportDeviceInfo(
        deviceModel: 'Test phone',
        operatingSystemVersion: '15',
      ),
    );
    await tester.pump();
  });

  testWidgets('keeps form data and reports a failed submission', (
    tester,
  ) async {
    await pumpBugReportForm(
      tester,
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
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    await tester.pump();
    await tester.pump();
    expect(bugReportTitleText(tester), 'A title');
    expect(bugReportFieldText(tester, 3), 'Test phone');
    expect(bugReportFieldText(tester, 4), '15');
    final context = tester.element(find.byType(BugReportPage));
    expect(
      find.text(AppLocalizations.of(context)!.submissionFailed),
      findsOneWidget,
    );
  });
}
