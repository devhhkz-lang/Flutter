import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/storage/secure_store.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Future<void> _openLink(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // Некоторые платформы сообщают об отсутствии обработчика исключением.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No app can open this')));
    }
  }

  List<(String, String)> get details {
    final address = user.address;
    return [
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          if (kDebugMode)
            ListTile(
              title: const Text('Copy token to clipboard'),
              onTap: () async {
                final token = await context.read<SecureStore>().readToken();
                if (token == null || !context.mounted) return;
                await Clipboard.setData(ClipboardData(text: token));
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Token copied')));
                }
              },
            ),
          for (final (label, value) in details)
            if (value.isNotEmpty)
              ListTile(
                title: Text(label),
                subtitle: Text(value),
                onTap: switch (label) {
                  'Email' => () => _openLink(
                    context,
                    Uri(scheme: 'mailto', path: value),
                  ),
                  'Phone' => () => _openLink(
                    context,
                    Uri(scheme: 'tel', path: user.phoneDigits),
                  ),
                  'Website' => () => _openLink(
                    context,
                    Uri.parse('https://$value'),
                  ),
                  _ => null,
                },
              ),
        ],
      ),
    );
  }
}
