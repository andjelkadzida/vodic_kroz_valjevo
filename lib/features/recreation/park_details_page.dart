import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/guide_details_content.dart';
import '../../core/widgets/place_details_page.dart';
import '../../data/place_repository.dart';
import '../../localization/supported_languages.dart';
import '../map/directions_launcher.dart';

class ParkDetailsPage extends StatelessWidget {
  const ParkDetailsPage({super.key, required this.parkId});

  final String parkId;

  @override
  Widget build(BuildContext context) {
    return PlaceDetailsPage(
      collection: Back4AppClass.parks,
      id: parkId,
      color: AppColors.recreation,
      // Park names end with a part in brackets, which the app bar leaves out.
      appBarTitle: (title) => title.split(' (').first,
      buildBody: (context, data) {
        final title = data['title'] as String;
        return GuideDetailsContent(
          contentId: 'park-description:$parkId',
          images: [
            data['park_image_path'] as String,
            data['park_image_path2'] as String,
            data['park_image_path3'] as String,
          ],
          imageLabel: context.l10n.image(title),
          description: data['description'] as String,
          readTooltip: context.l10n.tapToHearParkDetails,
          accentColor: AppColors.recreation,
          navigationHint: context.l10n.tapToNavigateToPark,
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
