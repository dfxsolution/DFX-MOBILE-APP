class TransactionModel {
  final String date;
  final String description;
  final String amount;
  final String goldAdded;
  final String type;

  TransactionModel({
    required this.date,
    required this.description,
    required this.amount,
    required this.goldAdded,
    required this.type,
  });
}

class SupportTicket {
  final String category;
  final String subject;
  final String description;
  final String date;
  final String status;

  SupportTicket({
    required this.category,
    required this.subject,
    required this.description,
    required this.date,
    this.status = 'Open',
  });
}
