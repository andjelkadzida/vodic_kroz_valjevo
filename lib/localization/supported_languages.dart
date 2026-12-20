import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/preference_keys.dart';

export 'l10n_extension.dart';

/// The values saved for each language choice.
///
/// Never change them: they are already stored on users' phones, and a new
/// value would reset their language. They are the same as in earlier versions
/// ('Latn', 'Cyrl', 'en', 'de').
abstract final class LanguageKeys {
  static const String serbianLatin = 'Latn';
  static const String serbianCyrillic = 'Cyrl';
  static const String english = 'en';
  static const String german = 'de';
}

// The locales the app can run in. Country codes are plain region codes
// (RS, US, DE), and only Serbian carries a script code.
const Locale serbianLatinLocale = Locale.fromSubtags(
  languageCode: 'sr',
  scriptCode: 'Latn',
  countryCode: 'RS',
);
const Locale serbianCyrillicLocale = Locale.fromSubtags(
  languageCode: 'sr',
  scriptCode: 'Cyrl',
  countryCode: 'RS',
);
const Locale englishLocale = Locale('en', 'US');
const Locale germanLocale = Locale('de', 'DE');

/// Pass this to MaterialApp.supportedLocales.
const List<Locale> appSupportedLocales = <Locale>[
  serbianCyrillicLocale,
  serbianLatinLocale,
  englishLocale,
  germanLocale,
];

Future<Locale> setLocale(String key) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(PreferenceKeys.language, key);
  return localeForKey(key);
}

Future<Locale> getLocale() async {
  final prefs = await SharedPreferences.getInstance();
  return localeForKey(
    prefs.getString(PreferenceKeys.language) ?? LanguageKeys.serbianCyrillic,
  );
}

Locale localeForKey(String key) {
  switch (key) {
    case LanguageKeys.serbianCyrillic:
      return serbianCyrillicLocale;
    case LanguageKeys.english:
      return englishLocale;
    case LanguageKeys.german:
      return germanLocale;
    case LanguageKeys.serbianLatin:
    default:
      return serbianLatinLocale;
  }
}
