/// Дата и порции типизированы сразу после разбора JSON.
class Plan {
  const Plan(
    this.id,
    this.recipeId,
    this.title,
    this.date,
    this.mealType,
    this.servings,
    this.done,
    this.note,
  );
  final String id, recipeId, title, mealType, note;
  final int servings;
  final bool done;
  final DateTime date;
  factory Plan.fromJson(Map<String, dynamic> j) => Plan(
    j['id'].toString(),
    j['recipeId'] as String,
    j['title'] as String,
    DateTime.parse(j['date'] as String),
    j['mealType'] as String,
    (j['servings'] as num).toInt(),
    j['done'] as bool,
    j['note'] as String,
  );
  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'recipeId': recipeId,
    'title': title,
    'date': date.toIso8601String(),
    'mealType': mealType,
    'servings': servings,
    'done': done,
    'note': note,
  };
  Plan copyWith({String? id, DateTime? date, String? mealType, int? servings, bool? done, String? note}) =>
      Plan(
        id ?? this.id,
        recipeId,
        title,
        date ?? this.date,
        mealType ?? this.mealType,
        servings ?? this.servings,
        done ?? this.done,
        note ?? this.note,
      );
}
