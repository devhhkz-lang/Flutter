import 'package:lab2/core/ui/routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/list_body.dart';
import '../../core/api/api_exception.dart';
import 'plan.dart';
import 'plan_state.dart';

/// Удаление требует подтверждения и показывает ошибку сервера.
class PlansScreen extends StatelessWidget {
  const PlansScreen(this.catalogue, {super.key});
  final VoidCallback catalogue;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlanState>();
    return ResourceListBody(
      loading: state.loading,
      error: state.error,
      empty: state.items.isEmpty,
      emptyText: 'Пока ничего не запланировано',
      action: 'Выбрать рецепт',
      onEmpty: catalogue,
      retry: state.load,
      child: RefreshIndicator(
        onRefresh: state.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            for (final p in state.items)
              ListTile(
                title: Text(p.title),
                subtitle: Text('${p.date.toIso8601String().split("T").first} · ${p.servings} порц.'),
                leading: Icon(p.done ? Icons.check_circle : Icons.restaurant),
                onTap: () => Navigator.pushNamed(context, Routes.edit, arguments: p),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _remove(context, p),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _remove(BuildContext context, Plan p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Удалить ${p.title}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Удалить')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await context.read<PlanState>().remove(p.id);
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}
