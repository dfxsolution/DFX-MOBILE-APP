import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../models/support_api_models.dart';
import '../../providers/support_provider.dart';
import '../../theme/jros_colors.dart';
import 'raise_ticket_screen.dart';

// ============================================================================
// MY TICKETS SCREEN — backend-backed
// ============================================================================
// GET /customer/support/tickets. Status color now derived from the real
// ticket status (OPEN/IN_PROGRESS/RESOLVED/CLOSED) instead of a hardcoded
// success-green for every ticket.
class MyTicketsScreen extends ConsumerWidget {
  const MyTicketsScreen({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'RESOLVED':
      case 'CLOSED':
        return JROSColors.success;
      case 'IN_PROGRESS':
        return JROSColors.gold;
      default:
        return JROSColors.danger;
    }
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_month(d.month)} ${d.year}';

  String _month(int m) => const [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ][m - 1];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(myTicketsProvider);

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('My Tickets',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: ticketsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: JROSColors.danger, size: 36),
                const SizedBox(height: 12),
                Text(
                  err is ApiException ? err.message : 'Could not load your tickets.',
                  style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(myTicketsProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (tickets) => tickets.isEmpty
            ? _buildEmpty(context)
            : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: tickets.length,
                itemBuilder: (context, index) =>
                    _buildCard(tickets[index]),
              ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎫', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            const Text(
              'You have no active support tickets.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: JROSColors.ink, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'If you are facing any issues regarding payments or schemes, feel free to raise a new support ticket.',
              textAlign: TextAlign.center,
              style: TextStyle(color: JROSColors.inkSoft, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: JROSColors.gold,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const RaiseTicketScreen()),
                );
              },
              child: const Text('Raise a Ticket',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(SupportTicketModel t) {
    return Card(
      color: JROSColors.paper,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: JROSColors.line)),
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: JROSColors.goldDim,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(t.category,
                      style: const TextStyle(
                          color: JROSColors.gold, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
                Text(t.status,
                    style: TextStyle(
                        color: _statusColor(t.status), fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            Text(t.subject,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15, color: JROSColors.ink)),
            const SizedBox(height: 4),
            Text(t.description,
                style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13, height: 1.3)),
            const SizedBox(height: 12),
            const Divider(color: JROSColors.line, height: 1),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text('Raised on: ${_formatDate(t.createdAt)}',
                  style: const TextStyle(color: Colors.grey, fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }
}
