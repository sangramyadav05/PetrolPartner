import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

typedef TokenRefresher = Future<String?> Function();

class ApiClient {
  ApiClient({http.Client? client, TokenRefresher? refreshToken})
    : _client = client ?? http.Client(),
      _refreshToken = refreshToken;

  static const backendUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  final http.Client _client;
  final TokenRefresher? _refreshToken;
  String? _accessToken;
  bool _isRefreshing = false;

  void setAccessToken(String? token) => _accessToken = token;

  Future<dynamic> get(String path) async {
    return _send('GET', path);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    return _send('POST', path, body: body);
  }

  Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    return _send('PATCH', path, body: body);
  }

  Future<dynamic> delete(String path) async {
    return _send('DELETE', path);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool retry = true,
  }) async {
    final request = http.Request(method, Uri.parse('$backendUrl/api/v1$path'));
    request.headers['Content-Type'] = 'application/json';
    if (_accessToken != null) {
      request.headers['Authorization'] = 'Bearer $_accessToken';
    }
    if (body != null) request.body = jsonEncode(body);

    try {
      final response = await _client
          .send(request)
          .timeout(const Duration(seconds: 15));
      final rawBody = await response.stream.bytesToString();
      final responseBody = rawBody.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(rawBody);

      if (response.statusCode == 401 &&
          retry &&
          _refreshToken != null &&
          !_isRefreshing) {
        _isRefreshing = true;
        final newToken = await _refreshToken();
        _isRefreshing = false;
        if (newToken != null) {
          _accessToken = newToken;
          return _send(method, path, body: body, retry: false);
        }
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          _messageFrom(responseBody),
          statusCode: response.statusCode,
        );
      }
      return responseBody;
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException('The backend returned an invalid response.');
    } catch (_) {
      throw const ApiException(
        'Unable to reach the backend. Check your connection.',
      );
    }
  }

  String _messageFrom(dynamic body) {
    if (body is! Map<String, dynamic>) {
      return 'The request failed. Please try again.';
    }
    final message = body['message'];
    if (message is List) {
      return message.join(', ');
    }
    if (message is String && message.isNotEmpty) return message;
    return 'The request failed. Please try again.';
  }
}
