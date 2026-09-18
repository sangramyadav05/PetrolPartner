import 'package:flutter_test/flutter_test.dart';

import 'package:petrolpartner_mobile/src/auth/api_client.dart';
import 'package:petrolpartner_mobile/src/auth/auth_api.dart';
import 'package:petrolpartner_mobile/src/auth/models.dart';
import 'package:petrolpartner_mobile/src/auth/secure_token_storage.dart';
import 'package:petrolpartner_mobile/src/auth/session_manager.dart';

class FakeStorage implements TokenStorage {
  String? access;
  String? refresh;

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
  }

  @override
  Future<String?> readAccessToken() async => access;

  @override
  Future<String?> readRefreshToken() async => refresh;

  @override
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    access = accessToken;
    refresh = refreshToken;
  }
}

class FakeAuthApi extends AuthApi {
  FakeAuthApi() : super(ApiClient());

  @override
  Future<AuthTokens> refresh(String refreshToken) async {
    return const AuthTokens(
      accessToken: 'new-access',
      refreshToken: 'new-refresh',
    );
  }

  @override
  Future<AuthUser> me() async {
    return const AuthUser(
      id: 'user-1',
      name: 'Aarav',
      phone: '+919876543210',
      email: 'aarav@example.com',
      phoneVerified: true,
      emailVerified: true,
      accountStatus: 'ACTIVE',
      role: 'USER',
    );
  }
}

void main() {
  test('restores a session and refreshes expired credentials', () async {
    final storage = FakeStorage()
      ..access = 'expired-access'
      ..refresh = 'refresh-token';
    final session = SessionManager(api: FakeAuthApi(), storage: storage);

    await session.restore();

    expect(session.isAuthenticated, isTrue);
    expect(session.user?.email, 'aarav@example.com');
    expect(storage.access, 'expired-access');
  });

  test('clears tokens on logout even when local state is cleared', () async {
    final storage = FakeStorage()
      ..access = 'access'
      ..refresh = 'refresh';
    final session = SessionManager(api: FakeAuthApi(), storage: storage);

    await session.clear();

    expect(storage.access, isNull);
    expect(storage.refresh, isNull);
    expect(session.isAuthenticated, isFalse);
  });
}
