import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/tour_data_service.dart';
import '../../core/widgets/remote_data_builder.dart';
import '../../localization/supported_languages.dart';
import '../map/directions_launcher.dart';
import '../../core/navigation/bottom_navigation.dart';
import '../../core/navigation/custom_app_bar.dart';
import 'hospitality_details_content.dart';

class HotelDetailsPage extends StatelessWidget {
  const HotelDetailsPage({super.key, required this.hotelId});

  final String hotelId;

  @override
  Widget build(BuildContext context) {
    final languageCode = localization(context).localeName;
    return RemoteDataBuilder<Map<String, dynamic>>(
      queryKey: '$hotelId:$languageCode',
      load: () => TourDataService.instance.get(
        TourCollection.hotels,
        hotelId,
        languageCode,
      ),
      standalone: true,
      refreshSignal: TourDataService.instance.refreshSignal(
        TourCollection.hotels,
      ),
      onRetry: () => TourDataService.instance.refresh(TourCollection.hotels),
      onData: (data) {
        const color = AppColors.navy;
        final website = data['website'] as String;
        return Scaffold(
          appBar: customAppBar(
            context,
            data['title'] as String,
            color,
            onRefresh: () =>
                TourDataService.instance.refresh(TourCollection.hotels),
          ),
          bottomNavigationBar: const CustomBottomNavigationBar(
            unselectedColor: color,
          ),
          body: HospitalityDetailsContent(
            title: data['title'] as String,
            images: [
              data['hotel_image_path'] as String,
              data['hotel_image_path2'] as String,
            ],
            imageLabel: localization(context).hotelImage,
            photoSourceUrl: website,
            website: website,
            stars: data['noStars'] as int,
            navigationHint: localization(context).tapToNavigateToHotel,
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
