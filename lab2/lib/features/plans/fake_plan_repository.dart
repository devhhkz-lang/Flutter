import 'plan.dart';
import 'plan_repository.dart';
import '../../core/api/api_exception.dart';

/// Счётчик ID делает сценарии воспроизводимыми на защите.
class FakePlanRepository implements PlanRepository {
  bool fail = false;
  final _items = <String, Plan>{};
  int _next = 1;
  void _check() {
    if (fail) throw NoConnectionException();
  }

  @override
  Future<List<Plan>> getAll() async {
    _check();
    return List.unmodifiable(_items.values);
  }

  @override
  Future<Plan> getById(String id) async {
    _check();
    return _items[id] ?? (throw MissingException());
  }

  @override
  Future<Plan> create(Plan item) async {
    _check();
    final saved = item.copyWith(id: '${_next++}');
    return _items[saved.id] = saved;
  }

  @override
  Future<Plan> update(Plan item) async {
    await getById(item.id);
    return _items[item.id] = item;
  }

  @override
  Future<void> delete(String id) async {
    await getById(id);
    _items.remove(id);
  }
}
