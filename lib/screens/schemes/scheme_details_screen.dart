import 'package:flutter/material.dart';

import '../../data/scheme_store.dart';
import '../../theme/jros_colors.dart';
import '../payments/payment_summary_screen.dart';
import 'digital_passbook_screen.dart';

// ============================================================================
// REDESIGNED SCHEME DETAILS PAGE
// ============================================================================
class SchemeDetailsScreen extends StatefulWidget {
  final String schemeName;
  const SchemeDetailsScreen(
      {super.key, this.schemeName = 'Monthly Gold Plan (11+1)'});

  @override
  State<SchemeDetailsScreen> createState() => _SchemeDetailsScreenState();
}

class _SchemeDetailsScreenState extends State<SchemeDetailsScreen> {
  bool autoPayEnabled = true;
  bool reminderEnabled = true;

  @override
  Widget build(BuildContext context) {
    final scheme = SchemeStore.activeSchemes.firstWhere(
        (s) => s.name == widget.schemeName,
        orElse: () => SchemeStore.activeSchemes[0]);

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        title: Text(widget.schemeName,
            style: const TextStyle(color: JROSColors.ink, fontSize: 16)),
        iconTheme: const IconThemeData(color: JROSColors.ink),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: JROSColors.paper,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: JROSColors.line),
              ),
              child: Row(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: CircularProgressIndicator(
                          value: scheme.progress,
                          backgroundColor: JROSColors.line,
                          color: JROSColors.gold,
                          strokeWidth: 8,
                        ),
                      ),
                      Text('${(scheme.progress * 100).toInt()}%',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: JROSColors.ink)),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Gold Saved',
                            style: TextStyle(
                                color: JROSColors.inkSoft, fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(scheme.goldSaved,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: JROSColors.ink)),
                        const SizedBox(height: 6),
                        Text(
                            'Installments: ${scheme.completedInstallments} / ${scheme.totalInstallments} Completed',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: JROSColors.paper,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: JROSColors.line),
              ),
              child: Column(
                children: [
                  _buildInfoRow('Current Gold Rate', '₹9,820 /g'),
                  const Divider(color: JROSColors.line, height: 16),
                  _buildInfoRow('Start Date', '25 Aug 2024'),
                  const Divider(color: JROSColors.line, height: 16),
                  _buildInfoRow('Maturity Date', '25 Jul 2027'),
                  const Divider(color: JROSColors.line, height: 16),
                  _buildInfoRow('Monthly Amount', scheme.monthlyAmount),
                  const Divider(color: JROSColors.line, height: 16),
                  _buildInfoRow('Bonus / Benefit', '1 Month Free (11+1)'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: JROSColors.paper,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: JROSColors.line)),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('AutoPay Installment',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Automatically deduct monthly on due date',
                        style: TextStyle(fontSize: 11, color: Colors.grey)),
                    value: autoPayEnabled,
                    activeColor: JROSColors.gold,
                    onChanged: (val) => setState(() => autoPayEnabled = val),
                  ),
                  const Divider(height: 1, color: JROSColors.line),
                  SwitchListTile(
                    title: const Text('Installment Reminders',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: const Text(
                        'Receive SMS and push notification alerts',
                        style: TextStyle(fontSize: 11, color: Colors.grey)),
                    value: reminderEnabled,
                    activeColor: JROSColors.gold,
                    onChanged: (val) => setState(() => reminderEnabled = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Payment History (Latest 5)',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: JROSColors.ink)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: JROSColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: JROSColors.line),
              ),
              child: Column(
                children: [
                  _buildHistoryItem(
                      '25 Jun 2026', '₹10,000 · 1.049 g', 'Success'),
                  const Divider(height: 1, color: JROSColors.line),
                  _buildHistoryItem(
                      '25 May 2026', '₹10,000 · 1.052 g', 'Success'),
                  const Divider(height: 1, color: JROSColors.line),
                  _buildHistoryItem(
                      '25 Apr 2026', '₹10,000 · 1.045 g', 'Success'),
                  const Divider(height: 1, color: JROSColors.line),
                  _buildHistoryItem(
                      '25 Mar 2026', '₹10,000 · 1.038 g', 'Success'),
                  const Divider(height: 1, color: JROSColors.line),
                  _buildHistoryItem(
                      '25 Feb 2026', '₹10,000 · 1.041 g', 'Success'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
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
                          builder: (context) => PaymentSummaryScreen(
                            schemeName: scheme.name,
                            schemeId: scheme.id,
                            installmentNumber: 'Next Due',
                            monthlyAmount: scheme.monthlyAmount,
                            currentGoldRate: '₹9,820 /g',
                            gst: '₹0',
                            lateFee: '₹0',
                            totalPayable: scheme.monthlyAmount,
                          ),
                        ),
                      ).then((_) => setState(() {}));
                    },
                    child: const Text('Pay Installment',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: JROSColors.ink,
                      side: const BorderSide(color: JROSColors.line),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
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
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: JROSColors.ink,
                      side: const BorderSide(color: JROSColors.line),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content:
                              Text('Downloading official receipt PDF...')));
                    },
                    child: const Text('Download Receipt',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: JROSColors.ink,
                      side: const BorderSide(color: JROSColors.line),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text(
                              'Scheme link copied to clipboard for sharing!')));
                    },
                    child: const Text('Share',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: JROSColors.ink,
                fontSize: 13)),
      ],
    );
  }

  Widget _buildHistoryItem(String date, String detail, String status) {
    return ListTile(
      dense: true,
      title: Text(date,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      subtitle: Text(detail,
          style: const TextStyle(fontSize: 11, color: Colors.grey)),
      trailing: Text(status,
          style: const TextStyle(
              color: JROSColors.success,
              fontSize: 11,
              fontWeight: FontWeight.bold)),
    );
  }
}
