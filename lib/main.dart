import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/language_service.dart';
import 'package:mini_kasif/core/theme/app_theme.dart';
import 'package:mini_kasif/features/home/home_screen.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final audioSettingsService = AudioSettingsService();
  final languageService = LanguageService();

  await Future.wait([audioSettingsService.load(), languageService.load()]);

  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
    DeviceOrientation.portraitUp,
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AudioSettingsService>.value(
          value: audioSettingsService,
        ),
        ChangeNotifierProvider<LanguageService>.value(value: languageService),
      ],
      child: const MiniKasifApp(),
    ),
  );
}

class MiniKasifApp extends StatelessWidget {
  const MiniKasifApp({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageService>();

    return MaterialApp(
      title: 'MiniKâşif',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: language.locale,
      supportedLocales: LanguageService.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomeScreen(),
    );
  }
}
