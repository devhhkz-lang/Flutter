import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_model.dart';

String _errorMessage(ApiException error) => switch (error) {
  NoConnectionException() => 'No network connection.',
  NotFoundException() => 'The requested resource was not found.',
  UnauthorizedException() => 'The server denied access.',
  ServerException(:final status) => 'The server returned an error ($status).',
  BadResponseException() => 'The server returned an unreadable response.',
};

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      floatingActionButton: model.loading || model.error != null
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => const _NewUserScreen()),
                );
              },
              icon: const Icon(Icons.person_add),
              label: const Text('New user'),
            ),
      body: model.loading && model.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : switch (model.error) {
              null => RefreshIndicator(
                onRefresh: model.load,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: model.items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final user = model.items[index];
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
                            builder: (_) => _UserDetailScreen(user: user),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              final NoConnectionException error => _LoadError(
                message: _errorMessage(error),
                onRetry: model.load,
              ),
              final ServerException error => _LoadError(
                message: _errorMessage(error),
                onRetry: model.load,
              ),
              final ApiException error &&
                  (NotFoundException() ||
                      UnauthorizedException() ||
                      BadResponseException()) =>
                _LoadError(message: _errorMessage(error)),
            },
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, this.onRetry});

  final String message;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}

class _UserDetailScreen extends StatelessWidget {
  const _UserDetailScreen({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final address = user.address;
    final details = [
      ('ID', '${user.id}'),
      ('Username', user.username),
      ('Email', user.email),
      ('Phone', user.phone),
      ('Website', user.website ?? ''),
      ('Street', address.street),
      ('Suite', address.suite),
      ('City', address.city),
      ('ZIP code', address.zipcode),
      if (address.street.isNotEmpty || address.city.isNotEmpty)
        ('Coordinates', '${address.geo.lat}, ${address.geo.lng}'),
      ('Company', user.company.name),
      ('Catchphrase', user.company.catchPhrase),
      ('Business', user.companyBusiness),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          for (final (label, value) in details)
            if (value.isNotEmpty)
              ListTile(
                title: Text(label),
                subtitle: Text(value),
                onTap: label == 'Phone' || label == 'Website' ? () {} : null,
              ),
        ],
      ),
    );
  }
}

class _NewUserScreen extends StatefulWidget {
  const _NewUserScreen();

  @override
  State<_NewUserScreen> createState() => _NewUserScreenState();
}

class _NewUserScreenState extends State<_NewUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  bool _saving = false;

  Future<void> _save() async {
    if (_saving || _formKey.currentState?.validate() != true) return;
    final model = context.read<UsersModel>();
    setState(() => _saving = true);

    try {
      await model.create(
        User.draft(
          name: _name.text.trim(),
          username: _username.text.trim(),
          email: _email.text.trim(),
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_errorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('New user')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextFormField(
            controller: _name,
            enabled: !_saving,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter a name.' : null,
          ),
          TextFormField(
            controller: _username,
            enabled: !_saving,
            decoration: const InputDecoration(labelText: 'Username'),
            validator: (value) =>
                RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch((value ?? '').trim())
                ? null
                : 'Enter a username using letters, digits, ., _ or -.',
          ),
          TextFormField(
            controller: _email,
            enabled: !_saving,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
            validator: (value) =>
                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                    .hasMatch((value ?? '').trim())
                ? null
                : 'Enter a valid email.',
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving…' : 'Save'),
          ),
        ],
      ),
    ),
  );
}
