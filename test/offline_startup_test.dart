import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodic_kroz_valjevo/core/network/internet_connectivity.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';
import 'package:vodic_kroz_valjevo/main.dart';

import 'support/platform_mocks.dart';

void main() {
  const connectivity = MethodChannel('dev.fluttercommunity.plus/connectivity');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockAppSettings();
    mockConnectivity(online: false);
  });

  testWidgets('a startup network failure shows offline guidance', (
    tester,
  ) async {
    await tester.pumpWidget(
      ApplicationBootstrap(
        initialize: () async => throw const SocketException('offline'),
      ),
    );
    await tester.pump();
    await tester.pump();
    final context = tester.element(find.byType(Scaffold));
    final messages = AppLocalizations.of(context)!;
    expect(find.text(messages.noInternetConnection), findsOneWidget);
    expect(find.text(messages.openSettings), findsOneWidget);
    expect(find.text(messages.errorLoadingData), findsNothing);
  });

  testWidgets('startup retries a network failure when connectivity returns', (
    tester,
  ) async {
    var connected = false;
    var attempts = 0;
    final retry = Completer<bool>();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          connectivity,
          (_) async => [connected ? 'wifi' : 'none'],
        );
    await tester.pumpWidget(
      ApplicationBootstrap(
        initialize: () {
          attempts++;
          if (attempts == 1) {
            return Future.error(const SocketException('offline'));
          }
          return retry.future;
        },
      ),
    );
    await tester.pump();
    await tester.pump();
    final context = tester.element(find.byType(Scaffold));
    final messages = AppLocalizations.of(context)!;
    expect(find.text(messages.noInternetConnection), findsOneWidget);

    connected = true;
    await NetworkStatusMonitor.instance.refresh();
    await tester.pump();
    expect(attempts, 2);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    retry.completeError(StateError('invalid configuration'));
    await tester.pump();
    await tester.pump();
    expect(find.text(messages.errorLoadingData), findsOneWidget);
    expect(find.text(messages.noInternetConnection), findsNothing);
  });
}
