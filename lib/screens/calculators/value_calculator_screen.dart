import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/gold_rate_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/jros_colors.dart';

// ==========================================================================
// ValueCalculatorScreen
// ==========================================================================
// Gold rate is live via goldRateProvider. Silver has no backend rate field,
// so it stays a fixed, non-refreshable placeholder — out of scope.
class ValueCalculatorScreen extends ConsumerStatefulWidget {
  const ValueCalculatorScreen({super.key});

  @override
  ConsumerState<ValueCalculatorScreen> createState() => _ValueCalculatorScreenState();
}

class _ValueCalculatorScreenState extends ConsumerState<ValueCalculatorScreen>
    with SingleTickerProviderStateMixin {
  // Config States
  String _selectedMetal = 'Gold';
  final List<String> _metals = ['Gold', 'Silver'];

  String _selectedPurity = '24K';
  List<String> get _currentPurities =>
      _selectedMetal == 'Gold' ? ['24K', '22K', '18K'] : ['Silver 999'];

  // Input Controllers
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _mcController = TextEditingController();
  final TextEditingController _gstController = TextEditingController();

  static const double _silverRate = 118.0;
  double _liveGoldRate = 0.0;

  // Results States
  bool _showResults = false;
  double _metalValue = 0.0;
  double _makingChargeValue = 0.0;
  double _gstValue = 0.0;
  double _grandTotal = 0.0;

  @override
  void dispose() {
    _weightController.dispose();
    _mcController.dispose();
    _gstController.dispose();
    super.dispose();
  }

  double get _currentBaseRate =>
      _selectedMetal == 'Gold' ? _liveGoldRate : _silverRate;

  void _refreshRate() {
    ref.invalidate(goldRateProvider);
    if (_showResults) _performCalculation();
  }

  void _reset() {
    setState(() {
      _selectedMetal = 'Gold';
      _selectedPurity = '24K';
      _weightController.clear();
      _mcController.clear();
      _gstController.clear();
      _showResults = false;
      FocusScope.of(context).unfocus();
    });
  }

  void _performCalculation() {
    final weightText = _weightController.text.trim();
    if (weightText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter weight in grams.',
              style: TextStyle(color: Colors.white)),
          backgroundColor: JROSColors.danger,
        ),
      );
      setState(() => _showResults = false);
      return;
    }

    final double weight = double.tryParse(weightText) ?? 0;
    if (weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Weight must be greater than zero.',
              style: TextStyle(color: Colors.white)),
          backgroundColor: JROSColors.warning,
        ),
      );
      setState(() => _showResults = false);
      return;
    }

    FocusScope.of(context).unfocus();

    double ratePerGram = _currentBaseRate;
    if (_selectedMetal == 'Gold') {
      if (_selectedPurity == '22K') ratePerGram = _currentBaseRate * (22 / 24);
      if (_selectedPurity == '18K') ratePerGram = _currentBaseRate * (18 / 24);
    }

    final double metalValue = weight * ratePerGram;

    final mcText = _mcController.text.trim();
    final double mcPercent =
        mcText.isNotEmpty ? (double.tryParse(mcText) ?? 0) : 0;
    final double makingChargeValue = metalValue * (mcPercent / 100);

    final gstText = _gstController.text.trim();
    final double gstPercent =
        gstText.isNotEmpty ? (double.tryParse(gstText) ?? 0) : 0;
    final double gstValue =
        (metalValue + makingChargeValue) * (gstPercent / 100);

    setState(() {
      _metalValue = metalValue;
      _makingChargeValue = makingChargeValue;
      _gstValue = gstValue;
      _grandTotal = metalValue + makingChargeValue + gstValue;
      _showResults = true;
    });
  }

  String _formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  void _copyToClipboard() {
    final invoiceText = '''
INVOICE SUMMARY
Metal: $_selectedMetal ($_selectedPurity) - ${_weightController.text}g
Metal Value: ${_formatCurrency(_metalValue)}
Making Charges: ${_formatCurrency(_makingChargeValue)}
GST: ${_formatCurrency(_gstValue)}
-------------------
GRAND TOTAL: ${_formatCurrency(_grandTotal)}
''';
    Clipboard.setData(ClipboardData(text: invoiceText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Invoice copied to clipboard!'),
        backgroundColor: JROSColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goldRateAsync = ref.watch(goldRateProvider);
    final isRefreshingRate = goldRateAsync.isLoading;
    _liveGoldRate = goldRateAsync.valueOrNull?.rate24k ?? 0.0;
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Value Calculator',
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
            // Live Rate Header Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                      Text('Live Market Rate ($_selectedMetal)',
                          style: const TextStyle(
                              color: JROSColors.inkSoft, fontSize: 11)),
                      const SizedBox(height: 4),
                      Text(
                        '${_formatCurrency(_currentBaseRate)} /g',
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
                                    strokeWidth: 2, color: JROSColors.gold),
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
                    // Metal & Purity Row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionLabel('Metal'),
                              _buildDropdownContainer(
                                child: DropdownButton<String>(
                                  value: _selectedMetal,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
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
                                    if (val != null && val != _selectedMetal) {
                                      setState(() {
                                        _selectedMetal = val;
                                        _selectedPurity =
                                            _currentPurities.first;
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionLabel('Purity'),
                              _buildDropdownContainer(
                                child: DropdownButton<String>(
                                  value: _selectedPurity,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: JROSColors.inkSoft),
                                  style: const TextStyle(
                                      color: JROSColors.ink,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600),
                                  items: _currentPurities.map((String purity) {
                                    return DropdownMenuItem<String>(
                                      value: purity,
                                      child: Text(purity),
                                    );
                                  }).toList(),
                                  onChanged: (String? val) {
                                    if (val != null) {
                                      setState(() {
                                        _selectedPurity = val;
                                        if (_showResults) _performCalculation();
                                      });
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Weight Input
                    _buildSectionLabel('Weight (Grams)'),
                    _buildDropdownContainer(
                      child: TextField(
                        controller: _weightController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d*')),
                        ],
                        style: const TextStyle(
                            color: JROSColors.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          hintText: 'e.g. 10.5',
                          hintStyle: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.normal),
                          border: InputBorder.none,
                          suffixIcon: Padding(
                            padding: EdgeInsets.only(top: 13.0, right: 2.0),
                            child: Text('g',
                                style: TextStyle(
                                    color: JROSColors.inkSoft,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Making Charges & GST Row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionLabel('Making Charge (%)'),
                              _buildDropdownContainer(
                                child: TextField(
                                  controller: _mcController,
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
                                  decoration: const InputDecoration(
                                    hintText: 'Optional',
                                    hintStyle: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 13,
                                        fontWeight: FontWeight.normal),
                                    border: InputBorder.none,
                                    suffixIcon: Padding(
                                      padding: EdgeInsets.only(
                                          top: 13.0, right: 2.0),
                                      child: Text('%',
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionLabel('GST (%)'),
                              _buildDropdownContainer(
                                child: TextField(
                                  controller: _gstController,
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
                                  decoration: const InputDecoration(
                                    hintText: 'Optional',
                                    hintStyle: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 13,
                                        fontWeight: FontWeight.normal),
                                    border: InputBorder.none,
                                    suffixIcon: Padding(
                                      padding: EdgeInsets.only(
                                          top: 13.0, right: 2.0),
                                      child: Text('%',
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
                      ],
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
                    child: const Text('Calculate Value',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Animated Results Invoice Card
            AnimatedSize(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child:
                  _showResults ? _buildInvoiceCard() : const SizedBox.shrink(),
            ),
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

  Widget _buildInvoiceCard() {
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
                    const Text('Grand Total',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      _formatCurrency(_grandTotal),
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
                  child: const Icon(Icons.receipt_long_rounded,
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
                _buildResultRow('Metal Value (${_weightController.text}g)',
                    _formatCurrency(_metalValue)),
                const Divider(color: JROSColors.inkSoft, height: 24),
                _buildResultRow(
                    'Making Charges', _formatCurrency(_makingChargeValue)),
                const Divider(color: JROSColors.inkSoft, height: 24),
                _buildResultRow('GST Amount', _formatCurrency(_gstValue)),

                const SizedBox(height: 24),

                // Copy & Share Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: _copyToClipboard,
                      icon: const Icon(Icons.copy_rounded,
                          color: JROSColors.goldLight, size: 16),
                      label: const Text('Copy Details',
                          style: TextStyle(
                              color: JROSColors.goldLight, fontSize: 12)),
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
