import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../models/scheme_api_models.dart';
import '../../providers/scheme_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';
import 'digital_passbook_screen.dart';
import 'scheme_details_screen.dart';

// ============================================================================
// SCHEMES PAGE (MY SCHEMES, EXPLORE, COMPLETED) — backend-backed
// ============================================================================
// Data sources: GET /customer/schemes (Explore), GET /customer/enrollments
// (My Schemes / Completed, split client-side by status), POST
// /customer/enrollments (Join). Category filtering and per-enrollment
// gold-saved/installment-progress from the old mock UI are not shown here —
// neither has a backend field (schemes have no category; per-enrollment
// progress lives in Passbook data, integrated separately). "Pay Installment"
// is intentionally not wired — payment gateway integration is on hold.
class SchemesListScreen extends ConsumerStatefulWidget {
  const SchemesListScreen({super.key});

  @override
  ConsumerState<SchemesListScreen> createState() => _SchemesListScreenState();
}

class _SchemesListScreenState extends ConsumerState<SchemesListScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: JROSColors.cream,
        appBar: AppBar(
          backgroundColor: JROSColors.cream,
          elevation: 0.5,
          title: const Text('Savings Schemes',
              style: TextStyle(color: JROSColors.ink, fontSize: 16)),
          bottom: const TabBar(
            labelColor: JROSColors.gold,
            unselectedLabelColor: JROSColors.inkSoft,
            indicatorColor: JROSColors.gold,
            tabs: [
              Tab(text: 'My Schemes'),
              Tab(text: 'Explore'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _MySchemesTab(),
            _buildExploreTab(context),
            const _CompletedTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildExploreTab(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: DFXResponsive.horizontalPadding(context),
          vertical: DFXSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: JROSColors.paper,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: JROSColors.line, width: 1.5),
            ),
            child: TextField(
              onChanged: (val) => setState(() => searchQuery = val),
              decoration: const InputDecoration(
                hintText: 'Search savings schemes...',
                border: InputBorder.none,
                icon: Icon(Icons.search, color: JROSColors.inkSoft, size: 20),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(child: _ExploreList(searchQuery: searchQuery)),
        ],
      ),
    );
  }
}

// ============================================================================
// MY SCHEMES TAB
// ============================================================================
class _MySchemesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enrollmentsAsync = ref.watch(enrollmentsProvider);

    return enrollmentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => _ErrorRetry(
        message: err is ApiException ? err.message : 'Could not load schemes.',
        onRetry: () => ref.invalidate(enrollmentsProvider),
      ),
      data: (enrollments) {
        final active =
            enrollments.where((e) => e.status == kEnrollmentActive).toList();

        if (active.isEmpty) {
          return _EmptyState(
            emoji: '💎',
            message: "You haven't joined any scheme yet.",
            onExplore: () => DefaultTabController.of(context).animateTo(1),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(enrollmentsProvider),
          child: ListView.builder(
            padding: EdgeInsets.symmetric(
                horizontal: DFXResponsive.horizontalPadding(context),
                vertical: DFXSpacing.md),
            itemCount: active.length,
            itemBuilder: (context, index) =>
                _EnrollmentCard(enrollment: active[index]),
          ),
        );
      },
    );
  }
}

class _EnrollmentCard extends StatelessWidget {
  final EnrollmentModel enrollment;
  const _EnrollmentCard({required this.enrollment});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: JROSColors.paper,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: JROSColors.line)),
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: JROSColors.goldDim,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.diamond_rounded,
                      color: JROSColors.gold, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(enrollment.schemeName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: JROSColors.ink)),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: JROSColors.successBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(enrollment.status,
                      style: const TextStyle(
                          color: JROSColors.success,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Enrollment No. ${enrollment.enrollmentNumber}',
                style:
                    const TextStyle(fontSize: 12, color: JROSColors.inkSoft)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _dateColumn('Joined', enrollment.joinedDate),
                _dateColumn('Maturity', enrollment.maturityDate,
                    alignEnd: true),
              ],
            ),
            const Divider(color: JROSColors.line, height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: JROSColors.gold,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => SchemeDetailsScreen(
                              schemeId: enrollment.schemeId,
                              schemeName: enrollment.schemeName,
                            )),
                  );
                },
                child: const Text('View Details',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateColumn(String label, DateTime date, {bool alignEnd = false}) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(color: JROSColors.inkSoft, fontSize: 11)),
        const SizedBox(height: 2),
        Text(_formatDate(date),
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: JROSColors.ink)),
      ],
    );
  }
}

// ============================================================================
// EXPLORE TAB
// ============================================================================
class _ExploreList extends ConsumerWidget {
  final String searchQuery;
  const _ExploreList({required this.searchQuery});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schemesAsync = ref.watch(schemesProvider);
    final enrollState = ref.watch(enrollNotifierProvider);

