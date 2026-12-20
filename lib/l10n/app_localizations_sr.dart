// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get aboutApp => 'O aplikaciji';

  @override
  String get aboutAppAccessibility =>
      'Pristupačnost: Posvećeni smo tome da našu aplikaciju učinimo dostupnom svima, uključujući korisnike sa invaliditetom. Naša aplikacija sadrži funkcije kao što su podrška za čitače ekrana i prilagodljive veličine teksta.';

  @override
  String get aboutAppDescription =>
      'Istražite bez napora uz VApp - Vodič kroz Valjevo, vašeg džepnog stručnjaka za putovanja. Zaronite u suštinu svake destinacije sa detaljnim vodičima za znamenitosti, hotele, restorane, parkove i sportske objekte. Navigacija je jednostavna, a uz bogate narative o vašem okruženju svako putovanje postaje doživljaj za pamćenje. Dizajnirana za pristupačnost, naša aplikacija osigurava besprekorno iskustvo za sve putnike. Krenite na put otkrića i dozvolite nam da vas vodimo do čuda sveta, sve iz dlana vaše ruke.';

  @override
  String get aboutAppLocalization =>
      'Lokalizacija: Naša aplikacija je dizajnirana za globalnu dostupnost, nudeći višejezičnu podršku koja obuhvata engleski, nemački i srpski jezik, uključujući i latinično i ćirilično pismo.';

  @override
  String get aboutCity => 'O gradu';

  @override
  String appAuthor(int year) {
    return '© $year Anđelka Džida';
  }

  @override
  String get appearance => 'Tema';

  @override
  String get appearanceSaveFailed =>
      'Nije moguće sačuvati temu. Pokušajte ponovo.';

  @override
  String get appLogo => 'Logo aplikacije';

  @override
  String get appTitle => 'VApp - Vodič kroz Valjevo';

  @override
  String get bugDescription => 'Opis greške';

  @override
  String get bugDescriptionLabel => 'Polje za unos opisa greške';

  @override
  String get bugReport => 'Formular za prijavu grešaka';

  @override
  String get bugReportAttachment => 'Prilog (opciono)';

  @override
  String get bugReportDetails => 'Opišite problem';

  @override
  String get bugReportDeviceDetails => 'Podaci o uređaju';

  @override
  String get bugReportDeviceNote => 'Ovi podaci se automatski prepoznaju.';

  @override
  String get bugReportIntro =>
      'Opišite problem kako bismo unapredili aplikaciju.';

  @override
  String get bugReportSent => 'Izveštaj o grešci uspešno poslat.';

  @override
  String get bugTitle => 'Naslov greške';

  @override
  String get bugTitleLabel => 'Polje za unos naslova greške';

  @override
  String buttonFor(Object label) {
    return 'Dugme za $label';
  }

  @override
  String changeLanguageLabel(Object lang) {
    return 'Promeni jezik na $lang';
  }

  @override
  String get chooseLanguage => 'Izaberite jezik';

  @override
  String get cityDay => 'Dan grada';

  @override
  String get cityDayDate => '20. mart';

  @override
  String cityDensitySpoken(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString stanovnika po kvadratnom kilometru $year. godine';
  }

  @override
  String cityDensityValue(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString st./km² ($year.)';
  }

  @override
  String cityElevationSpoken(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString metara';
  }

  @override
  String cityElevationValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString m';
  }

  @override
  String get cityFactsTitle => 'Osnovni podaci o Valjevu';

  @override
  String cityPopulationSpoken(int value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString stanovnika $year. godine';
  }

  @override
  String cityPopulationValue(int value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ($year.)';
  }

  @override
  String citySurfaceSpoken(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString hektara';
  }

  @override
  String citySurfaceValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ha';
  }

  @override
  String get close => 'Zatvori';

  @override
  String get connectionProblem =>
      'Zahtev nije moguće izvršiti. Proverite internet vezu i pokušajte ponovo.';

  @override
  String get copyLink => 'Kopiraj link';

  @override
  String get details => 'Detalji';

  @override
  String get deviceInfoNotAvailable => 'Nije dostupno';

  @override
  String get deviceInfoUnavailable =>
      'Neki podaci o uređaju nisu mogli biti utvrđeni i neće biti uključeni u izveštaj.';

  @override
  String get deviceModel => 'Model uređaja';

  @override
  String get district => 'Okrug';

  @override
  String get elevation => 'Nadmorska visina';

  @override
  String get enterDescription => 'Molimo unesite opis problema.';

  @override
  String get enterTitle => 'Molimo unesite naslov problema.';

  @override
  String get errorLoadingData =>
      'Došlo je do greške prilikom učitavanja podataka.';

  @override
  String get fileSelectionFailed =>
      'Nije moguće priložiti datoteku. Pokušajte ponovo.';

  @override
  String get fileUploadLabel => 'Dugme za otpremanje datoteke';

  @override
  String get getStarted => 'Počni';

  @override
  String get historyOfTheCity => 'Istorija grada';

  @override
  String get homePage => 'Početna';

  @override
  String get hotelImage => 'Slika hotela';

  @override
  String get hotels => 'Hoteli';

  @override
  String image(Object name) {
    return 'Slika $name';
  }

  @override
  String imageOfSight(Object name) {
    return 'Slika znamenitosti $name';
  }

  @override
  String get kolubaraDistrict => 'Kolubarski okrug';

  @override
  String get languageMenu => 'Meni za izbor jezika';

  @override
  String get legalPageUnavailable =>
      'Stranica nije mogla da se otvori u veb pregledaču. Kopirajte link da biste je otvorili na drugi način.';

  @override
  String get legendOfTheCity => 'Legende o imenu grada';

  @override
  String get linkCopied => 'Link je kopiran';

  @override
  String get listView => 'Prikaz liste';

  @override
  String get loading => 'Učitavanje podataka, molimo sačekajte...';

  @override
  String get map => 'Mapa grada Valjeva';

  @override
  String get mapCredits => 'Zasluge za mape';

  @override
  String get mapPage => 'Mapa grada';

  @override
  String get mapView => 'Prikaz mape';

  @override
  String get menu => 'Meni';

  @override
  String menuItem(Object item) {
    return 'Stavka menija: $item';
  }

  @override
  String get moveMapDown => 'Pomeri mapu nadole';

  @override
  String get moveMapLeft => 'Pomeri mapu nalevo';

  @override
  String get moveMapRight => 'Pomeri mapu nadesno';

  @override
  String get moveMapUp => 'Pomeri mapu nagore';

  @override
  String get movePhotoDown => 'Pomeri fotografiju nadole';

  @override
  String get movePhotoLeft => 'Pomeri fotografiju nalevo';

  @override
  String get movePhotoRight => 'Pomeri fotografiju nadesno';

  @override
  String get movePhotoUp => 'Pomeri fotografiju nagore';

  @override
  String get navigationUnavailable =>
      'Nije moguće otvoriti aplikaciju za mape radi navigacije.';

  @override
  String get networkSettingsFailed =>
      'Nije moguće otvoriti podešavanja uređaja.';

  @override
  String get networkSettingsHint =>
      'Uključite Wi-Fi ili mobilne podatke u podešavanjima uređaja.';

  @override
  String get networkSettingsIosHint =>
      'Uključite Wi-Fi ili mobilne podatke u Podešavanjima ili Kontrolnom centru.';

  @override
  String get nextItem => 'Sledeća stavka';

  @override
  String get nextPhoto => 'Sledeća fotografija';

  @override
  String get noDataAvailable => 'Podaci nisu dostupni!';

  @override
  String get noFileSelected => 'Nijedna datoteka nije odabrana';

  @override
  String get noInternetConnection => 'Nema internet konekcije!';

  @override
  String get ok => 'OK';

  @override
  String get openAboutDialog => 'Otvori dijalog o programu.';

  @override
  String get openInBrowserMessage =>
      'Napustićete aplikaciju i otvoriti ovu stranicu u veb pregledaču:';

  @override
  String get openInBrowserTitle => 'Otvoriti u pregledaču?';

  @override
  String get openLink => 'Otvori';

  @override
  String get openSettings => 'Otvori podešavanja';

  @override
  String get operatingSystem => 'Operativni sistem';

  @override
  String get osVersion => 'Verzija operativnog sistema';

  @override
  String get parks => 'Parkovi';

  @override
  String get pauseReading => 'Pauziraj čitanje';

  @override
  String get photoSource => 'Izvor fotografija';

  @override
  String get population => 'Broj stanovnika';

  @override
  String get populationDensity => 'Gustina naseljenosti';

  @override
  String positionInList(int current, int total) {
    return '$current od $total';
  }

  @override
  String get previousItem => 'Prethodna stavka';

  @override
  String get previousPhoto => 'Prethodna fotografija';

  @override
  String get privacyPolicy => 'Politika privatnosti';

  @override
  String readCityFact(String fact) {
    return 'Naglas pročitaj: $fact';
  }

  @override
  String get removeAttachment => 'Ukloni prilog';

  @override
  String get resetMap => 'Vrati mapu';

  @override
  String get resetZoom => 'Vrati uvećanje';

  @override
  String get restaurantImage => 'Slika restorana';

  @override
  String get restaurants => 'Restorani';

  @override
  String get restaurantsAndHotels => 'Hoteli i restorani';

  @override
  String get resumeReading => 'Nastavi čitanje';

  @override
  String get retryConnection => 'Pokušaj ponovo';

  @override
  String get retryImage => 'Ponovo učitaj sliku';

  @override
  String get saint => 'Slava grada';

  @override
  String get saintName => 'Trojice (Duhovi)';

  @override
  String selectLanguageLabel(Object lang) {
    return 'Izaberi $lang';
  }

  @override
  String get settings => 'Podešavanja';

  @override
  String get sights => 'Znamenitosti';

  @override
  String get song =>
      'Kad dođeš u bilo koji grad\n\nA u bilo koji grad se dolazi vrlo kasno\n\nKad dođeš vrlo kasno u bilo koji grad\n\nAko taj grad slučajno bude Valjevo...';

  @override
  String get songAuthor => 'Matija Bećković - \"Kad dođeš u bilo koji grad\"';

  @override
  String get speechUnavailable =>
      'Čitanje nije dostupno. Proverite podešavanja govora na uređaju.';

  @override
  String get sportFields => 'Sportski tereni';

  @override
  String get sportRecreation => 'Sport i rekreacija';

  @override
  String starCount(num numberOfStars) {
    String _temp0 = intl.Intl.pluralLogic(
      numberOfStars,
      locale: localeName,
      other: '$numberOfStars zvezdica',
      few: '$numberOfStars zvezdice',
      one: '$numberOfStars zvezdica',
    );
    return '$_temp0';
  }

  @override
  String get startNavigation => 'Pokreni navigaciju';

  @override
  String get stopReading => 'Zaustavi čitanje';

  @override
  String get submissionFailed => 'Nije uspelo slanje izveštaja o grešci...';

  @override
  String get submit => 'Pošalji';

  @override
  String get surface => 'Površina';

  @override
  String get tapToHearHistory => 'Pročitaj istoriju grada';

  @override
  String get tapToHearLegend => 'Pročitaj legendu o gradu';

  @override
  String get tapToHearParkDetails => 'Pročitaj detalje o parku';

  @override
  String get tapToHearSightDetails => 'Pročitaj detalje o znamenitosti';

  @override
  String get tapToHearSightName => 'Dodirnite da biste čuli naziv znamenitosti';

  @override
  String get tapToHearSportDetails => 'Pročitaj detalje o sportskom terenu';

  @override
  String get tapToNavigateToHotel => 'Dodirnite da biste navigirali do hotela.';

  @override
  String get tapToNavigateToPark => 'Dodirnite da biste navigirali do parka.';

  @override
  String get tapToNavigateToRestaurant =>
      'Dodirnite da biste navigirali do restorana.';

  @override
  String get tapToNavigateToSight =>
      'Dodirnite da biste navigirali do znamenitosti.';

  @override
  String get tapToNavigateToSportField =>
      'Dodirnite da biste navigirali do sportskog terena.';

  @override
  String tapToOpen(Object item) {
    return 'Dodirnite da biste otvorili $item';
  }

  @override
  String tapToSeeSightDetails(Object name) {
    return 'Da biste videli više informacija o znamenitosti pod imenom $name, jednostavno dodirnite.';
  }

  @override
  String get tapToViewPark => 'Dodirnite da vidite detalje parka.';

  @override
  String get tapToViewSport => 'Dodirnite da vidite detalje sportskog terena.';

  @override
  String get termsOfUse => 'Uslovi korišćenja';

  @override
  String get themeDark => 'Tamno';

  @override
  String get themeLight => 'Svetlo';

  @override
  String get themeSystem => 'Koristi sistemsko podešavanje';

  @override
  String get uploadFile => 'Otpremi datoteku';

  @override
  String get valjevoCityImage => 'Slika grada Valjeva';

  @override
  String get website => 'Veb-sajt';

  @override
  String get zoomIn => 'Uvećaj';

  @override
  String get zoomOut => 'Umanji';
}

