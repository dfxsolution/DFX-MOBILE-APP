// ============================================================================
// DOMAIN MODELS & MOCK REPOSITORY (Clean Architecture State)
// ============================================================================
class ActiveSchemeModel {
  final String id;
  final String name;
  final String status;
  String goldSaved;
  int completedInstallments;
  final int totalInstallments;
  final String monthlyAmount;
  final String nextDueDate;
  double progress;

  ActiveSchemeModel({
    required this.id,
    required this.name,
    required this.status,
    required this.goldSaved,
    required this.completedInstallments,
    required this.totalInstallments,
    required this.monthlyAmount,
    required this.nextDueDate,
    required this.progress,
  });
}

class ExploreSchemeModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final String minMonthlyAmount;
  final String duration;
  final String bonus;
  final String currentGoldRate;
  final String badge;

  ExploreSchemeModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.minMonthlyAmount,
    required this.duration,
    required this.bonus,
    required this.currentGoldRate,
    required this.badge,
  });
}

class CompletedSchemeModel {
  final String id;
  final String name;
  final String totalGoldSaved;
  final String totalAmountPaid;
  final String redeemedDate;
  final String status;

  CompletedSchemeModel({
    required this.id,
    required this.name,
    required this.totalGoldSaved,
    required this.totalAmountPaid,
    required this.redeemedDate,
    required this.status,
  });
}
