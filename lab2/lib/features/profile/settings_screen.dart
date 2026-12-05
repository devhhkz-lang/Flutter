import 'package:lab2/core/ui/routes.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'profile_state.dart';
import 'photo_action.dart';

/// Настройки читаются из того же хранилища, что использовалось до runApp.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProfileState>();
    return ListView(
      children: [
        if (p.photo case final path?)
          Image.file(File(path), height: 120, errorBuilder: (_, _, _) => const Icon(Icons.person)),
        ListTile(title: const Text('Сделать фото профиля'), onTap: () => takePhoto(context)),
        SwitchListTile(title: const Text('Тёмная тема'), value: p.dark, onChanged: p.setDark),
        ListTile(
          title: const Text('Начальный поиск'),
          trailing: DropdownButton(
            value: p.filter,
            items: [
              for (final v in ['', 'chicken', 'rice'])
                DropdownMenuItem(value: v, child: Text(v.isEmpty ? 'Все рецепты' : v)),
            ],
            onChanged: (v) => p.setFilter(v ?? ''),
          ),
        ),
        ListTile(title: const Text('О приложении'), onTap: () => Navigator.pushNamed(context, Routes.about)),
        ListTile(title: const Text('Выйти'), onTap: p.logout),
      ],
    );
  }
}
