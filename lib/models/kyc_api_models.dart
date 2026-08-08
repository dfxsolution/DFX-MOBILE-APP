// ============================================================================
// KYC MODEL (backend-backed)
// ============================================================================
// Mirrors GET/POST /customer/kyc's KYCResponse.
class KycModel {
  final String docType;
  final String docNumber;
  final String status;
  final String? rejectionReason;

  const KycModel({
    required this.docType,
    required this.docNumber,
    required this.status,
    this.rejectionReason,
  });

  factory KycModel.fromJson(Map<String, dynamic> json) => KycModel(
        docType: (json['doc_type'] ?? '') as String,
        docNumber: (json['doc_number'] ?? '') as String,
        status: (json['status'] ?? '') as String,
        rejectionReason: json['rejection_reason'] as String?,
      );
}
