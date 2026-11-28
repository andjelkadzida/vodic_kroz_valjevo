import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../helper/responsive_layout.dart';
import '../localization/supported_languages.dart';
import '../policies/privacy_policy.dart';
import '../policies/terms_of_use.dart';

AppBar customAppBar(BuildContext context, String title, Color color,
    {VoidCallback? onRefresh}) {
  final screenSize = MediaQuery.of(context).size;
  final titleStyle =
      (Theme.of(context).textTheme.titleLarge ?? const TextStyle()).copyWith(
    color: Colors.white,
    fontSize: 20,
  );
  final leadingWidth = Navigator.canPop(context) ? 56.0 : 0.0;
  final actionWidth = onRefresh == null ? 48.0 : 96.0;
  final titleWidth = max(
    1.0,
    screenSize.width -
        MediaQuery.of(context).padding.horizontal -
        leadingWidth -
        actionWidth -
        32,
  );
  final requiredHeight = max(kToolbarHeight,
      measureTextHeight(context, title, titleStyle, titleWidth) + 16);
  final maximumHeight =
      max(kToolbarHeight, min(160.0, screenSize.height * 0.35));
  final toolbarHeight = min(requiredHeight, maximumHeight);
  final titleContent = DefaultTextStyle(
    style: titleStyle,
    textAlign: TextAlign.center,
    overflow: TextOverflow.visible,
    child: Text(title),
  );

  return AppBar(
    toolbarHeight: toolbarHeight,
    title: requiredHeight > maximumHeight
        ? SingleChildScrollView(primary: false, child: titleContent)
        : titleContent,
    actions: <Widget>[
      if (onRefresh != null)
        IconButton(
          tooltip:
              MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
          icon: Icon(
            Icons.refresh,
            semanticLabel:
                MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
          ),
          onPressed: onRefresh,
        ),
      Semantics(
        button: true,
        enabled: true,
        onTapHint: localization(context).openAboutDialog,
        child: IconButton(
          tooltip: localization(context).aboutApp,
          icon: Icon(
            Icons.info_outline,
            semanticLabel: localization(context).aboutApp,
          ),
          onPressed: () {
            showDialog<void>(
              barrierDismissible: false,
              context: context,
              builder: (dialogContext) {
                final messages = localization(dialogContext);
                final theme = Theme.of(dialogContext);
                final material = MaterialLocalizations.of(dialogContext);
                final legalese = messages.appAuthor(DateTime.now().year);
                final icon = Semantics(
                  label: messages.appLogo,
                  child: Image.asset(
                    'images/appLogo.png',
                    width: 48,
                    cacheWidth:
                        (48 * MediaQuery.of(dialogContext).devicePixelRatio)
                            .ceil(),
                    fit: BoxFit.cover,
                  ),
                );
                return Dialog(
                  insetPadding: const EdgeInsets.all(16),
                  child: Semantics(
                    scopesRoute: true,
                    namesRoute: true,
                    explicitChildNodes: true,
                    label: messages.aboutApp,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                icon,
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Semantics(
                                        header: true,
                                        child: Text(messages.appTitle,
                                            style:
                                                theme.textTheme.headlineSmall),
                                      ),
                                      Text('2.0.0',
                                          style: theme.textTheme.bodyMedium),
                                      const SizedBox(height: 8),
                                      Text(legalese,
                                          style: theme.textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            for (final text in [
                              messages.aboutAppDescription,
                              messages.aboutAppLocalization,
                              messages.aboutAppAccessibility,
                            ])
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(text,
                                    style: theme.textTheme.bodyLarge),
                              ),
                            const SizedBox(height: 8),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                TextButton(
                                  onPressed: () =>
                                      showPrivacyPolicy(dialogContext),
                                  child: Text(
                                    messages.privacyPolicy,
                                    style: const TextStyle(
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      showTermsOfUse(dialogContext),
                                  child: Text(
                                    messages.termsOfUse,
                                    style: const TextStyle(
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Wrap(
                              alignment: WrapAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => showLicensePage(
                                    context: dialogContext,
                                    applicationName: messages.appTitle,
                                    applicationVersion: '2.0.0',
                                    applicationIcon: icon,
                                    applicationLegalese: legalese,
                                  ),
                                  child: Text(material.viewLicensesButtonLabel),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(dialogContext),
                                  child: Text(material.closeButtonLabel),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    ],
    excludeHeaderSemantics: false,
    centerTitle: true,
    backgroundColor: color,
    iconTheme: const IconThemeData(
      color: Colors.white,
    ),
    elevation: (screenSize.width / 150).clamp(0.0, 6.0),
  );
}
