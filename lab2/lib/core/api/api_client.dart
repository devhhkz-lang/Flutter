import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// Клиент привязан к одному серверу: токен никогда не уходит в публичный каталог.
class ApiClient {
  ApiClient(this.client, this.host, {this.token, this.local = false});
  final http.Client client;
  final String host;
  final Future<String?> Function()? token;
  final bool local;
  Future<dynamic> request(String method, String path, {Map<String, String>? query, Object? body}) async {
    final uri = local && kDebugMode ? Uri.http(host, path, query) : Uri.https(host, path, query);
    final request = http.Request(method, uri);
    final secret = await token?.call();
    if (secret != null) request.headers['Authorization'] = 'Bearer $secret';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final timer = Stopwatch()..start();
    try {
      final response = await _send(request).timeout(const Duration(seconds: 10));
      if (kDebugMode) log('$method $path ${response.statusCode} ${timer.elapsedMilliseconds}ms', name: 'api');
      _check(response.statusCode);
      if (response.bodyBytes.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on SocketException {
      throw NoConnectionException();
    } on http.ClientException {
      throw NoConnectionException();
    } on TimeoutException {
      throw NoConnectionException();
    } on FormatException {
      throw const BadResponseException('JSON');
    }
  }

  /// Таймаут охватывает и заголовки, и чтение тела.
  Future<http.Response> _send(http.Request request) async =>
      http.Response.fromStream(await client.send(request));
  void _check(int status) {
    if (status == 401) throw UnauthorizedException();
    if (status == 404) throw MissingException();
    if (status >= 500) throw ServerException(status);
    if (status < 200 || status >= 300) throw RequestException(status);
  }
}
