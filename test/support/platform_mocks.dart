import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Fakes for the plugins the app talks to. Each one is removed again after the
// test, so tests can't affect each other.

const _connectivity = MethodChannel('dev.fluttercommunity.plus/connectivity');
const _connectivityEvents = MethodChannel(
  'dev.fluttercommunity.plus/connectivity_status',
);
const _urlLauncher = MethodChannel('plugins.flutter.io/url_launcher');
const _appSettings = MethodChannel('com.spencerccf.app_settings/methods');

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

/// Makes the phone report Wi-Fi when [online], or no connection otherwise.
void mockConnectivity({bool online = true}) =>
    mockConnectivityFrom(() => online);

/// Like [mockConnectivity], but asks [isOnline] on every check, for tests
/// that go offline or back online part-way: `mockConnectivityFrom(() => up)`.
void mockConnectivityFrom(bool Function() isOnline) {
  _messenger.setMockMethodCallHandler(
    _connectivity,
    (_) async => [isOnline() ? 'wifi' : 'none'],
  );
  _messenger.setMockMethodCallHandler(_connectivityEvents, (_) async => null);
  addTearDown(() {
    _messenger.setMockMethodCallHandler(_connectivity, null);
    _messenger.setMockMethodCallHandler(_connectivityEvents, null);
  });
}

/// Pretends a browser opened every link, and returns the opened addresses in
/// order. Pass `opens: false` for a phone where no app can open links.
List<String> mockUrlLauncher({bool opens = true}) {
  final opened = <String>[];
  _messenger.setMockMethodCallHandler(_urlLauncher, (call) async {
    if (call.method == 'launch') {
      opened.add((call.arguments as Map)['url'] as String);
    }
    return opens;
  });
  addTearDown(() => _messenger.setMockMethodCallHandler(_urlLauncher, null));
  return opened;
}

/// Records every request to open the phone's settings.
List<MethodCall> mockAppSettings() {
  final calls = <MethodCall>[];
  _messenger.setMockMethodCallHandler(_appSettings, (call) async {
    calls.add(call);
    return null;
  });
  addTearDown(() => _messenger.setMockMethodCallHandler(_appSettings, null));
  return calls;
}
