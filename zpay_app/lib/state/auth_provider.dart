import 'dart:async';

import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../core/session_storage.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

/// Owns the current session: the logged-in user, the refresh token, and wiring
/// [ApiClient] so it can silently refresh an expired access token or fall back to
/// a logged-out state when the refresh token itself is no longer valid.
class AuthProvider extends ChangeNotifier {
  AuthProvider({required AuthService authService, required SessionStorage sessionStorage, required ApiClient apiClient})
    : _authService = authService,
      _sessionStorage = sessionStorage,
      _apiClient = apiClient {
    _apiClient.refreshAccessToken = _attemptSilentRefresh;
    _apiClient.onSessionExpired = () {
      unawaited(_clearSession());
    };
  }

  final AuthService _authService;
  final SessionStorage _sessionStorage;
  final ApiClient _apiClient;

  ZPayUser? _user;
  String? _refreshToken;
  bool _isBootstrapping = true;

  ZPayUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isBootstrapping => _isBootstrapping;

  /// Called once at app start: tries to restore a session from the refresh token
  /// saved in secure storage so the user doesn't have to log in every launch.
  Future<void> bootstrap() async {
    final storedRefreshToken = await _sessionStorage.readRefreshToken();
    if (storedRefreshToken != null) {
      try {
        final result = await _authService.refresh(storedRefreshToken);
        await _applyAuthResult(result);
      } catch (_) {
        await _clearSession();
      }
    }
    _isBootstrapping = false;
    notifyListeners();
  }

  Future<void> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    final result = await _authService.register(fullName: fullName, phone: phone, email: email, password: password);
    await _applyAuthResult(result);
  }

  Future<void> login({required String identifier, required String password}) async {
    final result = await _authService.login(identifier: identifier, password: password);
    await _applyAuthResult(result);
  }

  Future<void> logout() async {
    final refreshToken = _refreshToken;
    if (refreshToken != null) {
      try {
        await _authService.logout(refreshToken);
      } catch (_) {
        // Best-effort revoke -- still clear the local session below either way.
      }
    }
    await _clearSession();
  }

  Future<void> setPin(String pin) async {
    await _authService.setPin(pin);
    _user = _user?.copyWith(hasPin: true);
    notifyListeners();
  }

  Future<String?> sendOtp() => _authService.sendOtp();

  Future<void> verifyOtp(String code) async {
    await _authService.verifyOtp(code);
    _user = _user?.copyWith(phoneVerified: true);
    notifyListeners();
  }

  Future<void> _applyAuthResult(AuthResult result) async {
    _user = result.user;
    _refreshToken = result.refreshToken;
    _apiClient.accessToken = result.accessToken;
    await _sessionStorage.saveTokens(accessToken: result.accessToken, refreshToken: result.refreshToken);
    notifyListeners();
  }

  Future<bool> _attemptSilentRefresh() async {
    final refreshToken = _refreshToken;
    if (refreshToken == null) return false;
    try {
      final result = await _authService.refresh(refreshToken);
      await _applyAuthResult(result);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _clearSession() async {
    _user = null;
    _refreshToken = null;
    _apiClient.accessToken = null;
    await _sessionStorage.clear();
    notifyListeners();
  }
}
