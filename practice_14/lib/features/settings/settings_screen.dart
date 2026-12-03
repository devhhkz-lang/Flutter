import 'widgets/city_filter.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'developer_host_tile.dart';

import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../profile/profile_screen.dart';
import 'about_screen.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.cities});

  final List<String> cities;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<SettingsModel>();
    final choices = {...cities, ?model.city}.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (kDebugMode) const DeveloperHostTile(),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: model.dark,
            onChanged: model.setDark,
          ),
          CityFilter(
            city: model.city,
            choices: choices,
            onChanged: model.setCity,
          ),
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: const Text('Profile'),
            onTap: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () async {
              try {
                await context.read<AuthModel>().logout();
              } on Exception {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not sign out. Try again.'),
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
