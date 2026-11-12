import 'package:flutter/material.dart';

import 'api/fake_api.dart';
import 'students_screen.dart';
import 'students_future_screen.dart';
import 'countdown_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Preserve counters when a successful save closes the students screen.
  final _manualApi = FakeApi();
  final _futureApi = FakeApi();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('The Data Arrives Later')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Students Async',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 8),
        const Text('Practice 10 · Futures, streams and safe async UI'),
        const SizedBox(height: 32),
        _entry(
          'By hand',
          'Four loading states and safe saving',
          Icons.people_outline,
          () => StudentsScreen(api: _manualApi),
        ),
        _entry(
          'FutureBuilder',
          'One future, independent interface updates',
          Icons.sync,
          () => StudentsFutureScreen(api: _futureApi),
        ),
        _entry(
          'Countdown',
          'StreamBuilder and a manual subscription',
          Icons.timer_outlined,
          () => const CountdownScreen(),
        ),
      ],
    ),
  );

  Widget _entry(
    String title,
    String subtitle,
    IconData icon,
    Widget Function() screen,
  ) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.all(16),
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        await Navigator.of(context)
            .push<void>(MaterialPageRoute(builder: (_) => screen()));
      },
    ),
  );
}
