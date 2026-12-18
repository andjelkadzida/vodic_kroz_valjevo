// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Valjevo Reiseleiter';

  @override
  String get homePage => 'Startseite';

  @override
  String get aboutCity => 'Über Stadt';

  @override
  String get sights => 'Sehenswürdigkeiten';

  @override
  String sightName(Object name) {
    return 'Name der Sehenswürdigkeit: $name';
  }

  @override
  String get sportRecreation => 'Sport & Erholung';

  @override
  String get restaurantsAndHotels => 'Hotels & Gaststätten';

  @override
  String get hotels => 'Hotels';

  @override
  String get close => 'Schließen';

  @override
  String get serbian => 'Serbisch (Latein)';

  @override
  String get serbianCyrl => 'Serbisch (Kyrillisch)';

  @override
  String get english => 'Englisch';

  @override
  String get german => 'Deutsch';

  @override
  String get museum => 'Museum';

  @override
  String get languageMenu => 'Sprachmenü';

  @override
  String get startNavigation => 'Navigation starten';

  @override
  String get tapToNavigateToPark =>
      'Tippen Sie hier, um zum Park zu navigieren.';

  @override
  String get tapToNavigateToSportField =>
      'Tippen Sie hier, um zum Sportplatz zu navigieren.';

  @override
  String get tapToNavigateToRestaurant =>
      'Tippen Sie hier, um zum Restaurant zu navigieren.';

  @override
  String get tapToNavigateToHotel =>
      'Tippen Sie hier, um zum Hotel zu navigieren.';

  @override
  String get tapToNavigateToSight =>
      'Tippen Sie hier, um zur Sehenswürdigkeit zu navigieren.';

  @override
  String get settings => 'Einstellungen';

  @override
  String get appearance => 'Thema';

  @override
  String get themeSystem => 'Systemeinstellung verwenden';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get appearanceSaveFailed =>
      'Das Thema konnte nicht gespeichert werden. Bitte erneut versuchen.';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get connectionProblem =>
      'Die Anfrage konnte nicht abgeschlossen werden. Überprüfen Sie Ihre Internetverbindung und versuchen Sie es erneut.';

  @override
  String get networkSettingsHint =>
      'Aktivieren Sie WLAN oder mobile Daten in den Geräteeinstellungen.';

  @override
  String get networkSettingsIosHint =>
      'Aktivieren Sie WLAN oder mobile Daten in den Einstellungen oder im Kontrollzentrum.';

  @override
  String get networkSettingsFailed =>
      'Die Geräteeinstellungen konnten nicht geöffnet werden.';

  @override
  String get retryConnection => 'Erneut versuchen';

  @override
  String image(Object name) {
    return 'Build von $name';
  }

  @override
  String get loading => 'Daten werden geladen, bitte warten...';

  @override
  String get errorLoadingData => 'Fehler beim Laden der Daten aufgetreten.';

  @override
  String get noDataAvailable => 'Keine Daten verfügbar!';

  @override
  String get tapToHearSightDetails => 'Details zur Sehenswürdigkeit vorlesen';

  @override
  String get tapToHearParkDetails => 'Details zum Park vorlesen';

  @override
  String get tapToHearSportDetails => 'Details zum Sportplatz vorlesen';

  @override
  String get tapToViewPark => 'Tippen, um Details zum Park anzuzeigen.';

  @override
  String get tapToViewSport => 'Tippen, um Details zum Sportfeld anzuzeigen.';

  @override
  String get tapToHearLegend => 'Stadtlegende vorlesen';

  @override
  String get tapToHearHistory => 'Stadtgeschichte vorlesen';

  @override
  String readCityFact(String fact) {
    return '$fact vorlesen';
  }

  @override
  String tapToSeeSightDetails(Object name) {
    return 'Um weitere Informationen zu der Sehenswürdigkeit namens $name zu sehen, tippen Sie einfach darauf.';
  }

  @override
  String get legendOfTheCity => 'Legenden über den Namen der Stadt';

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
  String get details => 'Details';

  @override
  String get hotelImage => 'Hotelbild';

  @override
  String get hotelName => 'Hotelname: ';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get restaurantName => 'Restaurantname: ';

  @override
  String get restaurantImage => 'Restaurantbuild';

  @override
  String get sportFields => 'Sportplätze';

  @override
  String get parks => 'Parks';

  @override
  String get valjevoCityImage => 'Bild der Stadt Valjevo';

  @override
  String get chooseLanguage => 'Sprache wählen';

  @override
  String get menu => 'Menü';

  @override
  String get getStarted => 'Loslegen';

  @override
  String get mapPage => 'Stadtkarte';

  @override
  String get map => 'Stadtplan von Valjevo';

  @override
  String get mapView => 'Kartenansicht';

  @override
  String get listView => 'Listenansicht';

  @override
  String get previousItem => 'Vorheriger Eintrag';

  @override
  String get nextItem => 'Nächster Eintrag';

  @override
  String get previousPhoto => 'Vorheriges Foto';

  @override
  String get nextPhoto => 'Nächstes Foto';

  @override
  String get zoomIn => 'Vergrößern';

  @override
  String get zoomOut => 'Verkleinern';

  @override
  String get resetZoom => 'Zoom zurücksetzen';

  @override
  String get movePhotoUp => 'Foto nach oben bewegen';

  @override
  String get movePhotoDown => 'Foto nach unten bewegen';

  @override
  String get movePhotoLeft => 'Foto nach links bewegen';

  @override
  String get movePhotoRight => 'Foto nach rechts bewegen';

  @override
  String get moveMapUp => 'Karte nach oben bewegen';

  @override
  String get moveMapDown => 'Karte nach unten bewegen';

  @override
  String get moveMapLeft => 'Karte nach links bewegen';

  @override
  String get moveMapRight => 'Karte nach rechts bewegen';

  @override
  String get resetMap => 'Karte zurücksetzen';

  @override
  String get stopReading => 'Vorlesen stoppen';

  @override
  String get pauseReading => 'Vorlesen pausieren';

  @override
  String get resumeReading => 'Vorlesen fortsetzen';

  @override
  String get speechUnavailable =>
      'Sprachausgabe nicht verfügbar. Überprüfen Sie die Einstellungen der Sprachausgabe auf Ihrem Gerät.';

  @override
  String get retryImage => 'Bild erneut laden';

  @override
  String positionInList(int current, int total) {
    return '$current von $total';
  }

  @override
  String get website => 'Webseite';

  @override
  String menuItem(Object item) {
    return 'Menüpunkt: $item';
  }

  @override
  String tapToOpen(Object item) {
    return 'Tippen, um zu öffnen $item';
  }

  @override
  String imageOfSight(Object name) {
    return 'Bild der Sehenswürdigkeit $name';
  }

  @override
  String get tapToHearSightName =>
      'Berühren, um den Namen der Sehenswürdigkeit zu hören';

  @override
  String get historyOfTheCity => 'Stadtgeschichte';

  @override
  String get song =>
      'Wenn du in irgendeine Stadt kommst\n\nUnd in irgendeine Stadt kommt man sehr spät\n\nWenn du sehr spät in irgendeine Stadt kommst\n\nWenn diese Stadt zufällig Valjevo ist...';

  @override
  String get bugReport => 'Fehlerberichtsformular';

  @override
  String get bugReportIntro =>
      'Beschreiben Sie das Problem, damit wir die App verbessern können.';

  @override
  String get bugReportDetails => 'Problem beschreiben';

  @override
  String get bugReportDeviceDetails => 'Geräteinformationen';

  @override
  String get bugReportDeviceNote => 'Diese Angaben werden automatisch erkannt.';

  @override
  String get bugReportAttachment => 'Anhang (optional)';

  @override
  String get removeAttachment => 'Anhang entfernen';

  @override
  String get bugTitle => 'Fehlerbezeichnung';

  @override
  String get bugDescription => 'Fehlerbeschreibung';

  @override
  String get operatingSystem => 'Betriebssystem';

  @override
  String get selectOS => 'Bitte wählen Sie ein Betriebssystem aus.';

  @override
  String get selectOSLabel => 'Drücken Sie, um das Betriebssystem auszuwählen.';

  @override
  String get deviceModel => 'Gerätemodell';

  @override
  String get osVersion => 'Betriebssystemversion';

  @override
  String get deviceInfoUnavailable =>
      'Einige Gerätedaten konnten nicht ermittelt werden und werden nicht im Bericht enthalten sein.';

  @override
  String get deviceInfoNotAvailable => 'Nicht verfügbar';

  @override
  String get uploadFile => 'Datei hochladen';

  @override
  String get submit => 'Einreichen';

  @override
  String get enterDescription =>
      'Bitte geben Sie eine Beschreibung des Problems ein.';

  @override
  String get enterTitle => 'Bitte geben Sie einen Titel für das Problem ein.';

  @override
  String get submissionFailed => 'Fehler beim Einreichen des Fehlerberichts...';

  @override
  String get noFileSelected => 'Keine Datei ausgewählt';

  @override
  String get bugTitleLabel => 'Eingabefeld für Fehlertitel';

  @override
  String get bugDescriptionLabel => 'Eingabefeld für Fehlerbeschreibung';

  @override
  String get osLabel => 'Betriebssystem-Dropdown';

  @override
  String get fileUploadLabel => 'Datei-Upload-Button';

  @override
  String changeLanguageLabel(Object lang) {
    return 'Sprache ändern in $lang';
  }

  @override
  String selectLanguageLabel(Object lang) {
    return 'Wähle $lang';
  }

  @override
  String get bugReportSent => 'Fehlerbericht erfolgreich gesendet.';

  @override
  String get ok => 'OK';

  @override
  String get photoSource => 'Quelle der Fotos';

  @override
  String get copyrightOfImages => 'Urheberrecht der Fotos';

  @override
  String get noInternetConnection => 'Keine Internetverbindung!';

  @override
  String get aboutApp => 'Über die App';

  @override
  String appAuthor(int year) {
    return '© $year Andjelka Dzida';
  }

  @override
  String get appLogo => 'Anwendungslogo';

  @override
  String get aboutAppLocalization =>
      'Lokalisierung: Unsere Anwendung ist für globale Zugänglichkeit konzipiert und bietet mehrsprachige Unterstützung, die Englisch, Deutsch und Serbisch umfasst, einschließlich der lateinischen und kyrillischen Schriftsysteme.';

  @override
  String get aboutAppAccessibility =>
      'Zugänglichkeit: Wir setzen uns dafür ein, unsere App für jeden zugänglich zu machen, einschließlich Nutzern mit Behinderungen. Unsere App beinhaltet Funktionen wie Screenreader-Unterstützung und anpassbare Textgrößen.';

  @override
  String get aboutAppDescription =>
      'Erkunden Sie mühelos mit VApp - Valjevo-Reiseführer, Ihrem Taschenreiseexperten. Tauchen Sie ein in das Wesen jedes Ziels mit detaillierten Führern zu Sehenswürdigkeiten, Hotels, Restaurants, Parks und Sportanlagen. Navigieren Sie mit Leichtigkeit und hören Sie sich reiche Erzählungen über Ihre Umgebung an, die jede Reise zu einem immersiven Erlebnis machen. Unsere App ist für Barrierefreiheit konzipiert und gewährleistet ein nahtloses Erlebnis für alle Reisenden. Begeben Sie sich auf eine Entdeckungsreise und lassen Sie sich von uns zu den Wundern der Welt führen, alles aus der Handfläche.';

  @override
  String get privacyPolicy => 'Datenschutzrichtlinie';

  @override
  String buttonFor(Object label) {
    return 'Taste für $label';
  }

  @override
  String get songAuthor =>
      'Matija Bećković - \'Wenn du in eine beliebige Stadt kommst\'';

  @override
  String get surface => 'Fläche';

  @override
  String get elevation => 'Höhe über dem Meeresspiegel';

  @override
  String get populationDensity => 'Bevölkerungsdichte';

  @override
  String get population => 'Bevölkerung';

  @override
  String citySurfaceValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ha';
  }

  @override
  String citySurfaceSpoken(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Hektar';
  }

  @override
  String cityElevationValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString m';
  }

  @override
  String cityElevationSpoken(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Meter';
  }

  @override
  String cityDensityValue(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Einw./km² ($year)';
  }

  @override
  String cityDensitySpoken(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Einwohner pro Quadratkilometer im Jahr $year';
  }

  @override
  String cityPopulationValue(int value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ($year)';
  }

  @override
  String cityPopulationSpoken(int value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Einwohner im Jahr $year';
  }

  @override
  String get district => 'Bezirk';

  @override
  String get cityDay => 'Stadttag';

  @override
  String get saint => 'Stadt Schutzpatron Tag';

  @override
  String get kolubaraDistrict => 'Kolubara Bezirk';

  @override
  String get saintName => 'Trojice (Duhovi)';

  @override
  String get indicator => 'Anzeige';

  @override
  String get cityFactsTitle => 'Wichtige Fakten über Valjevo';

  @override
  String get openAboutDialog => 'Öffnen Sie den Info-Dialog.';

  @override
  String get cityDayDate => '20. März';

  @override
  String get termsOfUse => 'Nutzungsbedingungen';

  @override
  String get mapCredits => 'Kartencredits';
}
