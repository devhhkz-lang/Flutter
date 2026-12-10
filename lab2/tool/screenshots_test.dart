import 'dart:io';

import 'package:flutter/services.dart';

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lab2/features/catalogue/fake_catalogue_repository.dart';
import 'package:lab2/features/catalogue/catalogue_screen.dart';
import 'package:lab2/features/catalogue/catalogue_state.dart';
import 'package:lab2/features/plans/plan.dart';
import 'package:lab2/features/plans/fake_plan_repository.dart';
import 'package:lab2/features/plans/plan_state.dart';
import 'package:lab2/features/plans/plans_screen.dart';

/// Снимки экранов воспроизводятся на фиксированном размере без подключения.
void main() {
  testWidgets('Снимки двух функций', (tester) async {
    await tester.runAsync(() async {
      final font = File(
        Platform.environment['SCREENSHOT_FONT'] ?? '/System/Library/Fonts/Supplemental/Arial.ttf',
      );
      final loader = FontLoader('ScreenshotText')
        ..addFont(font.readAsBytes().then((b) => ByteData.sublistView(b)));
      await loader.load();
    });
    await tester.binding.setSurfaceSize(const Size(390, 700));
    final repository = FakeCatalogueRepository();
    final catalogue = CatalogueState(repository);
    await catalogue.load();
    final plans = PlanState(FakePlanRepository());
    await plans.save(
      Plan('', '52772', 'Teriyaki Chicken Casserole', DateTime(2026, 12, 7), 'dinner', 2, false, ''),
    );
    for (final entry in {
      'catalogue': const CatalogueScreen(),
      'plans': PlansScreen(() {}),
      'offline': const CatalogueScreen(),
    }.entries) {
      if (entry.key == 'offline') {
        repository.fail = true;
        await catalogue.load();
      }
      final key = GlobalKey();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: catalogue),
            ChangeNotifierProvider.value(value: plans),
          ],
          child: MaterialApp(
            theme: ThemeData(fontFamily: 'ScreenshotText'),
            home: RepaintBoundary(
              key: key,
              child: Scaffold(
                appBar: AppBar(title: Text(entry.key == 'plans' ? 'План питания' : 'Что готовим?')),
                body: entry.value,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final frame = await boundary.toImage(pixelRatio: 2);
        final bytes = await frame.toByteData(format: ui.ImageByteFormat.png);
        await File('docs/${entry.key}-screen.png').writeAsBytes(bytes!.buffer.asUint8List());
        frame.dispose();
      });
    }
  });
}
