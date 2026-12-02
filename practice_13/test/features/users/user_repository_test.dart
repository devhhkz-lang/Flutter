import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:practice_13/core/api/api_client.dart';
import 'package:practice_13/core/api/api_exception.dart';
import 'package:practice_13/core/storage/secure_store.dart';
import 'package:practice_13/features/users/http_user_repository.dart';
import 'package:practice_13/features/users/users_cache.dart';
import 'package:practice_13/features/users/users_model.dart';

import 'user_fixture.dart';

class _MemoryStore extends SecureStore {
  @override
  Future<String?> readToken() async => null;
}

HttpUserRepository repository(
  Future<http.Response> Function(http.Request) handler,
) {
  final api = ApiClient(MockClient(handler), _MemoryStore());
  addTearDown(api.close);
  return HttpUserRepository(api, UsersCache());
}

void main() {
  for (final (code, error) in [
    (404, isA<NotFoundException>()),
    (500, isA<ServerException>().having((e) => e.status, 'status', 500)),
  ]) {
    test('getById maps HTTP $code', () async {
      final repo = repository((request) async {
        expect(request.url.path, '/users/99');
        return http.Response('{"error":"gone"}', code);
      });
      await expectLater(repo.getById(99), throwsA(error));
    });
  }
  test('getById maps SocketException', () async {
    final repo = repository((_) async => throw const SocketException('down'));
    await expectLater(repo.getById(99), throwsA(isA<NoConnectionException>()));
  });
  test('numeric latitude reaches the model as BadResponseException', () async {
    final json = userJson();
    json['address']['geo']['lat'] = -37.3159;
    final repo = repository(
      (_) async => http.Response(jsonEncode([json]), 200),
    );
    final model = UsersModel(repo);
    await model.load();
    expect(
      model.error,
      isA<BadResponseException>().having(
        (e) => e.detail,
        'detail',
        'users: lat is not a String',
      ),
    );
  });
}