/// The translations for Serbian, using the Cyrillic script (`sr_Cyrl`).
class AppLocalizationsSrCyrl extends AppLocalizationsSr {
  AppLocalizationsSrCyrl() : super('sr_Cyrl');

  @override
  String get aboutApp => 'О апликацији';

  @override
  String get aboutAppAccessibility =>
      'Приступачност: Посвећени смо томе да нашу апликацију учинимо доступном свима, укључујући кориснике са инвалидитетом. Наша апликација садржи функције као што су подршка за читаче екрана и прилагодљиве величине текста.';

  @override
  String get aboutAppDescription =>
      'Истражите без напора уз VApp - Водич кроз Ваљево, вашег џепног стручњака за путовања. Зароните у суштину сваке дестинације са детаљним водичима за знаменитости, хотеле, ресторане, паркове и спортске објекте. Навигација је једноставна, а уз богате наративе о вашем окружењу свако путовање постаје доживљај за памћење. Дизајнирана за приступачност, наша апликација осигурава беспрекорно искуство за све путнике. Крените на пут открића и дозволите нам да вас водимо до чуда света, све из длана ваше руке.';

  @override
  String get aboutAppLocalization =>
      'Локализација: Наша апликација је дизајнирана за глобалну доступност, нудећи вишејезичну подршку која обухвата енглески, немачки и српски језик, укључујући и латинично и ћирилично писмо.';

