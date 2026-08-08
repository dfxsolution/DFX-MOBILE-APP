import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/kyc_api_models.dart';
import '../repositories/kyc_repository.dart';
import 'auth_provider.dart';

final kycRepositoryProvider = Provider<KycRepository>(
  (ref) => KycRepository(ref.watch(apiClientProvider)),
);

final kycStatusProvider = FutureProvider.autoDispose<KycModel?>((ref) {
  return ref.watch(kycRepositoryProvider).getKyc();
});

class SubmitKycNotifier extends StateNotifier<bool> {
  final KycRepository _repo;
  final Ref _ref;
  SubmitKycNotifier(this._repo, this._ref) : super(false);

  Future<void> submit({required String docType, required String docNumber}) async {
    state = true;
    try {
      await _repo.submitKyc(docType: docType, docNumber: docNumber);
      _ref.invalidate(kycStatusProvider);
    } finally {
      state = false;
    }
  }
}

final submitKycProvider = StateNotifierProvider.autoDispose<SubmitKycNotifier, bool>((ref) {
  return SubmitKycNotifier(ref.watch(kycRepositoryProvider), ref);
});
