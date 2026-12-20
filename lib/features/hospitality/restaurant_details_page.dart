import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/tour_data_service.dart';
import '../../core/widgets/remote_data_builder.dart';
import '../../localization/supported_languages.dart';
import '../map/directions_launcher.dart';
import '../../core/navigation/bottom_navigation.dart';
import '../../core/navigation/custom_app_bar.dart';
import 'hospitality_details_content.dart';

class RestaurantDetailsPage extends StatelessWidget {
  const RestaurantDetailsPage({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  Widget build(BuildContext context) {
    final languageCode = localization(context).localeName;
    return RemoteDataBuilder<Map<String, dynamic>>(
      queryKey: '$restaurantId:$languageCode',
      load: () => TourDataService.instance.get(
        TourCollection.restaurants,
        restaurantId,
        languageCode,
      ),
      standalone: true,
      refreshSignal: TourDataService.instance.refreshSignal(
        TourCollection.restaurants,
      ),
      onRetry: () =>
          TourDataService.instance.refresh(TourCollection.restaurants),
      onData: (data) {
        const color = AppColors.navy;
        return Scaffold(
          appBar: customAppBar(
            context,
            data['title'] as String,
            color,
            onRefresh: () =>
                TourDataService.instance.refresh(TourCollection.restaurants),
          ),
          bottomNavigationBar: const CustomBottomNavigationBar(
            unselectedColor: color,
          ),
          body: HospitalityDetailsContent(
            title: data['title'] as String,
            images: [
              data['restaurant_image_path'] as String,
              data['restaurant_image_path2'] as String,
            ],
            imageLabel: localization(context).restaurantImage,
            photoSourceUrl: data['restaurant_images_resource'] as String,
            navigationHint: localization(context).tapToNavigateToRestaurant,
            onNavigate: () => DirectionsLauncher().navigateToDestination(
              context,
              data['latitude'],
              data['longitude'],
            ),
          ),
        );
      },
    );
  }
}