  @override
  String get aboutCity => 'О граду';

  @override
  String appAuthor(int year) {
    return '© $year Анђелка Џида';
  }

  @override
  String get appearance => 'Тема';

  @override
  String get appearanceSaveFailed =>
      'Није могуће сачувати тему. Покушајте поново.';

  @override
  String get appLogo => 'Лого апликације';

  @override
  String get appTitle => 'VApp - Водич кроз Ваљево';

  @override
  String get bugDescription => 'Опис грешке';

  @override
  String get bugDescriptionLabel => 'Поље за унос описа грешке';

  @override
  String get bugReport => 'Формулар за пријаву грешака';

  @override
  String get bugReportAttachment => 'Прилог (опционо)';

  @override
  String get bugReportDetails => 'Опишите проблем';

  @override
  String get bugReportDeviceDetails => 'Подаци о уређају';

  @override
  String get bugReportDeviceNote => 'Ови подаци се аутоматски препознају.';

  @override
  String get bugReportIntro =>
      'Опишите проблем како бисмо унапредили апликацију.';

  @override
  String get bugReportSent => 'Извештај о грешци успешно послат.';

  @override
  String get bugTitle => 'Наслов грешке';

  @override
  String get bugTitleLabel => 'Поље за унос наслова грешке';

  @override
  String buttonFor(Object label) {
    return 'Дугме за $label';
  }

