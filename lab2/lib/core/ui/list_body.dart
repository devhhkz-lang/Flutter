import 'package:flutter/material.dart';

import '../api/api_exception.dart';

/// Обе вкладки показывают одинаковые состояния загрузки и ошибки.
class ResourceListBody extends StatelessWidget {
  const ResourceListBody({
    super.key,
    required this.loading,
    required this.error,
    required this.empty,
    required this.emptyText,
    required this.action,
    required this.onEmpty,
    required this.retry,
    required this.child,
  });
  final bool loading, empty;
  final String emptyText, action;
  final ApiException? error;
  final VoidCallback retry, onEmpty;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error == null && !empty) return child;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(error?.message ?? emptyText),
          TextButton(
            onPressed: error == null ? onEmpty : retry,
            child: Text(error == null ? action : 'Повторить'),
          ),
        ],
      ),
    );
  }
}
