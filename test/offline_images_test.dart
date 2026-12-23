import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodic_kroz_valjevo/core/widgets/photo_widget.dart';
import 'package:vodic_kroz_valjevo/l10n/app_localizations.dart';

import 'support/offline_test_support.dart';
import 'support/platform_mocks.dart';
import 'support/test_app.dart';

void main() {
  late List<MethodCall> settingsCalls;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    settingsCalls = mockAppSettings();
    mockConnectivity(online: false);
  });

  testWidgets('image network failures offer settings and retry on reconnect', (
    tester,
  ) async {
    final network = FakeNetwork(false);
    var retries = 0;
    try {
      await tester.pumpWidget(
        offlineApp(
          PhotoWidgetFailure(
            error: const SocketException('offline'),
            networkStatus: network.monitor,
            onRetry: () => retries++,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final context = tester.element(find.byType(PhotoWidgetFailure));
      final messages = AppLocalizations.of(context)!;
      expect(find.text(messages.noInternetConnection), findsOneWidget);
      expect(find.text(messages.openSettings), findsOneWidget);
      network.update(true);
      await tester.pump();
      expect(retries, 1);
    } finally {
      await disposeFakeNetwork(tester, network);
    }
  });

  testWidgets('a small photo without a connection offers one retry button', (
    tester,
  ) async {
    final network = FakeNetwork(false);
    final semantics = tester.ensureSemantics();
    var retries = 0;
    try {
      await tester.pumpWidget(
        offlineApp(
          Center(
            child: SizedBox(
              width: 104,
              height: 90,
              child: PhotoWidgetFailure(
                error: const SocketException('offline'),
                compact: true,
                iconOnly: true,
                networkStatus: network.monitor,
                onRetry: () => retries++,
              ),
            ),
          ),
          locale: const Locale('en'),
          textScale: 3,
        ),
      );
      await tester.pump();
      await tester.pump();
      final messages = AppLocalizations.of(
        tester.element(find.byType(PhotoWidgetFailure)),
      )!;
      final label = '${messages.noInternetConnection} ${messages.retryImage}';
      final button = find.byTooltip(label);

      expect(button, findsOneWidget);
      await tester.tap(button);
      expect(retries, 1);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      expect(tester.takeException(), isNull);
    } finally {
      await disposeFakeNetwork(tester, network);
      semantics.dispose();
    }
  });

  testWidgets('compact offline image settings work at large text sizes', (
    tester,
  ) async {
    final network = FakeNetwork(false);
    final semantics = tester.ensureSemantics();
    var openedDetails = false;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      setTestViewport(tester, const Size(320, 480));
      await tester.pumpWidget(
        offlineApp(
          Center(
            child: SizedBox(
              width: 140,
              height: 150,
              child: Semantics(
                label: 'Open item',
                button: true,
                child: InkWell(
                  onTap: () => openedDetails = true,
                  child: PhotoWidgetFailure(
                    error: const SocketException('offline'),
                    compact: true,
                    networkStatus: network.monitor,
                    onRetry: () {},
                  ),
                ),
              ),
            ),
          ),
          locale: const Locale.fromSubtags(
            languageCode: 'sr',
            scriptCode: 'Cyrl',
          ),
          textScale: 3,
        ),
      );
      await tester.pump();
      await tester.pump();
      final context = tester.element(find.byType(PhotoWidgetFailure));
      final messages = AppLocalizations.of(context)!;
      expect(find.text(messages.noInternetConnection), findsOneWidget);
      expect(find.text(messages.networkSettingsIosHint), findsOneWidget);
      final settingsButton = find.text(messages.openSettings);
      await Scrollable.ensureVisible(
        tester.element(settingsButton),
        alignment: 0.5,
      );
      await tester.pump();
      expect(
        settingsButton.hitTestable(),
        findsOneWidget,
        reason:
            'settings=${tester.getRect(settingsButton)}, '
            'image=${tester.getRect(find.byType(PhotoWidgetFailure))}',
      );
      await tester.tap(settingsButton);
      await tester.pump();
      expect(settingsCalls, hasLength(1));
      expect(openedDetails, isFalse);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
      await disposeFakeNetwork(tester, network);
      semantics.dispose();
    }
  });

  testWidgets('an image retry failure is reported without pretending success', (
    tester,
  ) async {
    var evicted = false;
    await tester.pumpWidget(
      offlineApp(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () => retryImageProviders(
                context: context,
                providers: () => [_FailingEvictImageProvider()],
                onEvicted: () => evicted = true,
              ),
              child: const Text('Retry image'),
            );
          },
        ),
      ),
    );
    final context = tester.element(find.byType(ElevatedButton));
    final messages = AppLocalizations.of(context)!;
    await tester.tap(find.text('Retry image'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text(messages.errorLoadingData), findsOneWidget);
    expect(find.text(messages.ok), findsOneWidget);
    expect(evicted, isFalse);
  });

  testWidgets('image retry errors after leaving the screen are handled', (
    tester,
  ) async {
    final key = Completer<_PendingEvictImageProvider>();
    final provider = _PendingEvictImageProvider(key.future);
    await tester.pumpWidget(
      offlineApp(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () => retryImageProviders(
                context: context,
                providers: () => [provider],
                onEvicted: () => fail('The failed retry must not succeed'),
              ),
              child: const Text('Retry image'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Retry image'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    key.completeError(StateError('Unable to evict the image'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

class _FailingEvictImageProvider
    extends ImageProvider<_FailingEvictImageProvider> {
  @override
  Future<_FailingEvictImageProvider> obtainKey(
    ImageConfiguration configuration,
  ) => Future.error(StateError('Unable to evict the image'));
}

class _PendingEvictImageProvider
    extends ImageProvider<_PendingEvictImageProvider> {
  const _PendingEvictImageProvider(this.key);

  final Future<_PendingEvictImageProvider> key;

  @override
  Future<_PendingEvictImageProvider> obtainKey(
    ImageConfiguration configuration,
  ) => key;
}
