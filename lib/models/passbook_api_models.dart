// ============================================================================
// PASSBOOK MODEL (backend-backed)
// ============================================================================
// Mirrors GET /customer/passbooks/{enrollment_id}'s PassbookResponse exactly:
// enrollment + scheme context, the full entry ledger, and a server-computed
// summary (lifetime totals, not derived client-side from the entry list).
class PassbookEntryModel {
  final String id;
  final int entryNumber;
  final DateTime entryDate;
  final String description;
  final double amount;
  final double goldRate;
  final double goldWeight;
  final int runningInstallmentCount;
  final String? remarks;

  const PassbookEntryModel({
    required this.id,
    required this.entryNumber,
    required this.entryDate,
    required this.description,
    required this.amount,
    required this.goldRate,
    required this.goldWeight,
    required this.runningInstallmentCount,
    this.remarks,
  });

  factory PassbookEntryModel.fromJson(Map<String, dynamic> json) =>
      PassbookEntryModel(
        id: (json['id'] ?? '') as String,
        entryNumber: (json['entry_number'] as num?)?.toInt() ?? 0,
        entryDate: DateTime.tryParse((json['entry_date'] ?? '') as String) ??
            DateTime.now(),
        description: (json['description'] ?? '') as String,
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        goldRate: (json['gold_rate'] as num?)?.toDouble() ?? 0.0,
        goldWeight: (json['gold_weight'] as num?)?.toDouble() ?? 0.0,
        runningInstallmentCount:
            (json['running_installment_count'] as num?)?.toInt() ?? 0,
        remarks: json['remarks'] as String?,
      );
}

class PassbookModel {
  final String enrollmentId;
  final String enrollmentNumber;
  final DateTime joinedDate;
  final String status;
  final DateTime maturityDate;

  final String schemeId;
  final String schemeName;
  final double monthlyAmount;
  final int durationMonths;
  final String? bonusDescription;

  final List<PassbookEntryModel> entries;

  final double totalAmountPaid;
  final double totalGoldWeight;
  final int entryCount;

  const PassbookModel({
    required this.enrollmentId,
    required this.enrollmentNumber,
    required this.joinedDate,
    required this.status,
    required this.maturityDate,
    required this.schemeId,
    required this.schemeName,
    required this.monthlyAmount,
    required this.durationMonths,
    this.bonusDescription,
    required this.entries,
    required this.totalAmountPaid,
    required this.totalGoldWeight,
    required this.entryCount,
  });

  /// Installments completed vs. scheme duration — the same honest proxy the
  /// backend itself has no dedicated field for; duration_months doubles as
  /// "total installments" since this is a monthly scheme.
  double get progress =>
      durationMonths > 0 ? (entryCount / durationMonths).clamp(0.0, 1.0) : 0.0;

  factory PassbookModel.fromJson(Map<String, dynamic> json) {
    final enrollment = json['enrollment'] as Map<String, dynamic>? ?? const {};
    final scheme = json['scheme'] as Map<String, dynamic>? ?? const {};
    final summary = json['summary'] as Map<String, dynamic>? ?? const {};
    final rawEntries = (json['entries'] as List?) ?? const [];

    return PassbookModel(
      enrollmentId: (enrollment['id'] ?? '') as String,
      enrollmentNumber: (enrollment['enrollment_number'] ?? '') as String,
      joinedDate:
          DateTime.tryParse((enrollment['joined_date'] ?? '') as String) ??
              DateTime.now(),
      status: (enrollment['status'] ?? '') as String,
      maturityDate:
          DateTime.tryParse((enrollment['maturity_date'] ?? '') as String) ??
              DateTime.now(),
      schemeId: (scheme['id'] ?? '') as String,
      schemeName: (scheme['name'] ?? '') as String,
      monthlyAmount: (scheme['monthly_amount'] as num?)?.toDouble() ?? 0.0,
      durationMonths: (scheme['duration_months'] as num?)?.toInt() ?? 0,
      bonusDescription: scheme['bonus_description'] as String?,
      entries: rawEntries
          .whereType<Map<String, dynamic>>()
          .map(PassbookEntryModel.fromJson)
          .toList(),
      totalAmountPaid: (summary['total_amount_paid'] as num?)?.toDouble() ?? 0.0,
      totalGoldWeight: (summary['total_gold_weight'] as num?)?.toDouble() ?? 0.0,
      entryCount: (summary['entry_count'] as num?)?.toInt() ?? 0,
    );
  }
}
