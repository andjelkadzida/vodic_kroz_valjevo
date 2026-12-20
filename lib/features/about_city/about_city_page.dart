import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/core/theme/app_colors.dart';

import '../../data/tour_data_service.dart';
import '../../core/widgets/tour_image.dart';
import '../../core/widgets/remote_data_builder.dart';
import '../../localization/supported_languages.dart';
import '../../core/navigation/bottom_navigation.dart';
import '../../core/navigation/custom_app_bar.dart';
import '../../text_to_speech/speech_controls.dart';

class AboutCityPage extends StatelessWidget {
  const AboutCityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = localization(context).localeName;
    const color = AppColors.aboutCity;
    return Scaffold(
      appBar: customAppBar(
        context,
        localization(context).aboutCity,
        color,
        onRefresh: () =>
            TourDataService.instance.refresh(TourCollection.aboutCity),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(
        unselectedColor: color,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: RemoteDataBuilder<List<Map<String, dynamic>>>(
          queryKey: languageCode,
          load: () => TourDataService.instance.list(
            TourCollection.aboutCity,
            languageCode,
          ),
          refreshSignal: TourDataService.instance.refreshSignal(
            TourCollection.aboutCity,
          ),
          onRetry: () =>
              TourDataService.instance.refresh(TourCollection.aboutCity),
          onData: (data) => _AboutCityContent(data: data),
        ),
      ),
    );
  }
}

class _AboutCityContent extends StatelessWidget {
  const _AboutCityContent({required this.data});

  final List<Map<String, dynamic>> data;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      label: localization(context).valjevoCityImage,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 400),
                        child: LayoutBuilder(
                          builder: (context, constraints) => TourImage(
                            image:
                                data.first['about_city_image_path'] as String,
                            cacheWidth: max(
                              1,
                              (constraints.maxWidth *
                                      MediaQuery.devicePixelRatioOf(context))
                                  .ceil(),
                            ),
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _CityFacts(),
                    const SizedBox(height: 16),
                    ExpansionTile(
                      title: Text(localization(context).historyOfTheCity),
                      children: [
                        _NarratedText(
                          contentId: 'city-history',
                          text: data.first['history'] as String,
                          tooltip: localization(context).tapToHearHistory,
                        ),
                      ],
                    ),
                    ExpansionTile(
                      title: Text(localization(context).legendOfTheCity),
                      children: [
                        for (final legend in data)
                          Card(
                            child: ExpansionTile(
                              title: Text(legend['title'] as String),
                              children: [
                                _NarratedText(
                                  contentId: 'city-legend:${legend['id']}',
                                  text: legend['description'] as String,
                                  tooltip: localization(context)
                                      .tapToHearLegend,
                                ),
                              ],
                            ),
                          ),
                      ],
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

class _CityFacts extends StatelessWidget {
  const _CityFacts();

  @override
  Widget build(BuildContext context) {
    final messages = localization(context);
    const surface = 2256;
    const elevation = 185;
    const populationDensity = 90.79;
    const population = 82541;
    const populationYear = 2022;
    final facts = <_CityFact>[
      _CityFact(
        'surface',
        messages.surface,
        messages.citySurfaceValue(surface),
        spokenValue: messages.citySurfaceSpoken(surface),
      ),
      _CityFact(
        'elevation',
        messages.elevation,
        messages.cityElevationValue(elevation),
        spokenValue: messages.cityElevationSpoken(elevation),
      ),
      _CityFact(
        'population-density',
        messages.populationDensity,
        messages.cityDensityValue(populationDensity, populationYear),
        spokenValue: messages.cityDensitySpoken(
          populationDensity,
          populationYear,
        ),
      ),
      _CityFact(
        'population',
        messages.population,
        messages.cityPopulationValue(population, populationYear),
        spokenValue: messages.cityPopulationSpoken(population, populationYear),
      ),
      _CityFact('district', messages.district, messages.kolubaraDistrict),
      _CityFact('city-day', messages.cityDay, messages.cityDayDate),
      _CityFact('saint', messages.saint, messages.saintName),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 560 ||
            MediaQuery.textScalerOf(context).scale(16) >= 24;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        return Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: colors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: AppColors.cityFactsHeader,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Semantics(
                  container: true,
                  header: true,
                  label: messages.cityFactsTitle,
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_city_outlined,
                          color: AppColors.cityFactsHeaderText,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            messages.cityFactsTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.cityFactsHeaderText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              for (var index = 0; index < facts.length; index++) ...[
                _buildFact(context, facts[index], compact),
                if (index < facts.length - 1)
                  const Divider(height: 1, indent: 12, endIndent: 12),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildFact(BuildContext context, _CityFact fact, bool compact) {
    final textStyle = Theme.of(context).textTheme.bodyLarge;
    final label = Text(
      fact.label,
      style: textStyle?.copyWith(fontWeight: FontWeight.w500),
    );
    final value = Text(fact.value, style: textStyle);
    final description = '${fact.label}: ${fact.spokenValue}';
    final information = Semantics(
      container: true,
      label: description,
      child: ExcludeSemantics(
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [label, value],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: label),
                  const SizedBox(width: 16),
                  Expanded(child: value),
                ],
              ),
      ),
    );
    final controls = SpeechControls(
      contentId: 'city-fact:${fact.id}',
      text: description,
      readLabel: localization(context).readCityFact(fact.label),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: information),
          const SizedBox(width: 8),
          controls,
        ],
      ),
    );
  }
}

class _CityFact {
  const _CityFact(this.id, this.label, this.value, {String? spokenValue})
    : spokenValue = spokenValue ?? value;

  final String id;
  final String label;
  final String value;
  final String spokenValue;
}

class _NarratedText extends StatelessWidget {
  const _NarratedText({
    required this.contentId,
    required this.text,
    required this.tooltip,
  });

  final String contentId;
  final String text;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
          Align(
            alignment: Alignment.centerRight,
            child: SpeechControls(
              contentId: contentId,
              text: text,
              readLabel: tooltip,
            ),
          ),
        ],
      ),
    );
  }
}
