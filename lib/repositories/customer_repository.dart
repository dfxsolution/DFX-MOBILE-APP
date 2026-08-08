import '../core/api/api_client.dart';
import '../models/user_model.dart';

// ============================================================================
// CUSTOMER REPOSITORY
// ============================================================================
// Wraps GET/PUT /customer/profile. Kept separate from AuthRepository because
// this endpoint returns richer, tenant-aware data (tenant_name, kyc_status,
// member_since) than /users/me, which auth only uses for session validation.
class CustomerRepository {
  final ApiClient _api;

  CustomerRepository(this._api);

  Future<UserModel> getProfile({UserModel? previous}) async {
    final data = await _api.get('/customer/profile');
    final profile = data['profile'];
    return UserModel.fromProfileJson(
      profile is Map<String, dynamic> ? profile : const {},
      previous: previous,
    );
  }

  /// Only `name` and `email` are sent — this app has no UI for changing phone
  /// or avatar yet, even though the backend's ProfileUpdateRequest accepts
  /// them too.
  Future<UserModel> updateProfile({
    required String name,
    String? email,
    UserModel? previous,
  }) async {
    final data = await _api.put('/customer/profile', body: {
      'name': name,
      if (email != null && email.isNotEmpty) 'email': email,
    });
    final profile = data['profile'];
    return UserModel.fromProfileJson(
      profile is Map<String, dynamic> ? profile : const {},
      previous: previous,
    );
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) {
    return _api.put('/customer/change-password', body: {
      'old_password': oldPassword,
      'new_password': newPassword,
    });
  }
}
