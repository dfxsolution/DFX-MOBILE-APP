import 'package:flutter/material.dart';

import '../../data/passbook_store.dart';
import '../../data/scheme_store.dart';
import '../../models/scheme_models.dart';
import '../../theme/jros_colors.dart';
import 'schemes_list_screen.dart';
import 'transaction_history_screen.dart';

// ============================================================================
// NEW DIGITAL PASSBOOK SCREENS (HOME & DETAILS)
// ============================================================================

class DigitalPassbookScreen extends StatefulWidget {
  const DigitalPassbookScreen({super.key});

  @override
  State<DigitalPassbookScreen> createState() => _DigitalPassbookScreenState();
}

class _DigitalPassbookScreenState extends State<DigitalPassbookScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        title: const Text('Digital Passbook',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        iconTheme: const IconThemeData(color: JROSColors.ink),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Container
            Container(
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
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSummaryStat('Total Gold Saved',
                          '${PassbookStore.totalGoldSaved.toStringAsFixed(3)} g'),
                      _buildSummaryStat('Total Invested',
                          '₹${PassbookStore.totalInvested.toStringAsFixed(0)}'),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Divider(color: JROSColors.inkSoft, height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSummaryStat('Active Schemes',
                          '${PassbookStore.activeSchemesCount}',
                          isSmall: true),
                      _buildSummaryStat('Completed Schemes',
                          '${PassbookStore.completedSchemesCount}',
                          isSmall: true),
                    ],
                  ),
                ],
              ),
            ),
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
            if (SchemeStore.activeSchemes.isEmpty &&
                SchemeStore.completedSchemes.isEmpty)
              Center(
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
                              borderRadius: BorderRadius.circular(12)),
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
                                fontSize: 14, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: SchemeStore.activeSchemes.length,
                itemBuilder: (context, index) {
                  final scheme = SchemeStore.activeSchemes[index];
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
                              Text(scheme.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: JROSColors.ink)),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: JROSColors.successBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(scheme.status,
                                    style: const TextStyle(
                                        color: JROSColors.success,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: scheme.progress,
                                  backgroundColor: JROSColors.line,
                                  color: JROSColors.gold,
                                  minHeight: 6,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                  '${(scheme.progress * 100).toInt()}% Complete',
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
                                  Text(scheme.goldSaved,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: JROSColors.gold)),
                                  const Text('Saved',
                                      style: TextStyle(
                                          color: JROSColors.inkSoft,
                                          fontSize: 11)),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                      '${scheme.completedInstallments} / ${scheme.totalInstallments}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: JROSColors.ink)),
                                  const Text('Installments',
                                      style: TextStyle(
                                          color: JROSColors.inkSoft,
                                          fontSize: 11)),
                                ],
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.0),
                            child: Divider(color: JROSColors.line, height: 1),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        PassbookDetailsScreen(scheme: scheme),
                                  ),
                                );
                              },
                              child: const Text('View Passbook →',
                                  style: TextStyle(
                                      color: JROSColors.gold,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13)),
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStat(String title, String value, {bool isSmall = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                color: const Color(0xFFB7ACC9), fontSize: isSmall ? 10.5 : 12)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: isSmall ? 16 : 22)),
      ],
    );
  }
}

class PassbookDetailsScreen extends StatelessWidget {
  final ActiveSchemeModel? scheme;

  const PassbookDetailsScreen({super.key, this.scheme});

  @override
  Widget build(BuildContext context) {
    if (scheme == null) {
      return Scaffold(
        backgroundColor: JROSColors.cream,
        appBar: AppBar(
          title: const Text('Passbook Details',
              style: TextStyle(color: JROSColors.ink, fontSize: 16)),
          backgroundColor: JROSColors.cream,
          iconTheme: const IconThemeData(color: JROSColors.ink),
          elevation: 0.5,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.book_outlined, size: 48, color: JROSColors.inkSoft),
                SizedBox(height: 16),
                Text(
                  'Passbook data is not available.',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: JROSColors.ink),
                ),
                SizedBox(height: 8),
                Text(
                  'Please try again later.',
                  style: TextStyle(fontSize: 14, color: JROSColors.inkSoft),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Calculations based on scheme data
    final int monthlyAmt =
        int.tryParse(scheme!.monthlyAmount.replaceAll(RegExp(r'[^0-9]'), '')) ??
            10000;
    final int totalPaid = scheme!.completedInstallments * monthlyAmt;
    final int remAmount =
        (scheme!.totalInstallments - scheme!.completedInstallments) *
            monthlyAmt;
    final double goldGrams =
        double.tryParse(scheme!.goldSaved.replaceAll(RegExp(r'[^0-9.]'), '')) ??
            0.0;
    final int goldValue = (goldGrams * 9820).toInt();

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: Text(scheme!.name,
            style: const TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Scheme Information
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
                      _buildDetailRow('Scheme Name', scheme!.name),
                      const Divider(color: JROSColors.line, height: 24),
                      _buildDetailRow('Scheme ID', scheme!.id),
                      const Divider(color: JROSColors.line, height: 24),
                      _buildDetailRow('Scheme Type', 'Monthly'),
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
                                Text(scheme!.status,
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

              // 2. Progress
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
                          Text('${(scheme!.progress * 100).toInt()}%',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: JROSColors.gold)),
                          Text(
                              '${scheme!.completedInstallments} / ${scheme!.totalInstallments} Installments Paid',
                              style: const TextStyle(
                                  color: JROSColors.inkSoft, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: scheme!.progress,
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

              // 3. Gold Summary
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
                            Text(scheme!.goldSaved,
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
                            const Text('Current Gold Value',
                                style: TextStyle(
                                    color: JROSColors.inkSoft, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text('₹$goldValue',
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

              // 4. Investment Summary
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
                      _buildDetailRow('Total Paid', '₹$totalPaid',
                          highlight: true),
                      const Divider(color: JROSColors.line, height: 24),
                      _buildDetailRow('Remaining Amount', '₹$remAmount'),
                      const Divider(color: JROSColors.line, height: 24),
                      _buildDetailRow(
                          'Monthly Installment', scheme!.monthlyAmount),
                      const Divider(color: JROSColors.line, height: 24),
                      _buildDetailRow('Next Installment', scheme!.nextDueDate),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // 5. Quick Actions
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
                            TransactionHistoryScreen(schemeName: scheme!.name),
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
                        content: Text('Preparing statement to share...')));
                  },
                  icon: const Icon(Icons.share, size: 20),
                  label: const Text('Share Statement',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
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
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: JROSColors.inkSoft),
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
