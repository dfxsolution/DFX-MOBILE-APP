// ============================================================================
// SCHEME & ENROLLMENT MODELS (backend-backed)
// ============================================================================
// Distinct from lib/models/scheme_models.dart (the pre-existing mock models,
// still used by the not-yet-integrated Passbook screens) — these mirror the
// backend's actual SchemeResponse/CustomerEnrollmentResponse shapes exactly,
// with numeric fields instead of pre-formatted display strings.

class SchemeModel {
  final String id;
  final String name;
  final String? description;
  final double monthlyAmount;
  final int durationMonths;
  final String? bonusDescription;

  const SchemeModel({
    required this.id,
    required this.name,
    this.description,
    required this.monthlyAmount,
    required this.durationMonths,
    this.bonusDescription,
  });

  factory SchemeModel.fromJson(Map<String, dynamic> json) => SchemeModel(
        id: (json['id'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        description: json['description'] as String?,
        monthlyAmount: (json['monthly_amount'] as num?)?.toDouble() ?? 0.0,
        durationMonths: (json['duration_months'] as num?)?.toInt() ?? 0,
        bonusDescription: json['bonus_description'] as String?,
      );
}

/// Mirrors EnrollmentModel.status server values exactly.
const String kEnrollmentActive = 'ACTIVE';
const String kEnrollmentCompleted = 'COMPLETED';
const String kEnrollmentCancelled = 'CANCELLED';

class EnrollmentModel {
  final String id;
  final String schemeId;
  final String schemeName;
  final String enrollmentNumber;
  final DateTime joinedDate;
  final String status;
  final DateTime maturityDate;

  const EnrollmentModel({
    required this.id,
    required this.schemeId,
    required this.schemeName,
    required this.enrollmentNumber,
    required this.joinedDate,
    required this.status,
    required this.maturityDate,
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) =>
      EnrollmentModel(
        id: (json['id'] ?? '') as String,
        schemeId: (json['scheme_id'] ?? '') as String,
        schemeName: (json['scheme_name'] ?? '') as String,
        enrollmentNumber: (json['enrollment_number'] ?? '') as String,
        joinedDate: DateTime.tryParse((json['joined_date'] ?? '') as String) ??
            DateTime.now(),
        status: (json['status'] ?? kEnrollmentActive) as String,
        maturityDate:
            DateTime.tryParse((json['maturity_date'] ?? '') as String) ??
                DateTime.now(),
      );
}
