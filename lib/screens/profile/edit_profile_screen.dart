import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  final UserModel user;
  const EditProfileScreen({super.key, required this.user});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _dobController;
  late TextEditingController _addressController;
  String _selectedGender = 'Not Specified';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _dobController = TextEditingController(text: widget.user.dob);
    _addressController = TextEditingController(text: widget.user.address);
    _selectedGender = widget.user.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Full name must be at least 2 characters.'),
            backgroundColor: JROSColors.danger),
      );
      return;
    }

    setState(() => _isSaving = true);

    // name/email are backend-tracked (PUT /customer/profile); dob/gender/
    // address have no equivalent column yet (see UserModel's doc comment),
    // so they're kept local-only exactly as this screen already did.
    final ok = await ref.read(authProvider.notifier).updateProfile(
          name: name,
          email: _emailController.text.trim(),
        );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (!ok) {
      final message = ref.read(authProvider).errorMessage ??
          'Could not update profile. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: JROSColors.danger),
      );
      ref.read(authProvider.notifier).clearError();
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user != null) {
      user.dob = _dobController.text;
      user.address = _addressController.text;
      user.gender = _selectedGender;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: JROSColors.success),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Edit Profile',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
              horizontal: DFXResponsive.horizontalPadding(context),
              vertical: DFXSpacing.md),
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
                  _buildLabel('Full Name'),
                  _buildTextFieldContainer(
                    child: TextField(
                        controller: _nameController,
                        style: const TextStyle(fontSize: 14),
                        decoration:
                            const InputDecoration(border: InputBorder.none)),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Mobile Number (Read Only)'),
                  _buildTextFieldContainer(
                    child: TextField(
                        controller: TextEditingController(
                            text: '+91 ${widget.user.mobileNumber}'),
                        readOnly: true,
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 14),
                        decoration:
                            const InputDecoration(border: InputBorder.none)),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Email Address'),
                  _buildTextFieldContainer(
                    child: TextField(
                        controller: _emailController,
                        style: const TextStyle(fontSize: 14),
                        decoration:
                            const InputDecoration(border: InputBorder.none)),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Date of Birth'),
                  _buildTextFieldContainer(
                    child: TextField(
                        controller: _dobController,
                        style: const TextStyle(fontSize: 14),
                        decoration:
                            const InputDecoration(border: InputBorder.none)),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Gender'),
                  _buildTextFieldContainer(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: _selectedGender,
                        style: const TextStyle(
                            color: JROSColors.ink, fontSize: 14),
                        items: ['Male', 'Female', 'Other', 'Not Specified']
                            .map((String val) {
                          return DropdownMenuItem<String>(
                              value: val, child: Text(val));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedGender = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Address'),
                  _buildTextFieldContainer(
                    child: TextField(
                        controller: _addressController,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 14),
                        decoration:
                            const InputDecoration(border: InputBorder.none)),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: JROSColors.ink,
                            side: const BorderSide(color: JROSColors.line),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: JROSColors.gold,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: _isSaving ? null : _saveProfile,
                          child: _isSaving
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2),
                                )
                              : const Text('Save Changes',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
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

  Widget _buildTextFieldContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: JROSColors.cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: JROSColors.line),
      ),
      child: child,
    );
  }
}
