import 'package:flutter/material.dart';

import '../../theme/jros_colors.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      {
        'q': 'How do I join a Gold Savings Scheme?',
        'a':
            'You can join any available savings scheme by tapping "Join Scheme" under Quick Actions on your home screen or through the Schemes tab.'
      },
      {
        'q': 'How are my monthly installment weights calculated?',
        'a':
            'Installment weights are calculated automatically based on the live 24K gold and 999 silver rates on the day your payment is successfully verified and credited.'
      },
      {
        'q': 'Can I make payments in different languages?',
        'a':
            'Yes! You can switch your preferred language anytime by going to Profile -> Settings -> Change Language.'
      },
      {
        'q': 'How can I view my accumulated gold weight?',
        'a':
            'Your total weight and savings balance are displayed directly on your Home Dashboard card and inside your Digital Passbook.'
      },
      {
        'q': 'What should I do if my installment payment fails?',
        'a':
            'If a payment fails, it will be listed under the "Failed" tab in Payments. You can retry or raise a support ticket if funds were deducted.'
      },
    ];

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Frequently Asked Questions',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: faqs.length,
        itemBuilder: (context, index) {
          final faq = faqs[index];
          return Card(
            color: JROSColors.paper,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: JROSColors.line)),
            margin: const EdgeInsets.only(bottom: 12.0),
            child: ExpansionTile(
              title: Text(faq['q']!,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: JROSColors.ink)),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                  child: Text(faq['a']!,
                      style: const TextStyle(
                          color: JROSColors.inkSoft,
                          fontSize: 12.5,
                          height: 1.4)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
