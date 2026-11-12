import 'dart:async';

import 'package:flutter/material.dart';

import 'api/countdown.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});
  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  bool _manual = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Countdown')),
    body: Column(
      children: [
        const SizedBox(height: 24),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('A · StreamBuilder')),
            ButtonSegment(value: true, label: Text('B · Subscription')),
          ],
          selected: {_manual},
          onSelectionChanged: (values) =>
              setState(() => _manual = values.single),
        ),
        Expanded(
          child: _manual
              ? const CountdownSubscriptionView()
              : const CountdownStreamView(),
        ),
      ],
    ),
  );
}

class CountdownStreamView extends StatefulWidget {
  const CountdownStreamView({super.key});
  @override
  State<CountdownStreamView> createState() => _CountdownStreamViewState();
}

class _CountdownStreamViewState extends State<CountdownStreamView> {
  late final Stream<int> _stream = countdown(10);
  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
    stream: _stream,
    builder: (context, snapshot) => _number(context, snapshot.data ?? 10),
  );
}

class CountdownSubscriptionView extends StatefulWidget {
  const CountdownSubscriptionView({super.key});
  @override
  State<CountdownSubscriptionView> createState() =>
      _CountdownSubscriptionViewState();
}

class _CountdownSubscriptionViewState extends State<CountdownSubscriptionView> {
  int _left = 10;
  late final StreamSubscription<int> _sub;
  @override
  void initState() {
    super.initState();
    _sub = countdown(10).listen((value) => setState(() => _left = value));
  }

  @override
  void dispose() {
    unawaited(_sub.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _number(context, _left);
}

Widget _number(BuildContext context, int value) => Center(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('$value', style: Theme.of(context).textTheme.displayLarge),
      const SizedBox(height: 16),
      Text(value == 0 ? 'Done' : 'Leave this screen to stop the countdown'),
    ],
  ),
);
