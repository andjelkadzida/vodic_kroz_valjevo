import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/core/theme/app_colors.dart';
import 'package:vodic_kroz_valjevo/core/theme/app_theme.dart';

void main() {
  test('text and links meet WCAG AA contrast against their surfaces', () {
    final appBarColors = [
      AppColors.sights,
      AppColors.recreation,
      const Color.fromRGBO(219, 33, 41, 1),
      AppColors.navy,
    ];
    for (final color in appBarColors) {
      expect(_contrast(Colors.white, color), greaterThanOrEqualTo(4.5));
    }
    expect(
      _contrast(accessibleLinkColor, Colors.white),
      greaterThanOrEqualTo(4.5),
    );
    final brightestScrimmedPhoto = Color.alphaBlend(
      photoTextScrim,
      Colors.white,
    );
    expect(
      _contrast(Colors.white, brightestScrimmedPhoto),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('dark interface palette meets WCAG AA contrast', () {
    final accents = [
      AppColors.sights,
      AppColors.recreation,
      const Color.fromRGBO(219, 33, 41, 1),
      AppColors.navy,
      AppColors.navy,
      const Color(0xFF5A1218),
    ];
    for (final accent in accents) {
      final tint = darkAccentTint(accent);
      // Accent tints are used as text and icons on dark surfaces, and as
      // filled button backgrounds below dark (onAccent) text.
      expect(_contrast(tint, darkSurfaceColor), greaterThanOrEqualTo(4.5));
      expect(_contrast(tint, darkScaffoldColor), greaterThanOrEqualTo(4.5));
    }
    expect(
      _contrast(accessibleLinkColorDark, darkSurfaceColor),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(accessibleLinkColorDark, darkScaffoldColor),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(Colors.white, darkSurfaceColor),
      greaterThanOrEqualTo(4.5),
    );
  });
}

double _contrast(Color foreground, Color background) {
  final first = foreground.computeLuminance();
  final second = background.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}
