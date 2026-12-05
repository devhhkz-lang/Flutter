import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab2/core/api/api_client.dart';
import 'package:lab2/core/api/api_exception.dart';
import 'package:lab2/features/catalogue/http_catalogue_repository.dart';

/// Временная папка изолирует кэш каждого теста от других запусков.
void main() {
  late Directory dir;
  late HttpCatalogueRepository repository;
  bool offline = false;
  setUp(() async {
    offline = false;
    dir = await Directory.systemTemp.createTemp('meal-test-');
    repository = HttpCatalogueRepository(
      ApiClient(
        MockClient((request) async {
          if (offline) throw const SocketException('offline');
          final row = {
            'idMeal': '1',
            'strMeal': 'Rice',
            'strInstructions': 'Boil',
            'strIngredient1': 'Rice',
            'strMeasure1': '1 cup',
          };
          return http.Response(
            jsonEncode({
              'meals': [row],
            }),
            200,
          );
        }),
        'example.org',
      ),
      dir,
    );
  });
  tearDown(() async {
    await dir.delete(recursive: true);
  });
  test('При потере сети возвращается последний удачный поиск', () async {
    expect((await repository.search('rice')).stale, false);
    offline = true;
    final page = await repository.search('rice');
    expect(page.stale, true);
    expect(page.items.single.ingredients.single.name, 'Rice');
  });
  test('Для другого запроса кэш не подходит', () async {
    await repository.search('rice');
    offline = true;
    await expectLater(repository.search('fish'), throwsA(isA<NoConnectionException>()));
  });
  test('Первый запуск без сети сообщает об ошибке', () async {
    offline = true;
    await expectLater(repository.search(''), throwsA(isA<NoConnectionException>()));
  });
}
