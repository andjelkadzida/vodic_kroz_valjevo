import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Short access to the app's translations: `context.l10n.sights`.
/// Works anywhere below the MaterialApp, where AppLocalizations is always available, so the `!` is safe.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
