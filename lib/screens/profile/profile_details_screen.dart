import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/jros_colors.dart';
import 'edit_profile_screen.dart';

class ProfileDetailsSubScreen extends StatefulWidget {
  final UserModel user;
  const ProfileDetailsSubScreen({super.key, required this.user});

  @override
  State<ProfileDetailsSubScreen> createState() =>
      _ProfileDetailsSubScreenState();
}

class _ProfileDetailsSubScreenState extends State<ProfileDetailsSubScreen> {
  @override
  Widget build(BuildContext context) {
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
        padding: const EdgeInsets.all(16.0),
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
                      widget.user.name.isEmpty ? 'Customer' : widget.user.name),
                  _buildDetailRow(
                      'Mobile Number', '+91 ${widget.user.mobileNumber}'),
                  _buildDetailRow(
                      'Email Address',
                      widget.user.email.isEmpty
                          ? 'Not Provided'
                          : widget.user.email),
                  _buildDetailRow('Date of Birth', widget.user.dob),
                  _buildDetailRow('Gender', widget.user.gender),
                  _buildDetailRow('Address', widget.user.address),
                  _buildDetailRow(
                      'Jewellery Provider', widget.user.jewelleryProvider),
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
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                EditProfileScreen(user: widget.user),
                          ),
                        ).then((_) => setState(() {}));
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
