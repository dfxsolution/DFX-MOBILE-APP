import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../models/dashboard_model.dart';
import '../../models/passbook_api_models.dart';
import '../../models/scheme_api_models.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/passbook_provider.dart';
import '../../providers/scheme_provider.dart';
import '../../theme/jros_colors.dart';
import 'schemes_list_screen.dart';
import 'transaction_history_screen.dart';

// ============================================================================
// DIGITAL PASSBOOK SCREENS (HOME & DETAILS) — backend-backed
// ============================================================================
// Summary totals (Total Gold Saved / Invested) reuse the dashboard aggregate
// (GET /customer/dashboard, Module 3) rather than re-deriving them here — one
// server-computed source of truth. The scheme list reuses the enrollments
// already fetched for the Schemes tab (Module 4). Per-scheme progress and the
// transaction ledger come from GET /customer/passbooks/{enrollment_id},
// fetched only when a scheme card is actually visible/opened.
class DigitalPassbookScreen extends ConsumerWidget {
  const DigitalPassbookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);
    final enrollmentsAsync = ref.watch(enrollmentsProvider);

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        title: const Text('Digital Passbook',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        iconTheme: const IconThemeData(color: JROSColors.ink),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardProvider);
          ref.invalidate(enrollmentsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryCard(dashboardAsync: dashboardAsync),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Text(
                  'My Schemes',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: JROSColors.ink),
                ),
              ),
              enrollmentsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Center(
                    child: Text(
                      err is ApiException
                          ? err.message
                          : 'Could not load passbooks.',
                      style: const TextStyle(
                          color: JROSColors.inkSoft, fontSize: 13),
                    ),
                  ),
                ),
                data: (enrollments) {
                  if (enrollments.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            const Text(
                              'No passbooks available.',
                              style: TextStyle(
                                  color: JROSColors.ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Join a savings scheme to start tracking your investments.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: JROSColors.inkSoft,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: JROSColors.gold,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 12),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const SchemesListScreen()),
                                );
                              },
                              child: const Text('Explore Schemes',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: enrollments.length,
                    itemBuilder: (context, index) =>
                        _SchemePassbookCard(enrollment: enrollments[index]),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final AsyncValue<DashboardData> dashboardAsync;
  const _SummaryCard({required this.dashboardAsync});

  @override
  Widget build(BuildContext context) {
    final data = dashboardAsync.valueOrNull;
    final isLoading = dashboardAsync.isLoading;

    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [JROSColors.ink2, JROSColors.ink],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: JROSColors.ink.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildSummaryStat(
              'Total Gold Saved',
              data != null
                  ? '${data.totalGoldGrams.toStringAsFixed(3)} g'
                  : (isLoading ? 'Loading…' : '— g')),
          _buildSummaryStat(
              'Total Invested',
              data != null
                  ? '₹${data.totalInvested.toStringAsFixed(0)}'
                  : (isLoading ? 'Loading…' : '₹—')),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(color: Color(0xFFB7ACC9), fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22)),
      ],
    );
  }
}

