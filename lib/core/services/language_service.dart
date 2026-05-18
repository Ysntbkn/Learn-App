import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  turkish('Türkçe', Locale('tr')),
  english('İngilizce', Locale('en'));

  const AppLanguage(this.label, this.locale);

  final String label;
  final Locale locale;
}

class LanguageService extends ChangeNotifier {
  static const _languageKey = 'selected_language';

  static const supportedLocales = [Locale('tr'), Locale('en')];

  AppLanguage _currentLanguage = AppLanguage.turkish;

  AppLanguage get currentLanguage => _currentLanguage;
  Locale get locale => _currentLanguage.locale;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_languageKey) ?? 'tr';
    _currentLanguage = code == 'en' ? AppLanguage.english : AppLanguage.turkish;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language) async {
    _currentLanguage = language;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language.locale.languageCode);
  }
}
