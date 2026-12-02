import 'package:flutter/material.dart';
import '../users_model.dart';
import '../user.dart';
import 'empty_users_view.dart';
import 'user_tile.dart';
import 'offline_banner.dart';
class UsersList extends StatelessWidget {const UsersList({super.key,required this.users,required this.model}); final List<User> users;final UsersModel model;
@override Widget build(BuildContext context) => Column(
                children: [
                  if (model.fromCache)
                    OfflineBanner(onRetry: model.loading ? null : model.load),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: model.load,
                      child: users.isEmpty ? const EmptyUsersView() : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: users.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return UserTile(user:user);
                        },
                      ),
                    ),
                  ),
                ],
              );
}
