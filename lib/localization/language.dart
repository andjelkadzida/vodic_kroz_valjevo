import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vodic_kroz_valjevo/core/layout/dimensions.dart';

import '../core/preference_keys.dart';
import '../core/theme/app_theme.dart';
import '../features/menu/menu_page.dart';
import '../core/navigation/navigation_helper.dart';
import 'locale_controller.dart';
import 'supported_languages.dart';
import '../core/navigation/app_routes.dart';

class Language {
  final int id;
  final String flag;
  final String name;

  /// Selection key stored in SharedPreferences and passed to
  /// LocaleScope.select(): one of the LanguageKeys values.
  final String key;

  const Language(this.id, this.flag, this.name, this.key);

  /// The real locale this entry stands for.
  Locale get locale => localeForKey(key);

  /// Each language is listed in its own name, not translated into the
  /// current one, so someone who lands in the wrong language can still find
  /// theirs.
  static const List<Language> nativeLanguages = <Language>[
    Language(1, '🇷🇸', 'Srpski (latinica)', LanguageKeys.serbianLatin),
    Language(2, '🇷🇸', 'Српски (ћирилица)', LanguageKeys.serbianCyrillic),
    Language(3, '🇺🇸', 'English', LanguageKeys.english),
    Language(4, '🇩🇪', 'Deutsch', LanguageKeys.german),
  ];

  static List<Language> languageList(BuildContext context) => nativeLanguages;
}

class LanguageButton extends StatelessWidget {
  final Language language;
  final bool calledFromNavBar;

  const LanguageButton({
    super.key,
    required this.language,
    this.calledFromNavBar = false,
  });

  Future<void> _select(BuildContext context) async {
    await LocaleScope.of(context).select(language.key);
    HapticFeedback.selectionClick();
    if (!context.mounted) return;
    // Always close the sheet. On first run, the page that opened it goes on
    // to the menu, so the sheet is not left open underneath.
    Navigator.pop(context, true);
    if (calledFromNavBar) HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Semantics(
        button: true,
        label: context.l10n.changeLanguageLabel(language.name),
        child: InkWell(
          onTap: () => _select(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTapTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      language.flag,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      language.name,
                      locale: language.locale,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w300,
                        color: onSurfaceColor(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showLanguageMenuIfNeeded(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  if (!context.mounted) return;
  if (prefs.getBool(PreferenceKeys.isFirstRun) ?? true) {
    final selected = await showLanguageMenu(context);
    if (selected != true || !context.mounted) return;
  }
  navigateTo(context, const MenuPage(), route: AppRoutes.menu);
}

/// Completes with true when a language was chosen, or null when the sheet
/// was dismissed.
Future<bool?> showLanguageMenu(
  BuildContext context, {
  bool calledFromNavBar = false,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: null,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext context) {
      final height = MediaQuery.of(context).size.height;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: height * 0.9),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Semantics(
                    child: Text(
                      context.l10n.chooseLanguage,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                ...Language.languageList(context).map(
                  (language) => Semantics(
                    button: true,
                    enabled: true,
                    onTapHint: context.l10n.selectLanguageLabel(language.name),
                    child: LanguageButton(
                      language: language,
                      calledFromNavBar: calledFromNavBar,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
