import 'auth_api.dart';
import 'models.dart';
import 'secure_token_storage.dart';

class SessionManager {
  SessionManager({required this.api, required this.storage});

  final AuthApi api;
  final TokenStorage storage;
  AuthUser? user;
  bool isInitializing = true;

  bool get isAuthenticated => user != null;

  Future<void> restore() async {
    final accessToken = await storage.readAccessToken();
    final refreshToken = await storage.readRefreshToken();
    if (accessToken == null || refreshToken == null) {
      isInitializing = false;
      return;
    }

    api.client.setAccessToken(accessToken);
    try {
      user = await api.me();
    } catch (_) {
      final newToken = await refreshSession();
      if (newToken != null) {
        try {
          user = await api.me();
        } catch (_) {
          await clear();
        }
      } else {
        await clear();
      }
    }
    isInitializing = false;
  }

  Future<void> saveLogin(AuthTokens tokens) async {
    await storage.saveTokens(tokens.accessToken, tokens.refreshToken);
    api.client.setAccessToken(tokens.accessToken);
    user = await api.me();
  }

  Future<String?> refreshSession() async {
    final refreshToken = await storage.readRefreshToken();
    if (refreshToken == null) return null;
    try {
      final tokens = await api.refresh(refreshToken);
      await storage.saveTokens(tokens.accessToken, tokens.refreshToken);
      api.client.setAccessToken(tokens.accessToken);
      return tokens.accessToken;
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    final refreshToken = await storage.readRefreshToken();
    try {
      if (refreshToken != null) await api.logout(refreshToken);
    } finally {
      await clear();
    }
  }

  Future<void> clear() async {
    await storage.clear();
    api.client.setAccessToken(null);
    user = null;
  }
}
