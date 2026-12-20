import 'dart:io';

import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:vodic_kroz_valjevo/data/place_repository.dart';

/// Connects the Parse SDK to [client] instead of Back4App, so tests never use
/// the network. Call it once, in `setUpAll`.
Future<void> initTestParse(ParseClient client) {
  return Parse().initialize(
    'test-application',
    'https://example.test/parse',
    clientKey: 'test-client',
    appName: 'Test',
    appVersion: '1',
    appPackageName: 'test.app',
    coreStore: CoreStoreMemoryImp(),
    fileDirectory: Directory.systemTemp.path,
    restRetryIntervals: [],
    clientCreator: ({
      required bool sendSessionId,
      SecurityContext? securityContext,
    }) => client,
  );
}

/// Forgets every cached place, so each test loads its data fresh.
void resetPlaceData() {
  for (final collection in Back4AppClass.values) {
    PlaceRepository.instance.refresh(collection);
  }
}
