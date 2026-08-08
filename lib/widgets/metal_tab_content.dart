import 'package:flutter/material.dart';

import '../models/product_models.dart';
import '../theme/jros_colors.dart';

// ============================================================================
// DEDICATED METAL TAB VIEW (ISOLATES GOLD & SILVER CONTENT)
// ============================================================================
class MetalTabContent extends StatefulWidget {
  final bool isGold;
  final List<MarketRateModel> rates;

  const MetalTabContent({super.key, required this.isGold, required this.rates});

  @override
  State<MetalTabContent> createState() => _MetalTabContentState();
}

class _MetalTabContentState extends State<MetalTabContent> {
  final TextEditingController _weightController =
      TextEditingController(text: '1');
  double _conversionWeight = 1.0;

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  String _formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMarketSummary(),
          const SizedBox(height: 24),
          _buildRatesList(),
          const SizedBox(height: 32),
          _buildSectionTitle('TOOLS & INSIGHTS'),
          const SizedBox(height: 16),
          _buildConversionTool(),
          const SizedBox(height: 16),
          _buildRateHistory(),
          const SizedBox(height: 16),
          _buildPurityInfoSection(),
          const SizedBox(height: 32),
          _buildDisclaimer(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: JROSColors.inkSoft,
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildMarketSummary() {
    final String avgRate =
        widget.isGold ? '24K Avg: ₹9,780' : '999 Avg: ₹92.50';
    final String highRate = widget.isGold ? '₹9,850' : '₹93.20';
    final String lowRate = widget.isGold ? '₹9,720' : '₹91.80';

    return Container(
      decoration: BoxDecoration(
        color: JROSColors.ink,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: JROSColors.ink.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Market Status',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                              color: JROSColors.success,
                              shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        const Text('OPEN',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5)),
                      ],
                    )
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: JROSColors.ink2,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: JROSColors.inkSoft)),
                  child: Text(avgRate,
                      style: const TextStyle(
                          color: JROSColors.goldLight,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                )
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: JROSColors.ink2,
              borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24)),
            ),
            child: Row(
              children: [
                Expanded(
                    child: _buildSummaryStat('Today\'s High', highRate, true)),
                Container(height: 30, width: 1, color: JROSColors.inkSoft),
                Expanded(
                    child: _buildSummaryStat('Today\'s Low', lowRate, false)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSummaryStat(String label, String value, bool isUp) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
                isUp
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                color: isUp ? JROSColors.success : JROSColors.danger,
                size: 14),
            const SizedBox(width: 4),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold)),
          ],
        )
      ],
    );
  }

  Widget _buildRatesList() {
    // BULLETPROOF FILTER: Forces list separation based on the active tab
    final List<MarketRateModel> filteredRates = widget.rates.where((r) {
      final purity = r.purityName.toUpperCase();
      if (widget.isGold) {
        return purity.contains('K') || purity.contains('GOLD');
      } else {
        return !purity.contains('K') && !purity.contains('GOLD');
      }
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: JROSColors.line),
        boxShadow: [
          BoxShadow(
              color: JROSColors.ink.withValues(alpha: 0.03),
              blurRadius: 15,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Text(widget.isGold ? '🟡' : '⚪',
                    style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 12),
                Text(widget.isGold ? 'Gold Rates' : 'Silver Rates',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: JROSColors.ink)),
              ],
            ),
          ),
          const Divider(color: JROSColors.line, height: 1),

          // NOTE: Now using filteredRates.length instead of widget.rates.length!
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredRates.length,
            separatorBuilder: (context, index) =>
                const Divider(color: JROSColors.line, height: 1),
            itemBuilder: (context, index) {
              // NOTE: Now grabbing from filteredRates instead of widget.rates!
              final rate = filteredRates[index];
              final double multiplier = widget.isGold ? 10.0 : 1000.0;
              final String unitLabel = widget.isGold ? '10g' : 'Kg';

              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    // Purity Badge
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(rate.purityName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: JROSColors.ink)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                                color: JROSColors.cream,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: JROSColors.line)),
                            child: Text(rate.description,
                                style: const TextStyle(
                                    fontSize: 9,
                                    color: JROSColors.inkSoft,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                    // Rate per Gram & Bulk
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          TweenAnimationBuilder<double>(
                            duration: const Duration(milliseconds: 800),
                            tween: Tween<double>(
                                begin: rate.ratePerGram * 0.8,
                                end: rate.ratePerGram),
                            builder: (context, value, child) {
                              return Text('${_formatCurrency(value)} / g',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: JROSColors.ink));
                            },
                          ),
                          const SizedBox(height: 2),
                          Text(
                              '${_formatCurrency(rate.ratePerGram * multiplier)} / $unitLabel',
                              style: const TextStyle(
                                  fontSize: 11, color: JROSColors.inkSoft)),
                        ],
                      ),
                    ),
                    // Change Percentage & Amount
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Icon(
                                  rate.isUp
                                      ? Icons.arrow_drop_up
                                      : Icons.arrow_drop_down,
                                  color: rate.isUp
                                      ? JROSColors.success
                                      : JROSColors.danger,
                                  size: 18),
                              Text(
                                  '${rate.changePercentage.toStringAsFixed(2)}%',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: rate.isUp
                                          ? JROSColors.success
                                          : JROSColors.danger)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                              '${rate.isUp ? '+' : '-'}${_formatCurrency(rate.changeAmount)}',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: rate.isUp
                                      ? JROSColors.success
                                      : JROSColors.danger)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildConversionTool() {
    return Container(
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: JROSColors.line),
        boxShadow: [
          BoxShadow(
              color: JROSColors.ink.withValues(alpha: 0.03),
              blurRadius: 15,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Weight Converter',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: JROSColors.ink)),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: JROSColors.goldDim,
                          borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.calculate_rounded,
                          color: JROSColors.gold, size: 18),
                    )
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                      color: JROSColors.cream,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: JROSColors.line)),
                  child: TextField(
                    controller: _weightController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                    onChanged: (val) {
                      setState(() {
                        _conversionWeight = double.tryParse(val) ?? 0.0;
                      });
                    },
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter weight',
                      suffixText: 'Grams',
                      suffixStyle: TextStyle(
                          color: JROSColors.inkSoft,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: JROSColors.line),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: JROSColors.ink2,
              borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24)),
            ),
            child: Column(
              children: widget.isGold
                  ? [
                      _buildSafeConversionRow('24K Gold', '24K'),
                      const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Divider(color: JROSColors.inkSoft, height: 1)),
                      _buildSafeConversionRow('22K Gold', '22K'),
                      const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Divider(color: JROSColors.inkSoft, height: 1)),
                      _buildSafeConversionRow('18K Gold', '18K'),
                    ]
                  : [
                      _buildSafeConversionRow('999 Silver', '999'),
                      const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Divider(color: JROSColors.inkSoft, height: 1)),
                      _buildSafeConversionRow('925 Sterling', '925'),
                    ],
            ),
          )
        ],
      ),
    );
  }

  // Safe fetcher to prevent crashes if a purity name is missing
  Widget _buildSafeConversionRow(String label, String searchKey) {
    double ratePerGram = 0.0;
    try {
      ratePerGram = widget.rates
          .firstWhere((r) =>
              r.purityName.toUpperCase().contains(searchKey.toUpperCase()))
          .ratePerGram;
    } catch (e) {
      ratePerGram = 0.0;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 13)),
        Text(_formatCurrency(ratePerGram * _conversionWeight),
            style: const TextStyle(
                color: JROSColors.goldLight,
                fontWeight: FontWeight.bold,
                fontSize: 15)),
      ],
    );
  }

  Widget _buildRateHistory() {
    final title =
        widget.isGold ? '24K Gold Rate History' : '999 Silver History';
    final todayRate = widget.isGold ? '₹9,820' : '₹92.50';
    final yestRate = widget.isGold ? '₹9,710' : '₹91.20';
    final weekRate = widget.isGold ? '₹9,650' : '₹90.50';
    final monthRate = widget.isGold ? '₹9,100' : '₹88.00';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: JROSColors.line),
        boxShadow: [
          BoxShadow(
              color: JROSColors.ink.withValues(alpha: 0.03),
              blurRadius: 15,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: JROSColors.ink)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildHistoryNode('Today', todayRate, true),
              _buildHistoryNode('Yesterday', yestRate, false),
              _buildHistoryNode('7 Days', weekRate, true),
              _buildHistoryNode('30 Days', monthRate, true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryNode(String label, String rate, bool upTrend) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(color: JROSColors.inkSoft, fontSize: 11)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: JROSColors.cream,
            shape: BoxShape.circle,
            border: Border.all(color: JROSColors.line),
          ),
          child: Icon(upTrend ? Icons.trending_up : Icons.trending_down,
              color: upTrend ? JROSColors.success : JROSColors.danger,
              size: 16),
        ),
        const SizedBox(height: 8),
        Text(rate,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: JROSColors.ink,
                fontSize: 12)),
      ],
    );
  }

  Widget _buildPurityInfoSection() {
    return Container(
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: JROSColors.line),
        boxShadow: [
          BoxShadow(
              color: JROSColors.ink.withValues(alpha: 0.03),
              blurRadius: 15,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          title: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: JROSColors.gold),
              SizedBox(width: 12),
              Text('Purity Information',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: JROSColors.ink)),
            ],
          ),
          children: [
            const Divider(color: JROSColors.line, height: 1),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: widget.isGold
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('GOLD (Karat)',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: JROSColors.inkSoft)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildPurityChip('24K', '99.9%'),
                            _buildPurityChip('22K', '91.6%'),
                            _buildPurityChip('20K', '83.3%'),
                            _buildPurityChip('18K', '75.0%'),
                            _buildPurityChip('14K', '58.5%'),
                            _buildPurityChip('10K', '41.7%'),
                            _buildPurityChip('9K', '37.5%'),
                          ],
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('SILVER (Fineness)',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: JROSColors.inkSoft)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildPurityChip('999', 'Fine'),
                            _buildPurityChip('958', 'Britannia'),
                            _buildPurityChip('925', 'Sterling'),
                            _buildPurityChip('900', 'Coin'),
                            _buildPurityChip('835', 'European'),
                            _buildPurityChip('800', 'Standard'),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPurityChip(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: JROSColors.cream,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: JROSColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: JROSColors.ink,
                  fontSize: 12)),
          const SizedBox(width: 6),
          Text(subtitle,
              style: const TextStyle(color: JROSColors.inkSoft, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: JROSColors.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: JROSColors.goldDim),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: JROSColors.gold, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Rates are indicative and subject to live market volatility. Actual shop billing rates may differ slightly. Standard making charges and GST (3%) are excluded from the displayed rates.',
              style: TextStyle(
                  fontSize: 11, color: JROSColors.inkSoft, height: 1.4),
            ),
          )
        ],
      ),
    );
  }
}
