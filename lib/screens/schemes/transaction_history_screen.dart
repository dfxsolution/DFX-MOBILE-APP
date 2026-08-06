import 'package:flutter/material.dart';

import '../../data/passbook_store.dart';
import '../../theme/jros_colors.dart';

// ============================================================================
// TRANSACTION HISTORY & DETAILS (NEW)
// ============================================================================

class TransactionHistoryScreen extends StatefulWidget {
  final String schemeName;

  const TransactionHistoryScreen({super.key, required this.schemeName});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String selectedFilter = 'All';
  String searchQuery = '';

  final List<String> filterChips = [
    'All',
    'Payments',
    'Gold Credits',
    'Bonus',
    'Redemption'
  ];

  @override
  Widget build(BuildContext context) {
    final filteredHistory = PassbookStore.fullHistory.where((txn) {
      final matchesFilter =
          selectedFilter == 'All' || txn['type'] == selectedFilter;
      final searchLower = searchQuery.toLowerCase();
      final matchesSearch = txn['txnId']!.toLowerCase().contains(searchLower) ||
          txn['installment']!.toLowerCase().contains(searchLower) ||
          txn['date']!.toLowerCase().contains(searchLower);
      return matchesFilter && matchesSearch;
    }).toList();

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
              widget.schemeName,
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
                  hintText: 'Search Transaction...',
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: JROSColors.inkSoft, size: 20),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 38,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              scrollDirection: Axis.horizontal,
              itemCount: filterChips.length,
              itemBuilder: (context, index) {
                final cat = filterChips[index];
                final isSelected = selectedFilter == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: JROSColors.goldDim,
                    backgroundColor: JROSColors.paper,
                    labelStyle: TextStyle(
                      color: isSelected ? JROSColors.gold : JROSColors.ink,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                          color:
                              isSelected ? JROSColors.gold : JROSColors.line),
                    ),
                    onSelected: (bool selected) {
                      setState(() => selectedFilter = cat);
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: JROSColors.line),
          Expanded(
            child: filteredHistory.isEmpty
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
                    itemCount: filteredHistory.length,
                    itemBuilder: (context, index) {
                      final txn = filteredHistory[index];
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
                                  Text(txn['date']!,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: JROSColors.ink)),
                                  Text(txn['installment']!,
                                      style: const TextStyle(
                                          color: JROSColors.inkSoft,
                                          fontSize: 12)),
                                ],
                              ),
                              const Divider(height: 24, color: JROSColors.line),
                              _buildTransactionRow(
                                  'Payment Received', txn['amount']!),
                              const SizedBox(height: 8),
                              _buildTransactionRow(
                                  'Gold Credited', txn['goldCredited']!,
                                  valueColor: JROSColors.success),
                              const SizedBox(height: 8),
                              _buildTransactionRow(
                                  'Payment Method', txn['paymentMethod']!),
                              const SizedBox(height: 8),
                              _buildTransactionRow(
                                  'Transaction ID', txn['txnId']!),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Status',
                                      style: TextStyle(
                                          color: JROSColors.inkSoft,
                                          fontSize: 12)),
                                  _buildStatusBadge(txn['status']!),
                                ],
                              ),
                              const Divider(height: 24, color: JROSColors.line),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  TextButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              TransactionDetailsScreen(
                                                  txn: txn,
                                                  schemeName:
                                                      widget.schemeName),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.visibility,
                                        size: 16, color: JROSColors.gold),
                                    label: const Text('View Details',
                                        style: TextStyle(
                                            color: JROSColors.gold,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                  TextButton.icon(
                                    onPressed: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content:
                                                Text('Downloading Receipt...')),
                                      );
                                    },
                                    icon: const Icon(Icons.download,
                                        size: 16, color: JROSColors.ink),
                                    label: const Text('Download Receipt',
                                        style: TextStyle(
                                            color: JROSColors.ink,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              )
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

  Widget _buildTransactionRow(String label, String value,
      {Color valueColor = JROSColors.ink}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: JROSColors.inkSoft, fontSize: 12)),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w600, color: valueColor, fontSize: 13)),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    IconData icon;

    switch (status) {
      case 'Successful':
        bgColor = JROSColors.successBg;
        textColor = JROSColors.success;
        icon = Icons.check_circle;
        break;
      case 'Pending':
        bgColor = const Color(0xFFFDF2E9);
        textColor = JROSColors.warning;
        icon = Icons.access_time_filled;
        break;
      case 'Failed':
        bgColor = const Color(0xFFFDECEE);
        textColor = JROSColors.danger;
        icon = Icons.error;
        break;
      case 'Refunded':
        bgColor = const Color(0xFFE3F2FD);
        textColor = Colors.blue;
        icon = Icons.replay_circle_filled;
        break;
      default:
        bgColor = JROSColors.cream;
        textColor = JROSColors.inkSoft;
        icon = Icons.info;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(icon, color: textColor, size: 12),
          const SizedBox(width: 4),
          Text(status,
              style: TextStyle(
                  color: textColor, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class TransactionDetailsScreen extends StatelessWidget {
  final Map<String, String> txn;
  final String schemeName;

  const TransactionDetailsScreen(
      {super.key, required this.txn, required this.schemeName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Transaction Details',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            color: JROSColors.paper,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: JROSColors.line)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow('Transaction ID', txn['txnId']!),
                  const Divider(color: JROSColors.line, height: 24),
                  _buildDetailRow('Scheme', schemeName),
                  const Divider(color: JROSColors.line, height: 24),
                  _buildDetailRow(
                      'Installment', txn['installment']!.split('#').last),
                  const Divider(color: JROSColors.line, height: 24),
                  _buildDetailRow('Payment Date', txn['date']!),
                  const Divider(color: JROSColors.line, height: 24),
                  _buildDetailRow('Amount Paid', txn['amount']!),
                  const Divider(color: JROSColors.line, height: 24),
                  _buildDetailRow('Gold Rate', txn['goldRate']!),
                  const Divider(color: JROSColors.line, height: 24),
                  _buildDetailRow('Gold Credited', txn['goldCredited']!,
                      highlight: true, valueColor: JROSColors.success),
                  const Divider(color: JROSColors.line, height: 24),
                  _buildDetailRow('Payment Method', txn['paymentMethod']!),
                  const Divider(color: JROSColors.line, height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Status',
                          style: TextStyle(
                              color: JROSColors.inkSoft, fontSize: 13)),
                      Text(txn['status']!,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: JROSColors.success,
                              fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: JROSColors.gold,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Downloading official receipt...')));
              },
              icon: const Icon(Icons.download, size: 18),
              label: const Text('Download Receipt',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value,
      {bool highlight = false, Color valueColor = JROSColors.ink}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: valueColor,
                fontSize: highlight ? 15 : 13)),
      ],
    );
  }
}
