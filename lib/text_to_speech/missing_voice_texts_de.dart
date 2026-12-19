import 'package:fluent_tts/widgets.dart';

/// German texts for the fluent_tts missing-voice dialog, which has no
/// built-in German translation.
const MissingVoiceTexts germanMissingVoiceTexts = MissingVoiceTexts(
  title: 'Stimme nicht installiert',
  noVoice: 'Auf diesem Gerät ist keine Stimme für {language} installiert.',
  notDownloaded:
      'Die Stimme für {language} wurde noch nicht auf dieses Gerät '
      'heruntergeladen.',
  relatedCanRead: '{name} ({locale}) kann den Text stattdessen vorlesen.',
  howToInstall: 'So installieren Sie eine Stimme: ',
  openSettings: 'Stimmeneinstellungen öffnen',
  ok: 'OK',
  cancel: 'Abbrechen',
  useVoice: '{name} verwenden',
  namedLanguage: '{name}',
  otherLanguage: '{tag}',
  languageNames: {
    'de': 'Deutsch',
    'en': 'Englisch',
    'sr': 'Serbisch',
    'hr': 'Kroatisch',
    'bs': 'Bosnisch',
    'cnr': 'Montenegrinisch',
  },
  installHints: {
    'ios':
        'Einstellungen → Bedienungshilfen → Gesprochene Inhalte → Stimmen',
    'android':
        'Einstellungen → System → Sprachen → Sprachausgabe → Einstellungen '
        'des bevorzugten Moduls → Sprachdaten installieren',
  },
);
