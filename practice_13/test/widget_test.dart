import 'package:flutter_test/flutter_test.dart';
import 'package:practice_13/features/users/user.dart';

void main() {
  const draft = User.draft(name: 'Dana', username: 'dana', email: 'd@ex.com');

  test('parses a user with nested coordinates', () {
    final user = User.fromJson(draft.toJson());
    expect(user.name, 'Dana');
    expect(user.address.geo.lat, 0.0);
  });

  test('rejects a string user id', () {
    final json = draft.toJson()..['id'] = '1';
    expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
  });
}
