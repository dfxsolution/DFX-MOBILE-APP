import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dashboard_model.dart';
import '../repositories/dashboard_repository.dart';
import 'auth_provider.dart';

// ============================================================================
// DASHBOARD PROVIDER
// ============================================================================
final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepository(ref.watch(apiClientProvider)),
);

/// FutureProvider rather than a StateNotifier: the dashboard has no local
/// mutation of its own (unlike auth/profile), it's a pure read that the
/// screen re-triggers via `ref.refresh` on pull-to-refresh.
final dashboardProvider = FutureProvider.autoDispose<DashboardData>((ref) {
  return ref.watch(dashboardRepositoryProvider).getDashboard();
});
