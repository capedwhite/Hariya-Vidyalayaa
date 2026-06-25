import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kLangKey = 'app_language';

class LanguageNotifier extends StateNotifier<String> {
  LanguageNotifier() : super('en') {
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kLangKey) ?? 'en';
    if (saved != state) state = saved;
  }

  Future<void> setLanguage(String lang) async {
    state = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLangKey, lang);
  }

  void toggle() => setLanguage(state == 'en' ? 'ne' : 'en');
}

final languageProvider =
    StateNotifierProvider<LanguageNotifier, String>(
  (ref) => LanguageNotifier(),
);
