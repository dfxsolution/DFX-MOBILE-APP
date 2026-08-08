import '../core/api/api_client.dart';
import '../models/scheme_api_models.dart';

// ============================================================================
// SCHEME REPOSITORY
// ============================================================================
class SchemeRepository {
  final ApiClient _api;

  SchemeRepository(this._api);

  /// GET /customer/schemes — active-only, customer-facing scheme catalog.
  Future<List<SchemeModel>> getSchemes() async {
    final data = await _api.get('/customer/schemes');
    final raw = (data['schemes'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(SchemeModel.fromJson)
        .toList();
  }

  /// GET /customer/enrollments — the authenticated customer's own enrollments,
  /// active and completed alike; the screen splits by `status` client-side.
  Future<List<EnrollmentModel>> getEnrollments() async {
    final data = await _api.get('/customer/enrollments');
    final raw = (data['enrollments'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(EnrollmentModel.fromJson)
        .toList();
  }

  /// POST /customer/enrollments — throws ApiException(kind: conflict) if the
  /// customer is already enrolled in this scheme.
  Future<EnrollmentModel> enroll(String schemeId) async {
    final data = await _api.post('/customer/enrollments', body: {
      'scheme_id': schemeId,
    });
    final enrollment = data['enrollment'];
    return EnrollmentModel.fromJson(
      enrollment is Map<String, dynamic> ? enrollment : const {},
    );
  }
}