class _SchemePassbookCard extends ConsumerWidget {
  final EnrollmentModel enrollment;
  const _SchemePassbookCard({required this.enrollment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final passbookAsync = ref.watch(passbookProvider(enrollment.id));

    return Card(
      color: JROSColors.paper,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: JROSColors.line)),
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(enrollment.schemeName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: JROSColors.ink)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
            const SizedBox(height: 12),
            passbookAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: LinearProgressIndicator(
                    backgroundColor: JROSColors.line, color: JROSColors.gold),
              ),
              error: (err, _) => Text(
                err is ApiException
                    ? err.message
                    : 'Could not load this passbook.',
                style: const TextStyle(color: JROSColors.danger, fontSize: 12),
              ),
              data: (passbook) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: passbook.progress,
                          backgroundColor: JROSColors.line,
                          color: JROSColors.gold,
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text('${(passbook.progress * 100).toInt()}% Complete',
                          style: const TextStyle(
                              color: JROSColors.inkSoft,
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              '${passbook.totalGoldWeight.toStringAsFixed(3)} g',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: JROSColors.gold)),
                          const Text('Saved',
                              style: TextStyle(
                                  color: JROSColors.inkSoft, fontSize: 11)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                              '${passbook.entryCount} / ${passbook.durationMonths}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: JROSColors.ink)),
                          const Text('Installments',
                              style: TextStyle(
                                  color: JROSColors.inkSoft, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Divider(color: JROSColors.line, height: 1),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            PassbookDetailsScreen(enrollmentId: enrollment.id),
                      ),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: Text('View Passbook →',
                        style: TextStyle(
                            color: JROSColors.gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class PassbookDetailsScreen extends ConsumerWidget {
  final String enrollmentId;
  const PassbookDetailsScreen({super.key, required this.enrollmentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final passbookAsync = ref.watch(passbookProvider(enrollmentId));

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: Text(
          passbookAsync.valueOrNull?.schemeName ?? 'Passbook Details',
          style: const TextStyle(color: JROSColors.ink, fontSize: 16),
        ),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: passbookAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.book_outlined,
                    size: 48, color: JROSColors.inkSoft),
                const SizedBox(height: 16),
                Text(
                  err is ApiException
                      ? err.message
                      : 'Passbook data is not available.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: JROSColors.ink),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () =>
                      ref.invalidate(passbookProvider(enrollmentId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (passbook) => _buildBody(context, passbook),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PassbookModel passbook) {
    final totalPaid = passbook.totalAmountPaid;
    final remainingInstallments =
        (passbook.durationMonths - passbook.entryCount).clamp(0, 1 << 30);
    final remAmount = remainingInstallments * passbook.monthlyAmount;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Scheme Information'),
            Card(
              color: JROSColors.paper,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: JROSColors.line)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Scheme Name', passbook.schemeName),
                    const Divider(color: JROSColors.line, height: 24),
                    _buildDetailRow(
                        'Enrollment No.', passbook.enrollmentNumber),
                    const Divider(color: JROSColors.line, height: 24),
                    _buildDetailRow(
                        'Duration', '${passbook.durationMonths} months'),
                    const Divider(color: JROSColors.line, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Status',
                            style: TextStyle(
                                color: JROSColors.inkSoft, fontSize: 13)),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: JROSColors.successBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.circle,
                                  color: JROSColors.success, size: 8),
                              const SizedBox(width: 6),
                              Text(passbook.status,
                                  style: const TextStyle(
                                      color: JROSColors.success,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionHeader('Progress'),
            Card(
              color: JROSColors.paper,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: JROSColors.line)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${(passbook.progress * 100).toInt()}%',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: JROSColors.gold)),
                        Text(
                            '${passbook.entryCount} / ${passbook.durationMonths} Installments Paid',
                            style: const TextStyle(
                                color: JROSColors.inkSoft, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: passbook.progress,
                      backgroundColor: JROSColors.line,
                      color: JROSColors.gold,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionHeader('Gold Summary'),
            Row(
              children: [
                Expanded(
                  child: Card(
                    color: JROSColors.paper,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: JROSColors.line)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Gold Saved',
                              style: TextStyle(
                                  color: JROSColors.inkSoft, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                              '${passbook.totalGoldWeight.toStringAsFixed(3)} g',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: JROSColors.ink)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    color: JROSColors.paper,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: JROSColors.line)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Paid',
                              style: TextStyle(
                                  color: JROSColors.inkSoft, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text('₹${totalPaid.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: JROSColors.success)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSectionHeader('Investment Summary'),
            Card(
              color: JROSColors.paper,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: JROSColors.line)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Total Paid', '₹${totalPaid.toStringAsFixed(0)}',
                        highlight: true),
                    const Divider(color: JROSColors.line, height: 24),
                    _buildDetailRow(
                        'Remaining Amount', '₹${remAmount.toStringAsFixed(0)}'),
                    const Divider(color: JROSColors.line, height: 24),
                    _buildDetailRow('Monthly Installment',
                        '₹${passbook.monthlyAmount.toStringAsFixed(0)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader('Quick Actions'),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: JROSColors.gold,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          TransactionHistoryScreen(passbook: passbook),
                    ),
                  );
                },
                icon: const Icon(Icons.list_alt, size: 20),
                label: const Text('View Transactions',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: JROSColors.ink,
                  side: const BorderSide(color: JROSColors.line),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Downloading statement PDF...')));
                },
                icon: const Icon(Icons.download, size: 20),
                label: const Text('Download Statement',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 4.0),
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.bold, color: JROSColors.inkSoft),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: highlight ? JROSColors.gold : JROSColors.ink,
                fontSize: highlight ? 15 : 13)),
      ],
    );
  }
}
