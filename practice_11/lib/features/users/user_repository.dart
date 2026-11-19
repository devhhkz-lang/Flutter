import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';

class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Future<List<User>> getAll() async {
    final result = await _api.get('/users');
    if (result is! List) {
      throw const BadResponseException('users: expected a list');
    }
    return [
      for (final (index, item) in result.indexed)
        _parse(item, 'users at index $index'),
    ];
  }

  Future<User> getById(int id) async {
    return _parse(await _api.get('/users/$id'), 'users/$id');
  }

  Future<User> create(User draft) async {
    final payload = draft.toJson()..remove('id');
    return _parse(await _api.post('/users', payload), 'POST users');
  }

  User _parse(Object? json, String context) {
    try {
      return User.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (error) {
      throw BadResponseException('$context: $error');
    } on FormatException catch (error) {
      throw BadResponseException('$context: $error');
    }
  }
}