    return schemesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => _ErrorRetry(
        message: err is ApiException ? err.message : 'Could not load schemes.',
        onRetry: () => ref.invalidate(schemesProvider),
      ),
      data: (schemes) {
        final q = searchQuery.toLowerCase();
        final filtered = schemes.where((s) {
          if (q.isEmpty) return true;
          return s.name.toLowerCase().contains(q) ||
              (s.description ?? '').toLowerCase().contains(q);
        }).toList();

        if (filtered.isEmpty) {
          return const Center(
            child: Text('No schemes available.',
                style: TextStyle(
                    color: JROSColors.inkSoft,
                    fontSize: 14,
                    fontWeight: FontWeight.w500)),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(schemesProvider),
          child: ListView.builder(
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final scheme = filtered[index];
              return _ExploreCard(
                scheme: scheme,
                isSubmitting: enrollState.isSubmitting,
                onJoin: () async {
                  final ok = await ref
                      .read(enrollNotifierProvider.notifier)
                      .join(scheme.id);
                  if (!context.mounted) return;
                  if (ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('Enrolled in ${scheme.name}!'),
                          backgroundColor: JROSColors.success),
                    );
                    DefaultTabController.of(context).animateTo(0);
                  } else {
                    final message = ref.read(enrollNotifierProvider).errorMessage ??
                        'Could not enroll. Please try again.';
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(message),
                          backgroundColor: JROSColors.danger),
                    );
                  }
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _ExploreCard extends StatelessWidget {
  final SchemeModel scheme;
  final bool isSubmitting;
  final VoidCallback onJoin;

  const _ExploreCard({
    required this.scheme,
    required this.isSubmitting,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: JROSColors.paper,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: JROSColors.line)),
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(scheme.name,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: JROSColors.ink)),
            if ((scheme.description ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(scheme.description!,
                  style: const TextStyle(
                      color: JROSColors.inkSoft, fontSize: 12, height: 1.3)),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Monthly: ₹${_formatAmount(scheme.monthlyAmount)}',
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.bold)),
                Text('Duration: ${scheme.durationMonths} mo',
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
            if ((scheme.bonusDescription ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(scheme.bonusDescription!,
                  style: const TextStyle(
                      fontSize: 11,
                      color: JROSColors.success,
                      fontWeight: FontWeight.bold)),
            ],
            const Divider(color: JROSColors.line, height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: JROSColors.ink,
                    side: const BorderSide(color: JROSColors.line),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => SchemeDetailsScreen(
                                schemeId: scheme.id,
                                schemeName: scheme.name,
                              )),
                    );
                  },
                  child: const Text('View Details',
                      style: TextStyle(fontSize: 11)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: JROSColors.gold,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                  ),
                  onPressed: isSubmitting ? null : onJoin,
                  child: isSubmitting
                      ? const SizedBox(
                          height: 12,
                          width: 12,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Join',
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// COMPLETED TAB
// ============================================================================
class _CompletedTab extends ConsumerWidget {
  const _CompletedTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enrollmentsAsync = ref.watch(enrollmentsProvider);

    return enrollmentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => _ErrorRetry(
        message: err is ApiException ? err.message : 'Could not load schemes.',
        onRetry: () => ref.invalidate(enrollmentsProvider),
      ),
      data: (enrollments) {
        final completed = enrollments
            .where((e) => e.status == kEnrollmentCompleted)
            .toList();

        if (completed.isEmpty) {
          return _EmptyState(
            emoji: '🏆',
            message: 'No completed schemes yet.',
            onExplore: () => DefaultTabController.of(context).animateTo(1),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(enrollmentsProvider),
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: completed.length,
            itemBuilder: (context, index) {
              final item = completed[index];
              return Card(
                color: JROSColors.paper,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: JROSColors.line)),
                margin: const EdgeInsets.only(bottom: 16.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(item.schemeName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: JROSColors.ink)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: JROSColors.successBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(item.status,
                                style: const TextStyle(
                                    color: JROSColors.success,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Enrollment No. ${item.enrollmentNumber}',
                          style: const TextStyle(
                              fontSize: 12, color: JROSColors.inkSoft)),
                      const SizedBox(height: 4),
                      Text('Matured on: ${_formatDate(item.maturityDate)}',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey)),
                      const Divider(color: JROSColors.line, height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: JROSColors.ink,
                            side: const BorderSide(color: JROSColors.line),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          onPressed: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const DigitalPassbookScreen()));
                          },
                          child: const Text('View Passbook',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ============================================================================
// SHARED WIDGETS
// ============================================================================
class _EmptyState extends StatelessWidget {
  final String emoji;
  final String message;
  final VoidCallback onExplore;
  const _EmptyState(
      {required this.emoji, required this.message, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: JROSColors.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: JROSColors.gold,
                foregroundColor: Colors.white,
                elevation: 0,
                shape:
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: onExplore,
              child: const Text('Explore Schemes',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorRetry({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: JROSColors.danger, size: 36),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
}

String _formatAmount(double amount) {
  final rounded = amount.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final posFromEnd = digits.length - i;
    if (i > 0 && posFromEnd == 3) {
      buffer.write(',');
    } else if (i > 0 && posFromEnd > 3 && (posFromEnd - 3) % 2 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return (rounded < 0 ? '-' : '') + buffer.toString();
}
