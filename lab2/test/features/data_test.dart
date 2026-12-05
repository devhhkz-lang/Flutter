import 'package:flutter_test/flutter_test.dart';
import 'package:lab2/features/catalogue/fake_catalogue_repository.dart';
import 'package:lab2/features/catalogue/recipe.dart';
import 'package:lab2/features/catalogue/ingredient.dart';
import 'package:lab2/features/plans/fake_plan_repository.dart';
import 'package:lab2/features/plans/plan.dart';

/// Проверяем формат хранения и весь цикл изменения записи.
void main() {
  final p = Plan('', '1', 'Рис', DateTime(2026, 1, 2), 'dinner', 2, false, '');
  test('Рецепт и вложенные ингредиенты сохраняются', () {
    final j = FakeCatalogueRepository.demo.toJson();
    expect(Recipe.fromJson(j).toJson(), j);
  });
  test('Неверный тип названия', () {
    expect(
      () => Recipe.fromJson({...FakeCatalogueRepository.demo.toJson(), 'title': 123}),
      throwsA(isA<TypeError>()),
    );
  });
  test('Неверное количество ингредиента', () {
    expect(() => Ingredient.fromJson({'name': 'Рис', 'measure': 2}), throwsA(isA<TypeError>()));
  });
  test('План сохраняет дату и поля', () {
    final j = p.copyWith(id: '1').toJson();
    expect(Plan.fromJson(j).toJson(), j);
  });
  test('Строка вместо порций', () {
    expect(() => Plan.fromJson({...p.toJson(), 'servings': '2'}), throwsA(isA<TypeError>()));
  });
  test('Создание, изменение и удаление', () async {
    final repo = FakePlanRepository();
    final created = await repo.create(p);
    await repo.update(created.copyWith(done: true));
    expect((await repo.getById(created.id)).done, isTrue);
    await repo.delete(created.id);
    expect(await repo.getAll(), isEmpty);
  });
}
