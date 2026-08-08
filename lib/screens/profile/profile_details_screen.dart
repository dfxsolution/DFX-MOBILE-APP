import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';
import 'edit_profile_screen.dart';

class ProfileDetailsSubScreen extends ConsumerWidget {
  final UserModel user;
  const ProfileDetailsSubScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watches the shared session user so a save in EditProfileScreen is
    // reflected here immediately on pop, without this screen managing its
    // own refetch.
    final user = ref.watch(currentUserProvider) ?? this.user;
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Profile Details',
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
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Personal Information',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: JROSColors.gold)),
                  const Divider(color: JROSColors.line),
                  _buildDetailRow('Full Name',
                      user.name.isEmpty ? 'Customer' : user.name),
                  _buildDetailRow(
                      'Mobile Number', '+91 ${user.mobileNumber}'),
                  _buildDetailRow(
                      'Email Address',
                      user.email.isEmpty
                          ? 'Not Provided'
                          : user.email),
                  _buildDetailRow('Date of Birth', user.dob),
                  _buildDetailRow('Gender', user.gender),
                  _buildDetailRow('Address', user.address),
                  _buildDetailRow(
                      'Jewellery Provider', user.jewelleryProvider),
                  const Divider(color: JROSColors.line, height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: JROSColors.gold,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        // No manual refresh needed on return: EditProfileScreen
                        // updates the shared session user via authProvider, and
                        // this screen watches currentUserProvider, so it
                        // rebuilds with the new values automatically.
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                EditProfileScreen(user: user),
                          ),
                        );
                      },
                      child: const Text('Edit Profile',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(label,
                style:
                    const TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
          ),
          Expanded(
            flex: 3,
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: JROSColors.ink,
                    fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
