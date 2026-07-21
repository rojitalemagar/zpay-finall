import '../core/api_client.dart';
import '../models/user.dart';

class AuthResult {
  const AuthResult({required this.user, required this.accessToken, required this.refreshToken});

  final ZPayUser user;
  final String accessToken;
  final String refreshToken;
}

/// Abstract so widget tests can inject an in-memory fake instead of hitting the network.
abstract class AuthService {
  Future<AuthResult> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  });

  Future<AuthResult> login({required String identifier, required String password});

  Future<AuthResult> refresh(String refreshToken);

  Future<void> logout(String refreshToken);

  Future<void> setPin(String pin);

  /// Returns the dev-mode OTP code when the server echoes one back (see backend README);
  /// null in a real deployment where a real SMS provider is wired up.
  Future<String?> sendOtp();

  Future<void> verifyOtp(String code);
}

class HttpAuthService implements AuthService {
  HttpAuthService(this._client);

  final ApiClient _client;

  AuthResult _parseAuthResult(Map<String, dynamic> json) {
    final tokens = json['tokens'] as Map<String, dynamic>;
    return AuthResult(
      user: ZPayUser.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: tokens['accessToken'] as String,
      refreshToken: tokens['refreshToken'] as String,
    );
  }

  @override
  Future<AuthResult> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    final json = await _client.post(
      '/auth/register',
      auth: false,
      body: {'fullName': fullName, 'phone': phone, 'email': email, 'password': password},
    );
    return _parseAuthResult(json as Map<String, dynamic>);
  }

  @override
  Future<AuthResult> login({required String identifier, required String password}) async {
    final json = await _client.post(
      '/auth/login',
      auth: false,
      body: {'identifier': identifier, 'password': password},
    );
    return _parseAuthResult(json as Map<String, dynamic>);
  }

  @override
  Future<AuthResult> refresh(String refreshToken) async {
    final json = await _client.post('/auth/refresh', auth: false, body: {'refreshToken': refreshToken});
    return _parseAuthResult(json as Map<String, dynamic>);
  }

  @override
  Future<void> logout(String refreshToken) async {
    await _client.post('/auth/logout', auth: false, body: {'refreshToken': refreshToken});
  }

  @override
  Future<void> setPin(String pin) async {
    await _client.post('/auth/pin', body: {'pin': pin});
  }

  @override
  Future<String?> sendOtp() async {
    final json = await _client.post('/auth/otp/send');
    return (json as Map<String, dynamic>)['devCode'] as String?;
  }

  @override
  Future<void> verifyOtp(String code) async {
    await _client.post('/auth/otp/verify', body: {'code': code});
  }
}
