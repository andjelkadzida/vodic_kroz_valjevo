import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/tour_data_service.dart';
import '../../core/widgets/remote_data_builder.dart';
import '../../localization/supported_languages.dart';
import '../map/places_view.dart';
import '../../core/navigation/custom_app_bar.dart';
import 'hotel_details_page.dart';

class HotelsPage extends StatelessWidget {
  const HotelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = context.l10n.localeName;
    return Scaffold(
      appBar: customAppBar(
        context,
        context.l10n.hotels,
        AppColors.navy,
        onRefresh: () =>
            TourDataService.instance.refresh(TourCollection.hotels),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: RemoteDataBuilder<List<Map<String, dynamic>>>(
          queryKey: languageCode,
          load: () => TourDataService.instance.list(
            TourCollection.hotels,
            languageCode,
          ),
          refreshSignal: TourDataService.instance.refreshSignal(
            TourCollection.hotels,
          ),
          onRetry: () =>
              TourDataService.instance.refresh(TourCollection.hotels),
          onData: (data) => buildWithMarkers(
            context,
            data,
            (hotelData) => HotelDetailsPage(hotelId: hotelData['id']),
          ),
        ),
      ),
    );
  }
}
