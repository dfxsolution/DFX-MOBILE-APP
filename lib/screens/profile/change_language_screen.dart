import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';

// ============================================================================
// CHANGE LANGUAGE SCREEN — locally persisted
// ============================================================================
// The backend has no preferred-language field, so this stays a local
// preference — but it's now written to SharedPreferences via LanguagePrefs
// (see auth_provider.dart) so it survives app restarts instead of resetting
// to English every session, which was the old behavior (in-memory only).
class ChangeLanguageScreen extends ConsumerStatefulWidget {
  final UserModel user;
  const ChangeLanguageScreen({super.key, required this.user});

  @override
  ConsumerState<ChangeLanguageScreen> createState() => _ChangeLanguageScreenState();
}

class _ChangeLanguageScreenState extends ConsumerState<ChangeLanguageScreen> {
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
        padding: EdgeInsets.symmetric(
            horizontal: DFXResponsive.horizontalPadding(context),
            vertical: DFXSpacing.md),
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
                onPressed: () async {
                  widget.user.preferredLanguage = selectedLang;
                  await ref.read(languagePrefsProvider).save(selectedLang);
                  if (!context.mounted) return;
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
