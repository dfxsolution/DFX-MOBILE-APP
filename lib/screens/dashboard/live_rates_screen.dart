import 'package:flutter/material.dart';

import '../../models/product_models.dart';
import '../../theme/jros_colors.dart';
import '../../widgets/metal_tab_content.dart';

// ============================================================================
// PREMIUM LIVE RATES DASHBOARD (SEPARATED TABS)
// ============================================================================

// ============================================================================
// LIVE RATES SCREEN (WITH TAB NAVIGATION FIX)
// ============================================================================
// ============================================================================
// LIVE RATES SCREEN (BULLETPROOF DEFAULT TAB CONTROLLER)
// ============================================================================
class LiveRatesScreen extends StatefulWidget {
  final int initialIndex;

  const LiveRatesScreen({super.key, this.initialIndex = 0});

  @override
  State<LiveRatesScreen> createState() => _LiveRatesScreenState();
}

class _LiveRatesScreenState extends State<LiveRatesScreen>
    with TickerProviderStateMixin {
  bool _isLoading = false;
  String _lastUpdated = 'Just now';

  late AnimationController _refreshController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  List<MarketRateModel> goldRates = [];
  List<MarketRateModel> silverRates = [];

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

    _loadData();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _refreshController.repeat();
    _fadeController.reset();

    await Future.delayed(const Duration(milliseconds: 1500));

    setState(() {
      _lastUpdated = 'Today, 10:35 AM';

      // Gold Data
      goldRates = [
        MarketRateModel(
            purityName: '24K (999)',
            description: '99.9% Pure',
            ratePerGram: 9820,
            changeAmount: 110,
            changePercentage: 1.25,
            isUp: true),
        MarketRateModel(
            purityName: '22K (916)',
            description: '91.6% Pure',
            ratePerGram: 9010,
            changeAmount: 95,
            changePercentage: 1.18,
            isUp: true),
        MarketRateModel(
            purityName: '20K (833)',
            description: '83.3% Pure',
            ratePerGram: 8190,
            changeAmount: 70,
            changePercentage: 0.96,
            isUp: true),
        MarketRateModel(
            purityName: '18K (750)',
            description: '75.0% Pure',
            ratePerGram: 7370,
            changeAmount: 55,
            changePercentage: 0.81,
            isUp: true),
        MarketRateModel(
            purityName: '14K (585)',
            description: '58.5% Pure',
            ratePerGram: 5740,
            changeAmount: 12,
            changePercentage: 0.12,
            isUp: false),
        MarketRateModel(
            purityName: '10K (417)',
            description: '41.7% Pure',
            ratePerGram: 4100,
            changeAmount: 8,
            changePercentage: 0.20,
            isUp: true),
        MarketRateModel(
            purityName: '9K (375)',
            description: '37.5% Pure',
            ratePerGram: 3690,
            changeAmount: 5,
            changePercentage: 0.08,
            isUp: false),
      ];

      // Silver Data
      silverRates = [
        MarketRateModel(
            purityName: '999 Fine Silver',
            description: '99.9% Pure',
            ratePerGram: 118,
            changeAmount: 1.2,
            changePercentage: 0.80,
            isUp: true),
        MarketRateModel(
            purityName: '958 Britannia',
            description: '95.8% Pure',
            ratePerGram: 113,
            changeAmount: 0.9,
            changePercentage: 0.72,
            isUp: true),
        MarketRateModel(
            purityName: '925 Sterling',
            description: '92.5% Pure',
            ratePerGram: 109,
            changeAmount: 0.8,
            changePercentage: 0.65,
            isUp: true),
        MarketRateModel(
            purityName: '900 Silver',
            description: '90.0% Pure',
            ratePerGram: 106,
            changeAmount: 0.2,
            changePercentage: 0.14,
            isUp: false),
        MarketRateModel(
            purityName: '835 Silver',
            description: '83.5% Pure',
            ratePerGram: 98,
            changeAmount: 0.3,
            changePercentage: 0.22,
            isUp: true),
        MarketRateModel(
            purityName: '800 Silver',
            description: '80.0% Pure',
            ratePerGram: 94,
            changeAmount: 0.1,
            changePercentage: 0.10,
            isUp: false),
      ];

      _isLoading = false;
    });

    _refreshController.stop();
    _refreshController.reset();
    _fadeController.forward();
  }

  @override
  Widget build(BuildContext context) {
    // THIS FORCES THE TAB TO OPEN CORRECTLY NO MATTER WHAT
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
                icon: const Icon(Icons.sync_rounded, color: JROSColors.gold),
                onPressed: _isLoading ? null : _loadData,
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
        body: _isLoading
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
