// The city map page, reached from the bottom bar.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../core/theme/app_colors.dart';
import '../../localization/supported_languages.dart';
import '../../core/navigation/bottom_navigation.dart';
import '../../core/navigation/custom_app_bar.dart';
import 'connectivity_aware_map.dart';

class MapPage extends StatelessWidget {
  const MapPage({super.key, this.tileProvider});

  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(context, context.l10n.mapPage, AppColors.navy),
      bottomNavigationBar: const CustomBottomNavigationBar(
        unselectedColor: AppColors.navy,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ConnectivityAwareMap(tileProvider: tileProvider),
      ),
    );
  }
}
