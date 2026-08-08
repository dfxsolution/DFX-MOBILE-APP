import '../core/api/api_client.dart';
import '../models/support_api_models.dart';

class SupportRepository {
  final ApiClient _api;
  SupportRepository(this._api);

  Future<List<SupportTicketModel>> getTickets() async {
    final data = await _api.get('/customer/support/tickets');
    final raw = (data['tickets'] as List?) ?? const [];
    return raw.whereType<Map<String, dynamic>>().map(SupportTicketModel.fromJson).toList();
  }

  Future<SupportTicketModel> getTicketDetail(String ticketId) async {
    final data = await _api.get('/customer/support/tickets/$ticketId');
    final ticket = data['ticket'];
    return SupportTicketModel.fromJson(ticket is Map<String, dynamic> ? ticket : const {});
  }

  Future<void> createTicket({
    required String subject,
    required String description,
    required String category,
    String priority = 'MEDIUM',
  }) {
    return _api.post('/customer/support/tickets', body: {
      'subject': subject,
      'description': description,
      'category': category,
      'priority': priority,
    });
  }

  Future<void> addMessage(String ticketId, String message) {
    return _api.post('/customer/support/tickets/$ticketId/messages', body: {
      'message': message,
    });
  }

  Future<List<FaqModel>> getFaqs() async {
    final data = await _api.get('/customer/support/faqs');
    final raw = (data['faqs'] as List?) ?? const [];
    return raw.whereType<Map<String, dynamic>>().map(FaqModel.fromJson).toList();
  }
}
