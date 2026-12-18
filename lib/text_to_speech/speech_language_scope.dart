import 'dart:async';

import 'package:fluent_tts/fluent_tts.dart';
import 'package:fluent_tts/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Speaks in the app's language: fluent_tts follows the locale, and cancels
/// speech in a language the app has left, since that text is no longer shown.
class SpeechLanguageScope extends StatefulWidget {
  const SpeechLanguageScope({super.key, required this.child});

  final Widget child;

  @override
  State<SpeechLanguageScope> createState() => _SpeechLanguageScopeState();
}

class _SpeechLanguageScopeState extends State<SpeechLanguageScope>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshVoices());
    }
  }

  Future<void> _refreshVoices() async {
    try {
      await FluentTts().voices(refresh: true);
    } catch (error) {
      debugPrint('Text-to-speech voice refresh failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FluentTtsScope(
      // Script tags such as sr-Latn may not match a native voice.
      language: Localizations.localeOf(context).languageCode,
      // SpeechControls shows the missing-voice dialog on every failure.
      promptForMissingVoice: false,
      child: widget.child,
    );
  }
}
