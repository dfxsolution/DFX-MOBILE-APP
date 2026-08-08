import 'package:flutter/material.dart';

import '../../models/passbook_api_models.dart';
import '../../theme/jros_colors.dart';

// ============================================================================
// TRANSACTION HISTORY & DETAILS — backend-backed
// ============================================================================
// Renders the entry ledger from GET /customer/passbooks/{enrollment_id}
// (passed in already-fetched, see DigitalPassbookScreen). The old mock
// version had a "type" filter (Payments/Gold Credits/Bonus/Redemption) and a
// per-transaction "status" (Successful/Pending/Failed/Refunded) — neither
// field exists on a real PassbookEntry, which is itself already a settled
// ledger record, not a pending/failable transaction. Both are dropped rather
// than filled with fabricated values; the search box now filters on the
// entry's real description/date instead.
class TransactionHistoryScreen extends StatefulWidget {
  final PassbookModel passbook;

  const TransactionHistoryScreen({super.key, required this.passbook});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final q = searchQuery.toLowerCase();
    final entries = widget.passbook.entries.where((e) {
      if (q.isEmpty) return true;
      return e.description.toLowerCase().contains(q) ||
          _formatDate(e.entryDate).toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) => b.entryDate.compareTo(a.entryDate));

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Transaction History',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              widget.passbook.schemeName,
              style: const TextStyle(
                  color: JROSColors.ink,
                  fontWeight: FontWeight.bold,
                  fontSize: 16),
            ),
          ),
          const Divider(height: 1, color: JROSColors.line),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: JROSColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: JROSColors.line, width: 1.5),
              ),
              child: TextField(
                onChanged: (val) => setState(() => searchQuery = val),
                decoration: const InputDecoration(
                  hintText: 'Search by description or date...',
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: JROSColors.inkSoft, size: 20),
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: JROSColors.line),
          Expanded(
            child: entries.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history,
                              size: 48, color: JROSColors.inkSoft),
                          SizedBox(height: 16),
                          Text(
                            'No transactions found.',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: JROSColors.ink),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Your payment history will appear here once you make your first payment.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 14, color: JROSColors.inkSoft),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return Card(
                        color: JROSColors.paper,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: JROSColors.line)),
                        margin: const EdgeInsets.only(bottom: 16.0),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_formatDate(entry.entryDate),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: JROSColors.ink)),
                                  Text('Installment #${entry.runningInstallmentCount}',
                                      style: const TextStyle(
                                          color: JROSColors.inkSoft,
                                          fontSize: 12)),
                                ],
                              ),
                              const Divider(height: 24, color: JROSColors.line),
                              _buildRow('Description', entry.description),
                              const SizedBox(height: 8),
                              _buildRow(
                                  'Amount', '₹${entry.amount.toStringAsFixed(0)}'),
                              const SizedBox(height: 8),
                              _buildRow('Gold Credited',
                                  '${entry.goldWeight.toStringAsFixed(3)} g',
                                  valueColor: JROSColors.success),
                              const SizedBox(height: 8),
                              _buildRow('Gold Rate',
                                  '₹${entry.goldRate.toStringAsFixed(0)} /g'),
                              if ((entry.remarks ?? '').isNotEmpty) ...[
                                const SizedBox(height: 8),
                                _buildRow('Remarks', entry.remarks!),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value,
      {Color valueColor = JROSColors.ink}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: JROSColors.inkSoft, fontSize: 12)),
        Flexible(
          child: Text(value,
              textAlign: TextAlign.right,
              style: TextStyle(
                  fontWeight: FontWeight.w600, color: valueColor, fontSize: 13)),
        ),
      ],
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
}
