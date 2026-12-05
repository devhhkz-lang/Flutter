import 'package:lab2/core/ui/routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/list_body.dart';
import 'catalogue_state.dart';
import 'recipe.dart';

/// Серверный поиск запускается клавишей ввода, поэтому запрос не идёт на каждый символ.
class CatalogueScreen extends StatelessWidget {
  const CatalogueScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogueState>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'Поиск по названию',
              hintText: 'Например, chicken',
              prefixIcon: Icon(Icons.search),
            ),
            textInputAction: TextInputAction.search,
            onSubmitted: state.load,
          ),
        ),
        if (state.stale && !state.loading && state.error == null)
          const Text('Нет сети · сохранённые рецепты'),
        Expanded(
          child: ResourceListBody(
            loading: state.loading,
            error: state.error,
            empty: state.items.isEmpty,
            emptyText: 'Рецепты не найдены',
            action: 'Показать все',
            onEmpty: () => state.load(''),
            retry: state.load,
            child: RefreshIndicator(
              onRefresh: state.load,
              child: LayoutBuilder(
                builder: (context, size) {
                  final wide = size.maxWidth >= 600;
                  return GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: wide ? 2 : 1,
                      mainAxisExtent: 80,
                    ),
                    itemCount: state.items.length,
                    itemBuilder: (context, i) => _tile(context, state.items[i]),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, Recipe r) => Card(
    child: ListTile(
      title: Text(r.title),
      subtitle: Text('Ингредиентов: ${r.ingredientCount}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.pushNamed(context, Routes.recipe, arguments: r),
    ),
  );
}
