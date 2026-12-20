import 'package:material_ui/material_ui.dart';

/// Sizes that keep the app accessible and consistent on every screen.
abstract final class AppDimensions {
  /// The smallest size of anything the user taps: 48 x 48 dp, as required by
  /// Android and recommended for iOS (44 pt). This is Flutter's own
  /// [kMinInteractiveDimension]. Never make a button, link or control smaller.
  static const double minTapTarget = kMinInteractiveDimension;

  /// [minTapTarget] as a size, for `minimumSize:` in button styles.
  static const Size minTapTargetSize = Size.square(minTapTarget);

  /// Dialogs and message panels are at most this wide, so lines stay readable
  /// on tablets and in one half of a folding screen.
  static const double dialogMaxWidth = 480;

  /// The space between a dialog and the screen edge. Smaller than Flutter's
  /// default, so dialogs keep room for large text on narrow phones.
  static const EdgeInsets dialogInset = EdgeInsets.all(16);
}
