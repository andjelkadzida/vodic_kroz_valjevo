import 'dart:async';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_device_info.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_page.dart';

import 'support/bug_report_test_support.dart';
import 'support/platform_mocks.dart';

void main() {
  setUp(() => mockConnectivity());

  testWidgets('detected device details are read-only and accessible', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    String? sentModel;
    String? sentVersion;
    try {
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
              sentModel = deviceModel;
              sentVersion = operatingSystemVersion;
            },
      );
      final context = tester.element(find.byType(BugReportPage));
      final messages = AppLocalizations.of(context)!;
      expect(find.text(messages.deviceModel), findsOneWidget);
      expect(find.text(messages.osVersion), findsOneWidget);
      for (final entry in {
        2: messages.operatingSystem,
        3: messages.deviceModel,
        4: messages.osVersion,
      }.entries) {
        final field = find.byType(TextFormField).at(entry.key);
        final input = find.descendant(
          of: field,
          matching: find.byType(TextField),
        );
        expect(tester.widget<TextField>(input).readOnly, isTrue);
        final node = tester.getSemantics(field);
        expect(node.label, contains(entry.value));
        expect(node.getSemanticsData().flagsCollection.isReadOnly, isTrue);
        await tester.ensureVisible(field);
        await tester.pump();
        await tester.tap(field);
        await tester.pump();
        expect(tester.testTextInput.isVisible, isFalse);
      }
      await fillBugReportForm(tester);
      await submitBugReport(tester);
      await tester.pump();
      expect(sentModel, 'Test phone');
      expect(sentVersion, '15');
      expect(bugReportFieldText(tester, 2), 'Android');
      expect(bugReportFieldText(tester, 3), 'Test phone');
      expect(bugReportFieldText(tester, 4), '15');
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      semantics.dispose();
    }
  });

  for (final entry in <TargetPlatform, String?>{
    TargetPlatform.android: 'Android',
    TargetPlatform.iOS: 'iOS',
    TargetPlatform.windows: null,
  }.entries) {
    testWidgets('detects a read-only operating system on ${entry.key}', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = entry.key;
      try {
        String? sentSystem;
        var submissions = 0;
        await pumpBugReportForm(
          tester,
          sender:
              (
                _,
                __,
                os,
                ____, {
                required deviceModel,
                required operatingSystemVersion,
              }) async {
                submissions++;
                sentSystem = os;
              },
        );
        final context = tester.element(find.byType(BugReportPage));
        final messages = AppLocalizations.of(context)!;
        expect(find.byType(DropdownButtonFormField<String>), findsNothing);
        final field = find.byType(TextFormField).at(2);
        final input = find.descendant(
          of: field,
          matching: find.byType(TextField),
        );
        expect(tester.widget<TextField>(input).readOnly, isTrue);
        expect(bugReportFieldText(tester, 2), entry.value ?? '');
        if (entry.value == null) {
          expect(find.text(messages.deviceInfoUnavailable), findsOneWidget);
          expect(find.text(messages.deviceInfoNotAvailable), findsOneWidget);
        }

        await fillBugReportForm(tester);
        await submitBugReport(tester);
        await tester.pump();
        expect(submissions, 1);
        expect(sentSystem, entry.value);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  testWidgets('submits without device details when detection fails', (
    tester,
  ) async {
    var submissions = 0;
    await pumpBugReportForm(
      tester,
      deviceInfoLoader: () async =>
          throw PlatformException(code: 'unavailable'),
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
            expect(deviceModel, isNull);
            expect(operatingSystemVersion, isNull);
          },
    );
    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    expect(find.text(messages.deviceInfoUnavailable), findsOneWidget);
    expect(find.text(messages.deviceInfoNotAvailable), findsNWidgets(2));
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    await tester.pump();
    expect(submissions, 1);
  });

  testWidgets('submits detected values and omits unavailable details', (
    tester,
  ) async {
    var submissions = 0;
    await pumpBugReportForm(
      tester,
      deviceInfoLoader: () async => const BugReportDeviceInfo(
        deviceModel: 'Detected phone',
        operatingSystemVersion: ' ',
      ),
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
            expect(deviceModel, 'Detected phone');
            expect(operatingSystemVersion, isNull);
          },
    );
    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    expect(find.text(messages.deviceInfoUnavailable), findsOneWidget);
    expect(find.text(messages.deviceInfoNotAvailable), findsOneWidget);
    expect(bugReportFieldText(tester, 3), 'Detected phone');
    expect(bugReportFieldText(tester, 4), isEmpty);
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    await tester.pump();
    expect(submissions, 1);
  });

  testWidgets('waits for detection before submitting', (tester) async {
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
            expect(deviceModel, 'Detected phone');
            expect(operatingSystemVersion, '18');
          },
    );
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    expect(submissions, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    detection.complete(
      const BugReportDeviceInfo(
        deviceModel: 'Detected phone',
        operatingSystemVersion: '18',
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(submissions, 1);
    expect(bugReportFieldText(tester, 3), 'Detected phone');
    expect(bugReportFieldText(tester, 4), '18');
  });

  testWidgets('submits without details when detection times out', (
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
            expect(deviceModel, isNull);
            expect(operatingSystemVersion, isNull);
          },
    );
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    expect(submissions, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    await tester.pump();
    expect(submissions, 1);

    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    expect(find.text(messages.deviceInfoUnavailable), findsOneWidget);
    expect(find.text(messages.loading), findsNothing);
    detection.complete(
      const BugReportDeviceInfo(
        deviceModel: 'Late phone',
        operatingSystemVersion: '18',
      ),
    );
    await tester.pump();
    expect(bugReportFieldText(tester, 3), isEmpty);
    expect(bugReportFieldText(tester, 4), isEmpty);
  });
}
