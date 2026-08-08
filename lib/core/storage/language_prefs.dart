import 'package:shared_preferences/shared_preferences.dart';

// ============================================================================
// LANGUAGE PREFERENCE — local-only persistence
// ============================================================================
// No backend field exists for preferred language (UserModel.preferredLanguage
// is a local-only field, per Module 1). Persisted via SharedPreferences so it
// survives app restarts instead of resetting every session, without needing
// a backend change.
class LanguagePrefs {
  static const _kLanguage = 'jros_preferred_language';

  Future<void> save(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguage, language);
  }

  Future<String?> read() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kLanguage);
  }
}
