import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/api_exception.dart';
import '../models/scheme_api_models.dart';
import '../repositories/scheme_repository.dart';
import 'auth_provider.dart';

// ============================================================================
// SCHEME PROVIDERS
// ============================================================================
final schemeRepositoryProvider = Provider<SchemeRepository>(
  (ref) => SchemeRepository(ref.watch(apiClientProvider)),
);

final schemesProvider = FutureProvider.autoDispose<List<SchemeModel>>((ref) {
  return ref.watch(schemeRepositoryProvider).getSchemes();
});

final enrollmentsProvider =
    FutureProvider.autoDispose<List<EnrollmentModel>>((ref) {
  return ref.watch(schemeRepositoryProvider).getEnrollments();
});

/// Enrollment action state — separate from the list providers above so a
/// "Join" tap doesn't reset the whole Explore tab's loading state.
class EnrollState {
  final bool isSubmitting;
  final String? errorMessage;
  const EnrollState({this.isSubmitting = false, this.errorMessage});
}

class EnrollNotifier extends StateNotifier<EnrollState> {
  final SchemeRepository _repo;
  final Ref _ref;

  EnrollNotifier(this._repo, this._ref) : super(const EnrollState());

  Future<bool> join(String schemeId) async {
    state = const EnrollState(isSubmitting: true);
    try {
      await _repo.enroll(schemeId);
      // Both tabs read from the same source of truth — invalidate so "My
      // Schemes" reflects the new enrollment immediately.
      _ref.invalidate(enrollmentsProvider);
      state = const EnrollState(isSubmitting: false);
      return true;
    } on ApiException catch (e) {
      state = EnrollState(isSubmitting: false, errorMessage: e.message);
      return false;
    }
  }
}

final enrollNotifierProvider =
    StateNotifierProvider.autoDispose<EnrollNotifier, EnrollState>(
  (ref) => EnrollNotifier(ref.watch(schemeRepositoryProvider), ref),
);
