import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  const SecureStore();

  static const _key = 'session_token';
  final _storage = const FlutterSecureStorage(
    // Обычный macOS Keychain работает с локальной подписью flutter run.
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  Future<void> saveToken(String token) =>
      _storage.write(key: _key, value: token);
  Future<String?> readToken() => _storage.read(key: _key);
  Future<void> clear() => _storage.delete(key: _key);
}
