// Full-screen background photos, decoded at the size they are shown.

import 'dart:math';

import 'package:material_ui/material_ui.dart';

const menuBackgroundPhoto = 'images/backgroundAndCoverImages/background.jpg';
const hospitalityBackgroundPhoto =
    'images/backgroundAndCoverImages/hotelsBackground.jpg';

/// Provides [asset] just large enough to cover the screen.
///
/// The size comes from the screen, not from the page body, so every page with
/// the same photo shares one decoded copy. [aspectRatio] is the width of the
/// photo divided by its height.
ImageProvider<Object> photoBackgroundProvider(
  BuildContext context,
  String asset, {
  double aspectRatio = 3 / 4,
}) {
  final size = MediaQuery.sizeOf(context);
  final width = max(size.width, size.height * aspectRatio);
  return ResizeImage(
    AssetImage(asset),
    width: max(1, (width * MediaQuery.devicePixelRatioOf(context)).ceil()),
  );
}