  @override
  String changeLanguageLabel(Object lang) {
    return 'Промени језик на $lang';
  }

  @override
  String get chooseLanguage => 'Изаберите језик';

  @override
  String get cityDay => 'Дан града';

  @override
  String get cityDayDate => '20. март';

  @override
  String cityDensitySpoken(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString становника по квадратном километру $year. године';
  }

  @override
  String cityDensityValue(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ст./км² ($year.)';
  }

  @override
  String cityElevationSpoken(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString метара';
  }

  @override
  String cityElevationValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString м';
  }

  @override
  String get cityFactsTitle => 'Основни подаци о Ваљеву';

  @override
  String cityPopulationSpoken(int value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString становника $year. године';
  }

  @override
  String cityPopulationValue(int value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ($year.)';
  }

  @override
  String citySurfaceSpoken(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString хектара';
  }

  @override
  String citySurfaceValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ха';
  }

  @override
  String get close => 'Затвори';

  @override
  String get connectionProblem =>
      'Захтев није могуће извршити. Проверите интернет везу и покушајте поново.';

  @override
  String get copyLink => 'Копирај линк';

  @override
  String get details => 'Детаљи';

  @override
  String get deviceInfoNotAvailable => 'Није доступно';

  @override
  String get deviceInfoUnavailable =>
      'Неки подаци о уређају нису могли бити утврђени и неће бити укључени у извештај.';

  @override
  String get deviceModel => 'Модел уређаја';

  @override
  String get district => 'Округ';

  @override
  String get elevation => 'Надморска висина';

  @override
  String get enterDescription => 'Молимо унесите опис проблема.';

  @override
  String get enterTitle => 'Молимо унесите наслов проблема.';

  @override
  String get errorLoadingData =>
      'Дошло је до грешке приликом учитавања података.';

  @override
  String get fileSelectionFailed =>
      'Није могуће приложити датотеку. Покушајте поново.';

  @override
  String get fileUploadLabel => 'Дугме за отпремање датотеке';

  @override
  String get getStarted => 'Почни';

  @override
  String get historyOfTheCity => 'Историја града';

  @override
  String get homePage => 'Почетна';

  @override
  String get hotelImage => 'Слика хотела';

  @override
  String get hotels => 'Хотели';

  @override
  String image(Object name) {
    return 'Слика $name';
  }

  @override
  String imageOfSight(Object name) {
    return 'Слика знаменитости $name';
  }

  @override
  String get kolubaraDistrict => 'Колубарски округ';

  @override
  String get languageMenu => 'Мени за избор језика';

  @override
  String get legalPageUnavailable =>
      'Страница није могла да се отвори у веб прегледачу. Копирајте линк да бисте је отворили на други начин.';

  @override
  String get legendOfTheCity => 'Легенде о имену града';

  @override
  String get linkCopied => 'Линк је копиран';

  @override
  String get listView => 'Приказ листе';

  @override
  String get loading => 'Учитавање података, молимо сачекајте...';

  @override
  String get map => 'Мапа града Ваљева';

  @override
  String get mapCredits => 'Заслуге за мапе';

  @override
  String get mapPage => 'Мапа града';

  @override
  String get mapView => 'Приказ мапе';

  @override
  String get menu => 'Мени';

  @override
  String menuItem(Object item) {
    return 'Ставка менија: $item';
  }

  @override
  String get moveMapDown => 'Помери мапу надоле';

  @override
  String get moveMapLeft => 'Помери мапу налево';

  @override
  String get moveMapRight => 'Помери мапу надесно';

  @override
  String get moveMapUp => 'Помери мапу нагоре';

  @override
  String get movePhotoDown => 'Помери фотографију надоле';

  @override
  String get movePhotoLeft => 'Помери фотографију налево';

  @override
  String get movePhotoRight => 'Помери фотографију надесно';

  @override
  String get movePhotoUp => 'Помери фотографију нагоре';

  @override
  String get navigationUnavailable =>
      'Није могуће отворити апликацију за мапе ради навигације.';

  @override
  String get networkSettingsFailed =>
      'Није могуће отворити подешавања уређаја.';

  @override
  String get networkSettingsHint =>
      'Укључите Wi-Fi или мобилне податке у подешавањима уређаја.';

  @override
  String get networkSettingsIosHint =>
      'Укључите Wi-Fi или мобилне податке у Подешавањима или Контролном центру.';

  @override
  String get nextItem => 'Следећа ставка';

  @override
  String get nextPhoto => 'Следећа фотографија';

  @override
  String get noDataAvailable => 'Подаци нису доступни!';

  @override
  String get noFileSelected => 'Ниједна датотека није одабрана';

  @override
  String get noInternetConnection => 'Нема интернет конекције!';

  @override
  String get ok => 'ОК';

  @override
  String get openAboutDialog => 'Отвори дијалог о програму.';

  @override
  String get openInBrowserMessage =>
      'Напустићете апликацију и отворити ову страницу у веб прегледачу:';

  @override
  String get openInBrowserTitle => 'Отворити у прегледачу?';

  @override
  String get openLink => 'Отвори';

  @override
  String get openSettings => 'Отвори подешавања';

  @override
  String get operatingSystem => 'Оперативни систем';

  @override
  String get osVersion => 'Верзија оперативног система';

  @override
  String get parks => 'Паркови';

  @override
  String get pauseReading => 'Паузирај читање';

  @override
  String get photoSource => 'Извор фотографија';

  @override
  String get population => 'Број становника';

  @override
  String get populationDensity => 'Густина насељености';

  @override
  String positionInList(int current, int total) {
    return '$current од $total';
  }

  @override
  String get previousItem => 'Претходна ставка';

  @override
  String get previousPhoto => 'Претходна фотографија';

  @override
  String get privacyPolicy => 'Политика приватности';

  @override
  String readCityFact(String fact) {
    return 'Наглас прочитај: $fact';
  }

  @override
  String get removeAttachment => 'Уклони прилог';

  @override
  String get resetMap => 'Врати мапу';

  @override
  String get resetZoom => 'Врати увећање';

  @override
  String get restaurantImage => 'Слика ресторана';

  @override
  String get restaurants => 'Ресторани';

  @override
  String get restaurantsAndHotels => 'Хотели и ресторани';

  @override
  String get resumeReading => 'Настави читање';

  @override
  String get retryConnection => 'Покушај поново';

  @override
  String get retryImage => 'Поново учитај слику';

  @override
  String get saint => 'Слава града';

  @override
  String get saintName => 'Тројице (Духови)';

  @override
  String selectLanguageLabel(Object lang) {
    return 'Изабери $lang';
  }

  @override
  String get settings => 'Подешавања';

  @override
  String get sights => 'Знаменитости';

  @override
  String get song =>
      'Кад дођеш у било који град\n\nА у било који град се долази врло касно\n\nКад дођеш врло касно у било који град\n\nАко тај град случајно буде Ваљево...';

  @override
  String get songAuthor => 'Матија Бећковић - \"Кад дођеш у било који град\"';

  @override
  String get speechUnavailable =>
      'Читање није доступно. Проверите подешавања говора на уређају.';

  @override
  String get sportFields => 'Спортски терени';

  @override
  String get sportRecreation => 'Спорт и рекреација';

  @override
  String starCount(num numberOfStars) {
    String _temp0 = intl.Intl.pluralLogic(
      numberOfStars,
      locale: localeName,
      other: '$numberOfStars звездица',
      few: '$numberOfStars звездице',
      one: '$numberOfStars звездица',
    );
    return '$_temp0';
  }

  @override
  String get startNavigation => 'Покрени навигацију';

  @override
  String get stopReading => 'Заустави читање';

  @override
  String get submissionFailed => 'Није успело слање извештаја о грешци...';

  @override
  String get submit => 'Пошаљи';

  @override
  String get surface => 'Површина';

  @override
  String get tapToHearHistory => 'Прочитај историју града';

  @override
  String get tapToHearLegend => 'Прочитај легенду о граду';

  @override
  String get tapToHearParkDetails => 'Прочитај детаље о парку';

  @override
  String get tapToHearSightDetails => 'Прочитај детаље о знаменитости';

  @override
  String get tapToHearSightName => 'Додирните да бисте чули назив знаменитости';

  @override
  String get tapToHearSportDetails => 'Прочитај детаље о спортском терену';

  @override
  String get tapToNavigateToHotel => 'Додирните да бисте навигирали до хотела.';

  @override
  String get tapToNavigateToPark => 'Додирните да бисте навигирали до парка.';

  @override
  String get tapToNavigateToRestaurant =>
      'Додирните да бисте навигирали до ресторана.';

  @override
  String get tapToNavigateToSight =>
      'Додирните да бисте навигирали до знаменитости.';

  @override
  String get tapToNavigateToSportField =>
      'Додирните да бисте навигирали до спортског терена.';

  @override
  String tapToOpen(Object item) {
    return 'Додирните да бисте отворили $item';
  }

  @override
  String tapToSeeSightDetails(Object name) {
    return 'Да бисте видели више информација о знаменитости под именом $name, једноставно додирните.';
  }

  @override
  String get tapToViewPark => 'Додирните да видите детаље парка.';

  @override
  String get tapToViewSport => 'Додирните да видите детаље спортског терена.';

  @override
  String get termsOfUse => 'Услови коришћења';

  @override
  String get themeDark => 'Тамно';

  @override
  String get themeLight => 'Светло';

  @override
  String get themeSystem => 'Користи системско подешавање';

  @override
  String get uploadFile => 'Отпреми датотеку';

  @override
  String get valjevoCityImage => 'Слика града Ваљева';

  @override
  String get website => 'Веб-сајт';

  @override
  String get zoomIn => 'Увећај';

  @override
  String get zoomOut => 'Умањи';
}

