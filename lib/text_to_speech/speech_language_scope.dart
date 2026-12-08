import 'dart:async';

import 'package:fluent_tts/fluent_tts.dart';
import 'package:fluent_tts/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'text_to_speech_config.dart';

/// Keeps the speech language in sync with the app's locale and stops speech
/// when the locale changes, since the text being read is no longer shown.
class SpeechLanguageScope extends StatefulWidget {
  const SpeechLanguageScope({super.key, required this.child});

  final Widget child;

  @override
  State<SpeechLanguageScope> createState() => _SpeechLanguageScopeState();
}

class _SpeechLanguageScopeState extends State<SpeechLanguageScope>
    with WidgetsBindingObserver {
  Locale? _locale;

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    final speech = TextToSpeechConfig.instance;
    if (_locale != null && _locale != locale && speech.isActive) {
      unawaited(
        speech.stop().catchError((Object error) {
          debugPrint('Text-to-speech failed to stop: $error');
        }),
      );
    }
    _locale = locale;
  }

  @override
  Widget build(BuildContext context) {
    return FluentTtsScope(
      // Script tags such as sr-Latn may not match a native voice.
      language: _locale!.languageCode,
      // SpeechControls shows the missing-voice dialog on every failure.
      promptForMissingVoice: false,
      child: widget.child,
    );
  }
}
