import 'package:flutter_test/flutter_test.dart';
import 'package:lab2/core/api/api_exception.dart';
import 'package:lab2/features/plans/plan.dart';
import 'package:lab2/features/plans/fake_plan_repository.dart';
import 'package:lab2/features/plans/plan_state.dart';

/// При неудачном сохранении или удалении старая версия списка остаётся видимой.
void main() {
  late FakePlanRepository repo;
  late PlanState state;
  final draft = Plan('', '1', 'Rice', DateTime(2026, 12, 7), 'dinner', 2, false, '');
  setUp(() {
    repo = FakePlanRepository();
    state = PlanState(repo);
  });
  test('Список принимает ID от сервера', () async {
    final saved = await state.save(draft);
    expect(state.items.single.id, saved.id);
    expect(saved.id, isNotEmpty);
  });
  test('Отказ при удалении сохраняет запись', () async {
    final saved = await state.save(draft);
    repo.fail = true;
    await expectLater(state.remove(saved.id), throwsA(isA<NoConnectionException>()));
    expect(state.items.single.id, saved.id);
  });
  test('Ошибка при загрузке завершает индикатор', () async {
    repo.fail = true;
    await state.load();
    expect(state.error, isA<NoConnectionException>());
    expect(state.loading, false);
  });
}
