import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/tour_data_service.dart';
import '../../core/widgets/remote_data_builder.dart';
import '../../localization/supported_languages.dart';
import '../../core/navigation/bottom_navigation.dart';
import '../../core/navigation/custom_app_bar.dart';
import '../../core/widgets/guide_details_content.dart';

class SightDetailsPage extends StatelessWidget {
  const SightDetailsPage({super.key, required this.sightId});

  final String sightId;

  @override
  Widget build(BuildContext context) {
    final languageCode = localization(context).localeName;
    return RemoteDataBuilder<Map<String, dynamic>>(
      queryKey: '$sightId:$languageCode',
      load: () => TourDataService.instance.get(
        TourCollection.sights,
        sightId,
        languageCode,
      ),
      standalone: true,
      refreshSignal: TourDataService.instance.refreshSignal(
        TourCollection.sights,
      ),
      onRetry: () => TourDataService.instance.refresh(TourCollection.sights),
      onData: (data) {
        final title = data['title'] as String;
        const color = AppColors.sights;
        return Scaffold(
          appBar: customAppBar(
            context,
            title.split(RegExp(r'-|"|\(')).first,
            color,
            onRefresh: () =>
                TourDataService.instance.refresh(TourCollection.sights),
          ),
          bottomNavigationBar: const CustomBottomNavigationBar(
            unselectedColor: color,
          ),
          body: GuideDetailsContent(
            contentId: 'sight-description:$sightId',
            images: [
              data['sight_image_path'] as String,
              data['sight_image_path2'] as String,
              data['sight_image_path3'] as String,
            ],
            imageLabel: localization(context).imageOfSight(title),
            description: data['description'] as String,
            readTooltip: localization(context).tapToHearSightDetails,
            accentColor: color,
          ),
        );
      },
    );
  }
}
