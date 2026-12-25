import 'package:material_ui/material_ui.dart';

import '../layout/dimensions.dart';
import '../theme/app_theme.dart';
import '../../localization/supported_languages.dart';
import '../../text_to_speech/speech_controls.dart';
import 'photo_gallery_widget.dart';

class GuideDetailsContent extends StatelessWidget {
  const GuideDetailsContent({
    super.key,
    required this.images,
    required this.imageLabel,
    required this.contentId,
    required this.description,
    required this.readTooltip,
    required this.accentColor,
    this.onNavigate,
    this.navigationHint,
  });

  final List<String> images;
  final String imageLabel;
  final String contentId;
  final String description;
  final String readTooltip;
  final Color accentColor;
  final VoidCallback? onNavigate;
  final String? navigationHint;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final padding = (constraints.maxWidth * 0.03).clamp(12.0, 24.0);
          final galleryHeight = (constraints.maxHeight * 0.45).clamp(
            160.0,
            400.0,
          );
          return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PhotoGalleryWidget(
                      images: images,
                      semanticLabel: imageLabel,
                      height: galleryHeight,
                    ),
                    if (onNavigate != null) ...[
                      const SizedBox(height: 16),
                      MergeSemantics(
                        child: Semantics(
                          onTapHint: navigationHint,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize: AppDimensions.minTapTargetSize,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              backgroundColor: adaptiveAccentColor(
                                context,
                                accentColor,
                              ),
                              foregroundColor: onAccentColor(context),
                              textStyle: Theme.of(context)
                                  .textTheme
                                  .titleMedium,
                            ),
                            onPressed: onNavigate,
                            icon: const Icon(Icons.directions_outlined),
                            label: Text(
                              context.l10n.startNavigation,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    ExpansionTile(
                      expandedAlignment: Alignment.bottomCenter,
                      enableFeedback: true,
                      initiallyExpanded: true,
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.l10n.details,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: onSurfaceColor(context),
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          SpeechControls(
                            contentId: contentId,
                            text: description,
                            readLabel: readTooltip,
                          ),
                        ],
                      ),
                      children: [
                        Divider(
                          color: adaptiveAccentColor(context, accentColor),
                          thickness: 3,
                        ),
                        Text(
                          description,
                          textAlign: TextAlign.left,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: onSurfaceColor(context)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
