import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/guide_details_content.dart';
import '../../core/widgets/place_details_page.dart';
import '../../data/place_repository.dart';
import '../../localization/supported_languages.dart';
import '../map/directions_launcher.dart';

class SightDetailsPage extends StatelessWidget {
  const SightDetailsPage({super.key, required this.sightId});

  final String sightId;

  @override
  Widget build(BuildContext context) {
    return PlaceDetailsPage(
      collection: Back4AppClass.sights,
      id: sightId,
      color: AppColors.sights,
      // The app bar shows the name up to the first dash, quote or bracket.
      appBarTitle: (title) => title.split(RegExp(r'-|"|\(')).first,
      buildBody: (context, data) {
        final title = data['title'] as String;
        return GuideDetailsContent(
          contentId: 'sight-description:$sightId',
          images: [
            data['sight_image_path'] as String,
            data['sight_image_path2'] as String,
            data['sight_image_path3'] as String,
          ],
          imageLabel: context.l10n.imageOfSight(title),
          description: data['description'] as String,
          readTooltip: context.l10n.tapToHearSightDetails,
          accentColor: AppColors.sights,
          navigationHint: context.l10n.tapToNavigateToSight,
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
