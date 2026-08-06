import 'package:flutter/material.dart';

import '../../data/notification_store.dart';
import '../../data/passbook_store.dart';
import '../../data/payment_store.dart';
import '../../data/scheme_store.dart';
import '../../theme/jros_colors.dart';
import 'payment_result_screen.dart';

class SecurePaymentGatewayScreen extends StatefulWidget {
  final String amount;
  final String schemeName;
  final bool isSuccess;

  const SecurePaymentGatewayScreen({
    super.key,
    required this.amount,
    required this.schemeName,
    required this.isSuccess,
  });

  @override
  State<SecurePaymentGatewayScreen> createState() =>
      _SecurePaymentGatewayScreenState();
}

class _SecurePaymentGatewayScreenState
    extends State<SecurePaymentGatewayScreen> {
  @override
  void initState() {
    super.initState();
    _processPayment();
  }

  void _processPayment() async {
    // Simulate gateway delay
    await Future.delayed(const Duration(seconds: 2));

    // Mock State Update: Updating Passbook/Dashboard visually for the prototype
    if (widget.isSuccess) {
      // 1. Update Schemes
      final schemeIndex = SchemeStore.activeSchemes
          .indexWhere((s) => s.name == widget.schemeName);
      if (schemeIndex != -1) {
        final scheme = SchemeStore.activeSchemes[schemeIndex];
        scheme.completedInstallments += 1;
        scheme.progress =
            scheme.completedInstallments / scheme.totalInstallments;

        // Mock calculating new gold value
        double currentGold = double.tryParse(
                scheme.goldSaved.replaceAll(RegExp(r'[^0-9.]'), '')) ??
            0.0;
        scheme.goldSaved = '${(currentGold + 1.018).toStringAsFixed(3)} g';
      }

      // 2. Remove from pending payments list
      PaymentStore.pendingPayments
          .removeWhere((p) => p['schemeName'] == widget.schemeName);

      // 3. Add to History
      PaymentStore.historyPayments.insert(0, {
        'date': '28 Jul 2026, 04:18 PM',
        'schemeName': widget.schemeName,
        'amount': widget.amount,
        'goldCredited': '1.018 g',
        'paymentMethod': 'UPI (Verified)',
      });

      // 4. Update Digital Passbook UI Summary directly
      PassbookStore.totalGoldSaved += 1.018;
      double parsedAmount =
          double.tryParse(widget.amount.replaceAll(RegExp(r'[^0-9]'), '')) ??
              10000;
      PassbookStore.totalInvested += parsedAmount.toInt();

      PassbookStore.timeline.insert(0, {
        'date': '28 Jul 2026',
        'installment': 'Installment #24',
        'amount': widget.amount,
        'goldCredited': '1.018 g',
        'status': 'Completed',
      });

      // 5. Update Full Transaction History
      PassbookStore.fullHistory.insert(0, {
        'date': '28 Jul 2026',
        'installment': 'Installment #25',
        'amount': widget.amount,
        'goldCredited': '1.018 g',
        'status': 'Successful',
        'txnId': 'TXN38475900',
        'paymentMethod': 'UPI',
        'goldRate': '₹9,820/g',
        'type': 'Payments'
      });

      // 6. Trigger a Notification
      NotificationStore.notifications.insert(0,
          'Payment of ${widget.amount} successful for ${widget.schemeName}. 1.018 g gold added to your savings.');
      NotificationStore.unreadCount += 1;
    } else {
      // Add to failed payments
      PaymentStore.failedPayments.insert(0, {
        'date': '28 Jul 2026, 04:18 PM',
        'schemeId': 'FAILED-TXN',
        'schemeName': widget.schemeName,
        'amount': widget.amount,
        'failureReason':
            'Simulated Failure (Insufficient Funds or Server Error).',
      });

      // Trigger a failure notification
      NotificationStore.notifications.insert(0,
          'Your payment of ${widget.amount} for ${widget.schemeName} has failed. Please try again.');
      NotificationStore.unreadCount += 1;
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentResultScreen(
          isSuccess: widget.isSuccess,
          schemeName: widget.schemeName,
          amount: widget.amount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: JROSColors.paper,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: JROSColors.gold, strokeWidth: 3),
            SizedBox(height: 24),
            Text('Processing Secure Payment...',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: JROSColors.ink)),
            SizedBox(height: 8),
            Text('Please do not press back or close the app.',
                style: TextStyle(fontSize: 12, color: JROSColors.inkSoft)),
          ],
        ),
      ),
    );
  }
}
