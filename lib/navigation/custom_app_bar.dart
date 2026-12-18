import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../helper/appearance_settings.dart';
import '../helper/responsive_layout.dart';
import '../helper/theme_controller.dart';
import '../localization/supported_languages.dart';
import '../policies/legal_links.dart';

AppBar customAppBar(BuildContext context, String title, Color color,
    {VoidCallback? onRefresh}) {
  final messages = localization(context);
  const actionSize = 48.0;
  final buttons = <Widget>[
      if (onRefresh != null)
        IconButton(
          tooltip:
              MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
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
                                  onPressed: () => _openLegal(
                                      dialogContext, privacyPolicyUrl),
                                  child: Text(
                                    messages.privacyPolicy,
                                    style: const TextStyle(
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => _openLegal(
                                      dialogContext, termsOfUseUrl),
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
  // Keep the title and full-size buttons from competing for a narrow pane.
  final actionsBelowTitle = inlineTitleWidth < 2 * actionSize;
  final titleWidth = max(1.0, actionsBelowTitle ? titleSpace : inlineTitleWidth);
  final titleStyle =
      (Theme.of(context).textTheme.titleLarge ?? const TextStyle()).copyWith(
    color: Colors.white,
    fontSize: 20,
  );
  final requiredHeight = max(kToolbarHeight,
      measureTextHeight(context, title, titleStyle, titleWidth) + 16);
  final maximumHeight =
      max(kToolbarHeight, min(160.0, screenSize.height * 0.35));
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
              child: IconTheme(data: iconTheme, child: Wrap(children: actions)),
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

/// Opens a legal page. When no browser opens it, explains why in a dialog
/// that also lets the user copy the link to open it elsewhere.
Future<void> _openLegal(BuildContext context, String url) async {
  var opened = false;
  try {
    opened = await openLegalPage(url);
  } catch (error) {
    debugPrint('Could not open legal page $url: $error');
  }
  if (opened || !context.mounted) return;
  await showDialog<void>(
    context: context,
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => _LegalPageUnavailableDialog(url: url),
  );
}

class _LegalPageUnavailableDialog extends StatefulWidget {
  const _LegalPageUnavailableDialog({required this.url});

  final String url;

  @override
  State<_LegalPageUnavailableDialog> createState() =>
      _LegalPageUnavailableDialogState();
}

class _LegalPageUnavailableDialogState
    extends State<_LegalPageUnavailableDialog> {
  bool _copied = false;

  Future<void> _copyLink() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.url));
    } catch (error) {
      debugPrint('Could not copy legal page link: $error');
      return;
    }
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final messages = localization(context);
    final buttonStyle =
        TextButton.styleFrom(minimumSize: const Size(48, 48));
    return AlertDialog(
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(messages.legalPageUnavailable),
          const SizedBox(height: 8),
          SelectableText(widget.url),
          // A live region, so screen readers announce the confirmation.
          Semantics(
            container: true,
            liveRegion: true,
            child: _copied
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(messages.linkCopied),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      actions: [
        TextButton(
          style: buttonStyle,
          onPressed: _copyLink,
          child: Text(messages.copyLink),
        ),
        TextButton(
          style: buttonStyle,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(messages.ok),
        ),
      ],
    );
  }
}