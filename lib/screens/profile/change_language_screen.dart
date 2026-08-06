import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/jros_colors.dart';

class ChangeLanguageScreen extends StatefulWidget {
  final UserModel user;
  const ChangeLanguageScreen({super.key, required this.user});

  @override
  State<ChangeLanguageScreen> createState() => _ChangeLanguageScreenState();
}

class _ChangeLanguageScreenState extends State<ChangeLanguageScreen> {
  late String selectedLang;

  final List<Map<String, String>> languages = [
    {'name': 'English', 'native': 'English'},
    {'name': 'Tamil', 'native': 'தமிழ்'},
    {'name': 'Hindi', 'native': 'हिंदी'},
    {'name': 'Telugu', 'native': 'తెలుగు'},
    {'name': 'Kannada', 'native': 'ಕನ್ನಡ'},
    {'name': 'Malayalam', 'native': 'മലയാളം'},
  ];

  @override
  void initState() {
    super.initState();
    selectedLang = widget.user.preferredLanguage;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Change Language',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.2,
                ),
                itemCount: languages.length,
                itemBuilder: (context, index) {
                  final lang = languages[index];
                  final isSelected = selectedLang == lang['name'];

                  return InkWell(
                    onTap: () {
                      setState(() {
                        selectedLang = lang['name']!;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color:
                            isSelected ? JROSColors.goldDim : JROSColors.paper,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? JROSColors.gold : JROSColors.line,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            lang['native']!,
                            style: TextStyle(
                              color:
                                  isSelected ? JROSColors.gold : JROSColors.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            lang['name']!,
                            style: TextStyle(
                              color: isSelected
                                  ? JROSColors.gold
                                  : JROSColors.inkSoft,
                              fontSize: 11,
                            ),
                          ),
                        ],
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
                  widget.user.preferredLanguage = selectedLang;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Language updated to $selectedLang')),
                  );
                  Navigator.pop(context);
                },
                child: const Text('Save Language',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
