import 'package:flutter/material.dart';

import '../../theme/jros_colors.dart';
import 'secure_payment_gateway_screen.dart';

class SelectPaymentMethodScreen extends StatefulWidget {
  final String schemeName;
  final String amount;

  const SelectPaymentMethodScreen({
    super.key,
    required this.schemeName,
    required this.amount,
  });

  @override
  State<SelectPaymentMethodScreen> createState() =>
      _SelectPaymentMethodScreenState();
}

class _SelectPaymentMethodScreenState extends State<SelectPaymentMethodScreen> {
  String selectedMethod = 'UPI';
  bool simulateSuccess = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Select Payment Method',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  const Text('RECOMMENDED',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: JROSColors.inkSoft)),
                  const SizedBox(height: 8),
                  _buildPaymentOption(
                    title: 'UPI (GPay, PhonePe, Paytm)',
                    icon: Icons.qr_code_scanner,
                    value: 'UPI',
                  ),
                  const SizedBox(height: 24),
                  const Text('CARDS & NETBANKING',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: JROSColors.inkSoft)),
                  const SizedBox(height: 8),
                  _buildPaymentOption(
                    title: 'Credit / Debit Card',
                    icon: Icons.credit_card,
                    value: 'Card',
                  ),
                  const SizedBox(height: 8),
                  _buildPaymentOption(
                    title: 'Netbanking',
                    icon: Icons.account_balance,
                    value: 'Netbanking',
                  ),
                  const SizedBox(height: 24),
                  const Text('TESTING TOGGLE (DEV ONLY)',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: JROSColors.danger)),
                  const SizedBox(height: 8),
                  Card(
                    color: JROSColors.paper,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: JROSColors.line)),
                    child: SwitchListTile(
                      title: const Text('Simulate Successful Payment',
                          style: TextStyle(fontSize: 13)),
                      activeColor: JROSColors.gold,
                      value: simulateSuccess,
                      onChanged: (val) {
                        setState(() {
                          simulateSuccess = val;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: JROSColors.paper,
                border: Border(top: BorderSide(color: JROSColors.line)),
              ),
              child: SizedBox(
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
                        builder: (context) => SecurePaymentGatewayScreen(
                          amount: widget.amount,
                          schemeName: widget.schemeName,
                          isSuccess: simulateSuccess,
                        ),
                      ),
                    );
                  },
                  child: Text('Pay ${widget.amount} securely',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required IconData icon,
    required String value,
  }) {
    final isSelected = selectedMethod == value;
    return InkWell(
      onTap: () {
        setState(() {
          selectedMethod = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? JROSColors.goldDim : JROSColors.paper,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: isSelected ? JROSColors.gold : JROSColors.line),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: isSelected ? JROSColors.gold : JROSColors.inkSoft),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: JROSColors.ink,
                  fontSize: 14,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: JROSColors.gold, size: 20),
          ],
        ),
      ),
    );
  }
}
