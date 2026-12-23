import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../data/place_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/photo_background.dart';
import '../../core/widgets/photo_widget.dart';
import '../../core/widgets/remote_data_builder.dart';
import '../../core/layout/responsive_layout.dart';
import '../../core/layout/dimensions.dart';
import '../../core/layout/photo_row_layout.dart';
import '../../core/navigation/bottom_navigation.dart';
import '../../core/navigation/custom_app_bar.dart';
import '../../core/navigation/navigation_helper.dart';
import '../../text_to_speech/speech_controls.dart';
import 'sight_details_page.dart';
import '../../core/navigation/app_routes.dart';
import '../../localization/l10n_extension.dart';

class SightsPage extends StatelessWidget {
  const SightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = context.l10n.localeName;
    return Scaffold(
      appBar: customAppBar(
        context,
        context.l10n.sights,
        AppColors.sights,
        onRefresh: () => PlaceRepository.instance.refresh(Back4AppClass.sights),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(
        unselectedColor: AppColors.sights,
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: photoBackgroundProvider(context, menuBackgroundPhoto),
            fit: BoxFit.cover,
            colorFilter: photoBackgroundFilter(context),
          ),
        ),
        child: SafeArea(
          top: false,
          bottom: false,
          child: RemoteDataBuilder<List<Map<String, dynamic>>>(
            queryKey: languageCode,
            load: () => PlaceRepository.instance.list(
              Back4AppClass.sights,
              languageCode,
            ),
            refreshSignal: PlaceRepository.instance.refreshSignal(
              Back4AppClass.sights,
            ),
            onRetry: () =>
                PlaceRepository.instance.refresh(Back4AppClass.sights),
            onData: (data) => buildSightsList(data, context),
          ),
        ),
      ),
    );
  }

  Widget buildSightsList(
    List<Map<String, dynamic>> sightsData,
    BuildContext context,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const padding = 16.0;
        final width = min(1100.0, constraints.maxWidth);
        final rowWidth = max(1.0, width - padding * 2);
        final largeText = MediaQuery.textScalerOf(context).scale(16) >= 24;
        final columns = width >= 1000 && !largeText ? 3 : 2;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: ListView.custom(
              padding: const EdgeInsets.all(padding),
              // Screen readers count the sights, not the rows. ListView.builder
              // does not accept more sights than rows.
              semanticChildCount: sightsData.length,
              childrenDelegate: SliverChildBuilderDelegate(
                (context, row) => Padding(
                  padding: EdgeInsets.only(
                    top: row == 0 ? 0 : _SightsRow.spacing,
                  ),
                  child: _SightsRow(
                    firstIndex: row * columns,
                    sights: sightsData
                        .skip(row * columns)
                        .take(columns)
                        .toList(),
                    width: rowWidth,
                    // Wide enough for the widest card in a row. It does not
                    // follow the size of the card, which would download the
                    // photo again.
                    cacheWidth:
                        (rowWidth *
                                (columns == 2 ? 0.7 : 0.5) *
                                MediaQuery.devicePixelRatioOf(context))
                            .ceil(),
                  ),
                ),
                childCount: (sightsData.length / columns).ceil(),
                addSemanticIndexes: false,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Sights next to each other, with whole landscape photos of the same height.
class _SightsRow extends StatefulWidget {
  const _SightsRow({
    required this.firstIndex,
    required this.sights,
    required this.width,
    required this.cacheWidth,
  });

  static const spacing = 12.0;

  final int firstIndex;
  final List<Map<String, dynamic>> sights;
  final double width;
  final int cacheWidth;

  @override
  State<_SightsRow> createState() => _SightsRowState();
}

class _SightsRowState extends State<_SightsRow> {
  /// Shapes of the photos seen so far, so that rows do not move again when the
  /// user scrolls back or returns to the page.
  static final Map<String, double> _aspectRatios = {};

  /// Keeps room for a photo until its shape is known.
  static const _loadingAspectRatio = 16 / 9;

  List<double> _shownRatios = const [];

  void _onAspectRatio(int index, String image, double aspectRatio) {
    final ratio = shownAspectRatio(aspectRatio);
    _aspectRatios[image] = ratio;
    if (index < _shownRatios.length && _shownRatios[index] != ratio) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = [
      for (final sight in widget.sights) sight['sight_image_path'] as String,
    ];
    final titleStyle = SightListItem.titleStyle(context);
    _shownRatios = [
      for (final image in images) _aspectRatios[image] ?? _loadingAspectRatio,
    ];
    final layout = PhotoRowLayout(
      width: widget.width,
      spacing: _SightsRow.spacing,
      aspectRatios: _shownRatios,
      minWidths: [
        for (final sight in widget.sights)
          max(
            // Pause and Stop next to each other.
            AppDimensions.minTapTarget * 2 + SightListItem.titlePadding,
            measureLongestWordWidth(
                  context,
                  sight['title'] as String,
                  titleStyle,
                ).ceilToDouble() +
                SightListItem.titlePadding * 2,
          ),
      ],
    );
    final cards = [
      for (var index = 0; index < images.length; index++)
        SizedBox(
          width: layout.widths[index],
          child: IndexedSemantics(
            index: widget.firstIndex + index,
            child: SightListItem(
              sightData: widget.sights[index],
              cacheWidth: widget.cacheWidth,
              photoHeight: layout.photoHeights[index],
              onAspectRatio: (aspectRatio) =>
                  _onAspectRatio(index, images[index], aspectRatio),
            ),
          ),
        ),
    ];
    if (!layout.sideBySide) {
      return Column(spacing: _SightsRow.spacing, children: cards);
    }
    return IntrinsicHeight(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _SightsRow.spacing,
        children: cards,
      ),
    );
  }
}

class SightListItem extends StatelessWidget {
  const SightListItem({
    super.key,
    required this.sightData,
    required this.cacheWidth,
    required this.photoHeight,
    required this.onAspectRatio,
  });

  static const titlePadding = 8.0;

  static TextStyle titleStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium!
          .copyWith(fontWeight: FontWeight.w500);

  final Map<String, dynamic> sightData;
  final int cacheWidth;
  final double photoHeight;
  final ValueChanged<double> onAspectRatio;

  @override
  Widget build(BuildContext context) {
    final messages = context.l10n;
    final title = sightData['title'] as String;
    final accent = adaptiveAccentColor(context, AppColors.sights);

    return Semantics(
      // Screen readers finish one card before moving to the next.
      container: true,
      explicitChildNodes: true,
      child: Card(
        semanticContainer: false,
        margin: EdgeInsets.zero,
        elevation: 3,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          // Keeps the buttons of a row of cards level with each other.
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The photo and the name are one button. Directions are on the page
            // that it opens, where they have room for a clear label.
            InkWell(
              onTap: () => navigateTo(
                context,
                SightDetailsPage(sightId: sightData['id'] as String),
                route: AppRoutes.sightDetails,
              ),
              child: Semantics(
                button: true,
                label: title,
                hint: messages.tapToSeeSightDetails(title),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: photoHeight,
                      child: PhotoWidget(
                        image: sightData['sight_image_path'] as String,
                        cacheWidth: cacheWidth,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        iconOnlyFailure: true,
                        onAspectRatio: onAspectRatio,
                      ),
                    ),
                    ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          titlePadding,
                          12,
                          titlePadding,
                          8,
                        ),
                        child: Text(title, style: titleStyle(context)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Play has its own line, with room for Pause and Stop in the
            // narrowest card, so nothing moves when reading starts.
            Padding(
              padding: const EdgeInsets.only(
                left: titlePadding,
                bottom: titlePadding,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButtonTheme(
                  data: IconButtonThemeData(
                    style: IconButton.styleFrom(foregroundColor: accent),
                  ),
                  child: Material(
                    color: accent.withValues(alpha: 0.12),
                    shape: const StadiumBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: SpeechControls(
                      contentId: 'sight-title:${sightData['id']}',
                      text: title,
                      readLabel: '${messages.tapToHearSightName}: $title',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
