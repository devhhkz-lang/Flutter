import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_client.dart';
import '../../core/env.dart';

class DeveloperHostTile extends StatelessWidget {
  const DeveloperHostTile({super.key});

  @override
  Widget build(BuildContext context) => ListTile(
    title: const Text('Developer: API host'),
    onTap: () async {
      final api = context.read<ApiClient>();
      var host = api.host;
      final form = GlobalKey<FormState>();
      final selected = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('API host'),
          content: Form(
            key: form,
            child: TextFormField(
              initialValue: host,
              onChanged: (value) => host = value.trim(),
              validator: (_) =>
                  RegExp(r'^[a-zA-Z0-9]+(?:[.-][a-zA-Z0-9]+)*$').hasMatch(host)
                  ? null
                  : 'Enter a hostname without https://',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, Env.host),
              child: const Text('Reset'),
            ),
            TextButton(
              onPressed: () {
                if (form.currentState!.validate()) Navigator.pop(context, host);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      );
      if (selected == null || !context.mounted) return;
      await SharedPreferencesAsync().setString(
        Env.debugHostPreference,
        selected,
      );
      if (context.mounted) api.host = selected;
    },
  );
}
