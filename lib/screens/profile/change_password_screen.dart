import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../providers/auth_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';

// ============================================================================
// CHANGE PASSWORD SCREEN — backend-backed
// ============================================================================
// POST /customer/change-password. The backend revokes refresh tokens on
// other devices but not this session's, so no forced logout here — matches
// the response message ("please log in again on OTHER devices").
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  bool _isSubmitting = false;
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

  Future<void> _handleChangePassword() async {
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

    setState(() => _isSubmitting = true);
    try {
      await ref.read(customerRepositoryProvider).changePassword(
            oldPassword: _currentController.text,
            newPassword: _newController.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Password updated successfully!'),
            backgroundColor: JROSColors.success),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: JROSColors.danger),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
        padding: EdgeInsets.symmetric(
            horizontal: DFXResponsive.horizontalPadding(context),
            vertical: DFXSpacing.md),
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
                    tooltip: 'Toggle password visibility',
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
                    tooltip: 'Toggle password visibility',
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
                    tooltip: 'Toggle password visibility',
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
                onPressed: _isSubmitting ? null : _handleChangePassword,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Update Password',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
