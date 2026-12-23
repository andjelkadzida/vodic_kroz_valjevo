import 'dart:math' as math;

/// The width of a photo divided by its height, as shown in a [PhotoRowLayout].
/// Landscape photos keep their own shape, so nothing is cropped. Portrait and
/// square photos are cropped to 4:3.
double shownAspectRatio(double aspectRatio) =>
    aspectRatio > 1 ? aspectRatio : 4 / 3;

/// Sizes for a row of cards with photos of different shapes.
///
/// The photos are equally tall and the cards fill the row together, so a wider
/// photo gets a wider card and no space stays empty. When that would make a card
/// narrower than its minimum, the cards go below each other instead.
class PhotoRowLayout {
  const PhotoRowLayout._(this.sideBySide, this.widths, this.photoHeights);

  factory PhotoRowLayout({
    required double width,
    required double spacing,
    required List<double> aspectRatios,
    required List<double> minWidths,
    double maxPhotoHeight = 360,
  }) {
    final free = width - spacing * (aspectRatios.length - 1);
    final height = math.min(
      maxPhotoHeight,
      free / aspectRatios.fold(0.0, (sum, ratio) => sum + ratio),
    );
    final widths = [for (final ratio in aspectRatios) height * ratio];
    if (Iterable<int>.generate(widths.length)
        .every((index) => widths[index] >= minWidths[index])) {
      return PhotoRowLayout._(true, widths, [for (final _ in widths) height]);
    }

    final stacked = [
      for (var index = 0; index < aspectRatios.length; index++)
        math.min(
          width,
          math.max(minWidths[index], maxPhotoHeight * aspectRatios[index]),
        ),
    ];
    return PhotoRowLayout._(false, stacked, [
      for (var index = 0; index < stacked.length; index++)
        stacked[index] / aspectRatios[index],
    ]);
  }

  /// Whether the cards are next to each other instead of below each other.
  final bool sideBySide;
  final List<double> widths;
  final List<double> photoHeights;
}