/// The translations for Serbian, using the Latin script (`sr_Latn`).
class AppLocalizationsSrLatn extends AppLocalizationsSr {
  AppLocalizationsSrLatn() : super('sr_Latn');

  @override
  String get aboutApp => 'O aplikaciji';

  @override
  String get aboutAppAccessibility =>
      'Pristupačnost: Posvećeni smo tome da našu aplikaciju učinimo dostupnom svima, uključujući korisnike sa invaliditetom. Naša aplikacija sadrži funkcije kao što su podrška za čitače ekrana i prilagodljive veličine teksta.';

  @override
  String get aboutAppDescription =>
      'Istražite bez napora uz VApp - Vodič kroz Valjevo, vašeg džepnog stručnjaka za putovanja. Zaronite u suštinu svake destinacije sa detaljnim vodičima za znamenitosti, hotele, restorane, parkove i sportske objekte. Navigacija je jednostavna, a uz bogate narative o vašem okruženju svako putovanje postaje doživljaj za pamćenje. Dizajnirana za pristupačnost, naša aplikacija osigurava besprekorno iskustvo za sve putnike. Krenite na put otkrića i dozvolite nam da vas vodimo do čuda sveta, sve iz dlana vaše ruke.';

  @override
  String get aboutAppLocalization =>
      'Lokalizacija: Naša aplikacija je dizajnirana za globalnu dostupnost, nudeći višejezičnu podršku koja obuhvata engleski, nemački i srpski jezik, uključujući i latinično i ćirilično pismo.';

