import 'package:flutter/material.dart';

import 'api/fake_api.dart';
import 'widgets/loading_view.dart';
import 'widgets/error_view.dart';
import 'widgets/empty_view.dart';
import 'widgets/student_list.dart';

class StudentsFutureScreen extends StatefulWidget {
  const StudentsFutureScreen({super.key, required this.api});
  final FakeApi api;
  @override
  State<StudentsFutureScreen> createState() => _StudentsFutureScreenState();
}

class _StudentsFutureScreenState extends State<StudentsFutureScreen> {
  // Not final: only an explicit retry replaces the request.
  late Future<List<Student>> _future;
  bool _compact = false;
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<List<Student>> _fetch() async {
    try {
      return await widget.api.fetchStudents();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _future = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('FutureBuilder'),
      actions: [
        IconButton(
          tooltip: 'Reload',
          onPressed: _loading ? null : _retry,
          icon: const Icon(Icons.refresh),
        ),
        const Text('Compact'),
        Switch(
          value: _compact,
          onChanged: (value) => setState(() => _compact = value),
        ),
      ],
    ),
    body: FutureBuilder<List<Student>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) return ErrorView(onRetry: _retry);
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView();
        }
        final list = snapshot.data ?? const <Student>[];
        if (list.isEmpty) return const EmptyView();
        return StudentList(list, compact: _compact);
      },
    ),
  );
}
