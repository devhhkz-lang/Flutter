import 'ingredient.dart';

/// Нормализованная модель одинакова для сети, кэша и учебного режима.
class Recipe {
  const Recipe(this.id, this.title, this.instructions, this.ingredients);
  final String id, title, instructions;
  final List<Ingredient> ingredients;
  int get ingredientCount => ingredients.length;
  factory Recipe.fromJson(Map<String, dynamic> j) => Recipe(
    j['id'] as String,
    j['title'] as String,
    j['instructions'] as String,
    List.unmodifiable((j['ingredients'] as List).map((v) => Ingredient.fromJson(v as Map<String, dynamic>))),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'instructions': instructions,
    'ingredients': [for (final i in ingredients) i.toJson()],
  };
  Recipe copyWith({String? id, String? title, String? instructions, List<Ingredient>? ingredients}) => Recipe(
    id ?? this.id,
    title ?? this.title,
    instructions ?? this.instructions,
    List.unmodifiable(ingredients ?? this.ingredients),
  );
}
