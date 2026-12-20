import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/guide_details_content.dart';
import '../../core/widgets/place_details_page.dart';
import '../../data/place_repository.dart';
import '../../localization/supported_languages.dart';
import '../map/directions_launcher.dart';

class SportDetailsPage extends StatelessWidget {
  const SportDetailsPage({super.key, required this.sportId});

  final String sportId;

  @override
  Widget build(BuildContext context) {
    return PlaceDetailsPage(
      collection: Back4AppClass.sports,
      id: sportId,
      color: AppColors.recreation,
      buildBody: (context, data) {
        final title = data['title'] as String;
        return GuideDetailsContent(
          contentId: 'sport-description:$sportId',
          images: [
            data['sport_image_path'] as String,
            data['sport_image_path2'] as String,
            data['sport_image_path3'] as String,
          ],
          imageLabel: context.l10n.image(title),
          description: data['description'] as String,
          readTooltip: context.l10n.tapToHearSportDetails,
          accentColor: AppColors.recreation,
          navigationHint: context.l10n.tapToNavigateToSportField,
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
