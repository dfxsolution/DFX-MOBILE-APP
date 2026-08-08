import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../providers/support_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';

// ============================================================================
// RAISE TICKET SCREEN — backend-backed
// ============================================================================
// POST /customer/support/tickets. Category list kept client-side (no
// categories endpoint exists) but no longer payment-flow-specific wording
// beyond what was already there — categories map onto the free-text
// `category` field the backend accepts, not an enum.
class RaiseTicketScreen extends ConsumerStatefulWidget {
  const RaiseTicketScreen({super.key});

  @override
  ConsumerState<RaiseTicketScreen> createState() => _RaiseTicketScreenState();
}

class _RaiseTicketScreenState extends ConsumerState<RaiseTicketScreen> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String selectedCategory = 'Payment Issue';
  String? _error;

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

  Future<void> _submitTicket() async {
    if (_subjectController.text.trim().isEmpty ||
        _descController.text.trim().isEmpty) {
      setState(() => _error = 'Please fill in all fields to submit your problem.');
      return;
    }
    setState(() => _error = null);
    try {
      await ref.read(createTicketProvider.notifier).submit(
            subject: _subjectController.text.trim(),
            description: _descController.text.trim(),
            category: selectedCategory,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Support ticket raised successfully!'),
            backgroundColor: JROSColors.success),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(createTicketProvider);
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
        padding: EdgeInsets.symmetric(
            horizontal: DFXResponsive.horizontalPadding(context),
            vertical: DFXSpacing.md),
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
                'Our support team will review your issue and get back to you promptly.',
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
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!,
                  style: const TextStyle(color: JROSColors.danger, fontSize: 12)),
            ],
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
                onPressed: isSubmitting ? null : _submitTicket,
                child: isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Submit Ticket',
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
