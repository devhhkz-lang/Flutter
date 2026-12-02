import 'package:flutter/material.dart';
import '../../settings/settings_screen.dart';

class UsersHeader extends StatelessWidget implements PreferredSizeWidget {
 const UsersHeader({super.key, required this.cities});
 final List<String> cities;
 @override Size get preferredSize => const Size.fromHeight(kToolbarHeight);
 @override Widget build(BuildContext context) => AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(cities: cities),
                ),
              );
            },
          ),
        ],
      );
}
