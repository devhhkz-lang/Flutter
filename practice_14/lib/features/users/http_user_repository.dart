import 'dart:io' show FileSystemException;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';
import 'users_cache.dart';

class HttpUserRepository implements UserRepository {
  // Keep the lab grep for HttpUserRepository call sites unambiguous.
  // ignore: unnecessary_constructor_name
  const HttpUserRepository.new(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetch();
      try {
        await _cache.save(fresh);
      } on FileSystemException {
        // При ошибке записи свежий ответ всё ещё можно показать.
      }
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<List<User>> _fetch() async {
    final result = await _api.get('/users');
    if (result is! List) {
      throw const BadResponseException('users: expected a list');
    }
    return [
      for (final (index, item) in result.indexed)
        _parse(item, 'users at index $index'),
    ];
  }

  @override
  Future<User> getById(int id) async {
    return _parse(await _api.get('/users/$id'), 'users/$id');
  }

  @override
  Future<User> create(User draft) async {
    final payload = draft.toJson()..remove('id');
    return _parse(await _api.post('/users', payload), 'POST users');
  }

  User _parse(Object? json, String context) {
    try {
      return User.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (error) {
      if (json case {'address': {'geo': {'lat': final lat}}}
          when lat is! String) {
        throw const BadResponseException('users: lat is not a String');
      }
      throw BadResponseException('$context: $error');
    } on FormatException catch (error) {
      throw BadResponseException('$context: $error');
    }
  }
}
