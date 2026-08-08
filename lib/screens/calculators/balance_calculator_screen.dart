import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/passbook_api_models.dart';
import '../../models/scheme_api_models.dart';
import '../../providers/passbook_provider.dart';
import '../../providers/scheme_provider.dart';
import '../../theme/jros_colors.dart';

// ==========================================================================
// RemainingBalanceCalculatorScreen — backend-backed
// ==========================================================================
// "Existing Scheme" mode now reads the customer's real ACTIVE enrollments
// (enrollmentsProvider) and that enrollment's real passbook
// (passbookProvider) for total/completed installments and monthly amount,
// instead of the mock SchemeStore.activeSchemes.
class RemainingBalanceCalculatorScreen extends ConsumerStatefulWidget {
  const RemainingBalanceCalculatorScreen({super.key});

  @override
  ConsumerState<RemainingBalanceCalculatorScreen> createState() =>
      _RemainingBalanceCalculatorScreenState();
}

class _RemainingBalanceCalculatorScreenState
    extends ConsumerState<RemainingBalanceCalculatorScreen>
    with SingleTickerProviderStateMixin {
  // Modes: false = Existing Scheme, true = Manual Mode
  bool _isManualMode = false;

  EnrollmentModel? _selectedEnrollment;

  final TextEditingController _totalController = TextEditingController();
  final TextEditingController _completedController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  // Results
  bool _showResults = false;
  double _paidAmount = 0.0;
  int _pendingInstallments = 0;
  double _remainingAmount = 0.0;
  double _completionPercentage = 0.0;
  String _expectedDate = '';

  @override
  void dispose() {
    _totalController.dispose();
    _completedController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _populateFromPassbook(PassbookModel passbook) {
    _totalController.text = passbook.durationMonths.toString();
    _completedController.text = passbook.entryCount.toString();
    _amountController.text = passbook.monthlyAmount.toStringAsFixed(0);
  }

  void _selectEnrollment(EnrollmentModel? enrollment) {
    setState(() {
      _selectedEnrollment = enrollment;
      _showResults = false;
    });
  }

  void _toggleMode(List<EnrollmentModel> activeEnrollments) {
    setState(() {
      _isManualMode = !_isManualMode;
      _showResults = false;
      if (!_isManualMode && activeEnrollments.isNotEmpty) {
        _selectedEnrollment = activeEnrollments.first;
      } else {
        _totalController.clear();
        _completedController.clear();
        _amountController.clear();
      }
    });
  }

  void _reset() {
    setState(() {
      _showResults = false;
      if (_isManualMode) {
        _totalController.clear();
        _completedController.clear();
        _amountController.clear();
      }
      // Non-manual mode: fields are re-populated reactively from the
      // passbook watcher in build(), nothing to do here.
      FocusScope.of(context).unfocus();
    });
  }

  void _performCalculation() {
    final totalText = _totalController.text.trim();
    final completedText = _completedController.text.trim();
    final amountText = _amountController.text.trim();

    if (totalText.isEmpty || completedText.isEmpty || amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields.',
              style: TextStyle(color: Colors.white)),
          backgroundColor: JROSColors.danger,
        ),
      );
      setState(() => _showResults = false);
      return;
    }

    final int total = int.tryParse(totalText) ?? 0;
    final int completed = int.tryParse(completedText) ?? 0;
    final double amount = double.tryParse(amountText) ?? 0.0;

    if (total <= 0 || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Total installments and amount must be greater than zero.',
              style: TextStyle(color: Colors.white)),
          backgroundColor: JROSColors.warning,
        ),
      );
      setState(() => _showResults = false);
      return;
    }

    if (completed > total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Completed installments cannot exceed total installments.',
              style: TextStyle(color: Colors.white)),
          backgroundColor: JROSColors.warning,
        ),
      );
      setState(() => _showResults = false);
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _pendingInstallments = total - completed;
      _paidAmount = completed * amount;
      _remainingAmount = _pendingInstallments * amount;
      _completionPercentage = completed / total;

      // Calculate expected date (adding pending months to today)
      DateTime now = DateTime.now();
      DateTime expected =
          DateTime(now.year, now.month + _pendingInstallments, now.day);
      _expectedDate = _formatDate(expected);

      _showResults = true;
    });
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  String _formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  @override
  Widget build(BuildContext context) {
    final enrollmentsAsync = ref.watch(enrollmentsProvider);
    final activeEnrollments = (enrollmentsAsync.valueOrNull ?? const [])
        .where((e) => e.status == kEnrollmentActive)
        .toList();

    if (!_isManualMode &&
        _selectedEnrollment == null &&
        activeEnrollments.isNotEmpty) {
      _selectedEnrollment = activeEnrollments.first;
    }
    if (!_isManualMode &&
        activeEnrollments.isEmpty &&
        enrollmentsAsync is! AsyncLoading) {
      _isManualMode = true; // No active schemes to source from.
    }

    if (!_isManualMode && _selectedEnrollment != null) {
      ref.watch(passbookProvider(_selectedEnrollment!.id)).whenData(_populateFromPassbook);
    }

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Remaining Balance',
            style: TextStyle(
                color: JROSColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: JROSColors.ink),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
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
                          _isManualMode ? 'Manual Entry' : 'Existing Scheme',
                          key: ValueKey<bool>(_isManualMode),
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
                if (activeEnrollments.isNotEmpty)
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
                    onPressed: () => _toggleMode(activeEnrollments),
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
                    // --- Existing Scheme Dropdown ---
                    if (!_isManualMode) ...[
                      _buildSectionLabel('Select Your Scheme'),
                      _buildDropdownContainer(
                        child: DropdownButton<EnrollmentModel>(
                          value: _selectedEnrollment,
                          isExpanded: true,
                          underline: const SizedBox(),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded,
                              color: JROSColors.inkSoft),
                          style: const TextStyle(
                              color: JROSColors.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w600),
                          items: activeEnrollments.map((enrollment) {
                            return DropdownMenuItem<EnrollmentModel>(
                              value: enrollment,
                              child: Text(enrollment.schemeName,
                                  overflow: TextOverflow.ellipsis),
                            );
                          }).toList(),
                          onChanged: _selectEnrollment,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // --- Input Fields ---
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionLabel('Total Installments'),
                              _buildDropdownContainer(
                                child: TextField(
                                  controller: _totalController,
                                  readOnly: !_isManualMode,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  style: TextStyle(
                                      color: !_isManualMode
                                          ? JROSColors.inkSoft
                                          : JROSColors.ink,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                  decoration: const InputDecoration(
                                    hintText: 'e.g. 12',
                                    hintStyle: TextStyle(
                                        color: Colors.grey,
                                        fontWeight: FontWeight.normal),
                                    border: InputBorder.none,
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
                              _buildSectionLabel('Completed'),
                              _buildDropdownContainer(
                                child: TextField(
                                  controller: _completedController,
                                  readOnly: !_isManualMode,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  style: TextStyle(
                                      color: !_isManualMode
                                          ? JROSColors.inkSoft
                                          : JROSColors.ink,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                  decoration: const InputDecoration(
                                    hintText: 'e.g. 5',
                                    hintStyle: TextStyle(
                                        color: Colors.grey,
                                        fontWeight: FontWeight.normal),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _buildSectionLabel('Monthly Installment Amount'),
                    _buildDropdownContainer(
                      child: TextField(
                        controller: _amountController,
                        readOnly: !_isManualMode,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d*')),
                        ],
                        style: TextStyle(
                            color: !_isManualMode
                                ? JROSColors.inkSoft
                                : JROSColors.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          hintText: 'e.g. 5000',
                          hintStyle: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.normal),
                          border: InputBorder.none,
                          prefixIcon: Padding(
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
                    child: const Text('Calculate Balance',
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
        color: _isManualMode
            ? JROSColors.cream
            : JROSColors.line.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: JROSColors.line),
      ),
      child: Align(alignment: Alignment.centerLeft, child: child),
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
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 70,
                      height: 70,
                      child: CircularProgressIndicator(
                        value: _completionPercentage,
                        backgroundColor: JROSColors.inkSoft,
                        color: JROSColors.gold,
                        strokeWidth: 8,
                      ),
                    ),
                    Text('${(_completionPercentage * 100).toInt()}%',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white)),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Remaining Balance',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(
                        _formatCurrency(_remainingAmount),
                        style: const TextStyle(
                            color: JROSColors.goldLight,
                            fontSize: 28,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Breakdown Details
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                _buildResultRow('Amount Paid', _formatCurrency(_paidAmount)),
                const Divider(color: JROSColors.inkSoft, height: 24),
                _buildResultRow(
                    'Pending Installments', '$_pendingInstallments Months'),
                const Divider(color: JROSColors.inkSoft, height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Expected Completion',
                        style: TextStyle(color: Colors.white70, fontSize: 13)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: JROSColors.success.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: JROSColors.success),
                      ),
                      child: Text(_expectedDate,
                          style: const TextStyle(
                              color: JROSColors.success,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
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
