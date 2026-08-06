import 'package:flutter/material.dart';

import '../../theme/jros_colors.dart';
import 'savings_calculator_screen.dart';
import 'weight_calculator_screen.dart';
import 'value_calculator_screen.dart';
import 'installment_calculator_screen.dart';
import 'balance_calculator_screen.dart';

// ============================================================================
// CALCULATOR DASHBOARD
// ============================================================================
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // Simulating state for future API integration
  bool _isRefreshing = false;
  final String _goldRate = '₹9,820';
  final String _silverRate = '₹118';
  String _lastUpdated = 'Today, 10:30 AM';

  // Future API refresh method
  Future<void> _refreshMarketRates() async {
    setState(() => _isRefreshing = true);

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      // In the future, parse actual API response here
      _lastUpdated = 'Just synced';
      _isRefreshing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Market rates updated successfully!',
              style: TextStyle(color: Colors.white)),
          backgroundColor: JROSColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Calculator',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
      ),
      body: RefreshIndicator(
        color: JROSColors.gold,
        backgroundColor: JROSColors.paper,
        onRefresh: _refreshMarketRates,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Section
              const Text(
                'Calculator',
                style: TextStyle(
                  color: JROSColors.ink,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Quick jewellery calculators',
                style: TextStyle(
                  color: JROSColors.inkSoft,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),

              // 2. Live Market Card (API Ready)
              _buildLiveMarketCard(),
              const SizedBox(height: 32),

              // 3. Calculator Feature Cards
              const Text(
                'TOOLS & PLANNERS',
                style: TextStyle(
                  color: JROSColors.inkSoft,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 16),

              _buildCalculatorCard(
                title: 'Gold & Silver Savings Calculator',
                description: 'Estimate future gold or silver savings.',
                icon: Icons.auto_graph_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SavingsCalculatorScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              _buildCalculatorCard(
                title: 'Gold & Silver Weight Calculator',
                description: 'Convert money into weight.',
                icon: Icons.scale_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const WeightCalculatorScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              _buildCalculatorCard(
                title: 'Gold & Silver Value Calculator',
                description: 'Calculate today\'s value.',
                icon: Icons.price_check_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ValueCalculatorScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              _buildCalculatorCard(
                title: 'Installment Calculator',
                description: 'Estimate monthly installment.',
                icon: Icons.date_range_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const InstallmentCalculatorScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              _buildCalculatorCard(
                title: 'Remaining Balance Calculator',
                description: 'Remaining installments and balance.',
                icon: Icons.pie_chart_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const RemainingBalanceCalculatorScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // WIDGET: LIVE MARKET CARD
  // ==========================================================================
  Widget _buildLiveMarketCard() {
    return Container(
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JROSColors.line),
        boxShadow: [
          BoxShadow(
            color: JROSColors.ink.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header of Card
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: JROSColors.goldDim,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.analytics_rounded,
                          color: JROSColors.gold, size: 16),
                    ),
                    const SizedBox(width: 10),
                    const Text('Live Market',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: JROSColors.ink)),
                  ],
                ),
                GestureDetector(
                  onTap: _isRefreshing ? null : _refreshMarketRates,
                  child: Row(
                    children: [
                      Text('Last updated: $_lastUpdated',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 10)),
                      const SizedBox(width: 6),
                      _isRefreshing
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: JROSColors.gold))
                          : const Icon(Icons.refresh_rounded,
                              size: 16, color: JROSColors.gold),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: JROSColors.line),
          // Rates
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Gold (24K)',
                          style: TextStyle(
                              color: JROSColors.inkSoft, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text('$_goldRate /g',
                          style: const TextStyle(
                              color: JROSColors.ink,
                              fontWeight: FontWeight.bold,
                              fontSize: 22)),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: JROSColors.line,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Silver (999)',
                            style: TextStyle(
                                color: JROSColors.inkSoft, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text('$_silverRate /g',
                            style: const TextStyle(
                                color: JROSColors.ink,
                                fontWeight: FontWeight.bold,
                                fontSize: 22)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // WIDGET: REUSABLE PREMIUM CALCULATOR CARD
  // ==========================================================================
  Widget _buildCalculatorCard({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(20), // 20px rounded corners
        border: Border.all(color: JROSColors.line),
        boxShadow: [
          BoxShadow(
            color: JROSColors.ink.withValues(alpha: 0.02),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 6), // Soft bottom shadow
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius:
              BorderRadius.circular(20), // Matches container bounds for ripple
          splashColor: JROSColors.goldDim,
          highlightColor: JROSColors.goldDim.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                // Large Left Icon Background
                Container(
                  height: 54,
                  width: 54,
                  decoration: BoxDecoration(
                    color: JROSColors.cream,
                    shape: BoxShape.circle,
                    border: Border.all(color: JROSColors.line, width: 1),
                  ),
                  child: Icon(icon, color: JROSColors.gold, size: 26),
                ),
                const SizedBox(width: 16),

                // Texts
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: JROSColors.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: const TextStyle(
                          color: JROSColors.inkSoft,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Right Arrow
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: JROSColors.cream,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: JROSColors.inkSoft,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
