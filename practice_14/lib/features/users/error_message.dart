import '../../core/api/api_exception.dart';

String errorMessage(ApiException error) => switch (error) {
  NoConnectionException() => 'No network connection.',
  NotFoundException() => 'The requested resource was not found.',
  UnauthorizedException() => 'The server denied access.',
  ServerException(:final status) => 'The server returned an error ($status).',
  BadResponseException() => 'The server returned an unreadable response.',
};
