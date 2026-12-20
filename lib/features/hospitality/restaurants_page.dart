import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/tour_data_service.dart';
import '../../core/widgets/remote_data_builder.dart';
import '../../localization/supported_languages.dart';
import '../map/map_page.dart';
import '../../core/navigation/custom_app_bar.dart';
import 'restaurant_details_page.dart';

class RestaurantsPage extends StatelessWidget {
  const RestaurantsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = localization(context).localeName;
    return Scaffold(
      appBar: customAppBar(
        context,
        localization(context).restaurants,
        AppColors.navy,
        onRefresh: () =>
            TourDataService.instance.refresh(TourCollection.restaurants),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: RemoteDataBuilder<List<Map<String, dynamic>>>(
          queryKey: languageCode,
          load: () => TourDataService.instance.list(
            TourCollection.restaurants,
            languageCode,
          ),
          refreshSignal: TourDataService.instance.refreshSignal(
            TourCollection.restaurants,
          ),
          onRetry: () =>
              TourDataService.instance.refresh(TourCollection.restaurants),
          onData: (data) => buildWithMarkers(
            context,
            data,
            (restaurantData) =>
                RestaurantDetailsPage(restaurantId: restaurantData['id']),
          ),
        ),
      ),
    );
  }
}
