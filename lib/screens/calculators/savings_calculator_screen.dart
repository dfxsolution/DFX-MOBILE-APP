import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/gold_rate_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/jros_colors.dart';

// ============================================================================
// DEDICATED SAVINGS CALCULATOR SCREEN
// ============================================================================
// Gold rate is live via goldRateProvider. Silver has no backend rate field,
// so it stays a fixed, non-refreshable placeholder — out of scope.
class SavingsCalculatorScreen extends ConsumerStatefulWidget {
  const SavingsCalculatorScreen({super.key});

  @override
  ConsumerState<SavingsCalculatorScreen> createState() =>
      _SavingsCalculatorScreenState();
}

class _SavingsCalculatorScreenState extends ConsumerState<SavingsCalculatorScreen>
    with SingleTickerProviderStateMixin {
  // Config States
  String _selectedMetal = 'Gold';
  final List<String> _metals = ['Gold', 'Silver'];

  int _selectedDuration = 11;
  final List<int> _durations = [6, 11, 12, 18, 24, 36];

  int _bonusMonths = 1;
  final TextEditingController _amountController = TextEditingController();

  static const double _silverRate = 118.0;
  double _liveGoldRate = 0.0;

  // Results States
  bool _showResults = false;
  double _totalInvestment = 0;
  double _maturityAmount = 0;
  double _estimatedWeight = 0;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double get _currentRate => _selectedMetal == 'Gold' ? _liveGoldRate : _silverRate;

  void _refreshRate() {
    ref.invalidate(goldRateProvider);
    if (_showResults) _performCalculation();
  }

  void _incrementBonus() {
    if (_bonusMonths < 2) setState(() => _bonusMonths++);
  }

  void _decrementBonus() {
    if (_bonusMonths > 0) setState(() => _bonusMonths--);
  }

  void _reset() {
    setState(() {
      _amountController.clear();
      _selectedMetal = 'Gold';
      _selectedDuration = 11;
      _bonusMonths = 1;
      _showResults = false;
    });
  }

  void _performCalculation() {
    final amountText = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid monthly investment amount.',
              style: TextStyle(color: Colors.white)),
          backgroundColor: JROSColors.danger,
        ),
      );
      setState(() => _showResults = false);
      return;
    }

    final double monthlyAmount = double.parse(amountText);
    if (monthlyAmount < 500) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimum monthly investment is ₹500.',
              style: TextStyle(color: Colors.white)),
          backgroundColor: JROSColors.warning,
        ),
      );
      setState(() => _showResults = false);
      return;
    }

    if (_currentRate <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$_selectedMetal rate is currently unavailable.',
              style: const TextStyle(color: Colors.white)),
          backgroundColor: JROSColors.danger,
        ),
      );
      setState(() => _showResults = false);
      return;
    }

    // Hide keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _totalInvestment = monthlyAmount * _selectedDuration;
      // Maturity is the total invested cash + cash value of bonus months
      _maturityAmount = _totalInvestment + (monthlyAmount * _bonusMonths);
      _estimatedWeight = _maturityAmount / _currentRate;
      _showResults = true;
    });
  }

  String _formatCurrency(double amount) {
    // Basic Indian formatting (comma separation)
    return '₹${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  @override
  Widget build(BuildContext context) {
    final goldRateAsync = ref.watch(goldRateProvider);
    final isRefreshingRate = goldRateAsync.isLoading;
    _liveGoldRate = goldRateAsync.valueOrNull?.rate24k ?? 0.0;
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Savings Calculator',
            style: TextStyle(
                color: JROSColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: JROSColors.ink),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
            horizontal: DFXResponsive.horizontalPadding(context), vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Config Card
            Container(
              decoration: BoxDecoration(
                color: JROSColors.paper,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: JROSColors.line),
                boxShadow: [
                  BoxShadow(
                    color: JROSColors.ink.withValues(alpha: 0.03),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Metal Selection ---
                    _buildSectionLabel('Select Metal'),
                    _buildDropdownContainer(
                      child: DropdownButton<String>(
                        value: _selectedMetal,
                        isExpanded: true,
                        underline: const SizedBox(),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: JROSColors.inkSoft),
                        style: const TextStyle(
                            color: JROSColors.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w600),
                        items: _metals.map((String metal) {
                          return DropdownMenuItem<String>(
                            value: metal,
                            child: Text(metal),
                          );
                        }).toList(),
                        onChanged: (String? val) {
                          if (val != null) {
                            setState(() {
                              _selectedMetal = val;
                              if (_showResults) _performCalculation();
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // --- Live Rate ---
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: JROSColors.goldDim,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Live Market Rate',
                                  style: TextStyle(
                                      color: JROSColors.inkSoft, fontSize: 11)),
                              const SizedBox(height: 4),
                              Text(
                                '${_formatCurrency(_currentRate)} /g',
                                style: const TextStyle(
                                    color: JROSColors.gold,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18),
                              ),
                            ],
                          ),
                          Material(
                            color: JROSColors.paper,
                            shape: const CircleBorder(
                                side: BorderSide(color: JROSColors.line)),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: isRefreshingRate ? null : _refreshRate,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: isRefreshingRate
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: JROSColors.gold),
                                      )
                                    : const Icon(Icons.sync_rounded,
                                        size: 18, color: JROSColors.ink),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- Monthly Investment ---
                    _buildSectionLabel('Monthly Investment'),
                    _buildDropdownContainer(
                      child: TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        style: const TextStyle(
                            color: JROSColors.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          hintText: 'e.g. 5000',
                          hintStyle: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.normal),
                          border: InputBorder.none,
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(top: 13.0, left: 2.0),
                            child: Text('₹ ',
                                style: TextStyle(
                                    color: JROSColors.inkSoft,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // --- Duration & Bonus Row ---
                    Row(
                      children: [
                        // Duration
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionLabel('Duration'),
                              _buildDropdownContainer(
                                child: DropdownButton<int>(
                                  value: _selectedDuration,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: JROSColors.inkSoft),
                                  style: const TextStyle(
                                      color: JROSColors.ink,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600),
                                  items: _durations.map((int duration) {
                                    return DropdownMenuItem<int>(
                                      value: duration,
                                      child: Text('$duration Months'),
                                    );
                                  }).toList(),
                                  onChanged: (int? val) {
                                    if (val != null) {
                                      setState(() {
                                        _selectedDuration = val;
                                        if (_showResults) _performCalculation();
                                      });
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Bonus
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionLabel('Bonus'),
                              Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  color: JROSColors.cream,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: JROSColors.line),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildStepperButton(
                                        Icons.remove, _decrementBonus),
                                    Text(
                                      '$_bonusMonths',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: JROSColors.ink),
                                    ),
                                    _buildStepperButton(
                                        Icons.add, _incrementBonus),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: JROSColors.ink,
                      side: const BorderSide(color: JROSColors.line),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _reset,
                    child: const Text('Reset',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: JROSColors.gold,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _performCalculation,
                    child: const Text('Calculate',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Animated Results Card
            AnimatedSize(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child:
                  _showResults ? _buildResultsCard() : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // HELPER WIDGETS
  // ==========================================================================

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0, left: 4.0),
      child: Text(
        text,
        style: const TextStyle(
          color: JROSColors.inkSoft,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDropdownContainer({required Widget child}) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: JROSColors.cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: JROSColors.line),
      ),
      child: Align(alignment: Alignment.centerLeft, child: child),
    );
  }

  Widget _buildStepperButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        onTap();
        if (_showResults) _performCalculation();
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 36,
        height: double.infinity,
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: JROSColors.ink),
      ),
    );
  }

  Widget _buildResultsCard() {
    return Container(
      decoration: BoxDecoration(
        color: JROSColors.ink,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: JROSColors.gold.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Highlight
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: JROSColors.ink2,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(22), topRight: Radius.circular(22)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Estimated Weight',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _estimatedWeight.toStringAsFixed(3),
                          style: const TextStyle(
                              color: JROSColors.goldLight,
                              fontSize: 28,
                              fontWeight: FontWeight.bold),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 4.0, left: 4.0),
                          child: Text('Grams',
                              style: TextStyle(
                                  color: JROSColors.goldLight, fontSize: 14)),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: JROSColors.ink,
                    shape: BoxShape.circle,
                    border: Border.all(color: JROSColors.inkSoft),
                  ),
                  child: const Icon(Icons.star_rounded,
                      color: JROSColors.gold, size: 24),
                ),
              ],
            ),
          ),

          // Breakdown Details
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                _buildResultRow('Monthly Investment',
                    _formatCurrency(double.parse(_amountController.text))),
                const Divider(color: JROSColors.inkSoft, height: 24),
                _buildResultRow('Duration', '$_selectedDuration Months'),
                const Divider(color: JROSColors.inkSoft, height: 24),
                _buildResultRow('Bonus Added', '$_bonusMonths Month(s)'),
                const Divider(color: JROSColors.inkSoft, height: 24),
                _buildResultRow(
                    'Total Paid by You', _formatCurrency(_totalInvestment)),
                const Divider(color: JROSColors.inkSoft, height: 24),

                // Final Highlight Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                        'Expected Maturity Amount\n(Total Value + Bonus)',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    Text(
                      _formatCurrency(_maturityAmount),
                      style: const TextStyle(
                          color: JROSColors.success,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 13)),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}
