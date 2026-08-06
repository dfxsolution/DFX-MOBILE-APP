import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/user_model.dart';
import '../../theme/jros_colors.dart';
import '../../utils/formatters.dart';

class KycScreen extends StatefulWidget {
  final UserModel user;
  const KycScreen({super.key, required this.user});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  String _selectedDocType = 'PAN';
  late TextEditingController _docController;

  @override
  void initState() {
    super.initState();
    // Pre-load data based on existing user information
    if (widget.user.panNumber.isNotEmpty) {
      _selectedDocType = 'PAN';
      _docController = TextEditingController(text: widget.user.panNumber);
    } else if (widget.user.aadharNumber.isNotEmpty) {
      _selectedDocType = 'Aadhaar';
      _docController =
          TextEditingController(text: _formatAadhaar(widget.user.aadharNumber));
    } else {
      _docController = TextEditingController();
    }
  }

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

  void _submitKyc() {
    String input = _docController.text.trim();

    if (_selectedDocType == 'PAN') {
      bool isPanValid = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(input);
      if (!isPanValid) {
        _showError('Please enter a valid 10-character PAN number.');
        return;
      }
      widget.user.panNumber = input;
    } else {
      String rawAadhaar = input.replaceAll(' ', '');
      bool isAadharValid =
          rawAadhaar.length == 12 && RegExp(r'^[0-9]+$').hasMatch(rawAadhaar);
      if (!isAadharValid) {
        _showError('Please enter a valid 12-digit Aadhaar number.');
        return;
      }
      widget.user.aadharNumber = rawAadhaar;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('KYC details saved successfully!',
            style: TextStyle(color: Colors.white)),
        backgroundColor: JROSColors.success,
      ),
    );
    Navigator.pop(context);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.white)),
        backgroundColor: JROSColors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('KYC Details',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Card(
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
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: JROSColors.ink)),
                  const SizedBox(height: 8),
                  const Text(
                      'Please provide one valid government-issued identity document.',
                      style:
                          TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
                  const SizedBox(height: 24),
                  const Divider(color: JROSColors.line),
                  const SizedBox(height: 16),

                  // 1. Document Type Dropdown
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
                        icon: const Icon(Icons.arrow_drop_down,
                            color: JROSColors.inkSoft),
                        style: const TextStyle(
                            color: JROSColors.ink, fontSize: 14),
                        onChanged: (String? newValue) {
                          if (newValue != null &&
                              newValue != _selectedDocType) {
                            setState(() {
                              _selectedDocType = newValue;
                              // Auto-fill existing saved details when switching tabs
                              if (newValue == 'PAN') {
                                _docController.text = widget.user.panNumber;
                              } else {
                                _docController.text =
                                    _formatAadhaar(widget.user.aadharNumber);
                              }
                            });
                          }
                        },
                        items: ['PAN', 'Aadhaar']
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. Dynamic Document Number Field
                  _buildLabel('Document Number'),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(
                      color: JROSColors.cream,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: JROSColors.line),
                    ),
                    child: TextField(
                        controller: _docController,
                        keyboardType: _selectedDocType == 'PAN'
                            ? TextInputType.text
                            : TextInputType.number,
                        inputFormatters: _selectedDocType == 'PAN'
                            ? [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z0-9]')),
                                LengthLimitingTextInputFormatter(10),
                                UpperCaseTextFormatter(),
                              ]
                            : [
                                FilteringTextInputFormatter.digitsOnly,
                                AadhaarNumberFormatter(),
                                LengthLimitingTextInputFormatter(
                                    14), // 12 digits + 2 spaces
                              ],
                        style:
                            const TextStyle(fontSize: 14, letterSpacing: 1.5),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: _selectedDocType == 'PAN'
                              ? 'ABCDE1234F'
                              : '[Aadhaar Redacted]',
                        )),
                  ),
                  const SizedBox(height: 24),
                  const Divider(color: JROSColors.line),
                  const SizedBox(height: 16),

                  // 3. Dynamic Validation Rules
                  const Text('Validation Rules',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: JROSColors.ink)),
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
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _submitKyc,
                      child: const Text('Save Details',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0, left: 2.0),
      child: Text(text,
          style: const TextStyle(
              color: JROSColors.inkSoft,
              fontSize: 12,
              fontWeight: FontWeight.bold)),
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
          _buildRuleItem('Auto-formats as [Aadhaar Redacted] while typing.'),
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
              style: TextStyle(
                  color: JROSColors.inkSoft,
                  fontSize: 13,
                  fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(text,
                style:
                    const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
