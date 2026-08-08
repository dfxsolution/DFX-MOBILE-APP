import '../core/api/api_client.dart';
import '../models/kyc_api_models.dart';

class KycRepository {
  final ApiClient _api;
  KycRepository(this._api);

  Future<KycModel?> getKyc() async {
    final data = await _api.get('/customer/kyc');
    final kyc = data['kyc'];
    if (kyc is! Map<String, dynamic>) return null;
    return KycModel.fromJson(kyc);
  }

  Future<KycModel> submitKyc({required String docType, required String docNumber}) async {
    final data = await _api.post('/customer/kyc', body: {
      'doc_type': docType,
      'doc_number': docNumber,
    });
    final kyc = data['kyc'];
    return KycModel.fromJson(kyc is Map<String, dynamic> ? kyc : const {});
  }
}
