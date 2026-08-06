class PassbookStore {
  static double totalGoldSaved = 42.356;
  static int totalInvested = 425000;
  static int activeSchemesCount = 3;
  static int completedSchemesCount = 2;

  // Used for the smaller timeline view in PassbookDetailsScreen
  static final List<Map<String, String>> timeline = [
    {
      'date': '25 Jun 2026',
      'installment': 'Installment #23',
      'amount': '₹10,000',
      'goldCredited': '1.05 g',
      'status': 'Completed',
    },
    {
      'date': '25 May 2026',
      'installment': 'Installment #22',
      'amount': '₹10,000',
      'goldCredited': '1.04 g',
      'status': 'Completed',
    },
  ];

  // Used for the comprehensive TransactionHistoryScreen
  static final List<Map<String, String>> fullHistory = [
    {
      'date': '25 Jul 2026',
      'installment': 'Installment #24',
      'amount': '₹10,000',
      'goldCredited': '1.018 g',
      'status': 'Successful',
      'txnId': 'TXN38475893',
      'paymentMethod': 'UPI',
      'goldRate': '₹9,825/g',
      'type': 'Payments'
    },
    {
      'date': '25 Jun 2026',
      'installment': 'Installment #23',
      'amount': '₹10,000',
      'goldCredited': '1.025 g',
      'status': 'Successful',
      'txnId': 'TXN38475892',
      'paymentMethod': 'Card',
      'goldRate': '₹9,750/g',
      'type': 'Payments'
    },
    {
      'date': '25 May 2026',
      'installment': 'Installment #22',
      'amount': '₹10,000',
      'goldCredited': '1.031 g',
      'status': 'Successful',
      'txnId': 'TXN38475891',
      'paymentMethod': 'Netbanking',
      'goldRate': '₹9,690/g',
      'type': 'Payments'
    },
  ];
}
