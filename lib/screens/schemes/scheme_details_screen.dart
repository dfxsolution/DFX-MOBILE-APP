import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../models/scheme_api_models.dart';
import '../../providers/scheme_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';
import 'digital_passbook_screen.dart';

// ============================================================================
// SCHEME DETAILS PAGE — backend-backed
// ============================================================================
// There is no single-scheme customer endpoint (GET /schemes/{id} is
// admin-only), so this screen matches [schemeId] against the already-fetched
// GET /customer/schemes list. Per-enrollment progress (gold saved,
// installments completed, next-due date) and payment history have no backend
// source at the Schemes layer — that data lives in Passbook, integrated
// separately — so those sections are not shown here rather than filled with
// mock numbers. AutoPay/reminder toggles and Download/Share actions remain
// local-only UI preferences; there is no backend field for them.
class SchemeDetailsScreen extends ConsumerStatefulWidget {
  final String schemeId;
  final String schemeName;
  const SchemeDetailsScreen({
    super.key,
    required this.schemeId,
    required this.schemeName,
  });

  @override
  ConsumerState<SchemeDetailsScreen> createState() =>
      _SchemeDetailsScreenState();
}

class _SchemeDetailsScreenState extends ConsumerState<SchemeDetailsScreen> {
  bool autoPayEnabled = true;
  bool reminderEnabled = true;

  @override
  Widget build(BuildContext context) {
    final schemesAsync = ref.watch(schemesProvider);

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        title: Text(widget.schemeName,
            style: const TextStyle(color: JROSColors.ink, fontSize: 16)),
        iconTheme: const IconThemeData(color: JROSColors.ink),
      ),
      body: schemesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    color: JROSColors.danger, size: 36),
                const SizedBox(height: 12),
                Text(
                  err is ApiException
                      ? err.message
                      : 'Could not load scheme details.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: JROSColors.inkSoft, fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(schemesProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (schemes) {
          final SchemeModel? scheme = schemes
              .cast<SchemeModel?>()
              .firstWhere((s) => s?.id == widget.schemeId, orElse: () => null);
          return _buildBody(context, scheme);
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, SchemeModel? scheme) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: DFXResponsive.horizontalPadding(context),
          vertical: DFXSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: JROSColors.paper,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: JROSColors.line),
            ),
            child: scheme == null
                ? const Text(
                    'Full scheme details are no longer available (it may have been deactivated).',
                    style: TextStyle(color: JROSColors.inkSoft, fontSize: 13),
                  )
                : Column(
                    children: [
                      _buildInfoRow('Monthly Amount',
                          '₹${_formatAmount(scheme.monthlyAmount)}'),
                      const Divider(color: JROSColors.line, height: 16),
                      _buildInfoRow(
                          'Duration', '${scheme.durationMonths} months'),
                      if ((scheme.bonusDescription ?? '').isNotEmpty) ...[
                        const Divider(color: JROSColors.line, height: 16),
                        _buildInfoRow(
                            'Bonus / Benefit', scheme.bonusDescription!),
                      ],
                      if ((scheme.description ?? '').isNotEmpty) ...[
                        const Divider(color: JROSColors.line, height: 16),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(scheme.description!,
                              style: const TextStyle(
                                  color: JROSColors.inkSoft, fontSize: 12)),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          Card(
            color: JROSColors.paper,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: JROSColors.line)),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('AutoPay Installment',
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: const Text(
                      'Automatically deduct monthly on due date',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                  value: autoPayEnabled,
                  activeThumbColor: JROSColors.gold,
                  onChanged: (val) => setState(() => autoPayEnabled = val),
                ),
                const Divider(height: 1, color: JROSColors.line),
                SwitchListTile(
                  title: const Text('Installment Reminders',
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: const Text(
                      'Receive SMS and push notification alerts',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                  value: reminderEnabled,
                  activeThumbColor: JROSColors.gold,
                  onChanged: (val) => setState(() => reminderEnabled = val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: JROSColors.ink,
                side: const BorderSide(color: JROSColors.line),
                shape:
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const DigitalPassbookScreen()));
              },
              child: const Text('View Passbook',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: JROSColors.ink,
                    side: const BorderSide(color: JROSColors.line),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Downloading official receipt PDF...')));
                  },
                  child: const Text('Download Receipt',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: JROSColors.ink,
                    side: const BorderSide(color: JROSColors.line),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            'Scheme link copied to clipboard for sharing!')));
                  },
                  child: const Text('Share',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
        Flexible(
          child: Text(value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: JROSColors.ink,
                  fontSize: 13)),
        ),
      ],
    );
  }
}

String _formatAmount(double amount) {
  final rounded = amount.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final posFromEnd = digits.length - i;
    if (i > 0 && posFromEnd == 3) {
      buffer.write(',');
    } else if (i > 0 && posFromEnd > 3 && (posFromEnd - 3) % 2 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return (rounded < 0 ? '-' : '') + buffer.toString();
}
