import 'plan.dart';

/// CRUD-контракт не зависит от способа хранения.
abstract interface class PlanRepository {
  Future<List<Plan>> getAll();
  Future<Plan> getById(String id);
  Future<Plan> create(Plan item);
  Future<Plan> update(Plan item);
  Future<void> delete(String id);
}
