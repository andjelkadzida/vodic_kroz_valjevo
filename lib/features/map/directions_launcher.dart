import 'package:flutter/services.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/supported_languages.dart';

class DirectionsLauncher {
  DirectionsLauncher._privateConstructor();
  static final DirectionsLauncher _instance =
      DirectionsLauncher._privateConstructor();

  factory DirectionsLauncher() => _instance;

  /// Opens walking directions in a maps app. When none can open them, for
  /// example because no maps app is installed, a message says so instead of
  /// the tap doing nothing.
  Future<void> navigateToDestination(
    BuildContext context,
    double destinationLatitude,
    double destinationLongitude,
  ) async {
    HapticFeedback.selectionClick();
    try {
      await MapLauncher.directions(
        LocationCoords(destinationLatitude, destinationLongitude),
        mode: TravelMode.walking,
      ).show();
    } catch (error) {
      debugPrint('Could not open directions: $error');
      if (!context.mounted) return;
      final messages = localization(context);
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(messages.navigationUnavailable),
            action: SnackBarAction(label: messages.ok, onPressed: () {}),
          ),
        );
    }
  }
}
