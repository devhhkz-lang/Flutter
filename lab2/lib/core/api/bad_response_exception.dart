part of 'api_exception.dart';

final class BadResponseException extends ApiException {
  final String field;
  const BadResponseException(this.field);
}
