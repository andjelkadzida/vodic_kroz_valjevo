// The OpenStreetMap attribution shown on the map, which opens the licence page.

import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/core/layout/dimensions.dart';

import '../../core/theme/app_theme.dart';
import '../../core/links/external_link.dart';
import '../../localization/supported_languages.dart';

/// Attribution required by the OpenStreetMap tile licence.
const mapAttribution = '© OpenStreetMap';

class MapCredits extends StatelessWidget {
  const MapCredits({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: max(0, min(400, width))),
      child: Material(
        color: surfaceColor(context),
        child: InkWell(
          onTap: () => openExternalLink(
            context,
            'https://www.openstreetmap.org/copyright',
          ),
          child: Semantics(
            link: true,
            label: '${context.l10n.mapCredits}: $mapAttribution',
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.minTapTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    mapAttribution,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: linkColor(context),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
