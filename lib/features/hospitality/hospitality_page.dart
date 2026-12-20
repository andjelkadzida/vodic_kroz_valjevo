import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/supported_languages.dart';
import '../../core/navigation/bottom_navigation.dart';
import '../../core/navigation/custom_app_bar.dart';
import '../../core/navigation/navigation_helper.dart';
import 'hotels_page.dart';
import 'restaurants_page.dart';
import '../../core/navigation/app_routes.dart';

class HospitalityPage extends StatelessWidget {
  const HospitalityPage({super.key});

  @override
  Widget build(BuildContext context) {
    const color = AppColors.navy;
    return Scaffold(
      appBar: customAppBar(context, context.l10n.restaurantsAndHotels, color),
      bottomNavigationBar: const CustomBottomNavigationBar(
        unselectedColor: color,
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage(
              'images/backgroundAndCoverImages/hotelsBackground.jpg',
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
              final padding = (constraints.maxWidth * 0.05).clamp(16.0, 40.0);
              final width = min(
                520.0,
                max(0.0, constraints.maxWidth - 2 * padding),
              );
              return SingleChildScrollView(
                padding: EdgeInsets.all(padding),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: max(0, constraints.maxHeight - 2 * padding),
                  ),
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildItem(
                            context,
                            label: context.l10n.hotels,
                            icon: Icons.hotel,
                            onTap: () =>
                                navigateTo(
                                  context,
                                  const HotelsPage(),
                                  route: AppRoutes.hotels,
                                ),
                          ),
                          _buildItem(
                            context,
                            label: context.l10n.restaurants,
                            icon: Icons.restaurant,
                            onTap: () =>
                                navigateTo(
                                  context,
                                  const RestaurantsPage(),
                                  route: AppRoutes.restaurants,
                                ),
                          ),
                        ],
                      ),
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

  Widget _buildItem(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final accent = adaptiveAccentColor(context, AppColors.navy);
    return Semantics(
      label: context.l10n.buttonFor(label),
      button: true,
      enabled: true,
      onTap: onTap,
      child: Card(
        elevation: 5,
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 128),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Lottie.asset(
                    'animations/menu_item.json',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    animate: !MediaQuery.disableAnimationsOf(context),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: surfaceColor(context),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 28, color: accent),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w400,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
