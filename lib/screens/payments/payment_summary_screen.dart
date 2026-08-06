import 'package:flutter/material.dart';

import '../../theme/jros_colors.dart';
import 'select_payment_method_screen.dart';

// ============================================================================
// FULL PAYMENT FLOW SCREENS (NEW ADDITIONS)
// ============================================================================

class PaymentSummaryScreen extends StatelessWidget {
  final String schemeName;
  final String schemeId;
  final String installmentNumber;
  final String monthlyAmount;
  final String currentGoldRate;
  final String gst;
  final String lateFee;
  final String totalPayable;

  const PaymentSummaryScreen({
    super.key,
    required this.schemeName,
    required this.schemeId,
    required this.installmentNumber,
    required this.monthlyAmount,
    required this.currentGoldRate,
    required this.gst,
    required this.lateFee,
    required this.totalPayable,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Payment Summary',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                color: JROSColors.paper,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: JROSColors.line)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(schemeName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: JROSColors.ink)),
                      const SizedBox(height: 4),
                      Text('Scheme ID: $schemeId',
                          style: const TextStyle(
                              fontSize: 12, color: JROSColors.inkSoft)),
                      const SizedBox(height: 16),
                      _buildSummaryRow(
                          'Installment Details', installmentNumber),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Monthly Amount', monthlyAmount),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Current Gold Rate', currentGoldRate),
                      const SizedBox(height: 12),
                      _buildSummaryRow('GST', gst),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Late Fee', lateFee),
                      const Divider(height: 32, color: JROSColors.line),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Payable',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: JROSColors.ink)),
                          Text(totalPayable,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: JROSColors.gold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: JROSColors.successBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: JROSColors.success.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline,
                        color: JROSColors.success, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Gold will be credited to your account immediately after successful payment and a receipt will be generated instantly.',
                        style: TextStyle(
                          color: JROSColors.ink,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: JROSColors.gold,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SelectPaymentMethodScreen(
                          schemeName: schemeName,
                          amount: totalPayable,
                        ),
                      ),
                    );
                  },
                  child: const Text('Continue to Payment',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: JROSColors.ink,
                fontSize: 14)),
      ],
    );
  }
}
