import 'package:flutter/material.dart';

import '../../theme/jros_colors.dart';
import 'language_screen.dart';

// ============================================================================
// 2. WELCOME SCREEN
// ============================================================================
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: JROSColors.cream,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: JROSColors.line, width: 1.5),
                ),
                child: const Center(
                  child: Text('💍', style: TextStyle(fontSize: 64)),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Welcome to\nGold Palace Jewellers',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: JROSColors.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Save gold in easy monthly installments, track it live, and redeem in-store — all from your phone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: JROSColors.inkSoft, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: JROSColors.gold,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LanguageSelectionScreen(),
                      ),
                    );
                  },
                  child: const Text('Get Started →',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'By continuing you agree to our Terms of Service and\nPrivacy Policy',
                textAlign: TextAlign.center,
                style: TextStyle(color: JROSColors.inkSoft, fontSize: 12),
              ),
              const Spacer(),
              const Center(
                child: Text(
                  'App developed by DFX solution',
                  style: TextStyle(
                    color: JROSColors.inkSoft,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
