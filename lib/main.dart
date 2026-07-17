import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mini_kasif/core/navigation/app_route_observer.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/language_service.dart';
import 'package:mini_kasif/core/services/premium_service.dart';
import 'package:mini_kasif/core/system_ui/app_display_mode.dart';
import 'package:mini_kasif/core/theme/app_theme.dart';
import 'package:mini_kasif/features/games/missing_letter_screen.dart';
import 'package:mini_kasif/features/home/home_screen.dart';
import 'package:mini_kasif/shared/widgets/landscape_stage.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final audioSettingsService = AudioSettingsService();
  final languageService = LanguageService();
  final premiumService = PremiumService();

  final loadServices = Future.wait([
    audioSettingsService.load(),
    languageService.load(),
    premiumService.load(),
  ]);

  if (kIsWeb) {
    unawaited(loadServices);
  } else {
    await loadServices;
  }

  await lockAppToLandscape(waitForFrame: false);
  appRouteObserver.onRouteChanged = applyImmersiveUi;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AudioSettingsService>.value(
          value: audioSettingsService,
        ),
        ChangeNotifierProvider<LanguageService>.value(value: languageService),
        ChangeNotifierProvider<PremiumService>.value(value: premiumService),
      ],
      child: const MiniKasifApp(),
    ),
  );
}

class MiniKasifApp extends StatefulWidget {
  const MiniKasifApp({super.key});

  @override
  State<MiniKasifApp> createState() => _MiniKasifAppState();
}

class _MiniKasifAppState extends State<MiniKasifApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      applyImmersiveUi();
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageService>();
    final initialScreen = Uri.base.queryParameters['screen'];

    return MaterialApp(
      title: 'Mini Kasif',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: (context, child) =>
          LandscapeStage(child: child ?? const SizedBox.shrink()),
      locale: language.locale,
      supportedLocales: LanguageService.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      navigatorObservers: [appRouteObserver],
      home: initialScreen == 'missing-letter'
          ? const MissingLetterScreen()
          : const HomeScreen(),
    );
  }
}
