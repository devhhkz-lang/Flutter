import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'plan_state.dart';
import 'plan.dart';
import 'plan_fields.dart';

part 'plan_editor_editor.dart';

/// Черновик принадлежит форме; список меняется только после сохранения.
class PlanEditor extends StatefulWidget {
  const PlanEditor(this.initial, {super.key});
  final Plan initial;
  @override
  State<PlanEditor> createState() => _Editor();
}
