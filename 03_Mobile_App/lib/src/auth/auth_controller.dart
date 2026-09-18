import 'package:flutter/foundation.dart';

import 'models.dart';
import 'session_manager.dart';

class AuthController extends ChangeNotifier {
  AuthController(this.session);

  final SessionManager session;
  String? error;
  bool isLoading = false;

  bool get isInitializing => session.isInitializing;
  bool get isAuthenticated => session.isAuthenticated;
  AuthUser? get user => session.user;

  Future<bool> login(String email, String password) async {
    return _run(() async {
      final tokens = await session.api.login(email, password);
      await session.saveLogin(tokens);
      return true;
    });
  }

  Future<bool> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    return _run(() async {
      await session.api.register(
        name: name,
        phone: phone,
        email: email,
        password: password,
      );
      return true;
    });
  }

  Future<bool> verifyPhone(String phone, String otp) async {
    return _run(() async {
      await session.api.verifyPhone(phone, otp);
      return true;
    });
  }

  Future<bool> requestPhoneOtp(String phone) async {
    return _run(() async {
      await session.api.requestPhoneOtp(phone);
      return true;
    });
  }

  Future<bool> verifyEmail(String token) async {
    return _run(() async {
      await session.api.verifyEmail(token);
      return true;
    });
  }

  Future<bool> loginAfterVerification(String email, String password) {
    return login(email, password);
  }

  Future<void> logout() async {
    isLoading = true;
    notifyListeners();
    await session.logout();
    isLoading = false;
    notifyListeners();
  }

  Future<bool> _run(Future<bool> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      return await action();
    } on ApiException catch (exception) {
      error = exception.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
