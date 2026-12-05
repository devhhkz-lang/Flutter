import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab2/core/api/api_client.dart';
import 'package:lab2/core/api/api_exception.dart';

/// Подменяем транспорт: ни один тест не открывает сетевое соединение.
void main() {
  for (final entry in {
    401: isA<UnauthorizedException>(),
    404: isA<MissingException>(),
    429: isA<RequestException>(),
    500: isA<ServerException>(),
  }.entries) {
    test('HTTP ${entry.key}', () async {
      final api = ApiClient(MockClient((_) async => http.Response('', entry.key)), 'example.org');
      await expectLater(api.request('GET', '/plans'), throwsA(entry.value));
    });
  }
  test('Обрыв соединения', () async {
    final api = ApiClient(MockClient((_) async => throw const SocketException('offline')), 'example.org');
    await expectLater(api.request('GET', '/plans'), throwsA(isA<NoConnectionException>()));
  });
  test('Повреждённый JSON', () async {
    final api = ApiClient(MockClient((_) async => http.Response('{', 200)), 'example.org');
    await expectLater(api.request('GET', '/plans'), throwsA(isA<BadResponseException>()));
  });
}
