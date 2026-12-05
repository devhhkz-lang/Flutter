part 'no_connection_exception.dart';
part 'unauthorized_exception.dart';
part 'missing_exception.dart';
part 'server_exception.dart';
part 'request_exception.dart';
part 'bad_response_exception.dart';

/// Закрытая иерархия заставляет обработать новый тип ошибки при компиляции.
sealed class ApiException implements Exception {
  const ApiException();
  String get message => switch (this) {
    NoConnectionException() => 'Нет соединения с сервером',
    UnauthorizedException() => 'Требуется вход',
    MissingException() => 'Запись не найдена',
    ServerException(:final status) => 'Ошибка сервера ($status)',
    RequestException(:final status) => 'Запрос отклонён ($status)',
    BadResponseException(:final field) => 'Некорректный ответ: $field',
  };
}
