import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../models/user_model.dart';
import '../../providers/kyc_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';
import '../../utils/formatters.dart';

// ============================================================================
// KYC SCREEN — backend-backed
// ============================================================================
// GET/POST /customer/kyc. Was purely local (mutated widget.user.panNumber
// in-place, never persisted). Now fetches the real submission status and
// shows it (PENDING/VERIFIED/REJECTED, with rejection reason if any) instead
// of always presenting a blank editable form; submitting posts to the
// backend and reflects the resulting status rather than a static toast.
class KycScreen extends ConsumerStatefulWidget {
  final UserModel user;
  const KycScreen({super.key, required this.user});

  @override
  ConsumerState<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends ConsumerState<KycScreen> {
  String _selectedDocType = 'PAN';
  final TextEditingController _docController = TextEditingController();
  bool _prefilled = false;
  String? _error;

  @override
  void dispose() {
    _docController.dispose();
    super.dispose();
  }

  String _formatAadhaar(String rawAadhar) {
    if (rawAadhar.length == 12 && !rawAadhar.contains(' ')) {
      return '${rawAadhar.substring(0, 4)} ${rawAadhar.substring(4, 8)} ${rawAadhar.substring(8, 12)}';
    }
    return rawAadhar;
  }

  Future<void> _submitKyc() async {
    String input = _docController.text.trim();
    setState(() => _error = null);

    if (_selectedDocType == 'PAN') {
      bool isPanValid = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(input);
      if (!isPanValid) {
        setState(() => _error = 'Please enter a valid 10-character PAN number.');
        return;
      }
    } else {
      String rawAadhaar = input.replaceAll(' ', '');
      bool isAadharValid =
          rawAadhaar.length == 12 && RegExp(r'^[0-9]+$').hasMatch(rawAadhaar);
      if (!isAadharValid) {
        setState(() => _error = 'Please enter a valid 12-digit Aadhaar number.');
        return;
      }
      input = rawAadhaar;
    }

    try {
      await ref.read(submitKycProvider.notifier).submit(
            docType: _selectedDocType == 'PAN' ? 'PAN' : 'AADHAAR',
            docNumber: input,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('KYC details submitted for verification!',
              style: TextStyle(color: Colors.white)),
          backgroundColor: JROSColors.success,
        ),
      );
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kycAsync = ref.watch(kycStatusProvider);
    final isSubmitting = ref.watch(submitKycProvider);

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('KYC Details',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: kycAsync.when(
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
                  err is ApiException ? err.message : 'Could not load KYC status.',
                  style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(kycStatusProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (kyc) {
          if (!_prefilled) {
            _prefilled = true;
            if (kyc != null) {
              _selectedDocType = kyc.docType == 'AADHAAR' ? 'Aadhaar' : 'PAN';
              _docController.text = kyc.docType == 'AADHAAR'
                  ? _formatAadhaar(kyc.docNumber)
                  : kyc.docNumber;
            }
          }
          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                  horizontal: DFXResponsive.horizontalPadding(context),
                  vertical: DFXSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (kyc != null) _buildStatusBanner(kyc.status, kyc.rejectionReason),
                  if (kyc != null) const SizedBox(height: 16),
                  if (kyc?.status != 'Verified') _buildForm(isSubmitting),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusBanner(String status, String? rejectionReason) {
    final Color color;
    final IconData icon;
    switch (status) {
      case 'Verified':
        color = JROSColors.success;
        icon = Icons.verified_rounded;
        break;
      case 'Rejected':
        color = JROSColors.danger;
        icon = Icons.error_outline_rounded;
        break;
      default:
        color = JROSColors.gold;
        icon = Icons.hourglass_top_rounded;
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status: $status',
                    style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
                if (rejectionReason != null && rejectionReason.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(rejectionReason,
                      style: const TextStyle(color: JROSColors.inkSoft, fontSize: 12)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(bool isSubmitting) {
    return Card(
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
            const Text('Proof of Documentation',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold, color: JROSColors.ink)),
            const SizedBox(height: 8),
            const Text('Please provide one valid government-issued identity document.',
                style: TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
            const SizedBox(height: 24),
            const Divider(color: JROSColors.line),
            const SizedBox(height: 16),
            _buildLabel('Document Type'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: JROSColors.cream,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: JROSColors.line),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _selectedDocType,
                  icon: const Icon(Icons.arrow_drop_down, color: JROSColors.inkSoft),
                  style: const TextStyle(color: JROSColors.ink, fontSize: 14),
                  onChanged: (String? newValue) {
                    if (newValue != null && newValue != _selectedDocType) {
                      setState(() {
                        _selectedDocType = newValue;
                        _docController.clear();
                      });
                    }
                  },
                  items: ['PAN', 'Aadhaar']
                      .map<DropdownMenuItem<String>>(
                          (String value) => DropdownMenuItem(value: value, child: Text(value)))
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildLabel('Document Number'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              decoration: BoxDecoration(
                color: JROSColors.cream,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: JROSColors.line),
              ),
              child: TextField(
                  controller: _docController,
                  keyboardType:
                      _selectedDocType == 'PAN' ? TextInputType.text : TextInputType.number,
                  inputFormatters: _selectedDocType == 'PAN'
                      ? [
                          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                          LengthLimitingTextInputFormatter(10),
                          UpperCaseTextFormatter(),
                        ]
                      : [
                          FilteringTextInputFormatter.digitsOnly,
                          AadhaarNumberFormatter(),
                          LengthLimitingTextInputFormatter(14),
                        ],
                  style: const TextStyle(fontSize: 14, letterSpacing: 1.5),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: _selectedDocType == 'PAN' ? 'ABCDE1234F' : '1234 5678 9012',
                  )),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: JROSColors.danger, fontSize: 12)),
            ],
            const SizedBox(height: 24),
            const Divider(color: JROSColors.line),
            const SizedBox(height: 16),
            const Text('Validation Rules',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold, color: JROSColors.ink)),
            const SizedBox(height: 12),
            _buildValidationRules(),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: JROSColors.gold,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: isSubmitting ? null : _submitKyc,
                child: isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Save Details',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0, left: 2.0),
      child: Text(text,
          style: const TextStyle(color: JROSColors.inkSoft, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildValidationRules() {
    if (_selectedDocType == 'PAN') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRuleItem('10-character PAN number'),
          _buildRuleItem('Format: ABCDE1234F'),
          _buildRuleItem('Letters must be uppercase'),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRuleItem('12-digit Aadhaar number'),
          _buildRuleItem('Numbers only'),
        ],
      );
    }
  }

  Widget _buildRuleItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ',
              style: TextStyle(color: JROSColors.inkSoft, fontSize: 13, fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(text, style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
