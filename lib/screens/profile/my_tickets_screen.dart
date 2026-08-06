import 'package:flutter/material.dart';

import '../../data/support_store.dart';
import '../../theme/jros_colors.dart';
import 'raise_ticket_screen.dart';

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  @override
  Widget build(BuildContext context) {
    final tickets = SupportStore.tickets;

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('My Tickets',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: tickets.isEmpty
          ? Center(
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
                          color: JROSColors.ink,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'If you are facing any issues regarding payments or schemes, feel free to raise a new support ticket.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: JROSColors.inkSoft, fontSize: 13, height: 1.4),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: JROSColors.gold,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const RaiseTicketScreen()),
                        );
                      },
                      child: const Text('Raise a Ticket',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final t = tickets[index];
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
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: JROSColors.goldDim,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(t.category,
                                  style: const TextStyle(
                                      color: JROSColors.gold,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold)),
                            ),
                            Text(t.status,
                                style: const TextStyle(
                                    color: JROSColors.success,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(t.subject,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: JROSColors.ink)),
                        const SizedBox(height: 4),
                        Text(t.description,
                            style: const TextStyle(
                                color: JROSColors.inkSoft,
                                fontSize: 13,
                                height: 1.3)),
                        const SizedBox(height: 12),
                        const Divider(color: JROSColors.line, height: 1),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text('Raised on: ${t.date}',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 11)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
