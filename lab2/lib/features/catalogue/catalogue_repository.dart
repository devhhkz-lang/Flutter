import 'recipe.dart';

/// Признак stale появляется только при чтении сохранённого ответа.
typedef CataloguePage = ({List<Recipe> items, bool stale});

abstract interface class CatalogueRepository {
  Future<CataloguePage> search(String term);
}
