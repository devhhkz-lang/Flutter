import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'catalogue_repository.dart';
import 'recipe.dart';

/// Номер запроса защищает список от опоздавшего ответа предыдущего поиска.
class CatalogueState extends ChangeNotifier {
  CatalogueState(this.repository);
  final CatalogueRepository repository;
  List<Recipe> items = [];
  String term = '';
  bool loading = false, stale = false;
  ApiException? error;
  int _version = 0;
  Future<void> load([String? query]) async {
    final version = ++_version;
    term = query ?? term;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final page = await repository.search(term);
      if (version != _version) return;
      items = page.items;
      stale = page.stale;
    } on ApiException catch (e) {
      if (version == _version) error = e;
    } finally {
      if (version == _version) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _version++;
    super.dispose();
  }
}
