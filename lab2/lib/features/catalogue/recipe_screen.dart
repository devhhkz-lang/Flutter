import 'package:lab2/core/ui/routes.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../plans/plan.dart';
import 'recipe.dart';

/// Карточка использует уже загруженную модель, включая офлайн-кэш.
class RecipeScreen extends StatelessWidget {
  const RecipeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final r = ModalRoute.of(context)!.settings.arguments as Recipe;
    return Scaffold(
      appBar: AppBar(title: const Text('Рецепт')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(r.title, style: Theme.of(context).textTheme.headlineMedium),
          for (final i in r.ingredients) ListTile(title: Text(i.name), trailing: Text(i.measure)),
          Text(r.instructions),
          TextButton(
            onPressed: () async {
              final opened = await launchUrl(Uri.https('www.themealdb.com', '/meal/${r.id}'));
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Не удалось открыть ссылку')));
              }
            },
            child: const Text('Открыть источник'),
          ),
          FilledButton(
            onPressed: () => Navigator.pushNamed(
              context,
              Routes.edit,
              arguments: Plan('', r.id, r.title, DateTime.now(), 'dinner', 2, false, ''),
            ),
            child: const Text('Запланировать'),
          ),
        ],
      ),
    );
  }
}
