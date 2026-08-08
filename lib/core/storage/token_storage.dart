import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// ============================================================================
// TOKEN STORAGE — encrypted at rest (Keystore on Android, Keychain on iOS)
// ============================================================================
// Access and refresh tokens are the only things stored here. Non-sensitive
// preferences (selected language, etc.) belong in SharedPreferences instead —
// secure storage is comparatively slow and should not be used as a cache.
class TokenStorage {
  static const _kAccessToken = 'jros_access_token';
  static const _kRefreshToken = 'jros_refresh_token';

  final FlutterSecureStorage _storage;

  TokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: _kAccessToken, value: accessToken),
      _storage.write(key: _kRefreshToken, value: refreshToken),
    ]);
  }

  Future<String?> readAccessToken() => _storage.read(key: _kAccessToken);

  Future<String?> readRefreshToken() => _storage.read(key: _kRefreshToken);

  Future<bool> hasSession() async =>
      (await readRefreshToken())?.isNotEmpty ?? false;

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _kAccessToken),
      _storage.delete(key: _kRefreshToken),
    ]);
  }
}
