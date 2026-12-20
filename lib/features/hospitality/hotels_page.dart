import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/place_repository.dart';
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
        onRefresh: () => PlaceRepository.instance.refresh(Back4AppClass.hotels),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: RemoteDataBuilder<List<Map<String, dynamic>>>(
          queryKey: languageCode,
          load: () =>
              PlaceRepository.instance.list(Back4AppClass.hotels, languageCode),
          refreshSignal: PlaceRepository.instance.refreshSignal(
            Back4AppClass.hotels,
          ),
          onRetry: () => PlaceRepository.instance.refresh(Back4AppClass.hotels),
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
