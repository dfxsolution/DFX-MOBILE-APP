import 'package:flutter/material.dart';

import '../../theme/jros_colors.dart';

class BranchLocatorScreen extends StatelessWidget {
  const BranchLocatorScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Branch Locator',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: JROSColors.ink),
      ),
      body: const Center(
          child: Text('Gold Palace Jewellers - Anna Nagar Branch',
              style: TextStyle(
                  color: JROSColors.ink,
                  fontWeight: FontWeight.bold,
                  fontSize: 15))),
    );
  }
}
