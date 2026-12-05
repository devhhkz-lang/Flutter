import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lab2/features/plans/fake_plan_repository.dart';
import 'package:lab2/features/plans/plan.dart';
import 'package:lab2/features/plans/plan_editor.dart';
import 'package:lab2/features/plans/plan_state.dart';

/// Проверяет реальный путь: открытие формы, ввод, pop с результатом.
void main() {
  testWidgets('Форма отклоняет ноль, сохраняет порции и возвращает запись', (tester) async {
    final state = PlanState(FakePlanRepository());
    final initial = Plan('', '1', 'Rice', DateTime(2026, 12, 7), 'dinner', 2, false, '');
    Plan? result;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          home: Builder(
            builder: (ctx) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await Navigator.push<Plan>(
                    ctx,
                    MaterialPageRoute(builder: (_) => PlanEditor(initial)),
                  );
                },
                child: const Text('Открыть форму'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть форму'));
    await tester.pumpAndSettle();
    final servings = find.widgetWithText(TextFormField, 'Порции');
    await tester.enterText(servings, '0');
    await tester.tap(find.text('Сохранить'));
    await tester.pump();
    expect(find.text('Укажи целое число больше нуля'), findsOneWidget);
    expect(state.items, isEmpty);
    await tester.enterText(servings, '4');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(result?.servings, 4);
    expect(state.items.single.id, result?.id);
    expect(find.text('Выйти без сохранения?'), findsNothing);
  });
}
