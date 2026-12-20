import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/supported_languages.dart';
import '../../core/navigation/bottom_navigation.dart';
import '../../core/navigation/custom_app_bar.dart';
import '../../core/navigation/navigation_helper.dart';
import '../about_city/about_city_page.dart';
import '../hospitality/hospitality_page.dart';
import '../sights/sights_page.dart';
import '../recreation/recreation_page.dart';
import 'menu_item.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    const color = AppColors.navy;
    const animation = 'animations/menu_item.json';
    return Scaffold(
      appBar: customAppBar(context, localization(context).menu, color),
      bottomNavigationBar: const CustomBottomNavigationBar(
        unselectedColor: color,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage(
              'images/backgroundAndCoverImages/background.jpg',
            ),
            fit: BoxFit.cover,
            colorFilter: photoBackgroundFilter(context),
          ),
        ),
        child: SafeArea(
          top: false,
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 12.0;
              final width = min(960.0, max(0.0, constraints.maxWidth - 32));
              final columns = width >= 720 ? 4 : (width >= 480 ? 3 : 2);
              final itemWidth = max(
                0.0,
                (width - spacing * (columns - 1)) / columns,
              );
              final items = [
                MenuItem(
                  label: localization(context).aboutCity,
                  icon: Icons.travel_explore,
                  lottieAsset: animation,
                  onTap: () => navigateTo(context, const AboutCityPage()),
                ),
                MenuItem(
                  label: localization(context).sights,
                  icon: Icons.location_city,
                  lottieAsset: animation,
                  onTap: () => navigateTo(context, SightsPage()),
                ),
                MenuItem(
                  label: localization(context).sportRecreation,
                  icon: Icons.sports_gymnastics,
                  lottieAsset: animation,
                  onTap: () => navigateTo(context, const RecreationPage()),
                ),
                MenuItem(
                  label: localization(context).restaurantsAndHotels,
                  icon: Icons.restaurant_menu,
                  lottieAsset: animation,
                  onTap: () => navigateTo(context, const HospitalityPage()),
                ),
              ];
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final item in items)
                          SizedBox(width: itemWidth, child: item),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
