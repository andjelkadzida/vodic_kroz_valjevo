import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/core/layout/photo_row_layout.dart';

void main() {
  PhotoRowLayout layout(
    List<double> aspectRatios, {
    double width = 370,
    double minWidth = 96,
  }) => PhotoRowLayout(
    width: width,
    spacing: 12,
    aspectRatios: aspectRatios,
    minWidths: List.filled(aspectRatios.length, minWidth),
  );

  for (final (name, ratios, width) in const [
    ('two shapes on a phone', [2.14, 1.31], 370.0),
    ('two shapes on a narrow phone', [1.2, 2.14], 328.0),
    ('three shapes on a tablet', [2.14, 1.31, 1.2], 1068.0),
  ]) {
    test('$name are whole, equally tall and fill the row', () {
      final row = layout(ratios, width: width);

      expect(row.sideBySide, isTrue);
      expect(row.photoHeights.toSet(), hasLength(1));
      for (var index = 0; index < ratios.length; index++) {
        expect(
          row.widths[index] / row.photoHeights[index],
          closeTo(ratios[index], 0.001),
        );
      }
      final used =
          row.widths.reduce((a, b) => a + b) + 12 * (ratios.length - 1);
      expect(used, closeTo(width, 0.001));
    });
  }

  test('cards go below each other when a name would not fit', () {
    final row = layout([2.14, 1.2], minWidth: 180);

    expect(row.sideBySide, isFalse);
    expect(row.widths, [370, 370]);
    expect(row.photoHeights.first, closeTo(370 / 2.14, 0.001));
  });

  test('a photo on its own does not outgrow the screen', () {
    final row = layout([4 / 3], width: 1068);

    expect(row.photoHeights.single, 360);
    expect(row.widths.single, closeTo(480, 0.001));
  });

  test('only landscape photos keep their own shape', () {
    expect(shownAspectRatio(2.14), 2.14);
    expect(shownAspectRatio(1), closeTo(4 / 3, 0.001));
    expect(shownAspectRatio(0.75), closeTo(4 / 3, 0.001));
  });
}
