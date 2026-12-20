import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodic_kroz_valjevo/data/place_repository.dart';
import 'package:vodic_kroz_valjevo/core/widgets/remote_data_builder.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';

import 'support/offline_test_support.dart';
import 'support/platform_mocks.dart';

void main() {
  late List<MethodCall> settingsCalls;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    settingsCalls = mockAppSettings();
    mockConnectivity(online: false);
  });

  testWidgets('a pending offline request offers settings and retries online', (
    tester,
  ) async {
    final network = FakeNetwork(false);
    final firstRequest = Completer<String>();
    var requests = 0;
    try {
      await tester.pumpWidget(
        offlineApp(
          RemoteDataBuilder<String>(
            queryKey: 'offline',
            networkStatus: network.monitor,
            load: () {
              requests++;
              return requests == 1
                  ? firstRequest.future
                  : Future.value('Loaded');
            },
            onData: (data) => Text(data),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final context = tester.element(find.byType(RemoteDataBuilder<String>));
      final messages = AppLocalizations.of(context)!;
      expect(find.text(messages.noInternetConnection), findsOneWidget);
      expect(find.text(messages.errorLoadingData), findsNothing);
      expect(find.text(messages.retryConnection), findsOneWidget);
      await tester.tap(find.text(messages.openSettings));
      await tester.pump();
      expect(settingsCalls, hasLength(1));
      expect(settingsCalls.single.method, 'openSettings');
      expect((settingsCalls.single.arguments as Map)['type'], 'wireless');

      network.update(true);
      await tester.pump();
      await tester.pump();
      expect(requests, 2);
      expect(find.text('Loaded'), findsOneWidget);

      firstRequest.completeError(const SocketException('old request failed'));
      await tester.pump();
      expect(find.text('Loaded'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await disposeFakeNetwork(tester, network);
    }
  });

  testWidgets('cached data remains visible offline and is not reloaded', (
    tester,
  ) async {
    final network = FakeNetwork(false);
    final cached = Completer<String>();
    var requests = 0;
    try {
      await tester.pumpWidget(
        offlineApp(
          RemoteDataBuilder<String>(
            queryKey: 'cached',
            networkStatus: network.monitor,
            load: () {
              requests++;
              return cached.future;
            },
            onData: (data) => Text(data),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final context = tester.element(find.byType(RemoteDataBuilder<String>));
      final messages = AppLocalizations.of(context)!;
      expect(find.text(messages.noInternetConnection), findsOneWidget);
      cached.complete('Cached data');
      await tester.pump();
      await tester.pump();
      expect(find.text('Cached data'), findsOneWidget);
      expect(find.text(messages.noInternetConnection), findsNothing);
      network.update(true);
      await tester.pump();
      expect(requests, 1);
    } finally {
      await disposeFakeNetwork(tester, network);
    }
  });

  testWidgets('shared refresh is triggered only once when reconnecting', (
    tester,
  ) async {
    final network = FakeNetwork(false);
    final signal = ValueNotifier<int>(0);
    final first = Completer<String>();
    final second = Completer<String>();
    var firstLoads = 0;
    var secondLoads = 0;
    var invalidations = 0;

    Widget request(Future<String> Function() load, String key) =>
        RemoteDataBuilder<String>(
          queryKey: key,
          networkStatus: network.monitor,
          refreshSignal: signal,
          onRetry: () {
            invalidations++;
            signal.value++;
          },
          load: load,
          onData: (data) => Text(data),
        );

    try {
      await tester.pumpWidget(
        offlineApp(
          Column(
            children: [
              Expanded(
                child: request(() {
                  firstLoads++;
                  return firstLoads == 1 ? first.future : Future.value('First');
                }, 'first'),
              ),
              Expanded(
                child: request(() {
                  secondLoads++;
                  return secondLoads == 1
                      ? second.future
                      : Future.value('Second');
                }, 'second'),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      network.update(true);
      await tester.pump();
      await tester.pump();
      expect(invalidations, 1);
      expect(firstLoads, 2);
      expect(secondLoads, 2);
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
      first.completeError(const SocketException('old first request'));
      second.completeError(const SocketException('old second request'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    } finally {
      await disposeFakeNetwork(tester, network);
      signal.dispose();
    }
  });

  for (final error in <Object>[
    const FormatException('invalid record'),
    const Back4AppDataException('forbidden', code: 119),
  ]) {
    testWidgets('a non-network error remains distinct while offline: $error', (
      tester,
    ) async {
      final network = FakeNetwork(false);
      try {
        await tester.pumpWidget(
          offlineApp(
            RemoteDataBuilder<String>(
              queryKey: error,
              networkStatus: network.monitor,
              load: () async => throw error,
              onData: (data) => Text(data),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        final context = tester.element(find.byType(RemoteDataBuilder<String>));
        final messages = AppLocalizations.of(context)!;
        expect(find.text(messages.errorLoadingData), findsOneWidget);
        expect(find.text(messages.noInternetConnection), findsNothing);
        expect(find.text(messages.openSettings), findsNothing);
      } finally {
        await disposeFakeNetwork(tester, network);
      }
    });
  }

  testWidgets(
    'a connection failure on Wi-Fi offers guidance without guessing',
    (tester) async {
      final network = FakeNetwork(true);
      try {
        await tester.pumpWidget(
          offlineApp(
            RemoteDataBuilder<String>(
              queryKey: 'connection',
              networkStatus: network.monitor,
              load: () async => throw const SocketException('unreachable'),
              onData: (data) => Text(data),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        final context = tester.element(find.byType(RemoteDataBuilder<String>));
        final messages = AppLocalizations.of(context)!;
        expect(find.text(messages.connectionProblem), findsOneWidget);
        expect(find.text(messages.noInternetConnection), findsNothing);
        expect(find.text(messages.openSettings), findsOneWidget);
      } finally {
        await disposeFakeNetwork(tester, network);
      }
    },
  );

  testWidgets('empty cached data remains a no-data state while offline', (
    tester,
  ) async {
    final network = FakeNetwork(false);
    try {
      await tester.pumpWidget(
        offlineApp(
          RemoteDataBuilder<List<String>>(
            queryKey: 'empty',
            networkStatus: network.monitor,
            load: () async => [],
            onData: (_) => const Text('unexpected'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final context = tester.element(
        find.byType(RemoteDataBuilder<List<String>>),
      );
      final messages = AppLocalizations.of(context)!;
      expect(find.text(messages.noDataAvailable), findsOneWidget);
      expect(find.text(messages.noInternetConnection), findsNothing);
    } finally {
      await disposeFakeNetwork(tester, network);
    }
  });
}
