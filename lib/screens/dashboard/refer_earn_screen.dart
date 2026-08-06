import 'package:flutter/material.dart';

import '../../theme/jros_colors.dart';

class ReferEarnScreen extends StatelessWidget {
  const ReferEarnScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Refer & Earn',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: JROSColors.ink),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text(
            'Your Referral Code: RAMESH500',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: JROSColors.inkSoft,
                fontSize: 15,
                fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
