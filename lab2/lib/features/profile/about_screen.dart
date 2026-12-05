import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

/// Версия берётся из установленного пакета.
class AboutScreen extends StatelessWidget {
  const AboutScreen(this.info, {super.key});
  final PackageInfo info;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('О приложении')),
    body: ListView(
      children: [
        ListTile(
          title: Text('Что готовим? ${info.version} (${info.buildNumber})'),
          subtitle: Text(
            '${kReleaseMode ? "release" : "development"} · ${Env.name}\n${Env.fake ? "Офлайн-демо" : Env.host}',
          ),
        ),
        ListTile(
          title: const Text('Лицензии'),
          onTap: () => showLicensePage(context: context),
        ),
      ],
    ),
  );
}
