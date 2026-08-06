// ============================================================================
// DYNAMIC STORES FOR AUTOMATIC UPDATES
// ============================================================================
class PaymentStore {
  static final List<Map<String, String>> pendingPayments = [
    {
      'schemeId': 'SCH-001',
      'schemeName': 'Monthly Gold Plan (11+1)',
      'installmentNumber': '24 / 36',
      'dueDate': '25 Jul 2026',
      'amount': '₹10,000',
      'goldRate': '₹9,820 /g',
      'totalPayable': '₹10,000',
    },
    {
      'schemeId': 'SCH-002',
      'schemeName': 'Wedding Jewellery Advance',
      'installmentNumber': '9 / 12',
      'dueDate': '01 Aug 2026',
      'amount': '₹25,000',
      'goldRate': '₹9,820 /g',
      'totalPayable': '₹25,000',
    },
  ];

  static final List<Map<String, String>> historyPayments = [
    {
      'date': '25 Jun 2026, 10:30 AM',
      'schemeName': 'Monthly Gold Plan (11+1)',
      'amount': '₹10,000',
      'goldCredited': '1.049 g',
      'paymentMethod': 'UPI (Google Pay)',
    },
    {
      'date': '25 May 2026, 02:15 PM',
      'schemeName': 'Monthly Gold Plan (11+1)',
      'amount': '₹10,000',
      'goldCredited': '1.052 g',
      'paymentMethod': 'Credit Card',
    },
  ];

  static final List<Map<String, String>> failedPayments = [
    {
      'date': '25 Jul 2026, 11:45 AM',
      'schemeId': 'EXP-103',
      'schemeName': 'Diwali Festival Bonanza',
      'amount': '₹5,000',
      'failureReason': 'Bank server timeout. Please try again.',
    },
  ];
}
