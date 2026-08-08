import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/support_api_models.dart';
import '../repositories/support_repository.dart';
import 'auth_provider.dart';

final supportRepositoryProvider = Provider<SupportRepository>(
  (ref) => SupportRepository(ref.watch(apiClientProvider)),
);

final myTicketsProvider = FutureProvider.autoDispose<List<SupportTicketModel>>((ref) {
  return ref.watch(supportRepositoryProvider).getTickets();
});

final ticketDetailProvider =
    FutureProvider.autoDispose.family<SupportTicketModel, String>((ref, ticketId) {
  return ref.watch(supportRepositoryProvider).getTicketDetail(ticketId);
});

final faqsProvider = FutureProvider.autoDispose<List<FaqModel>>((ref) {
  return ref.watch(supportRepositoryProvider).getFaqs();
});

class CreateTicketNotifier extends StateNotifier<bool> {
  final SupportRepository _repo;
  final Ref _ref;
  CreateTicketNotifier(this._repo, this._ref) : super(false);

  Future<void> submit({
    required String subject,
    required String description,
    required String category,
  }) async {
    state = true;
    try {
      await _repo.createTicket(subject: subject, description: description, category: category);
      _ref.invalidate(myTicketsProvider);
    } finally {
      state = false;
    }
  }
}

final createTicketProvider =
    StateNotifierProvider.autoDispose<CreateTicketNotifier, bool>((ref) {
  return CreateTicketNotifier(ref.watch(supportRepositoryProvider), ref);
});
