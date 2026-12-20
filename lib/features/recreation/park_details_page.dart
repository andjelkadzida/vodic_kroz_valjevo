import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/core/theme/app_colors.dart';

import '../../data/tour_data_service.dart';
import '../../core/widgets/remote_data_builder.dart';
import '../../localization/supported_languages.dart';
import '../map/directions_launcher.dart';
import '../../core/navigation/bottom_navigation.dart';
import '../../core/navigation/custom_app_bar.dart';
import '../../core/widgets/guide_details_content.dart';

class ParkDetailsPage extends StatelessWidget {
  const ParkDetailsPage({super.key, required this.parkId});

  final String parkId;

  @override
  Widget build(BuildContext context) {
    final languageCode = localization(context).localeName;
    return RemoteDataBuilder<Map<String, dynamic>>(
      queryKey: '$parkId:$languageCode',
      load: () => TourDataService.instance.get(
        TourCollection.parks,
        parkId,
        languageCode,
      ),
      standalone: true,
      refreshSignal: TourDataService.instance.refreshSignal(
        TourCollection.parks,
      ),
      onRetry: () => TourDataService.instance.refresh(TourCollection.parks),
      onData: (data) {
        final title = data['title'] as String;
        const color = AppColors.recreation;
        return Scaffold(
          appBar: customAppBar(
            context,
            title.split(' (').first,
            color,
            onRefresh: () =>
                TourDataService.instance.refresh(TourCollection.parks),
          ),
          bottomNavigationBar: const CustomBottomNavigationBar(
            unselectedColor: color,
          ),
          body: GuideDetailsContent(
            contentId: 'park-description:$parkId',
            images: [
              data['park_image_path'] as String,
              data['park_image_path2'] as String,
              data['park_image_path3'] as String,
            ],
            imageLabel: localization(context).image(title),
            description: data['description'] as String,
            readTooltip: localization(context).tapToHearParkDetails,
            accentColor: color,
            navigationHint: localization(context).tapToNavigateToPark,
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