  @override
  String get aboutCity => 'O gradu';

  @override
  String appAuthor(int year) {
    return '© $year Anđelka Džida';
  }

  @override
  String get appearance => 'Tema';

  @override
  String get appearanceSaveFailed =>
      'Nije moguće sačuvati temu. Pokušajte ponovo.';

  @override
  String get appLogo => 'Logo aplikacije';

  @override
  String get appTitle => 'VApp - Vodič kroz Valjevo';

  @override
  String get bugDescription => 'Opis greške';

  @override
  String get bugDescriptionLabel => 'Polje za unos opisa greške';

  @override
  String get bugReport => 'Formular za prijavu grešaka';

  @override
  String get bugReportAttachment => 'Prilog (opciono)';

  @override
  String get bugReportDetails => 'Opišite problem';

  @override
  String get bugReportDeviceDetails => 'Podaci o uređaju';

  @override
  String get bugReportDeviceNote => 'Ovi podaci se automatski prepoznaju.';

  @override
  String get bugReportIntro =>
      'Opišite problem kako bismo unapredili aplikaciju.';

  @override
  String get bugReportSent => 'Izveštaj o grešci uspešno poslat.';

  @override
  String get bugTitle => 'Naslov greške';

  @override
  String get bugTitleLabel => 'Polje za unos naslova greške';

  @override
  String buttonFor(Object label) {
    return 'Dugme za $label';
  }

  @override
  String changeLanguageLabel(Object lang) {
    return 'Promeni jezik na $lang';
  }

  @override
  String get chooseLanguage => 'Izaberite jezik';

  @override
  String get cityDay => 'Dan grada';

  @override
  String get cityDayDate => '20. mart';

  @override
  String cityDensitySpoken(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString stanovnika po kvadratnom kilometru $year. godine';
  }

  @override
  String cityDensityValue(double value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString st./km² ($year.)';
  }

  @override
  String cityElevationSpoken(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString metara';
  }

