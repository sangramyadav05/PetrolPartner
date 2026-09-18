import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:petrolpartner_mobile/src/auth/api_client.dart';
import 'package:petrolpartner_mobile/src/auth/models.dart';

class FakeHttpClient extends http.BaseClient {
  FakeHttpClient(this.responses);

  final List<http.StreamedResponse> responses;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return responses.removeAt(0);
  }
}

http.StreamedResponse response(int status, Map<String, dynamic> body) {
  return http.StreamedResponse(
    Stream.value(utf8.encode(jsonEncode(body))),
    status,
  );
}

void main() {
  test('parses successful API responses', () async {
    final client = ApiClient(
      client: FakeHttpClient([
        response(200, {'status': 'ok'}),
      ]),
    );

    final result = await client.get('/health');

    expect(result['status'], 'ok');
  });

  test('refreshes once and retries an expired access token', () async {
    var refreshCalls = 0;
    final client = ApiClient(
      client: FakeHttpClient([
        response(401, {'message': 'expired'}),
        response(200, {'id': 'user-1'}),
      ]),
      refreshToken: () async {
        refreshCalls++;
        return 'new-access-token';
      },
    );
    client.setAccessToken('old-access-token');

    final result = await client.get('/auth/me');

    expect(result['id'], 'user-1');
    expect(refreshCalls, 1);
  });

  test('surfaces backend errors without exposing token state', () async {
    final client = ApiClient(
      client: FakeHttpClient([
        response(401, {'message': 'Invalid credentials'}),
      ]),
    );

    expect(
      () => client.post('/auth/login', {'email': 'person@example.com'}),
      throwsA(isA<ApiException>()),
    );
  });
}
