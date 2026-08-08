import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/gold_rate_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/jros_colors.dart';

// ==========================================================================
// WeightCalculatorScreen
// ==========================================================================
// Gold rate is live via goldRateProvider. Silver has no backend rate field,
// so it stays a fixed, non-refreshable placeholder — out of scope for the
// gold-rate task.
class WeightCalculatorScreen extends ConsumerStatefulWidget {
  const WeightCalculatorScreen({super.key});

  @override
  ConsumerState<WeightCalculatorScreen> createState() => _WeightCalculatorScreenState();
}

class _WeightCalculatorScreenState extends ConsumerState<WeightCalculatorScreen>
    with SingleTickerProviderStateMixin {
  // Config States
  String _selectedMetal = 'Gold';
  final List<String> _metals = ['Gold', 'Silver'];

  // Input State
  final TextEditingController _inputController = TextEditingController();

  // Modes:
  // false = Money to Weight (Standard)
  // true  = Weight to Money (Reverse)
  bool _isReverseMode = false;

  static const double _silverRate = 118.0;
  double _liveGoldRate = 0.0;

  // Results States
  bool _showResults = false;
  double _resultGrams = 0.0;
  double _resultAmount = 0.0;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  double get _currentRate => _selectedMetal == 'Gold' ? _liveGoldRate : _silverRate;

  void _refreshRate() {
    ref.invalidate(goldRateProvider);
    if (_showResults) _performCalculation();
  }

  void _toggleMode() {
    setState(() {
      _isReverseMode = !_isReverseMode;
      _inputController.clear();
      _showResults = false;
    });
  }

  void _reset() {
    setState(() {
      _inputController.clear();
      _selectedMetal = 'Gold';
      _isReverseMode = false;
      _showResults = false;
    });
  }

  void _performCalculation() {
    final inputText = _inputController.text.trim();
    if (inputText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isReverseMode
                ? 'Please enter a valid weight in grams.'
                : 'Please enter a valid investment amount.',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: JROSColors.danger,
        ),
      );
      setState(() => _showResults = false);
      return;
    }

    final double inputValue = double.tryParse(inputText) ?? 0;
    if (inputValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Value must be greater than zero.',
              style: TextStyle(color: Colors.white)),
          backgroundColor: JROSColors.warning,
        ),
      );
      setState(() => _showResults = false);
      return;
    }

    if (!_isReverseMode && _currentRate <= 0) {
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
      if (_isReverseMode) {
        // Weight to Money
        _resultGrams = inputValue;
        _resultAmount = inputValue * _currentRate;
      } else {
        // Money to Weight
        _resultAmount = inputValue;
        _resultGrams = inputValue / _currentRate;
      }
      _showResults = true;
    });
  }

  String _formatCurrency(double amount) {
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
        title: const Text('Weight Calculator',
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
            // Header Row with Swap Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Conversion Mode',
                        style: TextStyle(
                          color: JROSColors.inkSoft,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.2),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: Text(
                          _isReverseMode
                              ? 'Weight to Money'
                              : 'Money to Weight',
                          key: ValueKey<bool>(_isReverseMode),
                          style: const TextStyle(
                            color: JROSColors.ink,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: JROSColors.goldDim,
                    foregroundColor: JROSColors.gold,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  onPressed: _toggleMode,
                  icon: const Icon(Icons.swap_vert_rounded, size: 20),
                  label: const Text('Swap',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 24),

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

                    // --- Dynamic Input Field ---
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      child: Column(
                        key: ValueKey<bool>(_isReverseMode),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionLabel(
                            _isReverseMode
                                ? 'Enter Weight (Grams)'
                                : 'Enter Amount',
                          ),
                          _buildDropdownContainer(
                            child: TextField(
                              controller: _inputController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d*')),
                              ],
                              style: const TextStyle(
                                  color: JROSColors.ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                hintText:
                                    _isReverseMode ? 'e.g. 10.5' : 'e.g. 50000',
                                hintStyle: const TextStyle(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.normal),
                                border: InputBorder.none,
                                prefixIcon: !_isReverseMode
                                    ? const Padding(
                                        padding: EdgeInsets.only(
                                            top: 13.0, left: 2.0, right: 8.0),
                                        child: Text('₹ ',
                                            style: TextStyle(
                                                color: JROSColors.inkSoft,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold)),
                                      )
                                    : null,
                                suffixIcon: _isReverseMode
                                    ? const Padding(
                                        padding: EdgeInsets.only(
                                            top: 13.0, right: 2.0),
                                        child: Text(' g',
                                            style: TextStyle(
                                                color: JROSColors.inkSoft,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold)),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildResultsCard() {
    final double kg = _resultGrams / 1000;
    final double mg = _resultGrams * 1000;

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
                    Text(
                        _isReverseMode ? 'Estimated Value' : 'Estimated Weight',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _isReverseMode
                              ? _formatCurrency(_resultAmount)
                              : _resultGrams.toStringAsFixed(3),
                          style: const TextStyle(
                              color: JROSColors.goldLight,
                              fontSize: 28,
                              fontWeight: FontWeight.bold),
                        ),
                        if (!_isReverseMode)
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
                  child: Icon(
                      _isReverseMode
                          ? Icons.account_balance_wallet_rounded
                          : Icons.scale_rounded,
                      color: JROSColors.gold,
                      size: 24),
                ),
              ],
            ),
          ),

          // Breakdown Details
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                if (!_isReverseMode) ...[
                  _buildResultRow(
                      'Kilograms (kg)', '${kg.toStringAsFixed(5)} kg'),
                  const Divider(color: JROSColors.inkSoft, height: 24),
                  _buildResultRow(
                      'Milligrams (mg)', '${mg.toStringAsFixed(0)} mg'),
                  const Divider(color: JROSColors.inkSoft, height: 24),
                  _buildResultRow(
                      'Input Amount', _formatCurrency(_resultAmount)),
                ] else ...[
                  _buildResultRow(
                      'Input Weight', '${_resultGrams.toStringAsFixed(3)} g'),
                  const Divider(color: JROSColors.inkSoft, height: 24),
                  _buildResultRow(
                      'Market Value', _formatCurrency(_resultAmount)),
                ],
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