  @override
  String cityElevationValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString m';
  }

  @override
  String get cityFactsTitle => 'Osnovni podaci o Valjevu';

  @override
  String cityPopulationSpoken(int value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString stanovnika $year. godine';
  }

  @override
  String cityPopulationValue(int value, int year) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ($year.)';
  }

  @override
  String citySurfaceSpoken(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString hektara';
  }

  @override
  String citySurfaceValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString ha';
  }

  @override
  String get close => 'Zatvori';

  @override
  String get connectionProblem =>
      'Zahtev nije moguće izvršiti. Proverite internet vezu i pokušajte ponovo.';

  @override
  String get copyLink => 'Kopiraj link';

  @override
  String get details => 'Detalji';

  @override
  String get deviceInfoNotAvailable => 'Nije dostupno';

  @override
  String get deviceInfoUnavailable =>
      'Neki podaci o uređaju nisu mogli biti utvrđeni i neće biti uključeni u izveštaj.';

  @override
  String get deviceModel => 'Model uređaja';

  @override
  String get district => 'Okrug';

  @override
  String get elevation => 'Nadmorska visina';

  @override
  String get enterDescription => 'Molimo unesite opis problema.';

  @override
  String get enterTitle => 'Molimo unesite naslov problema.';

  @override
  String get errorLoadingData =>
      'Došlo je do greške prilikom učitavanja podataka.';

  @override
  String get fileSelectionFailed =>
      'Nije moguće priložiti datoteku. Pokušajte ponovo.';

  @override
  String get fileUploadLabel => 'Dugme za otpremanje datoteke';

  @override
  String get getStarted => 'Počni';

  @override
  String get historyOfTheCity => 'Istorija grada';

  @override
  String get homePage => 'Početna';

  @override
  String get hotelImage => 'Slika hotela';

  @override
  String get hotels => 'Hoteli';

  @override
  String image(Object name) {
    return 'Slika $name';
  }

  @override
  String imageOfSight(Object name) {
    return 'Slika znamenitosti $name';
  }

  @override
  String get kolubaraDistrict => 'Kolubarski okrug';

  @override
  String get languageMenu => 'Meni za izbor jezika';

  @override
  String get legalPageUnavailable =>
      'Stranica nije mogla da se otvori u veb pregledaču. Kopirajte link da biste je otvorili na drugi način.';

  @override
  String get legendOfTheCity => 'Legende o imenu grada';

  @override
  String get linkCopied => 'Link je kopiran';

  @override
  String get listView => 'Prikaz liste';

  @override
  String get loading => 'Učitavanje podataka, molimo sačekajte...';

  @override
  String get map => 'Mapa grada Valjeva';

  @override
  String get mapCredits => 'Zasluge za mape';

  @override
  String get mapPage => 'Mapa grada';

  @override
  String get mapView => 'Prikaz mape';

  @override
  String get menu => 'Meni';

  @override
  String menuItem(Object item) {
    return 'Stavka menija: $item';
  }

  @override
  String get moveMapDown => 'Pomeri mapu nadole';

  @override
  String get moveMapLeft => 'Pomeri mapu nalevo';

  @override
  String get moveMapRight => 'Pomeri mapu nadesno';

  @override
  String get moveMapUp => 'Pomeri mapu nagore';

  @override
  String get movePhotoDown => 'Pomeri fotografiju nadole';

  @override
  String get movePhotoLeft => 'Pomeri fotografiju nalevo';

  @override
  String get movePhotoRight => 'Pomeri fotografiju nadesno';

  @override
  String get movePhotoUp => 'Pomeri fotografiju nagore';

  @override
  String get navigationUnavailable =>
      'Nije moguće otvoriti aplikaciju za mape radi navigacije.';

  @override
  String get networkSettingsFailed =>
      'Nije moguće otvoriti podešavanja uređaja.';

  @override
  String get networkSettingsHint =>
      'Uključite Wi-Fi ili mobilne podatke u podešavanjima uređaja.';

  @override
  String get networkSettingsIosHint =>
      'Uključite Wi-Fi ili mobilne podatke u Podešavanjima ili Kontrolnom centru.';

  @override
  String get nextItem => 'Sledeća stavka';

  @override
  String get nextPhoto => 'Sledeća fotografija';

  @override
  String get noDataAvailable => 'Podaci nisu dostupni!';

  @override
  String get noFileSelected => 'Nijedna datoteka nije odabrana';

  @override
  String get noInternetConnection => 'Nema internet konekcije!';

  @override
  String get ok => 'OK';

  @override
  String get openAboutDialog => 'Otvori dijalog o programu.';

  @override
  String get openInBrowserMessage =>
      'Napustićete aplikaciju i otvoriti ovu stranicu u veb pregledaču:';

  @override
  String get openInBrowserTitle => 'Otvoriti u pregledaču?';

  @override
  String get openLink => 'Otvori';

  @override
  String get openSettings => 'Otvori podešavanja';

  @override
  String get operatingSystem => 'Operativni sistem';

  @override
  String get osVersion => 'Verzija operativnog sistema';

  @override
  String get parks => 'Parkovi';

  @override
  String get pauseReading => 'Pauziraj čitanje';

  @override
  String get photoSource => 'Izvor fotografija';

  @override
  String get population => 'Broj stanovnika';

  @override
  String get populationDensity => 'Gustina naseljenosti';

  @override
  String positionInList(int current, int total) {
    return '$current od $total';
  }

  @override
  String get previousItem => 'Prethodna stavka';

  @override
  String get previousPhoto => 'Prethodna fotografija';

  @override
  String get privacyPolicy => 'Politika privatnosti';

  @override
  String readCityFact(String fact) {
    return 'Naglas pročitaj: $fact';
  }

  @override
  String get removeAttachment => 'Ukloni prilog';

  @override
  String get resetMap => 'Vrati mapu';

  @override
  String get resetZoom => 'Vrati uvećanje';

  @override
  String get restaurantImage => 'Slika restorana';

  @override
  String get restaurants => 'Restorani';

  @override
  String get restaurantsAndHotels => 'Hoteli i restorani';

  @override
  String get resumeReading => 'Nastavi čitanje';

  @override
  String get retryConnection => 'Pokušaj ponovo';

  @override
  String get retryImage => 'Ponovo učitaj sliku';

  @override
  String get saint => 'Slava grada';

  @override
  String get saintName => 'Trojice (Duhovi)';

  @override
  String selectLanguageLabel(Object lang) {
    return 'Izaberi $lang';
  }

  @override
  String get settings => 'Podešavanja';

  @override
  String get sights => 'Znamenitosti';

  @override
  String get song =>
      'Kad dođeš u bilo koji grad\n\nA u bilo koji grad se dolazi vrlo kasno\n\nKad dođeš vrlo kasno u bilo koji grad\n\nAko taj grad slučajno bude Valjevo...';

  @override
  String get songAuthor => 'Matija Bećković - \"Kad dođeš u bilo koji grad\"';

  @override
  String get speechUnavailable =>
      'Čitanje nije dostupno. Proverite podešavanja govora na uređaju.';

  @override
  String get sportFields => 'Sportski tereni';

  @override
  String get sportRecreation => 'Sport i rekreacija';

  @override
  String starCount(num numberOfStars) {
    String _temp0 = intl.Intl.pluralLogic(
      numberOfStars,
      locale: localeName,
      other: '$numberOfStars zvezdica',
      few: '$numberOfStars zvezdice',
      one: '$numberOfStars zvezdica',
    );
    return '$_temp0';
  }

  @override
  String get startNavigation => 'Pokreni navigaciju';

  @override
  String get stopReading => 'Zaustavi čitanje';

  @override
  String get submissionFailed => 'Nije uspelo slanje izveštaja o grešci...';

  @override
  String get submit => 'Pošalji';

  @override
  String get surface => 'Površina';

  @override
  String get tapToHearHistory => 'Pročitaj istoriju grada';

  @override
  String get tapToHearLegend => 'Pročitaj legendu o gradu';

  @override
  String get tapToHearParkDetails => 'Pročitaj detalje o parku';

  @override
  String get tapToHearSightDetails => 'Pročitaj detalje o znamenitosti';

  @override
  String get tapToHearSightName => 'Dodirnite da biste čuli naziv znamenitosti';

  @override
  String get tapToHearSportDetails => 'Pročitaj detalje o sportskom terenu';

  @override
  String get tapToNavigateToHotel => 'Dodirnite da biste navigirali do hotela.';

  @override
  String get tapToNavigateToPark => 'Dodirnite da biste navigirali do parka.';

  @override
  String get tapToNavigateToRestaurant =>
      'Dodirnite da biste navigirali do restorana.';

  @override
  String get tapToNavigateToSight =>
      'Dodirnite da biste navigirali do znamenitosti.';

  @override
  String get tapToNavigateToSportField =>
      'Dodirnite da biste navigirali do sportskog terena.';

  @override
  String tapToOpen(Object item) {
    return 'Dodirnite da biste otvorili $item';
  }

  @override
  String tapToSeeSightDetails(Object name) {
    return 'Da biste videli više informacija o znamenitosti pod imenom $name, jednostavno dodirnite.';
  }

  @override
  String get tapToViewPark => 'Dodirnite da vidite detalje parka.';

  @override
  String get tapToViewSport => 'Dodirnite da vidite detalje sportskog terena.';

  @override
  String get termsOfUse => 'Uslovi korišćenja';

  @override
  String get themeDark => 'Tamno';

  @override
  String get themeLight => 'Svetlo';

  @override
  String get themeSystem => 'Koristi sistemsko podešavanje';

  @override
  String get uploadFile => 'Otpremi datoteku';

  @override
  String get valjevoCityImage => 'Slika grada Valjeva';

  @override
  String get website => 'Veb-sajt';

  @override
  String get zoomIn => 'Uvećaj';

  @override
  String get zoomOut => 'Umanji';
}
