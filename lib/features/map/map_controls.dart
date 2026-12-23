// Buttons that move and zoom the map, as an accessible alternative to dragging and pinching.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_theme.dart';
import '../../localization/supported_languages.dart';

class MapControls extends StatelessWidget {
  const MapControls({
    super.key,
    required this.controller,
    required this.enabled,
  });

  final MapController controller;
  final bool enabled;

  void _move(Offset offset) {
    final camera = controller.camera;
    controller.move(camera.center, camera.zoom, offset: offset);
  }

  void _zoom(double delta) {
    final camera = controller.camera;
    final zoom = (camera.zoom + delta)
        .clamp(camera.minZoom ?? 0.0, camera.maxZoom ?? 18.0)
        .toDouble();
    controller.move(camera.center, zoom);
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.l10n;
    return Material(
      color: surfaceColor(context),
      // As wide as the page, so its background does not show at the ends.
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.center,
          children: [
            IconButton(
              tooltip: messages.moveMapUp,
              onPressed: enabled ? () => _move(const Offset(0, -96)) : null,
              icon: Icon(Icons.arrow_upward, semanticLabel: messages.moveMapUp),
            ),
            IconButton(
              tooltip: messages.moveMapDown,
              onPressed: enabled ? () => _move(const Offset(0, 96)) : null,
              icon: Icon(
                Icons.arrow_downward,
                semanticLabel: messages.moveMapDown,
              ),
            ),
            IconButton(
              tooltip: messages.moveMapLeft,
              onPressed: enabled ? () => _move(const Offset(-96, 0)) : null,
              icon: Icon(Icons.arrow_back, semanticLabel: messages.moveMapLeft),
            ),
            IconButton(
              tooltip: messages.moveMapRight,
              onPressed: enabled ? () => _move(const Offset(96, 0)) : null,
              icon: Icon(
                Icons.arrow_forward,
                semanticLabel: messages.moveMapRight,
              ),
            ),
            IconButton(
              tooltip: messages.zoomOut,
              onPressed: enabled ? () => _zoom(-1) : null,
              icon: Icon(Icons.zoom_out, semanticLabel: messages.zoomOut),
            ),
            IconButton(
              tooltip: messages.zoomIn,
              onPressed: enabled ? () => _zoom(1) : null,
              icon: Icon(Icons.zoom_in, semanticLabel: messages.zoomIn),
            ),
            IconButton(
              tooltip: messages.resetMap,
              onPressed: enabled
                  ? () => controller.move(const LatLng(44.267, 19.886), 13)
                  : null,
              icon: Icon(
                Icons.center_focus_strong,
                semanticLabel: messages.resetMap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
