import 'package:http/http.dart' as http;

/// Точка создания транспорта изолирует библиотеку HTTP от экранов.
http.Client createTransport() => http.Client();
