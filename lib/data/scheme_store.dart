import '../models/scheme_models.dart';

class SchemeStore {
  static final List<ActiveSchemeModel> activeSchemes = [
    ActiveSchemeModel(
      id: 'SCH-001',
      name: 'Monthly Gold Plan (11+1)',
      status: 'Active',
      goldSaved: '22.560 g',
      completedInstallments: 24,
      totalInstallments: 36,
      monthlyAmount: '₹10,000',
      nextDueDate: '25 Aug 2026',
      progress: 0.67,
    ),
    ActiveSchemeModel(
      id: 'SCH-002',
      name: 'Wedding Jewellery Advance',
      status: 'Active',
      goldSaved: '14.200 g',
      completedInstallments: 8,
      totalInstallments: 12,
      monthlyAmount: '₹25,000',
      nextDueDate: '01 Aug 2026',
      progress: 0.67,
    ),
  ];

  static final List<ExploreSchemeModel> exploreSchemes = [
    ExploreSchemeModel(
      id: 'EXP-101',
      name: 'Monthly Gold Plan (11+1)',
      category: 'Monthly',
      description:
          'Pay 11 monthly installments and get the 12th month absolutely free as bonus waiver.',
      minMonthlyAmount: '₹2,000',
      duration: '12 Months',
      bonus: '1 Month Free',
      currentGoldRate: '₹9,820 /g',
      badge: 'Popular',
    ),
    ExploreSchemeModel(
      id: 'EXP-102',
      name: 'Flexible Gold Accumulation',
      category: 'Flexible',
      description:
          'Deposit varying amounts every month according to your savings flexibility.',
      minMonthlyAmount: '₹1,000',
      duration: 'Flexible',
      bonus: '3% Annual Yield',
      currentGoldRate: '₹9,820 /g',
      badge: 'Best Value',
    ),
    ExploreSchemeModel(
      id: 'EXP-103',
      name: 'Diwali Festival Bonanza',
      category: 'Festival',
      description:
          'Special festive seasonal scheme with zero making charges on festival redemption.',
      minMonthlyAmount: '₹5,000',
      duration: '6 Months',
      bonus: '0% Making Charge',
      currentGoldRate: '₹9,820 /g',
      badge: 'Seasonal',
    ),
    ExploreSchemeModel(
      id: 'EXP-104',
      name: 'Royal Wedding Advance',
      category: 'Wedding',
      description:
          'Exclusive heavy jewellery accumulation designed specifically for upcoming family weddings.',
      minMonthlyAmount: '₹15,000',
      duration: '24 Months',
      bonus: 'Free Diamond Pendant',
      currentGoldRate: '₹9,820 /g',
      badge: 'Popular',
    ),
  ];

  static final List<CompletedSchemeModel> completedSchemes = [
    CompletedSchemeModel(
      id: 'CMP-901',
      name: 'Akshaya Tritiya Special Scheme',
      totalGoldSaved: '12.500 g',
      totalAmountPaid: '₹1,10,000',
      redeemedDate: '10 May 2025',
      status: 'Redeemed',
    ),
  ];
}
