part of 'api_exception.dart';

final class ServerException extends ApiException {
  final int status;
  const ServerException(this.status);
}
