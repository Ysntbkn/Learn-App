import 'package:flutter/material.dart';

class LanguageService extends ChangeNotifier {
  static const supportedLocales = [Locale('tr')];
  static const _locale = Locale('tr');

  Locale get locale => _locale;
  String get currentLanguageLabel => 'Turkce';

  Future<void> load() async {}
}
