import 'package:flutter_test/flutter_test.dart';
import 'package:practice_13/features/users/user.dart';
import 'package:practice_13/features/users/geo.dart';

import 'user_fixture.dart';

void main() {
  test('parses user 1, city and latitude', () {
    final user = User.fromJson(userJson());
    expect(user.name, 'Leanne Graham');
    expect(user.address.city, 'Gwenborough');
    expect(
      user.address.geo.lat,
      isA<double>().having((v) => v, 'latitude', -37.3159),
    );
  });
  test('rejects a string id', () {
    expect(
      () => User.fromJson(userJson()..['id'] = '1'),
      throwsA(isA<TypeError>()),
    );
  });
  test('Geo rejects numeric latitude in the wire format', () {
    expect(
      () => Geo.fromJson({'lat': -37.3159, 'lng': '81.1496'}),
      throwsA(isA<TypeError>()),
    );
  });
}
