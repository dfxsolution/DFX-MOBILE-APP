import 'package:flutter/material.dart';

import '../../theme/jros_colors.dart';

class PaymentReceiptScreen extends StatelessWidget {
  final String schemeName;
  final String amount;

  const PaymentReceiptScreen({
    super.key,
    required this.schemeName,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Official Receipt',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: JROSColors.paper,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: JROSColors.line),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text('GOLD PALACE',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2.0)),
                      const Text('JEWELLERS',
                          style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 3.0,
                              color: JROSColors.inkSoft)),
                      const SizedBox(height: 24),
                      const Text('E-RECEIPT',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: JROSColors.gold)),
                      const Divider(
                          height: 32, color: JROSColors.line, thickness: 1.5),
                      _buildReceiptRow('Transaction ID', 'TXN9876543210'),
                      const SizedBox(height: 12),
                      _buildReceiptRow('Date & Time', '28 Jul 2026, 04:18 PM'),
                      const SizedBox(height: 12),
                      _buildReceiptRow('Scheme', schemeName),
                      const SizedBox(height: 12),
                      _buildReceiptRow('Gold Rate (24K)', '₹9,820 /g'),
                      const SizedBox(height: 12),
                      _buildReceiptRow('Amount Paid', amount),
                      const Divider(
                          height: 32, color: JROSColors.line, thickness: 1.5),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Gold Credited',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: JROSColors.ink)),
                          Text('1.018 g',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: JROSColors.success)),
                        ],
                      ),
                      const Spacer(),
                      const Icon(Icons.qr_code_2,
                          size: 80, color: JROSColors.inkSoft),
                      const SizedBox(height: 12),
                      const Text('Scan to verify receipt',
                          style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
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
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: const Text('Back to Home Dashboard',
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

  Widget _buildReceiptRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
        const SizedBox(width: 16),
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
