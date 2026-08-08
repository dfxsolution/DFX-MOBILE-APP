import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/api_client.dart';
import '../core/api/api_exception.dart';
import '../core/storage/language_prefs.dart';
import '../core/storage/token_storage.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../repositories/customer_repository.dart';

final languagePrefsProvider = Provider<LanguagePrefs>((ref) => LanguagePrefs());

// ============================================================================
// FOUNDATION PROVIDERS
// ============================================================================
// These three are the roots every future module builds on: one ApiClient, one
// TokenStorage, one repository per domain.

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(tokenStorage: ref.watch(tokenStorageProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(tokenStorageProvider),
  ),
);

final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => CustomerRepository(ref.watch(apiClientProvider)),
);

/// Convenience accessor for the signed-in user. Null when logged out.
final currentUserProvider = Provider<UserModel?>(
  (ref) => ref.watch(authProvider).user,
);

// ============================================================================
// AUTH STATE
// ============================================================================

enum AuthStatus {
  /// App start — deciding whether a stored session is still valid.
  restoring,
  authenticated,
  unauthenticated,
}

class AuthState {
  final AuthStatus status;
  final UserModel? user;

  /// Set while a login/signup call is in flight, so screens can disable inputs.
  final bool isSubmitting;

  /// Last user-facing error, already translated by ApiException.
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.restoring,
    this.user,
    this.isSubmitting = false,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repo;
  final TokenStorage _tokens;
  final CustomerRepository _customerRepo;
  final LanguagePrefs _languagePrefs;

  AuthNotifier(this._repo, this._tokens, this._customerRepo,
      this._languagePrefs, ApiClient client)
      : super(const AuthState()) {
    // The notifier owns this wiring rather than the ApiClient provider, so the
    // two providers don't form a dependency cycle. When a token refresh fails
    // mid-session, the UI is dropped to logged-out immediately instead of
    // waiting for the next failed request.
    client.onSessionExpired = handleSessionExpired;
  }

  /// Called once on app start (from the splash screen). Restores a stored
  /// session by validating it against /users/me.
  Future<void> restoreSession() async {
    if (!await _tokens.hasSession()) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
      );
      return;
    }

    try {
      final user = await _repo.me();
      await _applySavedLanguage(user);
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    } on ApiException {
      // Stored refresh token is dead or the server is unreachable. Either way
      // the safe outcome is the login screen rather than a broken session.
      await _tokens.clear();
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
      );
    }
  }

  /// The backend has no preferred-language field — it's persisted locally
  /// (SharedPreferences) and overlaid onto the freshly-fetched user here so
  /// it survives restarts instead of resetting to the 'English' default.
  Future<void> _applySavedLanguage(UserModel user) async {
    final saved = await _languagePrefs.read();
    if (saved != null && saved.isNotEmpty) {
      user.preferredLanguage = saved;
    }
  }

  Future<List<TenantOption>> loadTenants() => _repo.fetchTenants();

  /// Registers, then immediately logs in so the user lands in the app rather
  /// than being bounced back to a login form they just filled out.
  Future<bool> signupAndLogin({
    required String name,
    required String password,
    required String tenantId,
    required String tenantName,
    String? email,
    String? phone,
  }) async {
    return _run(() async {
      await _repo.signup(
        name: name,
        password: password,
        tenantId: tenantId,
        email: email,
        phone: phone,
        tenantName: tenantName,
      );
      // Prefer email as the login identifier when present (the backend accepts
      // either, but email is the more reliably unique of the two).
      final identifier =
          (email != null && email.isNotEmpty) ? email : (phone ?? '');
      await _repo.login(username: identifier, password: password);
      final user = await _repo.me(tenantName: tenantName);
      await _applySavedLanguage(user);
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    });
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    return _run(() async {
      await _repo.login(username: username, password: password);
      final user = await _repo.me();
      await _applySavedLanguage(user);
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    });
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Invoked by the ApiClient when a token refresh fails mid-session.
  void handleSessionExpired() {
    if (state.status == AuthStatus.unauthenticated) return;
    state = const AuthState(
      status: AuthStatus.unauthenticated,
      errorMessage: 'Your session expired. Please log in again.',
    );
  }

  /// Refreshes the cached user from /users/me (session validity / role).
  Future<void> refreshUser() async {
    if (state.status != AuthStatus.authenticated) return;
    try {
      final user = await _repo.me(previous: state.user);
      state = state.copyWith(user: user);
    } on ApiException {
      // Non-fatal: keep showing the last known profile.
    }
  }

  /// Refreshes from GET /customer/profile — richer than /users/me (tenant
  /// name, kyc_status, member_since). Used by the Profile module.
  Future<void> refreshProfile() async {
    if (state.status != AuthStatus.authenticated) return;
    try {
      final user = await _customerRepo.getProfile(previous: state.user);
      state = state.copyWith(user: user);
    } on ApiException {
      // Non-fatal: keep showing the last known profile.
    }
  }

  /// Updates name/email via PUT /customer/profile and applies the result.
  /// Returns true on success; on failure, [errorMessage] carries the reason.
  Future<bool> updateProfile({required String name, String? email}) async {
    return _run(() async {
      final user = await _customerRepo.updateProfile(
        name: name,
        email: email,
        previous: state.user,
      );
      state = state.copyWith(user: user);
    });
  }

  void clearError() => state = state.copyWith(clearError: true);

  /// Shared submit wrapper: toggles [isSubmitting] and converts a thrown
  /// ApiException into [errorMessage]. Returns true on success.
  Future<bool> _run(Future<void> Function() action) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await action();
      state = state.copyWith(isSubmitting: false);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Something went wrong. Please try again.',
      );
      return false;
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(tokenStorageProvider),
    ref.watch(customerRepositoryProvider),
    ref.watch(languagePrefsProvider),
    ref.watch(apiClientProvider),
  );
});
