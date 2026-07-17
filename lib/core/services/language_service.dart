import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService extends ChangeNotifier {
  static const supportedLocales = [Locale('tr'), Locale('en')];
  static const _languageCodeKey = 'language_code';

  Locale _locale = const Locale('tr');

  Locale get locale => _locale;
  String get currentLanguageLabel =>
      _locale.languageCode == 'en' ? 'English' : 'Turkce';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_languageCodeKey);
    if (languageCode == 'en') {
      _locale = const Locale('en');
    } else {
      _locale = const Locale('tr');
    }
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (!supportedLocales.any(
      (supportedLocale) => supportedLocale.languageCode == locale.languageCode,
    )) {
      return;
    }

    if (_locale.languageCode == locale.languageCode) {
      return;
    }

    _locale = Locale(locale.languageCode);
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageCodeKey, _locale.languageCode);
  }
}
