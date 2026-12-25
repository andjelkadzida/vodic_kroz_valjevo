import 'dart:math' as math;
import 'dart:ui' show DisplayFeature;

import 'package:material_ui/material_ui.dart';

class FoldableLayout extends StatelessWidget {
  const FoldableLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screens = DisplayFeatureSubScreen.subScreensInBounds(
      Offset.zero & media.size,
      DisplayFeatureSubScreen.avoidBounds(media),
    );
    final screen = screens.reduce(
      (largest, candidate) =>
          candidate.width * candidate.height > largest.width * largest.height
          ? candidate
          : largest,
    );
    final right = media.size.width - screen.right;
    final bottom = media.size.height - screen.bottom;
    final screenMedia = media.removeDisplayFeatures(screen);
    final gestures = media.systemGestureInsets;

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: EdgeInsets.fromLTRB(screen.left, screen.top, right, bottom),
        child: MediaQuery(
          data: screenMedia.copyWith(
            size: screen.size,
            systemGestureInsets: EdgeInsets.fromLTRB(
              math.max(0, gestures.left - screen.left),
              math.max(0, gestures.top - screen.top),
              math.max(0, gestures.right - right),
              math.max(0, gestures.bottom - bottom),
            ),
            displayFeatures: screenMedia.displayFeatures
                .map(
                  (feature) => DisplayFeature(
                    bounds: feature.bounds.shift(-screen.topLeft),
                    type: feature.type,
                    state: feature.state,
                  ),
                )
                .toList(),
          ),
          child: child,
        ),
      ),
    );
  }
}

double measureTextHeight(
  BuildContext context,
  String text,
  TextStyle style,
  double maxWidth,
) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.localeOf(context),
  )..layout(maxWidth: maxWidth);
  final height = painter.height;
  painter.dispose();
  return height;
}

/// The width that [text] needs so that no word is broken over two lines.
double measureLongestWordWidth(
  BuildContext context,
  String text,
  TextStyle style,
) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: MediaQuery.boldTextOf(context)
          ? style.copyWith(fontWeight: FontWeight.bold)
          : style,
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.localeOf(context),
  )..layout();
  final width = painter.minIntrinsicWidth;
  painter.dispose();
  return width;
}
