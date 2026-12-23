import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/layout/dimensions.dart';
import '../../core/widgets/photo_background.dart';
import '../../localization/language.dart';
import '../../localization/supported_languages.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              // The asset is 3000 x 4000; cover may crop either dimension.
              final width = math.max(
                constraints.maxWidth,
                constraints.maxHeight * 3 / 4,
              );
              return Image.asset(
                'images/backgroundAndCoverImages/homeImage.jpg',
                fit: BoxFit.cover,
                cacheWidth: math.max(
                  1,
                  (width * MediaQuery.devicePixelRatioOf(context)).ceil(),
                ),
                semanticLabel: context.l10n.valjevoCityImage,
              );
            },
          ),
          const ExcludeSemantics(child: ColoredBox(color: photoTextScrim)),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = (constraints.maxWidth * 0.05).clamp(
                  16.0,
                  40.0,
                );
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontal,
                    vertical: 16,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 720,
                        minHeight: (constraints.maxHeight - 32).clamp(
                          0,
                          double.infinity,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.song,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            context.l10n.songAuthor,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          Semantics(
                            button: true,
                            label: context.l10n.getStarted,
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                // The menu opens next and shows this photo.
                                unawaited(
                                  precacheImage(
                                    photoBackgroundProvider(
                                      context,
                                      menuBackgroundPhoto,
                                    ),
                                    context,
                                  ),
                                );
                                showLanguageMenuIfNeeded(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black54,
                                foregroundColor: Colors.white,
                                minimumSize: AppDimensions.minTapTargetSize,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                              ),
                              child: Text(context.l10n.getStarted),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
