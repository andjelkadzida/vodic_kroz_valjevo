import 'package:material_ui/material_ui.dart';

import '../../data/data_service.dart';
import '../../localization/supported_languages.dart';
import '../navigation/bottom_navigation.dart';
import '../navigation/custom_app_bar.dart';
import 'remote_data_builder.dart';

/// The shell every place details page shares (hotel, restaurant, park,
/// sports field, sight): it loads the place from Back4App,
/// shows loading, offline and error states, and wraps the content in the app
/// bar (with refresh) and the bottom bar in the section's colour.
///
/// Each details page only decides what goes in the body, so loading, refresh
/// and error handling are written once and behave the same everywhere.
class PlaceDetailsPage extends StatelessWidget {
  const PlaceDetailsPage({
    super.key,
    required this.collection,
    required this.id,
    required this.color,
    required this.buildBody,
    this.appBarTitle = _fullTitle,
  });

  /// Which Back4App collection the record comes from.
  final TourCollection collection;

  /// The record's objectId.
  final String id;

  /// The section's colour, used by the app bar and the bottom bar.
  final Color color;

  /// Builds the page content from the loaded record.
  final Widget Function(BuildContext context, Map<String, dynamic> data)
  buildBody;

  /// Turns the record's title into the app bar title, for pages that show a
  /// shorter version there. Shows the full title by default.
  final String Function(String title) appBarTitle;

  static String _fullTitle(String title) => title;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.l10n.localeName;
    final service = TourDataService.instance;
    return RemoteDataBuilder<Map<String, dynamic>>(
      queryKey: '$id:$languageCode',
      load: () => service.get(collection, id, languageCode),
      standalone: true,
      refreshSignal: service.refreshSignal(collection),
      onRetry: () => service.refresh(collection),
      onData: (data) => Scaffold(
        appBar: customAppBar(
          context,
          appBarTitle(data['title'] as String),
          color,
          onRefresh: () => service.refresh(collection),
        ),
        bottomNavigationBar: CustomBottomNavigationBar(unselectedColor: color),
        body: buildBody(context, data),
      ),
    );
  }
}
