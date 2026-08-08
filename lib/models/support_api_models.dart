// ============================================================================
// SUPPORT MODELS (backend-backed)
// ============================================================================
class SupportMessageModel {
  final String id;
  final String senderName;
  final String message;
  final DateTime createdAt;

  const SupportMessageModel({
    required this.id,
    required this.senderName,
    required this.message,
    required this.createdAt,
  });

  factory SupportMessageModel.fromJson(Map<String, dynamic> json) =>
      SupportMessageModel(
        id: (json['id'] ?? '') as String,
        senderName: (json['sender_name'] ?? '') as String,
        message: (json['message'] ?? '') as String,
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
      );
}

class SupportTicketModel {
  final String id;
  final String ticketNumber;
  final String subject;
  final String description;
  final String category;
  final String priority;
  final String status;
  final DateTime createdAt;
  final List<SupportMessageModel> messages;

  const SupportTicketModel({
    required this.id,
    required this.ticketNumber,
    required this.subject,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.messages = const [],
  });

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    final rawMessages = (json['messages'] as List?) ?? const [];
    return SupportTicketModel(
      id: (json['id'] ?? '') as String,
      ticketNumber: (json['ticket_number'] ?? '') as String,
      subject: (json['subject'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      category: (json['category'] ?? '') as String,
      priority: (json['priority'] ?? '') as String,
      status: (json['status'] ?? '') as String,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      messages: rawMessages
          .whereType<Map<String, dynamic>>()
          .map(SupportMessageModel.fromJson)
          .toList(),
    );
  }
}

class FaqModel {
  final String id;
  final String question;
  final String answer;
  final String? category;

  const FaqModel({
    required this.id,
    required this.question,
    required this.answer,
    this.category,
  });

  factory FaqModel.fromJson(Map<String, dynamic> json) => FaqModel(
        id: (json['id'] ?? '') as String,
        question: (json['question'] ?? '') as String,
        answer: (json['answer'] ?? '') as String,
        category: json['category'] as String?,
      );
}
