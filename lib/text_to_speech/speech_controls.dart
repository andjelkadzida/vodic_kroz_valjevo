import 'dart:async';

import 'package:fluent_tts/fluent_tts.dart';
import 'package:fluent_tts/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/core/layout/dimensions.dart';

import '../localization/supported_languages.dart';
import 'missing_voice_texts_de.dart';

/// Displays text-to-speech controls for the current page.
///
/// fluent_tts holds the state of reading for the entire application, so the
/// buttons on each page follow it:
///  - nothing is being read:                 [play]
///  - this text is starting:                 [pause] [stop]
///  - the text of this page is being read:   [pause] [stop]
///  - the text of this page is paused:       [resume] [stop]
///  - the text of another page is being read: [play this] [stop]
///  - the text of another page is paused:    [play this] [stop]
class SpeechControls extends StatefulWidget {
  const SpeechControls({
    super.key,
    required this.contentId,
    required this.text,
    required this.readLabel,
  });

  /// Identifies the narrated item independently of its translated text.
  final String contentId;
  final String text;
  final String readLabel;

  @override
  State<SpeechControls> createState() => _SpeechControlsState();
}

class _SpeechControlsState extends State<SpeechControls> {
  static final Expando<bool> _reported = Expando<bool>();
  static final Expando<String> _contentIds = Expando<String>();
  static final ValueNotifier<int> _submissions = ValueNotifier(0);
  final FluentTts _tts = FluentTts();
  final FocusNode _primaryFocus = FocusNode();
  late final StreamSubscription<SpeechEvent> _events;
  Utterance? _observed;

  @override
  void initState() {
    super.initState();
    _submissions.addListener(_onSubmission);
    _events = _tts.events.listen((event) {
      // Words do not change which buttons are shown.
      if (event is! SpeechWord) setState(() {});
    });
    _observeCurrent();
  }

  @override
  void didUpdateWidget(SpeechControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contentId != widget.contentId) _observeCurrent();
  }

  @override
  void dispose() {
    _submissions.removeListener(_onSubmission);
    _events.cancel();
    _primaryFocus.dispose();
    super.dispose();
  }

  void _onSubmission() {
    _observeCurrent();
    setState(() {});
  }

  Future<void> _read() async {
    final utterance = _tts.speak(widget.text);
    _contentIds[utterance] = widget.contentId;
    // Nothing is reported until speech starts.
    final observation = _observe(utterance);
    _submissions.value++;
    await observation;
  }

  void _observeCurrent() {
    final utterance = _tts.current;
    if (utterance != null && _owns(utterance)) {
      unawaited(_observe(utterance));
    }
  }

  bool _owns(Utterance? utterance) =>
      utterance != null && _contentIds[utterance] == widget.contentId;

  Future<void> _observe(Utterance utterance) async {
    if (identical(_observed, utterance)) return;
    _observed = utterance;
    try {
      await utterance.done;
    } catch (error) {
      if (!mounted || !_owns(utterance)) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) {
        // Let an observer on the current route present the dialog first.
        await Future<void>.value();
      }
      if (!mounted || !_owns(utterance) || _reported[utterance] == true) {
        return;
      }
      _reported[utterance] = true;
      if (error is VoiceUnavailableException) {
        await _showMissingVoice(error);
      } else {
        debugPrint('Text-to-speech failed: $error');
        _showFailure();
      }
    }
  }

  Future<void> _setPaused(bool paused) async {
    final utterance = _tts.current;
    final changed = await (paused ? _tts.pause() : _tts.resume());
    // False also means that the utterance ended or is already in that state.
    if (!changed &&
        mounted &&
        utterance != null &&
        identical(_tts.current, utterance) &&
        _tts.isPaused != paused) {
      _showFailure();
    }
  }

  Future<void> _stop() {
    // Stop disappears, so its focus goes to the primary action.
    _primaryFocus.requestFocus();
    return _tts.stop();
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Text-to-speech failed: $error');
      if (mounted) _showFailure();
    }
  }

  Future<void> _showMissingVoice(VoiceUnavailableException error) {
    final locale = Localizations.localeOf(context);
    return showMissingVoiceDialog(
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
            style: TextButton.styleFrom(
              minimumSize: AppDimensions.minTapTargetSize,
            ),
            onPressed: () =>
                Navigator.of(dialogContext).pop(MissingVoiceChoice.cancel),
            child: Text(content.cancelLabel),
          ),
          if (content.relatedLabel != null)
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: AppDimensions.minTapTargetSize,
              ),
              onPressed: () =>
                  Navigator.of(dialogContext)
                      .pop(MissingVoiceChoice.useRelated),
              child: Text(content.relatedLabel!),
            ),
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: AppDimensions.minTapTargetSize,
            ),
            autofocus: true,
            onPressed: () =>
                Navigator.of(dialogContext).pop(MissingVoiceChoice.install),
            child: Text(content.installLabel),
          ),
        ],
      ),
    );
  }

  void _showFailure() {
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

  Widget _button({
    required IconData icon,
    required String label,
    required Future<void> Function() action,
    FocusNode? focusNode,
  }) {
    return IconButton(
      constraints: const BoxConstraints(
        minWidth: AppDimensions.minTapTarget,
        minHeight: AppDimensions.minTapTarget,
      ),
      visualDensity: VisualDensity.standard,
      tooltip: label,
      onPressed: () => _run(action),
      focusNode: focusNode,
      icon: Icon(icon, semanticLabel: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = localization(context);
    final isMine = _owns(_tts.current);

    final IconData primaryIcon;
    final String primaryLabel;
    final Future<void> Function() primaryAction;
    if (!isMine) {
      primaryIcon = Icons.play_arrow;
      primaryLabel = widget.readLabel;
      primaryAction = _read;
    } else if (_tts.isPaused) {
      primaryIcon = Icons.play_arrow;
      primaryLabel = l10n.resumeReading;
      primaryAction = () => _setPaused(false);
    } else {
      primaryIcon = Icons.pause;
      primaryLabel = l10n.pauseReading;
      primaryAction = () => _setPaused(true);
    }

    return Wrap(
      children: [
        // Keep the primary action mounted so it retains focus as playback
        // changes between Read, Pause, and Resume.
        _button(
          icon: primaryIcon,
          label: primaryLabel,
          focusNode: _primaryFocus,
          action: primaryAction,
        ),
        // Stop: for any active text, from this or another page.
        if (_tts.isBusy)
          _button(icon: Icons.stop, label: l10n.stopReading, action: _stop),
      ],
    );
  }
}
