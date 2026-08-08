// Mirrors GET /customer/gold-rate's CustomerGoldRateResponse.
class GoldRateModel {
  final double rate24k;
  final String effectiveDate;
  // Populated only once Module 31 (live market rate sync) is active for this
  // tenant — null on the pre-Module-31 manual-entry path, same as backend.
  final double? silver999;

  const GoldRateModel({
    required this.rate24k,
    required this.effectiveDate,
    this.silver999,
  });

  factory GoldRateModel.fromJson(Map<String, dynamic> json) => GoldRateModel(
        rate24k: (json['rate_24k'] as num).toDouble(),
        effectiveDate: (json['effective_date'] ?? '') as String,
        silver999: (json['silver_999'] as num?)?.toDouble(),
      );
}
