import '../core/api/api_client.dart';
import '../core/storage/token_storage.dart';
import '../models/user_model.dart';

// ============================================================================
// AUTH REPOSITORY
// ============================================================================
// Thin, typed mapping onto the backend's auth surface. Holds no state — the
// provider layer owns that. Every method either returns a model or throws an
// ApiException.
class AuthRepository {
  final ApiClient _api;
  final TokenStorage _tokens;

  AuthRepository(this._api, this._tokens);

  /// Public store list for the "Select Jewellery Provider" dropdown.
  /// Unauthenticated — safe to call before login.
  Future<List<TenantOption>> fetchTenants() async {
    final data = await _api.get('/tenants/public');
    final raw = (data['tenants'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(TenantOption.fromJson)
        .toList();
  }

  /// Registers a customer. Returns the created user; does NOT log them in —
  /// the backend requires a separate login call afterwards.
  Future<UserModel> signup({
    required String name,
    required String password,
    required String tenantId,
    String? email,
    String? phone,
    String? tenantName,
  }) async {
    final data = await _api.post('/auth/signup', body: {
      'name': name,
      'password': password,
      'tenant_id': tenantId,
      if (email != null && email.isNotEmpty) 'email': email,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    });

    final user = data['user'];
    return UserModel.fromJson(
      user is Map<String, dynamic> ? user : const {},
      jewelleryProvider: tenantName,
    );
  }

  /// Authenticates and persists the token pair. `username` is an email OR a
  /// phone number — the backend accepts either.
  Future<void> login({
    required String username,
    required String password,
  }) async {
    final data = await _api.post('/auth/login', body: {
      'username': username,
      'password': password,
    });

    final access = data['access_token'] as String?;
    final refresh = data['refresh_token'] as String?;
    if (access == null || refresh == null) {
      throw const _MalformedAuthResponse();
    }
    await _tokens.saveTokens(accessToken: access, refreshToken: refresh);
  }

  /// Current authenticated user. Also serves as the session-validity probe on
  /// app start — a 401 here means the stored refresh token is dead.
  Future<UserModel> me({UserModel? previous, String? tenantName}) async {
    final data = await _api.get('/users/me');
    final user = data['user'];
    return UserModel.fromJson(
      user is Map<String, dynamic> ? user : const {},
      previous: previous,
      jewelleryProvider: tenantName,
    );
  }

  /// Revokes the refresh token server-side, then clears local storage.
  /// Local state is cleared even if the network call fails, so the user is
  /// never stuck in a half-logged-out state.
  Future<void> logout({bool allDevices = false}) async {
    final refresh = await _tokens.readRefreshToken();
    try {
      await _api.post('/auth/logout', body: {
        if (refresh != null) 'refresh_token': refresh,
        'all_devices': allDevices,
      });
    } catch (_) {
      // Intentionally swallowed — see doc comment.
    } finally {
      await _tokens.clear();
    }
  }

  Future<void> forgotPassword(String email) =>
      _api.post('/auth/forgot-password', body: {'email': email});
}

class _MalformedAuthResponse implements Exception {
  const _MalformedAuthResponse();
  @override
  String toString() => 'Login succeeded but no tokens were returned.';
}
