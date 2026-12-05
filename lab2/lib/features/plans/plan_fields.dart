import 'package:flutter/material.dart';

import 'plan.dart';

part 'plan_fields_fields.dart';

/// Дата выбирается календарём, количество порций проверяется возле поля.
class PlanFields extends StatefulWidget {
  const PlanFields(this.p, this.change, {super.key});
  final Plan p;
  final ValueChanged<Plan> change;
  @override
  State<PlanFields> createState() => _Fields();
}
