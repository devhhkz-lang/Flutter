import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/users/http_user_repository.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  const store = SecureStore();

  // Загружаем настройки и сессию до первого кадра.
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final avatarPath = await prefs.getString('avatarPath');
  final apiHost = kDebugMode
      ? await prefs.getString(Env.debugHostPreference) ?? Env.host
      : Env.host;
  final token = await store.readToken();

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => store),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token)),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            city: city,
            avatarPath: avatarPath,
          ),
        ),
        Provider(
          create: (_) => ApiClient.live(store, host: apiHost),
          dispose: (_, api) => api.close(),
        ),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.select((SettingsModel model) => model.dark);
    final signedIn = context.watch<AuthModel>().signedIn;

    return MaterialApp(
      // Новый Navigator закрывает все экраны старой сессии при выходе.
      key: ValueKey(signedIn),
      title: 'Users',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: signedIn
          ? ChangeNotifierProvider(
              create: (context) {
                final api = context.read<ApiClient>();
                // final UserRepository repo = FakeUserRepository();
                final UserRepository repo = Env.useFakes
                    ? FakeUserRepository()
                    : HttpUserRepository(api, UsersCache());
                final model = UsersModel(repo);
                unawaited(model.load());
                return model;
              },
              child: const UsersScreen(),
            )
          : const LoginScreen(),
    );
  }
}
