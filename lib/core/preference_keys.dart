/// Names under which settings are saved on the device (SharedPreferences).
///
/// Never change these values: they are already stored on users' phones, and a
/// new name would silently reset their language, theme or first-run state.
/// The names may look odd (`scriptCode` holds any language), but they must
/// stay as they are. Tests use the literal strings on purpose, so they fail
/// if one changes.
abstract final class PreferenceKeys {
  /// Whether the app still has to ask for a language on the home page.
  /// A bool: true until the user picks a language.
  static const String isFirstRun = 'isFirstRun';

  /// The chosen language: 'Latn', 'Cyrl', 'en' or 'de'.
  /// Named `scriptCode` because it first stored only the Serbian script.
  static const String language = 'scriptCode';

  /// The chosen theme: 'system', 'light' or 'dark'.
  static const String themeMode = 'themeMode';
}
