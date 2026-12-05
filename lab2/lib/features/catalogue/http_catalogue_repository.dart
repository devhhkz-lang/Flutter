import 'dart:io';
import 'dart:convert';

import '../../core/api/api_exception.dart';
import '../../core/api/api_client.dart';
import 'catalogue_repository.dart';
import 'recipe.dart';

/// Кэш привязан к поисковой строке, чтобы не показывать чужую выдачу.
class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this.api, this.directory);
  final ApiClient api;
  final Directory directory;
  @override
  Future<CataloguePage> search(String term) async {
    final file = File('${directory.path}/recipes.json');
    try {
      final data = await api.request('GET', '/api/json/v1/1/search.php', query: {'s': term});
      final rows = (data['meals'] as List?) ?? [];
      final items = rows
          .map(
            (r) => Recipe.fromJson({
              'id': r['idMeal'],
              'title': r['strMeal'],
              'instructions': r['strInstructions'],
              'ingredients': [
                for (var n = 1; n <= 20; n++)
                  if ((r['strIngredient$n'] as String? ?? '').trim().isNotEmpty)
                    {'name': r['strIngredient$n'], 'measure': r['strMeasure$n'] ?? ''},
              ],
            }),
          )
          .toList();
      final tmp = await File('${file.path}.${DateTime.now().microsecondsSinceEpoch}').writeAsString(
        jsonEncode({
          'term': term,
          'items': [for (final r in items) r.toJson()],
        }),
      );
      await tmp.rename(file.path);
      return (items: items, stale: false);
    } on NoConnectionException {
      if (!await file.exists()) rethrow;
      final cache = jsonDecode(await file.readAsString());
      if (cache['term'] != term) rethrow;
      return (items: [for (final j in cache['items']) Recipe.fromJson(j)], stale: true);
    } on TypeError catch (e) {
      throw BadResponseException('Рецепт: $e');
    }
  }
}
