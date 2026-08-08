import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/passbook_api_models.dart';
import '../repositories/passbook_repository.dart';
import 'auth_provider.dart';

// ============================================================================
// PASSBOOK PROVIDERS
// ============================================================================
final passbookRepositoryProvider = Provider<PassbookRepository>(
  (ref) => PassbookRepository(ref.watch(apiClientProvider)),
);

/// Keyed by enrollment ID — each scheme's passbook is fetched independently,
/// on demand (autoDispose so an unvisited scheme never triggers a call).
final passbookProvider =
    FutureProvider.autoDispose.family<PassbookModel, String>((ref, enrollmentId) {
  return ref.watch(passbookRepositoryProvider).getPassbook(enrollmentId);
});
