import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/place_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/photo_background.dart';
import '../../core/widgets/photo_widget.dart';
import '../../core/widgets/remote_data_builder.dart';
import '../../core/layout/responsive_layout.dart';
import '../../localization/supported_languages.dart';
import '../../core/navigation/bottom_navigation.dart';
import '../../core/navigation/custom_app_bar.dart';
import '../../core/navigation/navigation_helper.dart';
import 'park_details_page.dart';
import 'sport_details_page.dart';

class RecreationPage extends StatelessWidget {
  const RecreationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = context.l10n.localeName;
    return Scaffold(
      appBar: customAppBar(
        context,
        context.l10n.sportRecreation,
        AppColors.recreation,
        onRefresh: () {
          PlaceRepository.instance.refresh(Back4AppClass.parks);
          PlaceRepository.instance.refresh(Back4AppClass.sports);
        },
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(
        unselectedColor: AppColors.recreation,
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: photoBackgroundProvider(context, menuBackgroundPhoto),
            fit: BoxFit.cover,
            colorFilter: const ColorFilter.mode(
              photoTextScrim,
              BlendMode.srcOver,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _RecreationSection(
                    title: context.l10n.parks,
                    collection: Back4AppClass.parks,
                    languageCode: languageCode,
                  ),
                  const SizedBox(height: 20),
                  _RecreationSection(
                    title: context.l10n.sportFields,
                    collection: Back4AppClass.sports,
                    languageCode: languageCode,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecreationSection extends StatelessWidget {
  const _RecreationSection({
    required this.title,
    required this.collection,
    required this.languageCode,
  });

  final String title;
  final Back4AppClass collection;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        RemoteDataBuilder<List<Map<String, dynamic>>>(
          queryKey: languageCode,
          load: () => PlaceRepository.instance.list(collection, languageCode),
          refreshSignal: PlaceRepository.instance.refreshSignal(collection),
          onRetry: () => PlaceRepository.instance.refresh(collection),
          onData: (data) => _RecreationCarousel(
            data: data,
            isPark: collection == Back4AppClass.parks,
          ),
        ),
      ],
    );
  }
}

class _RecreationCarousel extends StatelessWidget {
  const _RecreationCarousel({required this.data, required this.isPark});

  final List<Map<String, dynamic>> data;
  final bool isPark;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fraction = constraints.maxWidth < 600 ? 1.0 : 0.5;
        final pageWidth = constraints.maxWidth * fraction;
        final titleStyle =
            Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w300) ??
            const TextStyle(fontSize: 16, fontWeight: FontWeight.w300);
        final titleHeight = data
            .map(
              (item) => measureTextHeight(
                context,
                item['title'] as String,
                titleStyle,
                max(1, pageWidth - 40),
              ),
            )
            .fold<double>(0, max);
        final imageHeight = (pageWidth * 0.55).clamp(150.0, 260.0);
        const paddingHeight = 16.0;
        return _PagedRecreationCards(
          key: ValueKey(fraction),
          data: data,
          isPark: isPark,
          fraction: fraction,
          cardHeight: imageHeight + titleHeight + paddingHeight,
          cacheWidth: max(
            1,
            (pageWidth * MediaQuery.devicePixelRatioOf(context)).ceil(),
          ),
        );
      },
    );
  }
}

class _PagedRecreationCards extends StatefulWidget {
  const _PagedRecreationCards({
    super.key,
    required this.data,
    required this.isPark,
    required this.fraction,
    required this.cardHeight,
    required this.cacheWidth,
  });

  final List<Map<String, dynamic>> data;
  final bool isPark;
  final double fraction;
  final double cardHeight;
  final int cacheWidth;

  @override
  State<_PagedRecreationCards> createState() => _PagedRecreationCardsState();
}

class _PagedRecreationCardsState extends State<_PagedRecreationCards> {
  late final PageController _controller;
  // Only the position controls listen, so a swipe does not rebuild the photos.
  final ValueNotifier<int> _currentPage = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: widget.fraction);
  }

  @override
  void dispose() {
    _controller.dispose();
    _currentPage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visiblePages = (1 / widget.fraction).floor();
    final lastPage = max(0, widget.data.length - visiblePages);

    void moveTo(int page) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.jumpToPage(page);
      } else {
        _controller.animateToPage(
          page,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
        );
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.cardHeight,
          child: PageView.builder(
            controller: _controller,
            padEnds: false,
            itemCount: widget.data.length,
            onPageChanged: (page) => _currentPage.value = page,
            itemBuilder: (context, index) {
              final item = widget.data[index];
              final title = item['title'] as String;
              final image =
                  item[widget.isPark ? 'park_image_path' : 'sport_image_path']
                      as String;
              return Semantics(
                button: true,
                label: title,
                onTapHint: widget.isPark
                    ? context.l10n.tapToViewPark
                    : context.l10n.tapToViewSport,
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: InkWell(
                    onTap: () => showDetailsPage(
                      context,
                      widget.isPark
                          ? ParkDetailsPage(parkId: item['id'] as String)
                          : SportDetailsPage(sportId: item['id'] as String),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: PhotoWidget(
                            image: image,
                            cacheWidth: widget.cacheWidth,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            semanticLabel: context.l10n.image(title),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w300,
                                  color: onSurfaceColor(context),
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(
          height: max(12.0, MediaQuery.sizeOf(context).height * 0.04),
          child: const SizedBox.shrink(),
        ),
        ValueListenableBuilder<int>(
          valueListenable: _currentPage,
          builder: (context, currentPage, _) => Center(
            child: Material(
              color: surfaceColor(context),
              borderRadius: BorderRadius.circular(24),
              child: Semantics(
                container: true,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton(
                      tooltip: context.l10n.previousItem,
                      onPressed: currentPage > 0
                          ? () => moveTo(currentPage - 1)
                          : null,
                      icon: Icon(
                        Icons.chevron_left,
                        semanticLabel: context.l10n.previousItem,
                      ),
                    ),
                    Semantics(
                      liveRegion: true,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          context.l10n.positionInList(
                            currentPage + 1,
                            widget.data.length,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.nextItem,
                      onPressed: currentPage < lastPage
                          ? () => moveTo(currentPage + 1)
                          : null,
                      icon: Icon(
                        Icons.chevron_right,
                        semanticLabel: context.l10n.nextItem,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
