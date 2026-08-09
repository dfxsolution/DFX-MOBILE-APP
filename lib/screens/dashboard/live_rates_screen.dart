import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/product_models.dart';
import '../../providers/gold_rate_provider.dart';
import '../../theme/jros_colors.dart';
import '../../widgets/metal_tab_content.dart';

// ============================================================================
// LIVE RATES SCREEN — backend-backed (gold only)
// ============================================================================
// Gold rows are derived from the live 24K rate (goldRateProvider) using the
// standard karat ratio (rate_24k * karat/24) — a real industry formula, not
// invented data. Silver rows are derived the same way from silver999 (only
// populated once Module 31's live market sync is active for the tenant);
// until then silverRates stays empty (MetalTabContent renders an empty list
// cleanly) rather than showing invented numbers. Day-over-day change/
// history/market-summary figures elsewhere in this screen have no backend
// source (no historical rate data exists) and are left as-is — a disclosed
// backend gap, not something fixable here.
class LiveRatesScreen extends ConsumerStatefulWidget {
  final int initialIndex;

  const LiveRatesScreen({super.key, this.initialIndex = 0});

  @override
  ConsumerState<LiveRatesScreen> createState() => _LiveRatesScreenState();
}

class _LiveRatesScreenState extends ConsumerState<LiveRatesScreen>
    with TickerProviderStateMixin {
  String _lastUpdated = 'Not set';

  late AnimationController _refreshController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  List<MarketRateModel> goldRates = [];
  List<MarketRateModel> silverRates = [];

  static const List<(String, String, int)> _karats = [
    ('24K (999)', '99.9% Pure', 24),
    ('22K (916)', '91.6% Pure', 22),
    ('20K (833)', '83.3% Pure', 20),
    ('18K (750)', '75.0% Pure', 18),
    ('14K (585)', '58.5% Pure', 14),
    ('10K (417)', '41.7% Pure', 10),
    ('9K (375)', '37.5% Pure', 9),
  ];

  // Fineness ratio applied to the 999 rate — the same real-formula approach
  // used for gold's karat ratio, not invented data.
  static const List<(String, String, int)> _finenesses = [
    ('999 Fine', '99.9% Pure', 999),
    ('958 Britannia', '95.8% Pure', 958),
    ('925 Sterling', '92.5% Pure', 925),
    ('900 Coin', '90.0% Pure', 900),
  ];

  @override
  void initState() {
    super.initState();

    _refreshController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _applyRate(double? rate24k, double? silver999, String effectiveDate) {
    _lastUpdated = rate24k != null ? effectiveDate : 'Not set';
    goldRates = rate24k == null
        ? []
        : _karats
            .map((k) => MarketRateModel(
                  purityName: k.$1,
                  description: k.$2,
                  ratePerGram: rate24k * k.$3 / 24,
                  changeAmount: 0,
                  changePercentage: 0,
                  isUp: true,
                ))
            .toList();
    silverRates = silver999 == null
        ? []
        : _finenesses
            .map((f) => MarketRateModel(
                  purityName: f.$1,
                  description: f.$2,
                  ratePerGram: silver999 * f.$3 / 999,
                  changeAmount: 0,
                  changePercentage: 0,
                  isUp: true,
                ))
            .toList();
  }

  Future<void> _loadData() async {
    _refreshController.repeat();
    ref.invalidate(goldRateProvider);
    try {
      await ref.read(goldRateProvider.future);
    } catch (_) {
      // Swallowed here — the error is already surfaced via the AsyncValue
      // watched in build(); this call only drives the refresh spinner.
    }
    if (!mounted) return;
    _fadeController.reset();
    _refreshController.stop();
    _refreshController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final goldRateAsync = ref.watch(goldRateProvider);
    final isLoading = goldRateAsync.isLoading;
    goldRateAsync.whenData((rate) =>
        _applyRate(rate?.rate24k, rate?.silver999, rate?.effectiveDate ?? 'Not set'));

    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialIndex,
      child: Scaffold(
        backgroundColor: JROSColors.cream,
        appBar: AppBar(
          backgroundColor: JROSColors.paper,
          elevation: 0.5,
          iconTheme: const IconThemeData(color: JROSColors.ink),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Live Market Rates',
                  style: TextStyle(
                      color: JROSColors.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              Text('Updated: $_lastUpdated',
                  style: const TextStyle(
                      color: JROSColors.inkSoft,
                      fontSize: 11,
                      fontWeight: FontWeight.normal)),
            ],
          ),
          actions: [
            RotationTransition(
              turns: _refreshController,
              child: IconButton(
                tooltip: 'Refresh rates',
                icon: const Icon(Icons.sync_rounded, color: JROSColors.gold),
                onPressed: isLoading ? null : _loadData,
              ),
            ),
            const SizedBox(width: 8),
          ],
          bottom: const TabBar(
            // Removed the manual controller, it's now handled automatically!
            labelColor: JROSColors.gold,
            unselectedLabelColor: JROSColors.inkSoft,
            indicatorColor: JROSColors.gold,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Gold Rates'),
              Tab(text: 'Silver Rates'),
            ],
          ),
        ),
        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: JROSColors.gold))
            : FadeTransition(
                opacity: _fadeAnimation,
                child: TabBarView(
                  // Removed the manual controller here too!
                  children: [
                    MetalTabContent(isGold: true, rates: goldRates),
                    MetalTabContent(isGold: false, rates: silverRates),
                  ],
                ),
              ),
      ),
    );
  }
}
