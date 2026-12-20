// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get aboutApp => 'Über die App';

  @override
  String get aboutAppAccessibility =>
      'Zugänglichkeit: Wir setzen uns dafür ein, unsere App für jeden zugänglich zu machen, einschließlich Nutzern mit Behinderungen. Unsere App beinhaltet Funktionen wie Screenreader-Unterstützung und anpassbare Textgrößen.';

  @override
  String get aboutAppDescription =>
      'Erkunden Sie mühelos mit VApp - Valjevo-Reiseführer, Ihrem Taschenreiseexperten. Tauchen Sie ein in das Wesen jedes Ziels mit detaillierten Führern zu Sehenswürdigkeiten, HotelsPage, RestaurantsPage, Parks und Sportanlagen. Navigieren Sie mit Leichtigkeit und hören Sie sich reiche Erzählungen über Ihre Umgebung an, die jede Reise zu einem immersiven Erlebnis machen. Unsere App ist für Barrierefreiheit konzipiert und gewährleistet ein nahtloses Erlebnis für alle Reisenden. Begeben Sie sich auf eine Entdeckungsreise und lassen Sie sich von uns zu den Wundern der Welt führen, alles aus der Handfläche.';

  @override
  String get aboutAppLocalization =>
      'Lokalisierung: Unsere Anwendung ist für globale Zugänglichkeit konzipiert und bietet mehrsprachige Unterstützung, die Englisch, Deutsch und Serbisch umfasst, einschließlich der lateinischen und kyrillischen Schriftsysteme.';

  @override
  String get aboutCity => 'Über die Stadt';

  @override
  String appAuthor(int year) {
    return '© $year Andjelka Dzida';
  }

  @override
  String get appearance => 'Thema';

  @override
  String get appearanceSaveFailed =>
      'Das Thema konnte nicht gespeichert werden. Bitte erneut versuchen.';

  @override
  String get appLogo => 'Anwendungslogo';

  @override
  String get appTitle => 'VApp - Valjevo-Reiseführer';

  @override
  String get bugDescription => 'Fehlerbeschreibung';

  @override
  String get bugDescriptionLabel => 'Eingabefeld für Fehlerbeschreibung';

  @override
  String get bugReport => 'Fehlerberichtsformular';

  @override
  String get bugReportAttachment => 'Anhang (optional)';

  @override
  String get bugReportDetails => 'Problem beschreiben';

  @override
  String get bugReportDeviceDetails => 'Geräteinformationen';

  @override
  String get bugReportDeviceNote => 'Diese Angaben werden automatisch erkannt.';

  @override
  String get bugReportIntro =>
      'Beschreiben Sie das Problem, damit wir die App verbessern können.';

  @override
  String get bugReportSent => 'Fehlerbericht erfolgreich gesendet.';

  @override
  String get bugTitle => 'Fehlerbezeichnung';

  @override
  String get bugTitleLabel => 'Eingabefeld für Fehlertitel';

  @override
  String buttonFor(Object label) {
    return 'Schaltfläche für $label';
  }

  @override
  String changeLanguageLabel(Object lang) {
    return 'Sprache ändern in $lang';
  }

  @override
  String get chooseLanguage => 'Sprache wählen';

  @override
  String get cityDay => 'Stadttag';

  @override
  String get cityDayDate => '20. März';

  @override
  String cityDensitySpoken(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Einwohner pro Quadratkilometer im Jahr $year';
  }

  @override
  String cityDensityValue(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Einw./km² ($year)';
  }

  @override
  String cityElevationSpoken(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Meter';
  }

  @override
  String cityElevationValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString m';
  }

  @override
  String get cityFactsTitle => 'Wichtige Fakten über Valjevo';

  @override
  String cityPopulationSpoken(int value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Einwohner im Jahr $year';
  }

  @override
  String cityPopulationValue(int value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ($year)';
  }

  @override
  String citySurfaceSpoken(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Hektar';
  }

  @override
  String citySurfaceValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ha';
  }

  @override
  String get close => 'Schließen';

  @override
  String get connectionProblem =>
      'Die Anfrage konnte nicht abgeschlossen werden. Überprüfen Sie Ihre Internetverbindung und versuchen Sie es erneut.';

  @override
  String get copyLink => 'Link kopieren';

  @override
  String get details => 'Details';

  @override
  String get deviceInfoNotAvailable => 'Nicht verfügbar';

  @override
  String get deviceInfoUnavailable =>
      'Einige Gerätedaten konnten nicht ermittelt werden und werden nicht im Bericht enthalten sein.';

  @override
  String get deviceModel => 'Gerätemodell';

  @override
  String get district => 'Bezirk';

  @override
  String get elevation => 'Höhe über dem Meeresspiegel';

  @override
  String get enterDescription =>
      'Bitte geben Sie eine Beschreibung des Problems ein.';

  @override
  String get enterTitle => 'Bitte geben Sie einen Titel für das Problem ein.';

  @override
  String get errorLoadingData =>
      'Beim Laden der Daten ist ein Fehler aufgetreten.';

  @override
  String get fileSelectionFailed =>
      'Die Datei konnte nicht angehängt werden. Bitte versuchen Sie es erneut.';

  @override
  String get fileUploadLabel => 'Datei-Upload-Button';

  @override
  String get getStarted => 'Loslegen';

  @override
  String get historyOfTheCity => 'Stadtgeschichte';

  @override
  String get homePage => 'Startseite';

  @override
  String get hotelImage => 'Hotelbild';

  @override
  String get hotels => 'HotelsPage';

  @override
  String image(Object name) {
    return 'Bild von $name';
  }

  @override
  String imageOfSight(Object name) {
    return 'Bild der Sehenswürdigkeit $name';
  }

  @override
  String get kolubaraDistrict => 'Bezirk Kolubara';

  @override
  String get languageMenu => 'Sprachmenü';

  @override
  String get legalPageUnavailable =>
      'Die Seite konnte nicht in einem Webbrowser geöffnet werden. Kopieren Sie den Link, um sie auf andere Weise zu öffnen.';

  @override
  String get legendOfTheCity => 'Legenden über den Namen der Stadt';

  @override
  String get linkCopied => 'Link kopiert';

  @override
  String get listView => 'Listenansicht';

  @override
  String get loading => 'Daten werden geladen, bitte warten...';

  @override
  String get map => 'Stadtplan von Valjevo';

  @override
  String get mapCredits => 'Kartencredits';

  @override
  String get mapPage => 'Stadtkarte';

  @override
  String get mapView => 'Kartenansicht';

  @override
  String get menu => 'Menü';

  @override
  String menuItem(Object item) {
    return 'Menüpunkt: $item';
  }

  @override
  String get moveMapDown => 'Karte nach unten bewegen';

  @override
  String get moveMapLeft => 'Karte nach links bewegen';

  @override
  String get moveMapRight => 'Karte nach rechts bewegen';

  @override
  String get moveMapUp => 'Karte nach oben bewegen';

  @override
  String get movePhotoDown => 'Foto nach unten bewegen';

  @override
  String get movePhotoLeft => 'Foto nach links bewegen';

  @override
  String get movePhotoRight => 'Foto nach rechts bewegen';

  @override
  String get movePhotoUp => 'Foto nach oben bewegen';

  @override
  String get navigationUnavailable =>
      'Es konnte keine Karten-App für die Navigation geöffnet werden.';

  @override
  String get networkSettingsFailed =>
      'Die Geräteeinstellungen konnten nicht geöffnet werden.';

  @override
  String get networkSettingsHint =>
      'Aktivieren Sie WLAN oder mobile Daten in den Geräteeinstellungen.';

  @override
  String get networkSettingsIosHint =>
      'Aktivieren Sie WLAN oder mobile Daten in den Einstellungen oder im Kontrollzentrum.';

  @override
  String get nextItem => 'Nächster Eintrag';

  @override
  String get nextPhoto => 'Nächstes Foto';

  @override
  String get noDataAvailable => 'Keine Daten verfügbar!';

  @override
  String get noFileSelected => 'Keine Datei ausgewählt';

  @override
  String get noInternetConnection => 'Keine Internetverbindung!';

  @override
  String get ok => 'OK';

  @override
  String get openAboutDialog => 'Öffnen Sie den Info-Dialog.';

  @override
  String get openInBrowserMessage =>
      'Sie verlassen die App und öffnen diese Seite in Ihrem Webbrowser:';

  @override
  String get openInBrowserTitle => 'Im Browser öffnen?';

  @override
  String get openLink => 'Öffnen';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get operatingSystem => 'Betriebssystem';

  @override
  String get osVersion => 'Betriebssystemversion';

  @override
  String get parks => 'Parks';

  @override
  String get pauseReading => 'Vorlesen pausieren';

  @override
  String get photoSource => 'Quelle der Fotos';

  @override
  String get population => 'Bevölkerung';

  @override
  String get populationDensity => 'Bevölkerungsdichte';

  @override
  String positionInList(int current, int total) {
    return '$current von $total';
  }

  @override
  String get previousItem => 'Vorheriger Eintrag';

  @override
  String get previousPhoto => 'Vorheriges Foto';

  @override
  String get privacyPolicy => 'Datenschutzrichtlinie';

  @override
  String readCityFact(String fact) {
    return '$fact vorlesen';
  }

  @override
  String get removeAttachment => 'Anhang entfernen';

  @override
  String get resetMap => 'Karte zurücksetzen';

  @override
  String get resetZoom => 'Zoom zurücksetzen';

  @override
  String get restaurantImage => 'Restaurantbild';

  @override
  String get restaurants => 'RestaurantsPage';

  @override
  String get restaurantsAndHotels => 'HotelsPage & RestaurantsPage';

  @override
  String get resumeReading => 'Vorlesen fortsetzen';

  @override
  String get retryConnection => 'Erneut versuchen';

  @override
  String get retryImage => 'Bild erneut laden';

  @override
  String get saint => 'Tag des Stadtpatrons';

  @override
  String get saintName => 'Heilige Dreifaltigkeit (Pfingsten)';

  @override
  String selectLanguageLabel(Object lang) {
    return '$lang auswählen';
  }

  @override
  String get settings => 'Einstellungen';

  @override
  String get sights => 'Sehenswürdigkeiten';

  @override
  String get song =>
      'Wenn du in irgendeine Stadt kommst\n\nUnd in irgendeine Stadt kommt man sehr spät\n\nWenn du sehr spät in irgendeine Stadt kommst\n\nWenn diese Stadt zufällig Valjevo ist...';

  @override
  String get songAuthor =>
      'Matija Bećković - \"Wenn du in irgendeine Stadt kommst\"';

  @override
  String get speechUnavailable =>
      'Sprachausgabe nicht verfügbar. Überprüfen Sie die Einstellungen der Sprachausgabe auf Ihrem Gerät.';

  @override
  String get sportFields => 'Sportplätze';

  @override
  String get sportRecreation => 'Sport & Erholung';

  @override
  String starCount(num numberOfStars) {
    String _temp0 = intl.Intl.pluralLogic(
      numberOfStars,
      locale: localeName,
      other: '$numberOfStars Sterne',
      one: '1 Stern',
    );
    return '$_temp0';
  }

  @override
  String get startNavigation => 'Navigation starten';

  @override
  String get stopReading => 'Vorlesen stoppen';

  @override
  String get submissionFailed => 'Fehler beim Einreichen des Fehlerberichts...';

  @override
  String get submit => 'Einreichen';

  @override
  String get surface => 'Fläche';

  @override
  String get tapToHearHistory => 'Stadtgeschichte vorlesen';

  @override
  String get tapToHearLegend => 'Stadtlegende vorlesen';

  @override
  String get tapToHearParkDetails => 'Details zum Park vorlesen';

  @override
  String get tapToHearSightDetails => 'Details zur Sehenswürdigkeit vorlesen';

  @override
  String get tapToHearSightName =>
      'Berühren, um den Namen der Sehenswürdigkeit zu hören';

  @override
  String get tapToHearSportDetails => 'Details zum Sportplatz vorlesen';

  @override
  String get tapToNavigateToHotel =>
      'Tippen Sie hier, um zum Hotel zu navigieren.';

  @override
  String get tapToNavigateToPark =>
      'Tippen Sie hier, um zum Park zu navigieren.';

  @override
  String get tapToNavigateToRestaurant =>
      'Tippen Sie hier, um zum Restaurant zu navigieren.';

  @override
  String get tapToNavigateToSight =>
      'Tippen Sie hier, um zur Sehenswürdigkeit zu navigieren.';

  @override
  String get tapToNavigateToSportField =>
      'Tippen Sie hier, um zum Sportplatz zu navigieren.';

  @override
  String tapToOpen(Object item) {
    return 'Tippen, um $item zu öffnen';
  }

  @override
  String tapToSeeSightDetails(Object name) {
    return 'Um weitere Informationen zu der Sehenswürdigkeit namens $name zu sehen, tippen Sie einfach darauf.';
  }

  @override
  String get tapToViewPark => 'Tippen, um Details zum Park anzuzeigen.';

  @override
  String get tapToViewSport => 'Tippen, um Details zum Sportplatz anzuzeigen.';

  @override
  String get termsOfUse => 'Nutzungsbedingungen';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeSystem => 'Systemeinstellung verwenden';

  @override
  String get uploadFile => 'Datei hochladen';

  @override
  String get valjevoCityImage => 'Bild der Stadt Valjevo';

  @override
  String get website => 'Webseite';

  @override
  String get zoomIn => 'Vergrößern';

  @override
  String get zoomOut => 'Verkleinern';
}
