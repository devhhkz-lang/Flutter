import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Учебный вход: только признак сессии лежит в защищённом хранилище.
class ProfileState extends ChangeNotifier {
  ProfileState(this.prefs, this.vault, this.signedIn);
  final SharedPreferences prefs;
  final FlutterSecureStorage vault;
  bool signedIn;
  bool get dark => prefs.getBool('dark') ?? false;
  String get filter => prefs.getString('filter') ?? '';
  String? get photo => prefs.getString('photo');
  Future<void> login(String email, String password) async {
    if (email != 'demo@lab.test' || password != 'mealplan') {
      throw const FormatException('Проверьте логин и пароль');
    }
    await vault.write(key: 'session', value: 'local-demo-session');
    signedIn = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await vault.delete(key: 'session');
    signedIn = false;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    await prefs.setBool('dark', value);
    notifyListeners();
  }

  Future<void> setFilter(String value) async {
    await prefs.setString('filter', value);
    notifyListeners();
  }

  Future<void> setPhoto(String path) async {
    await prefs.setString('photo', path);
    notifyListeners();
  }
}
