import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../theme/jros_colors.dart';
import '../dashboard/main_navigation.dart';
import 'welcome_screen.dart';

// ============================================================================
// 1. SPLASH SCREEN
// ============================================================================
// Doubles as the session gate: while the progress bar animates, a stored
// session (if any) is validated against /users/me. An already-signed-in user
// goes straight to the app; everyone else continues to onboarding.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  /// Session restore runs in parallel with the animation so the splash never
  /// takes longer than it already did.
  late Future<void> _restore;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _restore = ref.read(authProvider.notifier).restoreSession();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _progressAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_progressController)
          ..addListener(() {
            setState(() {});
          })
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              _continue();
            }
          });

    _progressController.forward();
  }

  Future<void> _continue() async {
    if (_navigated) return;
    _navigated = true;

    await _restore;
    if (!mounted) return;

    final auth = ref.read(authProvider);
    final isSignedIn =
        auth.status == AuthStatus.authenticated && auth.user != null;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => isSignedIn
            ? MainCustomerNavigation(user: auth.user!)
            : const WelcomeScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.ink,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                const Text('👑', style: TextStyle(fontSize: 42)),
                const SizedBox(height: 4),
                const Text(
                  'DFX Solution',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: JROSColors.goldLight,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Times New Roman',
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Jewellery Relationship\nOperating System',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: JROSColors.ink2.withValues(alpha: 0.5),
                    boxShadow: [
                      BoxShadow(
                        color: JROSColors.gold.withValues(alpha: 0.15),
                        blurRadius: 30,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  child: const Center(
                    child: Text('💍', style: TextStyle(fontSize: 90)),
                  ),
                ),
                const Spacer(),
                const Text(
                  'Trust. Save. Shine. Forever.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: JROSColors.goldLight,
                    fontSize: 14,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  width: 140,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A2E50),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 140 * _progressAnimation.value,
                      height: 4,
                      decoration: BoxDecoration(
                        color: JROSColors.goldLight,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'App developed by DFX solution',
                  style: TextStyle(
                    color: Color(0xFF8B7FA3),
                    fontSize: 11,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
