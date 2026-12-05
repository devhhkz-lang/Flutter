part of 'api_exception.dart';

final class RequestException extends ApiException {
  final int status;
  const RequestException(this.status);
}
