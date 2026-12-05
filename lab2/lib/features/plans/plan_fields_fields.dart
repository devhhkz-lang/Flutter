part of 'plan_fields.dart';

class _Fields extends State<PlanFields> {
  Plan get p => widget.p;
  ValueChanged<Plan> get change => widget.change;
  late final count = TextEditingController(text: p.servings.toString());
  late final notes = TextEditingController(text: p.note);
  late final date = TextEditingController(text: p.date.toIso8601String().split('T').first);
  // Контроллеры принадлежат форме и освобождаются вместе с маршрутом.
  @override
  void dispose() {
    count.dispose();
    notes.dispose();
    date.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextFormField(
        controller: date,
        readOnly: true,
        decoration: const InputDecoration(labelText: 'Дата'),
        onTap: () async {
          final d = await showDatePicker(
            context: context,
            initialDate: p.date,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (d != null && context.mounted) {
            date.text = d.toIso8601String().split('T').first;
            change(p.copyWith(date: d));
          }
        },
      ),
      DropdownButtonFormField<String>(
        initialValue: p.mealType,
        decoration: const InputDecoration(labelText: 'Приём пищи'),
        items: [
          for (final e in const {'breakfast': 'Завтрак', 'lunch': 'Обед', 'dinner': 'Ужин'}.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: (v) => change(p.copyWith(mealType: v)),
      ),
      TextFormField(
        controller: count,
        decoration: const InputDecoration(labelText: 'Порции'),
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        validator: (v) => (int.tryParse(v ?? '') ?? 0) < 1 ? 'Укажи целое число больше нуля' : null,
        onChanged: (v) => change(p.copyWith(servings: int.tryParse(v))),
      ),
      TextFormField(
        controller: notes,
        decoration: const InputDecoration(labelText: 'Заметка'),
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        onChanged: (v) => change(p.copyWith(note: v)),
      ),
      SwitchListTile(
        title: const Text('Приготовлено'),
        value: p.done,
        onChanged: (v) => change(p.copyWith(done: v)),
      ),
    ],
  );
}
