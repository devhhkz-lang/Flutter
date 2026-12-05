import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lab2/features/catalogue/catalogue_screen.dart';
import 'package:lab2/features/catalogue/catalogue_state.dart';
import 'package:lab2/features/catalogue/fake_catalogue_repository.dart';
import 'package:lab2/features/plans/fake_plan_repository.dart';
import 'package:lab2/features/plans/plan_state.dart';
import 'package:lab2/features/plans/plans_screen.dart';

/// Повторная загрузка должна устранить ошибку на обоих экранах.
void main() {
  testWidgets('Каталог повторяет поиск после ошибки', (tester) async {
    final repo = FakeCatalogueRepository()..fail = true;
    final state = CatalogueState(repo);
    await state.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: CatalogueScreen())),
      ),
    );
    repo.fail = false;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text(FakeCatalogueRepository.demo.title), findsOneWidget);
  });
  testWidgets('План повторяет загрузку после ошибки', (tester) async {
    final repo = FakePlanRepository()..fail = true;
    final state = PlanState(repo);
    await state.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(home: Scaffold(body: PlansScreen(() {}))),
      ),
    );
    repo.fail = false;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Пока ничего не запланировано'), findsOneWidget);
  });
}
