import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io' show SocketException;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {this.host = 'jsonplaceholder.typicode.com'});

  factory ApiClient.standard() => ApiClient(http.Client());

  final http.Client _client;
  final String host;

  Map<String, String> get _headers => {'Accept': 'application/json'};

  Future<Object?> get(String path) async {
    final uri = Uri.https(host, path);
    final response = await _send(() => _client.get(uri, headers: _headers));
    _check(response, 200);
    return _decode(response);
  }

  Future<Object?> post(String path, Map<String, Object?> payload) async {
    final uri = Uri.https(host, path);
    final response = await _send(
      () => _client.post(
        uri,
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ),
    );
    _check(response, 201);
    return _decode(response);
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      final response = await call().timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        log(
          '${response.statusCode} ${response.request?.method} ${response.request?.url}',
          name: 'api',
        );
      }
      return response;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response response, int expected) {
    final status = response.statusCode;
    if (status == expected) return;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    throw BadResponseException('Unexpected HTTP status $status');
  }

  Object? _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (error) {
      throw BadResponseException(error.message);
    }
  }

  void close() => _client.close();
}
