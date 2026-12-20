import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/core/network/internet_connectivity.dart';

import 'test_app.dart';

/// Shows [body] in a test app with reduced motion, as the offline screens do.
Widget offlineApp(
  Widget body, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) => testApp(
  Scaffold(body: body),
  locale: locale,
  textScale: textScale,
  disableAnimations: true,
);

/// A network monitor whose connection the test turns on and off with
/// [update].
class FakeNetwork {
  FakeNetwork(this.connected) {
    monitor = NetworkStatusMonitor(
      checkConnection: () async => connected,
      connectionChanges: () => events.stream,
    );
  }

  bool connected;
  final StreamController<bool> events = StreamController<bool>.broadcast(
    sync: true,
  );
  late final NetworkStatusMonitor monitor;

  void update(bool value) {
    connected = value;
    events.add(value);
  }
}

/// Removes the widgets and closes the monitor and its events.
Future<void> disposeFakeNetwork(
  WidgetTester tester,
  FakeNetwork network,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  network.monitor.dispose();
  await network.events.close();
}
