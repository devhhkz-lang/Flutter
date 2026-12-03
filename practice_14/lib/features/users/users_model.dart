import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;
  List<User> items = const [];
  ApiException? error;
  bool fromCache = false;
  bool loading = false;
  bool _disposed = false;

  Future<void> load() async {
    if (loading || _disposed) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.getAll();
      items = List.unmodifiable(result.items);
      fromCache = result.fromCache;
    } on ApiException catch (failure) {
      error = failure;
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> create(User draft) async {
    final user = await _repo.create(draft);
    if (_disposed) return;
    items = List.unmodifiable([user, ...items]);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
