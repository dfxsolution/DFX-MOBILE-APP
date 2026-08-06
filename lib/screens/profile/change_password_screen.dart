import 'package:flutter/material.dart';

import '../../theme/jros_colors.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  double _calculatePasswordStrength(String password) {
    if (password.isEmpty) return 0.0;
    double score = 0.0;
    if (password.length >= 8) score += 0.2;
    if (RegExp(r'[A-Z]').hasMatch(password)) score += 0.2;
    if (RegExp(r'[a-z]').hasMatch(password)) score += 0.2;
    if (RegExp(r'[0-9]').hasMatch(password)) score += 0.2;
    if (RegExp(r'[!@#\$&*~]').hasMatch(password)) score += 0.2;
    return score;
  }

  Color _getStrengthColor(double score) {
    if (score <= 0.4) return JROSColors.danger;
    if (score <= 0.8) return JROSColors.warning;
    return JROSColors.success;
  }

  void _handleChangePassword() {
    if (_currentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter your current password.',
                style: TextStyle(color: Colors.white)),
            backgroundColor: JROSColors.danger),
      );
      return;
    }
    if (_newController.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('New password must be at least 8 characters long.',
                style: TextStyle(color: Colors.white)),
            backgroundColor: JROSColors.danger),
      );
      return;
    }
    if (_newController.text != _confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('New passwords do not match.',
                style: TextStyle(color: Colors.white)),
            backgroundColor: JROSColors.danger),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Password updated successfully!'),
          backgroundColor: JROSColors.success),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final pwdStrength = _calculatePasswordStrength(_newController.text);

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Change Password',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Current Password'),
            _buildTextFieldContainer(
              child: TextField(
                controller: _currentController,
                obscureText: _obscureCurrent,
                style: const TextStyle(color: JROSColors.ink, fontSize: 15),
                decoration: InputDecoration(
                  hintText: '••••••••',
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: Icon(
                        _obscureCurrent
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: JROSColors.inkSoft,
                        size: 20),
                    onPressed: () =>
                        setState(() => _obscureCurrent = !_obscureCurrent),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildLabel('New Password'),
            _buildTextFieldContainer(
              child: TextField(
                controller: _newController,
                obscureText: _obscureNew,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: JROSColors.ink, fontSize: 15),
                decoration: InputDecoration(
                  hintText: '••••••••',
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: Icon(
                        _obscureNew ? Icons.visibility_off : Icons.visibility,
                        color: JROSColors.inkSoft,
                        size: 20),
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                ),
              ),
            ),
            if (_newController.text.isNotEmpty) ...[
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: pwdStrength,
                backgroundColor: JROSColors.line,
                color: _getStrengthColor(pwdStrength),
                minHeight: 4,
              ),
            ],
            const SizedBox(height: 16),
            _buildLabel('Confirm New Password'),
            _buildTextFieldContainer(
              child: TextField(
                controller: _confirmController,
                obscureText: _obscureConfirm,
                style: const TextStyle(color: JROSColors.ink, fontSize: 15),
                decoration: InputDecoration(
                  hintText: '••••••••',
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: JROSColors.inkSoft,
                        size: 20),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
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
                onPressed: _handleChangePassword,
                child: const Text('Update Password',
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
      child: Text(
        text,
        style: const TextStyle(
            color: JROSColors.ink, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildTextFieldContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: JROSColors.line, width: 1.5),
      ),
      child: child,
    );
  }
}
