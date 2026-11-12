import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practice_10/main.dart';
import 'package:practice_10/api/fake_api.dart';
import 'package:practice_10/students_screen.dart';
import 'package:practice_10/students_future_screen.dart';
import 'package:practice_10/countdown_screen.dart';

Future<void> finishLoad(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('Home provides the three practice sections', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('By hand'), findsOneWidget);
    expect(find.text('FutureBuilder'), findsOneWidget);
    expect(find.text('Countdown'), findsOneWidget);
  });

  testWidgets('Manual screen loads, fails on third request and retries', (
    tester,
  ) async {
    final api = FakeApi();
    await tester.pumpWidget(MaterialApp(home: StudentsScreen(api: api)));
    expect(find.text('Loading students…'), findsOneWidget);
    await finishLoad(tester);
    expect(find.text('Aida Nurlanova'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Reload'));
      await tester.pump();
      await finishLoad(tester);
    }
    expect(find.text('Could not load students'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await finishLoad(tester);
    expect(find.text('Aida Nurlanova'), findsOneWidget);
    expect(api.calls, 4);
  });

  testWidgets('Empty response has its own view', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: StudentsScreen(api: FakeApi(empty: true))),
    );
    await finishLoad(tester);
    expect(find.text('No students yet'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Switch does not refetch students', (tester) async {
    final api = FakeApi();
    await tester.pumpWidget(MaterialApp(home: StudentsFutureScreen(api: api)));
    await finishLoad(tester);
    for (var i = 0; i < 10; i++) {
      await tester.tap(find.byType(Switch));
      await tester.pump();
    }
    expect(api.calls, 1);
    expect(find.text('Aida Nurlanova'), findsOneWidget);
  });

  testWidgets('Leaving during a request does not update disposed state', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: StudentsScreen(api: FakeApi())));
    await tester.pumpWidget(const SizedBox());
    await finishLoad(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Failed save stays on screen and blocks duplicate requests', (
    tester,
  ) async {
    final api = FakeApi()..saveCalls = 1;
    await tester.pumpWidget(MaterialApp(home: StudentsScreen(api: api)));
    await finishLoad(tester);
    await tester.tap(find.byTooltip('Save'));
    await tester.pump();
    await tester.tap(find.byTooltip('Save'));
    expect(api.saveCalls, 2);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('server rejected 6'), findsOneWidget);
    expect(find.text('By hand'), findsOneWidget);
  });

  for (final manual in [false, true]) {
    testWidgets('Countdown ${manual ? 'B' : 'A'} cancels on removal', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: manual
              ? const CountdownSubscriptionView()
              : const CountdownStreamView(),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('9'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  }
}
