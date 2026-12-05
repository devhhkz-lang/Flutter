/// Ингредиент объединяет две связанные строки исходного API.
class Ingredient {
  const Ingredient(this.name, this.measure);
  final String name, measure;
  factory Ingredient.fromJson(Map<String, dynamic> j) =>
      Ingredient(j['name'] as String, j['measure'] as String);
  Map<String, dynamic> toJson() => {'name': name, 'measure': measure};
  Ingredient copyWith({String? name, String? measure}) =>
      Ingredient(name ?? this.name, measure ?? this.measure);
}
