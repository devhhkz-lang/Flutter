import 'dart:io';

/// Все параметры сборки читаются в одной точке.
abstract final class Env {
  static const fake = bool.fromEnvironment('USE_FAKES');
  static String get localHost => Platform.isMacOS ? '127.0.0.1:3000' : '10.0.2.2:3000';
  static const _host = String.fromEnvironment('PLAN_HOST');
  static String get host => _host.isEmpty ? localHost : _host;
  static const name = String.fromEnvironment('ENV', defaultValue: 'development');
}
