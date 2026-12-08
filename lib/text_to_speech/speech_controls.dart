import 'package:fluent_tts/fluent_tts.dart';
import 'package:fluent_tts/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/supported_languages.dart';
import 'missing_voice_texts_de.dart';
import 'text_to_speech_config.dart';

/// Displays text-to-speech controls for the current page.
///
/// State of reading is shared across the entire application, so the buttons on each
/// page refresh themselves automatically:
///  - nothing is being read:                 [play]
///  - this text is starting:                 [pause] [stop]
///  - the text of this page is being read:   [pause] [stop]
///  - the text of this page is paused:       [resume] [stop]
///  - the text of another page is being read: [play this] [stop]
///  - the text of another page is paused:    [play this] [stop]
class SpeechControls extends StatefulWidget {
  const SpeechControls({
    super.key,
    required this.text,
    required this.readLabel,
  });

  final String text;
  final String readLabel;

  @override
  State<SpeechControls> createState() => _SpeechControlsState();
}

class _SpeechControlsState extends State<SpeechControls> {
  final FocusNode _primaryFocus = FocusNode();
  late int _lastPlaybackErrorRevision;
  bool _refocusPrimary = false;

  @override
  void initState() {
    super.initState();
    final speech = TextToSpeechConfig.instance;
    _lastPlaybackErrorRevision = speech.playbackErrorRevision;
    speech.addListener(_handlePlaybackChange);
  }

  @override
  void dispose() {
    TextToSpeechConfig.instance.removeListener(_handlePlaybackChange);
    _primaryFocus.dispose();
    super.dispose();
  }

  void _handlePlaybackChange() {
    final speech = TextToSpeechConfig.instance;
    if (_lastPlaybackErrorRevision == speech.playbackErrorRevision) return;
    _lastPlaybackErrorRevision = speech.playbackErrorRevision;
    if (speech.playbackErrorText != widget.text) return;
    final error = speech.playbackError;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (error is VoiceUnavailableException &&
          (ModalRoute.of(context)?.isCurrent ?? true)) {
        _showMissingVoice(context, error);
      } else {
        _showFailure(context);
      }
    });
  }

  void _showMissingVoice(
    BuildContext context,
    VoiceUnavailableException error,
  ) {
    final locale = Localizations.localeOf(context);
    showMissingVoiceDialog(
      context,
      error,
      texts: locale.languageCode == 'de'
          ? germanMissingVoiceTexts
          : MissingVoiceTexts.forLocale(locale),
      builder: (dialogContext, content) => AlertDialog(
        scrollable: true,
        title: Text(content.title),
        content: Text('${content.message}\n\n${content.hint}'),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.of(dialogContext)
                .pop(MissingVoiceChoice.cancel),
            child: Text(content.cancelLabel),
          ),
          if (content.relatedLabel != null)
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => Navigator.of(dialogContext)
                  .pop(MissingVoiceChoice.useRelated),
              child: Text(content.relatedLabel!),
            ),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext)
                .pop(MissingVoiceChoice.install),
            child: Text(content.installLabel),
          ),
        ],
      ),
      // Replays would bypass TextToSpeechConfig's playback state.
      speakAgain: false,
    );
  }

  void _showFailure(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(localization(context).speechUnavailable),
          action: SnackBarAction(
            label: localization(context).ok,
            onPressed: () {},
          ),
        ),
      );
  }

  Future<void> _run(
      BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Text-to-speech failed: $error');
      if (context.mounted) _showFailure(context);
    }
  }

  Widget _button({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    FocusNode? focusNode,
  }) {
    return IconButton(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      visualDensity: VisualDensity.standard,
      tooltip: label,
      onPressed: onPressed,
      focusNode: focusNode,
      icon: Icon(icon, semanticLabel: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final speech = TextToSpeechConfig.instance;

    return ListenableBuilder(
      listenable: speech,
      builder: (context, _) {
        final l10n = localization(context);
        // Whether the text of this page is active.
        final isMine = speech.isCurrent(widget.text);

        IconData primaryIcon;
        String primaryLabel;
        VoidCallback? primaryAction;
        if (isMine && speech.isPaused) {
          primaryIcon = Icons.play_arrow;
          primaryLabel = l10n.resumeReading;
          primaryAction = () => _run(context, speech.resume);
        } else if (isMine && (speech.isPlaying || speech.isStarting)) {
          primaryIcon = Icons.pause;
          primaryLabel = l10n.pauseReading;
          primaryAction =
              speech.canPause ? () => _run(context, speech.pause) : null;
        } else {
          primaryIcon = Icons.play_arrow;
          primaryLabel = widget.readLabel;
          primaryAction = () => _run(context, () => speech.speak(widget.text));
        }

        // Restore focus only if it remains on the disabled button's fallback.
        if (primaryAction == null) {
          if (_primaryFocus.hasFocus) _refocusPrimary = true;
        } else if (_refocusPrimary) {
          _refocusPrimary = false;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                (FocusManager.instance.primaryFocus ==
                        _primaryFocus.enclosingScope ||
                    _primaryFocus.hasPrimaryFocus)) {
              _primaryFocus.requestFocus();
            }
          });
        }

        return Wrap(
          children: [
            // Keep the primary action mounted so it retains focus as playback
            // changes between Read, Pause, and Resume.
            _button(
              icon: primaryIcon,
              label: primaryLabel,
              focusNode: _primaryFocus,
              onPressed: primaryAction,
            ),
            // Stop: for any active text, from this or another page.
            if (speech.isActive)
              _button(
                icon: Icons.stop,
                label: l10n.stopReading,
                onPressed: () => _run(context, () async {
                  if (mounted) {
                    // Pause may be disabled while a previous utterance stops.
                    _refocusPrimary = true;
                    _primaryFocus.requestFocus();
                  }
                  await speech.stop();
                }),
              ),
          ],
        );
      },
    );
  }
}
