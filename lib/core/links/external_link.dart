import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../localization/supported_languages.dart';
import '../layout/dimensions.dart';

/// Opens [url] in an external app, such as a browser.
///
/// Completes with false when no app could open [url], and may throw a
/// platform exception: [openExternalLink] handles both.
Future<bool> launchExternalUrl(String url) =>
    launchUrlString(url, mode: LaunchMode.externalApplication);

/// Opens [url] outside the app.
///
/// First asks the user to confirm leaving the app, showing where the link
/// goes. When no app then opens it, a dialog explains this and lets the user
/// copy the link to open it another way, so a tap never fails silently.
Future<void> openExternalLink(
  BuildContext context,
  String url, {
  Future<bool> Function(String url) open = launchExternalUrl,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    animationStyle: _dialogAnimation(context),
    builder: (_) => _LeaveAppDialog(url: url),
  );
  if (confirmed != true || !context.mounted) return;

  var opened = false;
  try {
    opened = await open(url);
  } catch (error) {
    debugPrint('Could not open link $url: $error');
  }
  if (opened || !context.mounted) return;
  await showDialog<void>(
    context: context,
    animationStyle: _dialogAnimation(context),
    builder: (_) => _LinkUnavailableDialog(url: url),
  );
}

AnimationStyle? _dialogAnimation(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ? AnimationStyle.noAnimation : null;

// Both dialogs follow the app's other dialogs (AppDimensions): a 16 px margin
// and at most 480 px wide, so they fit narrow phones and one half of a folding
// screen (FoldableLayout keeps every route inside one screen), and they scroll
// when large text makes them taller than the screen. Their buttons are at
// least 48 x 48 and wrap onto separate lines when they don't fit side by side.
const _dialogConstraints = BoxConstraints(
  maxWidth: AppDimensions.dialogMaxWidth,
);

ButtonStyle _buttonStyle() =>
    TextButton.styleFrom(minimumSize: AppDimensions.minTapTargetSize);

/// Asks before the app hands a link to the browser. Cancel is focused first,
/// so staying in the app is the default, and Escape or Back also cancel.
class _LeaveAppDialog extends StatelessWidget {
  const _LeaveAppDialog({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final messages = localization(context);
    final buttonStyle = _buttonStyle();
    return AlertDialog(
      scrollable: true,
      insetPadding: AppDimensions.dialogInset,
      constraints: _dialogConstraints,
      // Screen readers announce the dialog by its question, not as "Alert".
      semanticLabel: messages.openInBrowserTitle,
      title: Semantics(header: true, child: Text(messages.openInBrowserTitle)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(messages.openInBrowserMessage),
          const SizedBox(height: 8),
          // Where the link goes, so the user can decide before leaving.
          Text(url, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
      actions: [
        TextButton(
          style: buttonStyle,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            MaterialLocalizations.of(context).cancelButtonLabel,
            textAlign: TextAlign.center,
          ),
        ),
        TextButton(
          style: buttonStyle,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(messages.openLink, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

class _LinkUnavailableDialog extends StatefulWidget {
  const _LinkUnavailableDialog({required this.url});

  final String url;

  @override
  State<_LinkUnavailableDialog> createState() => _LinkUnavailableDialogState();
}

class _LinkUnavailableDialogState extends State<_LinkUnavailableDialog> {
  bool _copied = false;

  Future<void> _copyLink() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.url));
    } catch (error) {
      debugPrint('Could not copy link: $error');
      return;
    }
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final messages = localization(context);
    final buttonStyle = _buttonStyle();
    return AlertDialog(
      scrollable: true,
      insetPadding: AppDimensions.dialogInset,
      constraints: _dialogConstraints,
      semanticLabel: messages.legalPageUnavailable,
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
          child: Text(messages.copyLink, textAlign: TextAlign.center),
        ),
        TextButton(
          style: buttonStyle,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(messages.ok, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
