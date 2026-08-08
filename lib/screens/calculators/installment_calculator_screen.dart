import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/dfx_responsive.dart';
import '../../theme/jros_colors.dart';

// ==========================================================================
// InstallmentCalculatorScreen (NEW ADDITION)
// ==========================================================================
class InstallmentCalculatorScreen extends StatefulWidget {
  const InstallmentCalculatorScreen({super.key});

  @override
  State<InstallmentCalculatorScreen> createState() =>
      _InstallmentCalculatorScreenState();
}

class _InstallmentCalculatorScreenState
    extends State<InstallmentCalculatorScreen>
    with SingleTickerProviderStateMixin {
  // Config States
  // Mode: false = Calculate Target Amount, true = Calculate Monthly Amount
  bool _isTargetMode = false;
  int _selectedDuration = 11;
  final List<int> _durations = [6, 11, 12, 18, 24, 36];

  // Input Controllers
  final TextEditingController _inputController = TextEditingController();

  // Results States
  bool _showResults = false;
  double _monthlyAmountResult = 0.0;
  double _totalAmountResult = 0.0;
  double _bonusAmountResult = 0.0;
  double _targetAmountResult = 0.0;
  int _bonusMonths = 0;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isTargetMode = !_isTargetMode;
      _inputController.clear();
      _showResults = false;
    });
  }

  void _reset() {
    setState(() {
      _inputController.clear();
      _selectedDuration = 11;
      _showResults = false;
      FocusScope.of(context).unfocus();
    });
  }

  void _performCalculation() {
    final inputText = _inputController.text.trim();
    if (inputText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              _isTargetMode
                  ? 'Please enter your desired target amount.'
                  : 'Please enter a monthly installment amount.',
              style: const TextStyle(color: Colors.white)),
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

    FocusScope.of(context).unfocus();

    // Standard JROS Logic: 1 Month Free for every 11 months paid
    int durationMonths = _selectedDuration;
    int bonusCount = durationMonths >= 11 ? (durationMonths ~/ 11) : 0;

    setState(() {
      _bonusMonths = bonusCount;

      if (_isTargetMode) {
        // Calculate Monthly Installment based on Target
        double target = inputValue;
        _monthlyAmountResult = target / (durationMonths + bonusCount);
        _totalAmountResult = _monthlyAmountResult * durationMonths;
        _bonusAmountResult = _monthlyAmountResult * bonusCount;
        _targetAmountResult = target;
      } else {
        // Calculate Target Amount based on Monthly Installment
        double monthly = inputValue;
        _monthlyAmountResult = monthly;
        _totalAmountResult = monthly * durationMonths;
        _bonusAmountResult = monthly * bonusCount;
        _targetAmountResult = _totalAmountResult + _bonusAmountResult;
      }
      _showResults = true;
    });
  }

  String _formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Installment Calculator',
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
            // Mode Switcher Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Calculation Mode',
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
                          _isTargetMode
                              ? 'Calculate Monthly'
                              : 'Calculate Target',
                          key: ValueKey<bool>(_isTargetMode),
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

            // Input Form Card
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
                    // Dynamic Amount Input
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Column(
                        key: ValueKey<bool>(_isTargetMode),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionLabel(
                            _isTargetMode
                                ? 'Target Value Amount'
                                : 'Monthly Installment Amount',
                          ),
                          _buildInputContainer(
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
                                    _isTargetMode ? 'e.g. 150000' : 'e.g. 5000',
                                hintStyle: const TextStyle(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.normal),
                                border: InputBorder.none,
                                prefixIcon: const Padding(
                                  padding: EdgeInsets.only(
                                      top: 13.0, left: 2.0, right: 8.0),
                                  child: Text('₹ ',
                                      style: TextStyle(
                                          color: JROSColors.inkSoft,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Duration Selection
                    _buildSectionLabel('Duration (Months)'),
                    _buildInputContainer(
                      child: DropdownButton<int>(
                        value: _selectedDuration,
                        isExpanded: true,
                        underline: const SizedBox(),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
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
            ),
            const SizedBox(height: 24),

            // Action Buttons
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
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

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

  Widget _buildInputContainer({required Widget child}) {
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
    double progressRatio = _targetAmountResult > 0
        ? _totalAmountResult / _targetAmountResult
        : 0.0;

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
                        _isTargetMode
                            ? 'Required Monthly Amount'
                            : 'Expected Target Amount',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      _isTargetMode
                          ? _formatCurrency(_monthlyAmountResult)
                          : _formatCurrency(_targetAmountResult),
                      style: const TextStyle(
                          color: JROSColors.goldLight,
                          fontSize: 28,
                          fontWeight: FontWeight.bold),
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
                  child: const Icon(Icons.check_circle_outline_rounded,
                      color: JROSColors.gold, size: 24),
                ),
              ],
            ),
          ),

          // Illustration & Breakdown
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Visual Progress Illustration
                const Text('Contribution Breakdown',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 12,
                    child: Row(
                      children: [
                        Expanded(
                          flex: (progressRatio * 100).toInt(),
                          child: Container(color: JROSColors.gold),
                        ),
                        Expanded(
                          flex: ((1 - progressRatio) * 100).toInt(),
                          child: Container(color: JROSColors.success),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: JROSColors.gold)),
                        const SizedBox(width: 6),
                        const Text('You Pay',
                            style:
                                TextStyle(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: JROSColors.success)),
                        const SizedBox(width: 6),
                        const Text('Bonus',
                            style:
                                TextStyle(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const Divider(color: JROSColors.inkSoft, height: 32),

                // Breakdown Rows
                _buildResultRow('Monthly Installment',
                    _formatCurrency(_monthlyAmountResult)),
                const Divider(color: JROSColors.inkSoft, height: 24),
                _buildResultRow('Duration', '$_selectedDuration Months'),
                const Divider(color: JROSColors.inkSoft, height: 24),
                _buildResultRow('Bonus Added', '$_bonusMonths Month(s)',
                    JROSColors.success),
                const Divider(color: JROSColors.inkSoft, height: 24),
                _buildResultRow(
                    'Total Paid by You', _formatCurrency(_totalAmountResult)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, String value,
      [Color valueColor = Colors.white]) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 13)),
        Text(value,
            style: TextStyle(
                color: valueColor, fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
