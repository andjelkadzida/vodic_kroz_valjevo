// A list of places shown on a map or as a list, with a toggle between the
// two. Used by the hotels and restaurants pages.

import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:vodic_kroz_valjevo/core/layout/dimensions.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/supported_languages.dart';
import '../../core/navigation/navigation_helper.dart';
import 'connectivity_aware_map.dart';

Widget buildWithMarkers(
  BuildContext context,
  List<Map<String, dynamic>> data,
  Widget Function(Map<String, dynamic>) buildDetailsPage,
) {
  return _PlacesView(data: data, buildDetailsPage: buildDetailsPage);
}

class _PlacesView extends StatefulWidget {
  const _PlacesView({required this.data, required this.buildDetailsPage});

  final List<Map<String, dynamic>> data;
  final Widget Function(Map<String, dynamic>) buildDetailsPage;

  @override
  State<_PlacesView> createState() => _PlacesViewState();
}

class _PlacesViewState extends State<_PlacesView> {
  bool _showMap = true;

  @override
  Widget build(BuildContext context) {
    final markers = widget.data.map((item) {
      return Marker(
        point: LatLng(item['latitude'] as double, item['longitude'] as double),
        width: AppDimensions.minTapTarget,
        height: AppDimensions.minTapTarget,
        child: Semantics(
          button: true,
          label: item['title'] as String,
          child: GestureDetector(
            onTap: () =>
                showDetailsPage(context, widget.buildDetailsPage(item)),
            child: Tooltip(
              message: item['title'] as String,
              child: const Icon(
                Icons.location_pin,
                size: 36,
                color: AppColors.navy,
              ),
            ),
          ),
        ),
      );
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final headerHeight = min(
          constraints.maxHeight,
          max(48.0, constraints.maxHeight * 0.4),
        );
        return Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: headerHeight),
              child: SingleChildScrollView(
                primary: false,
                padding: const EdgeInsets.all(8),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    _ViewToggle(
                      label: context.l10n.mapView,
                      selected: _showMap,
                      onPressed: () => setState(() => _showMap = true),
                    ),
                    _ViewToggle(
                      label: context.l10n.listView,
                      selected: !_showMap,
                      onPressed: () => setState(() => _showMap = false),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _showMap
                  ? ConnectivityAwareMap(markers: markers, restrictZoom: true)
                  : ListView.builder(
                      itemCount: widget.data.length,
                      itemBuilder: (context, index) {
                        final item = widget.data[index];
                        return ListTile(
                          title: Text(item['title'] as String),
                          leading: const ExcludeSemantics(
                            child: Icon(Icons.location_on_outlined),
                          ),
                          trailing: const ExcludeSemantics(
                            child: Icon(Icons.chevron_right),
                          ),
                          onTap: () => showDetailsPage(
                            context,
                            widget.buildDetailsPage(item),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _ViewToggle extends StatelessWidget {
  const _ViewToggle({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const baseColor = AppColors.navy;
    final color = adaptiveAccentColor(context, baseColor);
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: AppDimensions.minTapTargetSize,
          foregroundColor: selected ? onAccentColor(context) : color,
          backgroundColor: selected ? color : surfaceColor(context),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            if (selected) const ExcludeSemantics(child: Icon(Icons.check)),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
