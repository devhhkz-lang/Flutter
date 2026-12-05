/// Все параметры сборки читаются в одной точке.
abstract final class Env {
  static const fake = bool.fromEnvironment('USE_FAKES');
  static const host = String.fromEnvironment('PLAN_HOST', defaultValue: '10.0.2.2:3000');
  static const name = String.fromEnvironment('ENV', defaultValue: 'development');
}
