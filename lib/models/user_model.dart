// ============================================================================
// USER DATA MODEL
// ============================================================================
// Mirrors the backend's UserResponse (GET /users/me, POST /auth/signup).
//
// Fields marked "local-only" below have no backend counterpart yet. They are
// retained so the existing profile screens keep working unchanged; they are NOT
// persisted server-side and will reset on reinstall until the backend grows
// equivalent columns.
class UserModel {
  // -- Server-backed ---------------------------------------------------------
  String id;
  String? tenantId;
  String name;
  String mobileNumber; // backend: phone
  String email;
  String selectedRole; // backend: role (server-assigned, never client-chosen)
  String kycStatus;
  String memberSince;
  bool isActive;

  /// Display name of the customer's jewellery store. Populated from the tenant
  /// list at signup and from the profile endpoint thereafter.
  String jewelleryProvider;

  // -- Local-only (no backend field yet) ------------------------------------
  String preferredLanguage;
  String dob;
  String gender;
  String address;
  String panNumber;
  String aadharNumber;

  UserModel({
    this.id = '',
    this.tenantId,
    required this.name,
    required this.mobileNumber,
    this.email = '',
    this.selectedRole = 'Customer',
    this.kycStatus = 'Pending',
    this.memberSince = '',
    this.isActive = true,
    this.jewelleryProvider = '',
    this.preferredLanguage = 'English',
    this.dob = '05 May 1995',
    this.gender = 'Male',
    this.address = '123 Gold Market Road,\nT Nagar, Chennai - 600017',
    this.panNumber = '',
    this.aadharNumber = '',
  });

  /// Builds from the backend's UserResponse shape. `jewelleryProvider` is not
  /// part of that payload — pass it through when the tenant name is known
  /// (e.g. carried over from the signup dropdown or the profile endpoint).
  factory UserModel.fromJson(
    Map<String, dynamic> json, {
    String? jewelleryProvider,
    UserModel? previous,
  }) {
    return UserModel(
      id: (json['id'] ?? '') as String,
      tenantId: json['tenant_id'] as String?,
      name: (json['name'] ?? '') as String,
      mobileNumber: (json['phone'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      selectedRole: (json['role'] ?? 'Customer') as String,
      kycStatus: (json['kyc_status'] ?? 'Pending') as String,
      memberSince: (json['member_since'] ?? '') as String,
      isActive: (json['is_active'] ?? true) as bool,
      jewelleryProvider:
          jewelleryProvider ?? previous?.jewelleryProvider ?? '',
      // Carry local-only fields across refreshes so they survive a /users/me
      // round trip within a session.
      preferredLanguage: previous?.preferredLanguage ?? 'English',
      dob: previous?.dob ?? '05 May 1995',
      gender: previous?.gender ?? 'Male',
      address: previous?.address ??
          '123 Gold Market Road,\nT Nagar, Chennai - 600017',
      panNumber: previous?.panNumber ?? '',
      aadharNumber: previous?.aadharNumber ?? '',
    );
  }

  /// Builds from the backend's CustomerProfileResponse shape
  /// (GET/PUT /customer/profile) — richer than UserResponse: carries
  /// tenant_name and kyc_status directly, but has no `role`, so
  /// [selectedRole] is preserved from [previous] rather than overwritten.
  factory UserModel.fromProfileJson(
    Map<String, dynamic> json, {
    UserModel? previous,
  }) {
    return UserModel(
      id: (json['id'] ?? previous?.id ?? '') as String,
      tenantId: (json['tenant_id'] as String?) ?? previous?.tenantId,
      name: (json['name'] ?? previous?.name ?? '') as String,
      mobileNumber: (json['phone'] ?? previous?.mobileNumber ?? '') as String,
      email: (json['email'] ?? previous?.email ?? '') as String,
      selectedRole: previous?.selectedRole ?? 'Customer',
      kycStatus: (json['kyc_status'] ?? previous?.kycStatus ?? 'Pending')
          as String,
      memberSince:
          (json['member_since'] ?? previous?.memberSince ?? '') as String,
      isActive: previous?.isActive ?? true,
      jewelleryProvider:
          (json['tenant_name'] ?? previous?.jewelleryProvider ?? '')
              as String,
      preferredLanguage: previous?.preferredLanguage ?? 'English',
      dob: previous?.dob ?? '05 May 1995',
      gender: previous?.gender ?? 'Male',
      address: previous?.address ??
          '123 Gold Market Road,\nT Nagar, Chennai - 600017',
      panNumber: previous?.panNumber ?? '',
      aadharNumber: previous?.aadharNumber ?? '',
    );
  }

  String get initials {
    if (name.trim().isEmpty) return 'U';
    List<String> parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  String get firstName {
    if (name.trim().isEmpty) return 'User';
    return name.trim().split(' ')[0];
  }
}

// ============================================================================
// TENANT OPTION — one entry of the "Select Jewellery Provider" dropdown
// ============================================================================
class TenantOption {
  final String id;
  final String name;
  final String slug;

  const TenantOption({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory TenantOption.fromJson(Map<String, dynamic> json) => TenantOption(
        id: (json['id'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        slug: (json['slug'] ?? '') as String,
      );
}
