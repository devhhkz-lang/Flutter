import 'widgets/users_header.dart';
import 'widgets/load_error.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../settings/settings_model.dart';

import 'new_user_screen.dart';
import 'error_message.dart';
import 'widgets/users_list.dart';
import 'users_model.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;
    final cities = {
      for (final user in model.items)
        if (user.address.city.isNotEmpty) user.address.city,
    }.toList();
    final users = model.items
        .where((user) => city == null || user.address.city == city)
        .toList();

    return Scaffold(
      appBar: UsersHeader(cities: cities),
      floatingActionButton: model.loading || model.error != null
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider.value(
                      value: model,
                      child: const NewUserScreen(),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.person_add),
              label: const Text('New user'),
            ),
      body: model.loading && model.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : switch (model.error) {
              null => UsersList(users: users, model: model),
              NoConnectionException() => LoadError(
                message: 'No connection',
                onRetry: model.load,
              ),
              final ServerException error => LoadError(
                message: errorMessage(error),
                onRetry: model.load,
              ),
              final ApiException error &&
                  (NotFoundException() ||
                      UnauthorizedException() ||
                      BadResponseException()) =>
                LoadError(message: errorMessage(error)),
            },
    );
  }
}
