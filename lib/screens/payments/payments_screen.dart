import 'package:flutter/material.dart';

import '../../data/payment_store.dart';
import '../../theme/jros_colors.dart';
import 'payment_receipt_screen.dart';
import 'payment_summary_screen.dart';

// ============================================================================
// UPDATED PAYMENTS SCREEN TAB BAR
// ============================================================================
class PaymentsScreenTabBar extends StatefulWidget {
  const PaymentsScreenTabBar({super.key});

  @override
  State<PaymentsScreenTabBar> createState() => _PaymentsScreenTabBarState();
}

class _PaymentsScreenTabBarState extends State<PaymentsScreenTabBar> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: JROSColors.cream,
        appBar: AppBar(
          backgroundColor: JROSColors.cream,
          elevation: 0.5,
          title: const Text('Payments',
              style: TextStyle(color: JROSColors.ink, fontSize: 16)),
          bottom: const TabBar(
            labelColor: JROSColors.gold,
            unselectedLabelColor: JROSColors.inkSoft,
            indicatorColor: JROSColors.gold,
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'History'),
              Tab(text: 'Failed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // 1. Pending Tab
            PaymentStore.pendingPayments.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text(
                        'No pending installments.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: JROSColors.inkSoft,
                            fontSize: 14,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: PaymentStore.pendingPayments.length,
                    itemBuilder: (context, index) {
                      final payment = PaymentStore.pendingPayments[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _buildPendingPaymentCard(
                          context,
                          schemeId: payment['schemeId']!,
                          schemeName: payment['schemeName']!,
                          installmentNumber: payment['installmentNumber']!,
                          dueDate: payment['dueDate']!,
                          amount: payment['amount']!,
                          goldRate: payment['goldRate']!,
                          totalPayable: payment['totalPayable']!,
                        ),
                      );
                    },
                  ),

            // 2. History Tab
            PaymentStore.historyPayments.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text(
                        'No payment history.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: JROSColors.inkSoft,
                            fontSize: 14,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: PaymentStore.historyPayments.length,
                    itemBuilder: (context, index) {
                      final history = PaymentStore.historyPayments[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _buildHistoryPaymentCard(
                          context,
                          date: history['date']!,
                          schemeName: history['schemeName']!,
                          amount: history['amount']!,
                          goldCredited: history['goldCredited']!,
                          paymentMethod: history['paymentMethod']!,
                        ),
                      );
                    },
                  ),

            // 3. Failed Tab
            PaymentStore.failedPayments.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text(
                        'No failed payments.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: JROSColors.inkSoft,
                            fontSize: 14,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: PaymentStore.failedPayments.length,
                    itemBuilder: (context, index) {
                      final failed = PaymentStore.failedPayments[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _buildFailedPaymentCard(
                          context,
                          date: failed['date']!,
                          schemeId: failed['schemeId']!,
                          schemeName: failed['schemeName']!,
                          amount: failed['amount']!,
                          failureReason: failed['failureReason']!,
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingPaymentCard(
    BuildContext context, {
    required String schemeName,
    required String schemeId,
    required String installmentNumber,
    required String dueDate,
    required String amount,
    required String goldRate,
    required String totalPayable,
  }) {
    return Card(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(schemeName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: JROSColors.ink)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF2E9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('Pending',
                      style: TextStyle(
                          color: JROSColors.warning,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildPaymentDetailRow('Installment Number', installmentNumber),
            const SizedBox(height: 8),
            _buildPaymentDetailRow('Due Date', dueDate),
            const SizedBox(height: 8),
            _buildPaymentDetailRow('Amount', amount),
            const SizedBox(height: 8),
            _buildPaymentDetailRow('Gold Rate', goldRate),
            const Divider(color: JROSColors.line, height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Total Payable',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: JROSColors.ink)),
              Text(totalPayable,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: JROSColors.gold)),
            ]),
            const SizedBox(height: 16),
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
                      builder: (context) => PaymentSummaryScreen(
                        schemeName: schemeName,
                        schemeId: schemeId,
                        installmentNumber: installmentNumber,
                        monthlyAmount: amount,
                        currentGoldRate: goldRate,
                        gst: '₹0',
                        lateFee: '₹0',
                        totalPayable: totalPayable,
                      ),
                    ),
                  ).then((_) {
                    setState(
                        () {}); // Refresh list dynamically if payment succeeded
                  });
                },
                child: const Text('Pay Now',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryPaymentCard(
    BuildContext context, {
    required String date,
    required String schemeName,
    required String amount,
    required String goldCredited,
    required String paymentMethod,
  }) {
    return Card(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(date,
                    style: const TextStyle(
                        color: JROSColors.inkSoft, fontSize: 12)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: JROSColors.successBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('Success',
                      style: TextStyle(
                          color: JROSColors.success,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(schemeName,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: JROSColors.ink)),
            const SizedBox(height: 16),
            _buildPaymentDetailRow('Amount Paid', amount),
            const SizedBox(height: 8),
            _buildPaymentDetailRow('Gold Credited', goldCredited),
            const SizedBox(height: 8),
            _buildPaymentDetailRow('Payment Method', paymentMethod),
            const Divider(color: JROSColors.line, height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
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
                      builder: (context) => PaymentReceiptScreen(
                        schemeName: schemeName,
                        amount: amount,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.receipt_long, size: 18),
                label: const Text('View Receipt',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFailedPaymentCard(
    BuildContext context, {
    required String date,
    required String schemeName,
    required String schemeId,
    required String amount,
    required String failureReason,
  }) {
    return Card(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(date,
                    style: const TextStyle(
                        color: JROSColors.inkSoft, fontSize: 12)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDECEE),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('Failed',
                      style: TextStyle(
                          color: JROSColors.danger,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(schemeName,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: JROSColors.ink)),
            const SizedBox(height: 16),
            _buildPaymentDetailRow('Amount', amount),
            const SizedBox(height: 8),
            _buildPaymentDetailRow('Reason', failureReason),
            const Divider(color: JROSColors.line, height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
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
                        schemeName: schemeName,
                        schemeId: schemeId,
                        installmentNumber: 'Retry Payment',
                        monthlyAmount: amount,
                        currentGoldRate: '₹9,820 /g', // Fallback value
                        gst: '₹0',
                        lateFee: '₹0',
                        totalPayable: amount,
                      ),
                    ),
                  ).then((_) => setState(() {}));
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Retry Payment',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label,
              style: const TextStyle(color: JROSColors.inkSoft, fontSize: 12)),
        ),
        Expanded(
          child: Text(value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: JROSColors.ink,
                  fontSize: 13)),
        ),
      ],
    );
  }
}
