import 'api_client.dart';
import 'models.dart';

class AuthApi {
  const AuthApi(this.client);

  final ApiClient client;

  Future<AuthUser> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final response = await client.post('/auth/register', {
      'name': name,
      'phone': phone,
      'email': email,
      'password': password,
    });
    return AuthUser.fromJson(response['user'] as Map<String, dynamic>);
  }

  Future<void> requestPhoneOtp(String phone) async {
    await client.post('/auth/phone/request', {'phone': phone});
  }

  Future<AuthUser> verifyPhone(String phone, String otp) async {
    final response = await client.post('/auth/phone/verify', {
      'phone': phone,
      'otp': otp,
    });
    return AuthUser.fromJson(response['user'] as Map<String, dynamic>);
  }

  Future<void> requestEmailVerification() async {
    await client.post('/auth/email/request', {});
  }

  Future<AuthUser> verifyEmail(String token) async {
    final response = await client.post('/auth/email/verify', {'token': token});
    return AuthUser.fromJson(response['user'] as Map<String, dynamic>);
  }

  Future<AuthTokens> login(String email, String password) async {
    final response = await client.post('/auth/login', {
      'email': email,
      'password': password,
    });
    return AuthTokens.fromJson(response);
  }

  Future<AuthTokens> refresh(String refreshToken) async {
    final response = await client.post('/auth/refresh', {
      'refreshToken': refreshToken,
    });
    return AuthTokens.fromJson(response);
  }

  Future<AuthUser> me() async {
    final response = await client.get('/auth/me');
    return AuthUser.fromJson(response);
  }

  Future<void> logout(String refreshToken) async {
    await client.post('/auth/logout', {'refreshToken': refreshToken});
  }
}
