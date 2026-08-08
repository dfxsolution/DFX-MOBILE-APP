import '../core/api/api_client.dart';
import '../models/passbook_api_models.dart';

// ============================================================================
// PASSBOOK REPOSITORY
// ============================================================================
class PassbookRepository {
  final ApiClient _api;

  PassbookRepository(this._api);

  /// GET /customer/passbooks/{enrollment_id} — read-only, per-enrollment.
  Future<PassbookModel> getPassbook(String enrollmentId) async {
    final data = await _api.get('/customer/passbooks/$enrollmentId');
    final passbook = data['passbook'];
    return PassbookModel.fromJson(
      passbook is Map<String, dynamic> ? passbook : const {},
    );
  }
}
