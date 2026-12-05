import 'plan.dart';
import 'plan_repository.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';

/// После записи берём присвоенный сервером идентификатор из ответа.
class HttpPlanRepository implements PlanRepository {
  HttpPlanRepository(this.api);
  final ApiClient api;
  Plan _parse(dynamic j) {
    try {
      return Plan.fromJson(j);
    } on TypeError catch (e) {
      throw BadResponseException('План: $e');
    } on FormatException {
      throw const BadResponseException('План.date');
    }
  }

  @override
  Future<List<Plan>> getAll() async {
    final data = await api.request('GET', '/plans');
    if (data is! List) throw const BadResponseException('plans');
    return data.map(_parse).toList();
  }

  @override
  Future<Plan> getById(String id) async => _parse(await api.request('GET', '/plans/$id'));
  @override
  Future<Plan> create(Plan item) async => _parse(await api.request('POST', '/plans', body: item.toJson()));
  @override
  Future<Plan> update(Plan item) async =>
      _parse(await api.request('PUT', '/plans/${item.id}', body: item.toJson()));
  @override
  Future<void> delete(String id) async {
    await api.request('DELETE', '/plans/$id');
  }
}
