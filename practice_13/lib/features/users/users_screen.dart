import 'widgets/load_error.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'error_message.dart';
import 'user_detail_screen.dart';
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
      appBar: AppBar(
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
      ),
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
              null => Column(
                children: [
                  if (model.fromCache)
                    MaterialBanner(
                      content: const Text('Saved data · no connection'),
                      actions: [
                        TextButton(
                          onPressed: model.loading ? null : model.load,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: model.load,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: users.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return ListTile(
                            title: Text(user.name),
                            subtitle: Text(
                              [
                                user.email,
                                user.address.city,
                              ].where((value) => value.isNotEmpty).join(' · '),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () async {
                              await Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: (_) => UserDetailScreen(user: user),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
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
