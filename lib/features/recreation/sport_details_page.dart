import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/tour_data_service.dart';
import '../../core/widgets/remote_data_builder.dart';
import '../../localization/supported_languages.dart';
import '../map/directions_launcher.dart';
import '../../core/navigation/bottom_navigation.dart';
import '../../core/navigation/custom_app_bar.dart';
import '../../core/widgets/guide_details_content.dart';

class SportDetailsPage extends StatelessWidget {
  const SportDetailsPage({super.key, required this.sportId});

  final String sportId;

  @override
  Widget build(BuildContext context) {
    final languageCode = localization(context).localeName;
    return RemoteDataBuilder<Map<String, dynamic>>(
      queryKey: '$sportId:$languageCode',
      load: () => TourDataService.instance.get(
        TourCollection.sports,
        sportId,
        languageCode,
      ),
      standalone: true,
      refreshSignal: TourDataService.instance.refreshSignal(
        TourCollection.sports,
      ),
      onRetry: () => TourDataService.instance.refresh(TourCollection.sports),
      onData: (data) {
        final title = data['title'] as String;
        const color = AppColors.recreation;
        return Scaffold(
          appBar: customAppBar(
            context,
            title,
            color,
            onRefresh: () =>
                TourDataService.instance.refresh(TourCollection.sports),
          ),
          bottomNavigationBar: const CustomBottomNavigationBar(
            unselectedColor: color,
          ),
          body: GuideDetailsContent(
            contentId: 'sport-description:$sportId',
            images: [
              data['sport_image_path'] as String,
              data['sport_image_path2'] as String,
              data['sport_image_path3'] as String,
            ],
            imageLabel: localization(context).image(title),
            description: data['description'] as String,
            readTooltip: localization(context).tapToHearSportDetails,
            accentColor: color,
            navigationHint: localization(context).tapToNavigateToSportField,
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
