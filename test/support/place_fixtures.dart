import 'package:vodic_kroz_valjevo/data/data_mapper.dart';

typedef PlaceFixtureData = Map<Back4AppClass, List<Map<String, dynamic>>>;

const fixtureCounts = {
  Back4AppClass.sights: 12,
  Back4AppClass.sports: 3,
  Back4AppClass.parks: 3,
  Back4AppClass.hotels: 3,
  Back4AppClass.restaurants: 5,
  Back4AppClass.aboutCity: 4,
};

PlaceFixtureData makePlaceFixtures() => {
  for (final entry in fixtureCounts.entries)
    entry.key: List.generate(
      entry.value,
      (index) => _record(entry.key, index + 1),
    ),
};

Map<String, dynamic> _record(Back4AppClass collection, int id) {
  final name = DataMapper.className(collection);
  final data = <String, dynamic>{'id': id};
  for (final locale in DataMapper.supportedLocales) {
    final language = _language(locale);
    if (collection == Back4AppClass.aboutCity) {
      data['legend_title_$locale'] = '$name $id $language title';
      data['legend_description_$locale'] = '$name $id $language description';
      data['history_$locale'] = '$name $language history';
    } else {
      data['title_$locale'] = '$name $id $language title';
      if (collection == Back4AppClass.sights ||
          collection == Back4AppClass.sports ||
          collection == Back4AppClass.parks) {
        data['description_$locale'] = '$name $id $language description';
      }
    }
  }

  const images = [
    'images/appLogo.png',
    'images/backgroundAndCoverImages/homeImage.jpg',
    'images/backgroundAndCoverImages/background.jpg',
  ];
  if (collection == Back4AppClass.aboutCity) {
    data['about_city_image_path'] = images.first;
    return data;
  }
  data['latitude'] = 44.0 + id / 100;
  data['longitude'] = 19.0 + id / 100;
  switch (collection) {
    case Back4AppClass.sights:
      data.addAll({
        'sight_image_path': images[0],
        'sight_image_path2': images[1],
        'sight_image_path3': images[2],
      });
      break;
    case Back4AppClass.sports:
      data.addAll({
        'sport_image_path': images[0],
        'sport_image_path2': images[1],
        'sport_image_path3': images[2],
      });
      break;
    case Back4AppClass.parks:
      data.addAll({
        'park_image_path': images[0],
        'park_image_path2': images[1],
        'park_image_path3': images[2],
      });
      break;
    case Back4AppClass.hotels:
      data.addAll({
        'hotel_image_path': images[0],
        'hotel_image_path2': images[1],
        'website': 'https://example.test/hotel',
        'noStars': 3,
      });
      break;
    case Back4AppClass.restaurants:
      data.addAll({
        'restaurant_image_path': images[0],
        'restaurant_image_path2': images[1],
        'restaurant_images_resource': 'https://example.test/restaurant',
      });
      break;
    case Back4AppClass.aboutCity:
      break;
  }
  return data;
}

String _language(String locale) {
  switch (locale) {
    case 'en':
      return 'English';
    case 'de':
      return 'Deutsch';
    case 'sr':
      return 'Srpski';
    case 'sr_Cyrl':
      return 'Ћирилица';
    case 'sr_Latn':
      return 'Latinica č';
    default:
      throw ArgumentError.value(locale, 'locale');
  }
}
