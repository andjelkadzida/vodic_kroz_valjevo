import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/localization/l10n_extension.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/place_details_page.dart';
import '../../data/data_service.dart';
import '../map/directions_launcher.dart';
import 'hospitality_details_content.dart';

class HotelDetailsPage extends StatelessWidget {
  const HotelDetailsPage({super.key, required this.hotelId});

  final String hotelId;

  @override
  Widget build(BuildContext context) {
    return PlaceDetailsPage(
      collection: TourCollection.hotels,
      id: hotelId,
      color: AppColors.navy,
      buildBody: (context, data) {
        final website = data['website'] as String;
        return HospitalityDetailsContent(
          title: data['title'] as String,
          images: [
            data['hotel_image_path'] as String,
            data['hotel_image_path2'] as String,
          ],
          imageLabel: context.l10n.hotelImage,
          photoSourceUrl: website,
          website: website,
          stars: data['noStars'] as int,
          navigationHint: context.l10n.tapToNavigateToHotel,
          onNavigate: () => DirectionsLauncher().navigateToDestination(
            context,
            data['latitude'],
            data['longitude'],
          ),
        );
      },
    );
  }
}
