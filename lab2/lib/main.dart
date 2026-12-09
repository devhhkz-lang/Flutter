import 'package:lab2/core/ui/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/api/transport.dart';
import 'core/env.dart';
import 'core/ui/home.dart';
import 'features/catalogue/catalogue_state.dart';
import 'features/catalogue/fake_catalogue_repository.dart';
import 'features/catalogue/http_catalogue_repository.dart';
import 'features/catalogue/recipe_screen.dart';
import 'features/plans/edit_screen.dart';
import 'features/plans/fake_plan_repository.dart';
import 'features/plans/http_plan_repository.dart';
import 'features/plans/plan_state.dart';
import 'features/profile/about_screen.dart';
import 'features/profile/login_screen.dart';
import 'features/profile/profile_state.dart';

/// Единственное место выбора между сетью и автономными репозиториями.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Локальная сборка macOS сохраняет сессию в личной связке ключей.
  const vault = FlutterSecureStorage(mOptions: MacOsOptions(usesDataProtectionKeychain: false));
  final prefs = await SharedPreferences.getInstance();
  final profile = ProfileState(prefs, vault, await vault.read(key: 'session') != null);
  final info = await PackageInfo.fromPlatform();
  final client = createTransport();
  final catalogue = Env.fake
      ? FakeCatalogueRepository()
      : HttpCatalogueRepository(
          ApiClient(client, 'www.themealdb.com'),
          await getApplicationDocumentsDirectory(),
        );
  final plans = Env.fake
      ? FakePlanRepository()
      : HttpPlanRepository(
          ApiClient(
            client,
            Env.host,
            local: Env.host == Env.localHost,
            token: () => vault.read(key: 'session'),
          ),
        );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: profile),
        ChangeNotifierProvider(create: (_) => CatalogueState(catalogue)),
        ChangeNotifierProvider(create: (_) => PlanState(plans)),
      ],
      child: Builder(
        builder: (context) {
          final p = context.watch<ProfileState>();
          return MaterialApp(
            title: 'Что готовим?',
            theme: ThemeData(colorSchemeSeed: Colors.teal),
            darkTheme: ThemeData(brightness: Brightness.dark, colorSchemeSeed: Colors.teal),
            themeMode: p.dark ? ThemeMode.dark : ThemeMode.light,
            home: p.signedIn ? const Home() : const LoginScreen(),
            routes: {
              Routes.recipe: (_) => const RecipeScreen(),
              Routes.edit: (_) => const EditScreen(),
              Routes.about: (_) => AboutScreen(info),
            },
          );
        },
      ),
    ),
  );
}
