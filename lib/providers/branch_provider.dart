import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/branch_api_models.dart';
import '../repositories/branch_repository.dart';
import 'auth_provider.dart';

final branchRepositoryProvider = Provider<BranchRepository>(
  (ref) => BranchRepository(ref.watch(apiClientProvider)),
);

final branchesProvider = FutureProvider.autoDispose<List<BranchModel>>((ref) {
  return ref.watch(branchRepositoryProvider).getBranches();
});
