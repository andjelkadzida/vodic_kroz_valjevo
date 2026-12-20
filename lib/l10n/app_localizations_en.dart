// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aboutApp => 'About the application';

  @override
  String get aboutAppAccessibility =>
      'Accessibility: We are committed to ensuring our app is accessible to everyone, including users with disabilities. Our app includes features such as screen reader support and adjustable text sizes.';

  @override
  String get aboutAppDescription =>
      'Explore effortlessly with VApp - Valjevo Tour Guide, your pocket-sized travel expert. Dive into the essence of each destination with detailed guides on sights, hotels, restaurants, parks, and sports facilities. Navigate with ease and listen to rich narratives about your surroundings, making every journey an immersive experience. Designed for accessibility, our app ensures a seamless experience for all travelers. Embark on a journey of discovery and let us guide you to the wonders of the world, all from the palm of your hand.';

  @override
  String get aboutAppLocalization =>
      'Localization: Our application is designed for global accessibility, offering multilingual support that encompasses English, German, and Serbian, inclusive of both Latin and Cyrillic scripts.';

  @override
  String get aboutCity => 'About the city';

  @override
  String appAuthor(int year) {
    return '© $year Andjelka Dzida';
  }

  @override
  String get appearance => 'Theme';

  @override
  String get appearanceSaveFailed => 'Could not save theme. Please try again.';

  @override
  String get appLogo => 'Application Logo';

  @override
  String get appTitle => 'VApp - Valjevo tour guide';

  @override
  String get bugDescription => 'Bug Description';

  @override
  String get bugDescriptionLabel => 'Bug description input field';

  @override
  String get bugReport => 'Bug Report Form';

  @override
  String get bugReportAttachment => 'Attachment (optional)';

  @override
  String get bugReportDetails => 'Describe the issue';

  @override
  String get bugReportDeviceDetails => 'Device details';

  @override
  String get bugReportDeviceNote => 'These details are detected automatically.';

  @override
  String get bugReportIntro =>
      'Tell us what went wrong so we can improve the app.';

  @override
  String get bugReportSent => 'Bug report successfully sent.';

  @override
  String get bugTitle => 'Bug Title';

  @override
  String get bugTitleLabel => 'Bug title input field';

  @override
  String buttonFor(Object label) {
    return 'Button for $label';
  }

  @override
  String changeLanguageLabel(Object lang) {
    return 'Change language to $lang';
  }

  @override
  String get chooseLanguage => 'Select language';

  @override
  String get cityDay => 'City Day';

  @override
  String get cityDayDate => 'March 20';

  @override
  String cityDensitySpoken(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString people per square kilometer in $year';
  }

  @override
  String cityDensityValue(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString people/km² ($year)';
  }

  @override
  String cityElevationSpoken(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString meters';
  }

  @override
  String cityElevationValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString m';
  }

  @override
  String get cityFactsTitle => 'Key facts about Valjevo';

  @override
  String cityPopulationSpoken(int value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString people in $year';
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

    return '$valueString hectares';
  }

  @override
  String citySurfaceValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ha';
  }

  @override
  String get close => 'Close';

  @override
  String get connectionProblem =>
      'Unable to complete the request. Check your internet connection and try again.';

  @override
  String get copyLink => 'Copy link';

  @override
  String get details => 'Details';

  @override
  String get deviceInfoNotAvailable => 'Not available';

  @override
  String get deviceInfoUnavailable =>
      'Some device details could not be detected and will not be included in the report.';

  @override
  String get deviceModel => 'Device Model';

  @override
  String get district => 'District';

  @override
  String get elevation => 'Elevation above sea level';

  @override
  String get enterDescription => 'Please enter a description of the issue.';

  @override
  String get enterTitle => 'Please enter a title for the issue.';

  @override
  String get errorLoadingData => 'An error occurred while loading data.';

  @override
  String get fileSelectionFailed =>
      'Could not attach the file. Please try again.';

  @override
  String get fileUploadLabel => 'File upload button';

  @override
  String get getStarted => 'Get Started';

  @override
  String get historyOfTheCity => 'City History';

  @override
  String get homePage => 'Home';

  @override
  String get hotelImage => 'Hotel image';

  @override
  String get hotels => 'HotelsPage';

  @override
  String image(Object name) {
    return 'Image of $name';
  }

  @override
  String imageOfSight(Object name) {
    return 'Image of sight $name';
  }

  @override
  String get kolubaraDistrict => 'Kolubara District';

  @override
  String get languageMenu => 'Language menu';

  @override
  String get legalPageUnavailable =>
      'The page could not be opened in a web browser. Copy the link to open it another way.';

  @override
  String get legendOfTheCity => 'Legends about the name of the city';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get listView => 'List view';

  @override
  String get loading => 'Loading data, please wait...';

  @override
  String get map => 'Map of the city of Valjevo';

  @override
  String get mapCredits => 'Map Credits';

  @override
  String get mapPage => 'City map';

  @override
  String get mapView => 'Map view';

  @override
  String get menu => 'Menu';

  @override
  String menuItem(Object item) {
    return 'Menu Item: $item';
  }

  @override
  String get moveMapDown => 'Move map down';

  @override
  String get moveMapLeft => 'Move map left';

  @override
  String get moveMapRight => 'Move map right';

  @override
  String get moveMapUp => 'Move map up';

  @override
  String get movePhotoDown => 'Move photo down';

  @override
  String get movePhotoLeft => 'Move photo left';

  @override
  String get movePhotoRight => 'Move photo right';

  @override
  String get movePhotoUp => 'Move photo up';

  @override
  String get navigationUnavailable =>
      'Could not open a maps app for directions.';

  @override
  String get networkSettingsFailed => 'Could not open device settings.';

  @override
  String get networkSettingsHint =>
      'Turn on Wi-Fi or mobile data in your device settings.';

  @override
  String get networkSettingsIosHint =>
      'Turn on Wi-Fi or mobile data in Settings or Control Center.';

  @override
  String get nextItem => 'Next item';

  @override
  String get nextPhoto => 'Next photo';

  @override
  String get noDataAvailable => 'No data available!';

  @override
  String get noFileSelected => 'No file selected';

  @override
  String get noInternetConnection => 'No Internet Connection!';

  @override
  String get ok => 'OK';

  @override
  String get openAboutDialog => 'Open about dialog.';

  @override
  String get openInBrowserMessage =>
      'You are about to leave the app and open this page in your web browser:';

  @override
  String get openInBrowserTitle => 'Open in browser?';

  @override
  String get openLink => 'Open';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get operatingSystem => 'Operating System';

  @override
  String get osVersion => 'Operating System Version';

  @override
  String get parks => 'Parks';

  @override
  String get pauseReading => 'Pause reading';

  @override
  String get photoSource => 'Source of the photos';

  @override
  String get population => 'Population';

  @override
  String get populationDensity => 'Population density';

  @override
  String positionInList(int current, int total) {
    return '$current of $total';
  }

  @override
  String get previousItem => 'Previous item';

  @override
  String get previousPhoto => 'Previous photo';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String readCityFact(String fact) {
    return 'Read $fact aloud';
  }

  @override
  String get removeAttachment => 'Remove attachment';

  @override
  String get resetMap => 'Reset map';

  @override
  String get resetZoom => 'Reset zoom';

  @override
  String get restaurantImage => 'Restaurant image';

  @override
  String get restaurants => 'RestaurantsPage';

  @override
  String get restaurantsAndHotels => 'HotelsPage & restaurants';

  @override
  String get resumeReading => 'Resume reading';

  @override
  String get retryConnection => 'Try again';

  @override
  String get retryImage => 'Retry loading image';

  @override
  String get saint => 'City Patron Saint Day';

  @override
  String get saintName => 'Holy Trinity (Pentecost)';

  @override
  String selectLanguageLabel(Object lang) {
    return 'Select $lang';
  }

  @override
  String get settings => 'Settings';

  @override
  String get sights => 'SightsPage';

  @override
  String get song =>
      'When you come to any city\n\nAnd one comes to any city very late\n\nWhen you come very late to any city\n\nIn case that city happens to be Valjevo...';

  @override
  String get songAuthor => 'Matija Bećković - \"When You Come to Any City\"';

  @override
  String get speechUnavailable =>
      'Speech is unavailable. Check your device\'s text-to-speech settings.';

  @override
  String get sportFields => 'Sport fields';

  @override
  String get sportRecreation => 'Sport & recreation';

  @override
  String starCount(num numberOfStars) {
    String _temp0 = intl.Intl.pluralLogic(
      numberOfStars,
      locale: localeName,
      other: '$numberOfStars stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get startNavigation => 'Start navigation';

  @override
  String get stopReading => 'Stop reading';

  @override
  String get submissionFailed => 'Failed to submit bug report...';

  @override
  String get submit => 'Submit';

  @override
  String get surface => 'Surface';

  @override
  String get tapToHearHistory => 'Read the city history aloud';

  @override
  String get tapToHearLegend => 'Read the city legend aloud';

  @override
  String get tapToHearParkDetails => 'Read park details aloud';

  @override
  String get tapToHearSightDetails => 'Read sight details aloud';

  @override
  String get tapToHearSightName => 'Touch to hear the name of the sight';

  @override
  String get tapToHearSportDetails => 'Read sports field details aloud';

  @override
  String get tapToNavigateToHotel => 'Tap to navigate to the hotel.';

  @override
  String get tapToNavigateToPark => 'Tap to navigate to the park.';

  @override
  String get tapToNavigateToRestaurant => 'Tap to navigate to the restaurant.';

  @override
  String get tapToNavigateToSight => 'Tap to navigate to the sight.';

  @override
  String get tapToNavigateToSportField =>
      'Tap to navigate to the sports field.';

  @override
  String tapToOpen(Object item) {
    return 'Tap to open $item';
  }

  @override
  String tapToSeeSightDetails(Object name) {
    return 'To view further information regarding the sight named $name, simply tap on it.';
  }

  @override
  String get tapToViewPark => 'Tap to view park\'s details.';

  @override
  String get tapToViewSport => 'Tap to view sport field\'s details.';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'Use system setting';

  @override
  String get uploadFile => 'Upload File';

  @override
  String get valjevoCityImage => 'Image of the city of Valjevo';

  @override
  String get website => 'Website';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';
}
