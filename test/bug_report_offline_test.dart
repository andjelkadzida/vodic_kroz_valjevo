import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart'
    show ParseError;
import 'package:vodic_kroz_valjevo/core/network/internet_connectivity.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/features/bug_report/bug_report_page.dart';

import 'support/bug_report_test_support.dart';
import 'support/platform_mocks.dart';
import 'support/test_app.dart';

void main() {
  const settings = MethodChannel('com.spencerccf.app_settings/methods');
  var online = true;

  setUp(() {
    online = true;
    mockConnectivityFrom(() => online);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(settings, null);
  });

  testWidgets('does not send when connectivity is unavailable', (tester) async {
    online = false;
    var submissions = 0;
    await pumpBugReportForm(
      tester,
      sender: (
        _,
        __,
        ___,
        ____, {
        required deviceModel,
        required operatingSystemVersion,
      }) async => submissions++,
    );
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    await tester.pump();
    await tester.pump();
    expect(submissions, 0);
    expect(bugReportTitleText(tester), 'A title');
    final context = tester.element(find.byType(BugReportPage));
    expect(
      find.text(AppLocalizations.of(context)!.noInternetConnection),
      findsOneWidget,
    );
  });

  testWidgets('offers settings if the connection drops during submission', (
    tester,
  ) async {
    final request = Completer<void>();
    final settingsCalls = <MethodCall>[];
    var submissions = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(settings, (call) async {
          settingsCalls.add(call);
          return null;
        });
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
          }) {
            submissions++;
            return request.future;
          },
    );
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    online = false;
    request.completeError(const SocketException('connection lost'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    expect(find.text(messages.noInternetConnection), findsOneWidget);
    expect(bugReportTitleText(tester), 'A title');
    expect(submissions, 1);
    await tester.tap(find.text(messages.openSettings));
    await tester.pump();
    expect(settingsCalls.single.method, 'openSettings');
    expect((settingsCalls.single.arguments as Map)['type'], 'wireless');
  });

  testWidgets('a failed connection on Wi-Fi offers guidance', (tester) async {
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
            throw const SocketException('unreachable');
          },
    );
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    await tester.pump();
    await tester.pump();
    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    expect(find.text(messages.connectionProblem), findsOneWidget);
    expect(find.text(messages.noInternetConnection), findsNothing);
    expect(find.text(messages.openSettings), findsOneWidget);
    expect(bugReportTitleText(tester), 'A title');
  });

  testWidgets('Parse network failures show offline guidance after disconnect', (
    tester,
  ) async {
    final request = Completer<void>();
    await pumpBugReportForm(
      tester,
      sender: (
        _,
        __,
        ___,
        ____, {
        required deviceModel,
        required operatingSystemVersion,
      }) => request.future,
    );
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    online = false;
    request.completeError(const BugReportException(ParseError.otherCause));
    await tester.pump();
    await tester.pump();
    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    expect(find.text(messages.noInternetConnection), findsOneWidget);
    expect(find.text(messages.submissionFailed), findsNothing);
    expect(bugReportTitleText(tester), 'A title');
  });

  testWidgets('settings failures stay visible above the report dialog', (
    tester,
  ) async {
    online = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(settings, (_) async {
          throw PlatformException(code: 'unavailable');
        });
    await pumpBugReportForm(tester);
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    await tester.pump(const Duration(milliseconds: 350));
    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    await tester.tap(find.text(messages.openSettings));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text(messages.networkSettingsFailed), findsOneWidget);
    await tester.tap(find.text(messages.ok));
    await tester.pumpAndSettle();
    expect(find.text(messages.noInternetConnection), findsOneWidget);
    expect(bugReportTitleText(tester), 'A title');
  });

  testWidgets('reconnection closes the offline dialog without resubmitting', (
    tester,
  ) async {
    online = false;
    var submissions = 0;
    await pumpBugReportForm(
      tester,
      sender: (
        _,
        __,
        ___,
        ____, {
        required deviceModel,
        required operatingSystemVersion,
      }) async => submissions++,
    );
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    expect(find.text(messages.noInternetConnection), findsOneWidget);

    online = true;
    await NetworkStatusMonitor.instance.refresh();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text(messages.noInternetConnection), findsNothing);
    expect(bugReportTitleText(tester), 'A title');
    expect(submissions, 0);
  });

  testWidgets('server errors are not mislabeled when connectivity drops', (
    tester,
  ) async {
    final request = Completer<void>();
    await pumpBugReportForm(
      tester,
      sender: (
        _,
        __,
        ___,
        ____, {
        required deviceModel,
        required operatingSystemVersion,
      }) => request.future,
    );
    await fillBugReportForm(tester);
    await submitBugReport(tester);
    online = false;
    request.completeError(const BugReportException(119));
    await tester.pump();
    await tester.pump();
    final context = tester.element(find.byType(BugReportPage));
    final messages = AppLocalizations.of(context)!;
    expect(find.text(messages.submissionFailed), findsOneWidget);
    expect(find.text(messages.noInternetConnection), findsNothing);
    expect(bugReportTitleText(tester), 'A title');
  });

  testWidgets(
    'offline report guidance remains accessible with large iOS text',
    (tester) async {
      final semantics = tester.ensureSemantics();
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      online = false;
      setTestViewport(tester, const Size(320, 480));
      try {
        await pumpBugReportForm(tester, textScale: 3);
        await fillBugReportForm(tester);
        await submitBugReport(tester);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        final context = tester.element(find.byType(BugReportPage));
        final messages = AppLocalizations.of(context)!;
        expect(find.text(messages.noInternetConnection), findsOneWidget);
        expect(find.text(messages.networkSettingsIosHint), findsOneWidget);
        final settingsButton = find.text(messages.openSettings);
        await Scrollable.ensureVisible(
          tester.element(settingsButton),
          alignment: 0.5,
        );
        await tester.pump();
        expect(settingsButton.hitTestable(), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expect(tester.takeException(), isNull);
      } finally {
        debugDefaultTargetPlatformOverride = null;
        semantics.dispose();
      }
    },
  );
}
