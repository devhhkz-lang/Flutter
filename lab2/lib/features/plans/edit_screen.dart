import 'package:flutter/material.dart';

import 'plan.dart';
import 'plan_editor.dart';

/// Один маршрут обслуживает и создание, и изменение записи.
class EditScreen extends StatelessWidget {
  const EditScreen({super.key});
  @override
  Widget build(BuildContext context) => PlanEditor(ModalRoute.of(context)!.settings.arguments as Plan);
}
