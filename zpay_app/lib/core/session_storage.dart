import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the refresh token (and last-known access token) so a session survives
/// an app restart. Abstract so widget tests can swap in an in-memory fake instead
/// of touching the platform's secure-storage channel.
abstract class SessionStorage {
  Future<void> saveTokens({required String accessToken, required String refreshToken});

  Future<String?> readAccessToken();

  Future<String?> readRefreshToken();

  Future<void> clear();
}

/// OS-backed secure storage. On web this falls back to browser storage, which
/// flutter_secure_storage documents as not truly secure -- acceptable for local
/// development/demo use, not a claim of production hardening.
class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'zpay.accessToken';
  static const _refreshTokenKey = 'zpay.refreshToken';

  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: accessToken),
      _storage.write(key: _refreshTokenKey, value: refreshToken),
    ]);
  }

  @override
  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  @override
  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  @override
  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
    ]);
  }
}
