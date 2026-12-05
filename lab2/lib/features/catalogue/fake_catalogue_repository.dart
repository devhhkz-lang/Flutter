import '../../core/api/api_exception.dart';
import 'catalogue_repository.dart';
import 'recipe.dart';
import 'ingredient.dart';

/// Фиксированные данные позволяют защищать поиск без подключения.
class FakeCatalogueRepository implements CatalogueRepository {
  bool fail = false;
  static const demo = Recipe(
    '52772',
    'Teriyaki Chicken Casserole',
    'Смешайте рис, курицу и соус. Запеките до готовности.',
    [Ingredient('Рис', '1 стакан'), Ingredient('Курица', '300 г')],
  );
  @override
  Future<CataloguePage> search(String term) async {
    if (fail) throw NoConnectionException();
    return (items: [if (demo.title.toLowerCase().contains(term.toLowerCase())) demo], stale: false);
  }
}
