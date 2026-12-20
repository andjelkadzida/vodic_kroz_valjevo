import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/core/layout/dimensions.dart';

import '../theme/appearance_settings.dart';
import '../links/external_link.dart';
import '../layout/responsive_layout.dart';
import '../theme/theme_controller.dart';
import '../../localization/supported_languages.dart';
import '../links/legal_links.dart';

AppBar customAppBar(
  BuildContext context,
  String title,
  Color color, {
  VoidCallback? onRefresh,
}) {
  const appVersion = '2.1.3';
  final messages = localization(context);
  const actionSize = AppDimensions.minTapTarget;
  final buttons = <Widget>[
    if (onRefresh != null)
      IconButton(
        tooltip: MaterialLocalizations.of(context)
            .refreshIndicatorSemanticLabel,
        icon: const Icon(Icons.refresh),
        onPressed: onRefresh,
      ),
    if (ThemeScope.maybeOf(context) != null)
      IconButton(
        tooltip: messages.settings,
        onPressed: () => showSettingsDialog(context),
        icon: const Icon(Icons.settings_outlined),
      ),
    Semantics(
      button: true,
      enabled: true,
      onTapHint: messages.openAboutDialog,
      child: IconButton(
        tooltip: messages.aboutApp,
        icon: const Icon(Icons.info_outline),
        onPressed: () {
          showDialog<void>(
            barrierDismissible: false,
            context: context,
            animationStyle: MediaQuery.disableAnimationsOf(context)
                ? AnimationStyle.noAnimation
                : null,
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
                insetPadding: AppDimensions.dialogInset,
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        messages.appTitle,
                                        style: theme.textTheme.headlineSmall,
                                      ),
                                    ),
                                    Text(
                                      appVersion,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      legalese,
                                      style: theme.textTheme.bodySmall,
                                    ),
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
                              child: Text(
                                text,
                                style: theme.textTheme.bodyLarge,
                              ),
                            ),
                          const SizedBox(height: 8),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              TextButton(
                                onPressed: () =>
                                    _openLegal(dialogContext, privacyPolicyUrl),
                                child: Text(
                                  messages.privacyPolicy,
                                  style: const TextStyle(
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    _openLegal(dialogContext, termsOfUseUrl),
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
                                  applicationVersion: appVersion,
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
  ];
  final actions = [
    for (final button in buttons)
      SizedBox.square(dimension: actionSize, child: button),
  ];

  final media = MediaQuery.of(context);
  final screenSize = media.size;
  final availableWidth = screenSize.width - media.padding.horizontal;
  final hasLeading = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
  const leadingWidth = 56.0;
  const titleSpacing = NavigationToolbar.kMiddleSpacing;
  final titleSpace =
      availableWidth - (hasLeading ? leadingWidth : 0) - 2 * titleSpacing;
  final inlineTitleWidth = titleSpace - actions.length * actionSize;
  var titleStyle = (Theme.of(context).textTheme.titleLarge ?? const TextStyle())
      .copyWith(color: Colors.white, fontSize: 20);
  final widestWord = _widestWordWidth(context, title, titleStyle);
  // Keep the title and full-size buttons from competing for a narrow pane,
  // and move the buttons down before any word would have to break.
  final actionsBelowTitle = inlineTitleWidth < max(2 * actionSize, widestWord);
  final titleWidth = max(
    1.0,
    actionsBelowTitle ? titleSpace : inlineTitleWidth,
  );
  titleStyle = _fitWidestWord(context, title, titleStyle, titleWidth);
  final requiredHeight = max(
    kToolbarHeight,
    measureTextHeight(context, title, titleStyle, titleWidth) + 16,
  );
  final maximumHeight = max(
    kToolbarHeight,
    min(160.0, screenSize.height * 0.35),
  );
  final toolbarHeight = min(requiredHeight, maximumHeight);
  final titleContent = Text(
    title,
    style: titleStyle,
    textScaler: media.textScaler,
    textAlign: TextAlign.center,
    softWrap: true,
    overflow: TextOverflow.visible,
  );
  final actionsPerRow = max(1, (availableWidth / actionSize).floor());
  final actionRows = (actions.length + actionsPerRow - 1) ~/ actionsPerRow;
  const iconTheme = IconThemeData(color: Colors.white);

  return AppBar(
    toolbarHeight: toolbarHeight,
    leadingWidth: leadingWidth,
    titleSpacing: titleSpacing,
    title: requiredHeight > maximumHeight
        ? ConstrainedBox(
            constraints: BoxConstraints(maxHeight: toolbarHeight),
            child: SingleChildScrollView(primary: false, child: titleContent),
          )
        : titleContent,
    actionsPadding: EdgeInsets.zero,
    actions: actionsBelowTitle ? null : actions,
    bottom: actionsBelowTitle
        ? PreferredSize(
            preferredSize: Size.fromHeight(actionRows * actionSize),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconTheme(
                data: iconTheme,
                child: Wrap(children: actions),
              ),
            ),
          )
        : null,
    excludeHeaderSemantics: false,
    centerTitle: true,
    backgroundColor: color,
    iconTheme: iconTheme,
    elevation: (screenSize.width / 150).clamp(0.0, 6.0),
  );
}

/// Width of the title's widest word, laid out on one line with the user's
/// text scale.
double _widestWordWidth(BuildContext context, String title, TextStyle style) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  );
  var widest = 0.0;
  for (final word in title.split(RegExp(r'\s+'))) {
    if (word.isEmpty) continue;
    painter
      ..text = TextSpan(text: word, style: style)
      ..layout();
    widest = max(widest, painter.width);
  }
  painter.dispose();
  return widest;
}

/// Keeps every word of the title on a single row. Lines still wrap between
/// words, and the user's text scale is respected; the font only shrinks when
/// even the full width of the bar is too narrow for the widest word, so a
/// word such as "Znamenitosti" is never split into "Znamenitos" / "ti".
TextStyle _fitWidestWord(
  BuildContext context,
  String title,
  TextStyle style,
  double maxWidth,
) {
  var fitted = style;
  var width = _widestWordWidth(context, title, fitted);
  // Glyph widths do not scale exactly linearly, so re-measure until it fits.
  for (var attempt = 0; attempt < 8 && width > maxWidth; attempt++) {
    final fontSize = fitted.fontSize! * (maxWidth / width) * 0.99;
    fitted = fitted.copyWith(fontSize: fontSize);
    width = _widestWordWidth(context, title, fitted);
  }
  return fitted;
}

/// Opens a legal page in the browser, after the user confirms leaving the app.
/// When no browser opens it, a dialog lets the user copy the link instead.
Future<void> _openLegal(BuildContext context, String url) =>
    openExternalLink(context, url, open: openLegalPage);
