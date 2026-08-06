import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/jros_colors.dart';
import '../dashboard/main_navigation.dart';

// ============================================================================
// 6. ROLE SELECTION SCREEN
// ============================================================================
class RoleSelectionScreen extends StatefulWidget {
  final UserModel user;
  const RoleSelectionScreen({super.key, required this.user});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String selectedRole = 'Customer';

  final List<Map<String, String>> roles = [
    {'title': 'Customer', 'desc': 'Manage savings & buy gold', 'icon': '👤'},
    {
      'title': 'Sales Executive',
      'desc': 'Enrolls & collects payments',
      'icon': '👔'
    },
    {'title': 'Cashier', 'desc': 'Processes in-store receipts', 'icon': '💳'},
    {'title': 'Manager', 'desc': 'Manages scheme operations', 'icon': '📈'},
    {
      'title': 'Branch Manager',
      'desc': 'Oversees branch performance',
      'icon': '🏛️'
    },
    {
      'title': 'Store Owner',
      'desc': 'Full revenue & business view',
      'icon': '👑'
    },
    {'title': 'Super Admin', 'desc': 'System tenant management', 'icon': '⚙️'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Select Portal Role',
                style: TextStyle(
                  color: JROSColors.ink,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Account created for ${widget.user.name}',
                style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: roles.length,
                  itemBuilder: (context, index) {
                    final role = roles[index];
                    final isSelected = selectedRole == role['title'];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedRole = role['title']!;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? JROSColors.goldDim
                                : JROSColors.cream,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? JROSColors.gold
                                  : JROSColors.line,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(role['icon']!,
                                  style: const TextStyle(fontSize: 24)),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      role['title']!,
                                      style: TextStyle(
                                        color: isSelected
                                            ? JROSColors.gold
                                            : JROSColors.ink,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      role['desc']!,
                                      style: const TextStyle(
                                          color: JROSColors.inkSoft,
                                          fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check_circle,
                                    color: JROSColors.gold, size: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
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
                  onPressed: () {
                    widget.user.selectedRole = selectedRole;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            MainCustomerNavigation(user: widget.user),
                      ),
                      (Route<dynamic> route) => false,
                    );
                  },
                  child: Text(
                    'Enter $selectedRole Portal',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'App developed by DFX solution',
                  style: TextStyle(
                    color: JROSColors.inkSoft,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
