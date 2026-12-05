import 'package:lab2/features/plans/plan.dart';

/// Имитирует ошибочный ответ сервера для разбора первого собственного кадра.
void main() {
  Plan.fromJson({
    'id': '1',
    'recipeId': '52772',
    'title': 'Rice',
    'date': '2026-12-07',
    'mealType': 'dinner',
    'servings': 'две',
    'done': false,
    'note': '',
  });
}
