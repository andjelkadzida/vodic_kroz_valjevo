import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/place_details_page.dart';
import '../../data/place_repository.dart';
import '../../localization/supported_languages.dart';
import '../map/directions_launcher.dart';
import 'hospitality_details_content.dart';

class RestaurantDetailsPage extends StatelessWidget {
  const RestaurantDetailsPage({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  Widget build(BuildContext context) {
    return PlaceDetailsPage(
      collection: Back4AppClass.restaurants,
      id: restaurantId,
      color: AppColors.navy,
      buildBody: (context, data) => HospitalityDetailsContent(
        title: data['title'] as String,
        images: [
          data['restaurant_image_path'] as String,
          data['restaurant_image_path2'] as String,
        ],
        imageLabel: context.l10n.restaurantImage,
        photoSourceUrl: data['restaurant_images_resource'] as String,
        navigationHint: context.l10n.tapToNavigateToRestaurant,
        onNavigate: () => DirectionsLauncher().navigateToDestination(
          context,
          data['latitude'],
          data['longitude'],
        ),
      ),
    );
  }
}
