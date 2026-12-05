import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'plan.dart';
import 'plan_repository.dart';

/// Список меняется только после подтверждения операции репозиторием.
class PlanState extends ChangeNotifier {
  PlanState(this.repository);
  final PlanRepository repository;
  List<Plan> items = [];
  bool loading = false;
  ApiException? error;
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await repository.getAll();
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<Plan> save(Plan p) async {
    final saved = p.id.isEmpty ? await repository.create(p) : await repository.update(p);
    items = [
      for (final old in items)
        if (old.id != saved.id) old,
      saved,
    ];
    notifyListeners();
    return saved;
  }

  Future<void> remove(String id) async {
    await repository.delete(id);
    items = items.where((x) => x.id != id).toList();
    notifyListeners();
  }
}
