import 'package:flutter/material.dart';

import '../../models/payment_models.dart';
import '../../data/support_store.dart';
import '../../theme/jros_colors.dart';

class RaiseTicketScreen extends StatefulWidget {
  const RaiseTicketScreen({super.key});

  @override
  State<RaiseTicketScreen> createState() => _RaiseTicketScreenState();
}

class _RaiseTicketScreenState extends State<RaiseTicketScreen> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String selectedCategory = 'Payment Issue';

  final List<String> categories = [
    'Payment Issue',
    'Scheme Enrollment',
    'Passbook Discrepancy',
    'Gold Rate Inquiry',
    'Account & Login',
    'Other'
  ];

  @override
  void dispose() {
    _subjectController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submitTicket() {
    if (_subjectController.text.trim().isEmpty ||
        _descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please fill in all fields to submit your problem.'),
            backgroundColor: JROSColors.danger),
      );
      return;
    }

    SupportStore.tickets.add(
      SupportTicket(
        category: selectedCategory,
        subject: _subjectController.text.trim(),
        description: _descController.text.trim(),
        date: '25 Jul 2026',
        status: 'Open',
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Support ticket raised successfully!'),
          backgroundColor: JROSColors.success),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Raise Support Ticket',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Describe Your Problem or Inquiry',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: JROSColors.ink)),
            const SizedBox(height: 6),
            const Text(
                'Our support team at Gold Palace Jewellers will review your issue and get back to you promptly.',
                style: TextStyle(fontSize: 12, color: JROSColors.inkSoft)),
            const SizedBox(height: 20),
            _buildLabel('Select Category'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: JROSColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: JROSColors.line, width: 1.5),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCategory,
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down,
                      color: JROSColors.inkSoft),
                  style: const TextStyle(color: JROSColors.ink, fontSize: 14),
                  onChanged: (String? val) {
                    if (val != null) setState(() => selectedCategory = val);
                  },
                  items: categories
                      .map((cat) =>
                          DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildLabel('Subject'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              decoration: BoxDecoration(
                color: JROSColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: JROSColors.line, width: 1.5),
              ),
              child: TextField(
                controller: _subjectController,
                style: const TextStyle(color: JROSColors.ink, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'e.g. Payment deducted but not updated',
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildLabel('Problem Description'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              decoration: BoxDecoration(
                color: JROSColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: JROSColors.line, width: 1.5),
              ),
              child: TextField(
                controller: _descController,
                maxLines: 5,
                style: const TextStyle(color: JROSColors.ink, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Provide details about your issue...',
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: JROSColors.gold,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _submitTicket,
                child: const Text('Submit Ticket',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0, left: 2.0),
      child: Text(text,
          style: const TextStyle(
              color: JROSColors.ink,
              fontSize: 12,
              fontWeight: FontWeight.bold)),
    );
  }
}
