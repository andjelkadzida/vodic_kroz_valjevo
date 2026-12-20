import 'package:flutter_test/flutter_test.dart';
import 'package:vodic_kroz_valjevo/data/data_mapper.dart';

// These are the table names in the Back4App database. They must match the
// server exactly, so they are written out here on purpose: renaming a Dart
// class must never change them.
const _back4AppClassNames = {
  Back4AppClass.sights: 'Sights',
  Back4AppClass.sports: 'Sports',
  Back4AppClass.parks: 'Parks',
  Back4AppClass.hotels: 'Hotels',
  Back4AppClass.restaurants: 'Restaurants',
  Back4AppClass.aboutCity: 'AboutCity',
};

void main() {
  test('every collection uses its Back4App class name', () {
    expect(
      _back4AppClassNames.keys.toSet(),
      Back4AppClass.values.toSet(),
      reason: 'Add the Back4App class name of every new collection here',
    );
    for (final entry in _back4AppClassNames.entries) {
      expect(DataMapper.className(entry.key), entry.value);
    }
  });
}
