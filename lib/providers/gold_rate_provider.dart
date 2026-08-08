import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/gold_rate_api_model.dart';
import '../repositories/gold_rate_repository.dart';
import 'auth_provider.dart';

final goldRateRepositoryProvider = Provider<GoldRateRepository>(
  (ref) => GoldRateRepository(ref.watch(apiClientProvider)),
);

/// Centralized live 24K gold rate — every calculator and rates screen reads
/// this single provider instead of fetching independently.
final goldRateProvider = FutureProvider.autoDispose<GoldRateModel?>((ref) {
  return ref.watch(goldRateRepositoryProvider).getRate();
});
