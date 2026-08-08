import 'package:flutter/material.dart';

import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';
import 'raise_ticket_screen.dart';
import 'my_tickets_screen.dart';
import 'faq_screen.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Support',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(
            horizontal: DFXResponsive.horizontalPadding(context),
            vertical: DFXSpacing.md),
        children: [
          Card(
            color: JROSColors.paper,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: JROSColors.line)),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Raise Ticket',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  leading: const Icon(Icons.confirmation_number_outlined,
                      color: JROSColors.gold, size: 22),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RaiseTicketScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('My Tickets',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  leading: const Icon(Icons.list_alt_outlined,
                      color: JROSColors.gold, size: 22),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyTicketsScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('FAQs',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  leading: const Icon(Icons.help_outline_rounded,
                      color: JROSColors.gold, size: 22),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FaqScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.only(left: 4.0, bottom: 12.0),
            child: Text(
              'Quick Contact',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: JROSColors.inkSoft),
            ),
          ),
          Card(
            color: JROSColors.paper,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: JROSColors.line)),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Call Us',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('+91 1800 123 4567',
                      style: TextStyle(fontSize: 12)),
                  leading: const Icon(Icons.call_outlined,
                      color: JROSColors.gold, size: 22),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening dialer...')));
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('WhatsApp',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('+91 98765 43210',
                      style: TextStyle(fontSize: 12)),
                  leading: const Icon(Icons.chat_bubble_outline_rounded,
                      color: JROSColors.gold, size: 22),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening WhatsApp...')));
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('Email',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('support@goldpalace.com',
                      style: TextStyle(fontSize: 12)),
                  leading: const Icon(Icons.email_outlined,
                      color: JROSColors.gold, size: 22),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Opening email client...')));
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                const ListTile(
                  title: Text('Working Hours',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: Text('Mon - Sat, 10:00 AM - 8:00 PM',
                      style: TextStyle(fontSize: 12)),
                  leading: Icon(Icons.schedule_rounded,
                      color: JROSColors.gold, size: 22),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
