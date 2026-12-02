import 'package:flutter_test/flutter_test.dart';
import 'package:practice_13/core/api/api_exception.dart';
import 'package:practice_13/features/users/users_model.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  test('load publishes two users and clears loading', () async {
    final model = UsersModel(FakeUserRepository());
    await model.load();
    expect(model.items, hasLength(2));
    expect(model.error, isNull);
    expect(model.loading, isFalse);
  });
  test('NoConnection sets error and clears loading', () async {
    final model = UsersModel(FakeUserRepository(fail: true));
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });
}
