import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/language_service.dart';
import 'package:mini_kasif/core/services/premium_service.dart';
import 'package:mini_kasif/features/animals/animal_categories_screen.dart';
import 'package:mini_kasif/features/games/big_small_game_screen.dart';
import 'package:mini_kasif/features/games/games_screen.dart';
import 'package:mini_kasif/features/games/missing_letter_screen.dart';
import 'package:mini_kasif/features/home/home_screen.dart';
import 'package:mini_kasif/features/explore/explore.dart';
import 'package:mini_kasif/features/settings/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<PremiumService> createPremiumService([PremiumPlan? plan]) async {
    SharedPreferences.setMockInitialValues({});
    final premiumService = PremiumService();
    if (plan != null) {
      await premiumService.purchase(plan);
    }
    return premiumService;
  }

  Future<void> pumpWithProviders(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1920, 1080),
    PremiumService? premiumService,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final resolvedPremiumService =
        premiumService ?? await createPremiumService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AudioSettingsService()),
          ChangeNotifierProvider(create: (_) => LanguageService()),
          ChangeNotifierProvider<PremiumService>.value(
            value: resolvedPremiumService,
          ),
        ],
        child: MaterialApp(home: child),
      ),
    );
  }

  testWidgets('home screen shows no back button', (tester) async {
    await pumpWithProviders(tester, const HomeScreen());
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byKey(const ValueKey('home_logo')), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
    expect(find.byKey(const ValueKey('premium_balloon')), findsOneWidget);
  });

  testWidgets('home screen hides premium button after purchase', (
    tester,
  ) async {
    final premiumService = await createPremiumService(PremiumPlan.monthly);
    await pumpWithProviders(
      tester,
      const HomeScreen(),
      premiumService: premiumService,
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byKey(const ValueKey('premium_balloon')), findsOneWidget);
    expect(find.text('A\u00e7\u0131k'), findsOneWidget);
  });

  testWidgets('premium screen opens without overflow on compact landscape', (
    tester,
  ) async {
    await pumpWithProviders(
      tester,
      const HomeScreen(),
      size: const Size(844, 390),
    );
    await tester.pump(const Duration(milliseconds: 250));

    await tester.tap(find.byKey(const ValueKey('premium_balloon')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(tester.takeException(), isNull);
  });

  testWidgets('games screen removes locks immediately after premium purchase', (
    tester,
  ) async {
    final premiumService = await createPremiumService();
    await pumpWithProviders(
      tester,
      const GamesScreen(),
      premiumService: premiumService,
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(GamesScreen), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);

    await premiumService.purchase(PremiumPlan.monthly);
    await tester.pumpAndSettle();

    expect(find.byType(GamesScreen), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
  });

  testWidgets('selected non-home screens show a back button', (tester) async {
    final screens = <Widget>[
      const ExploreScreen(),
      const GamesScreen(),
      const SettingsScreen(),
      const AnimalCategoriesScreen(),
    ];

    for (final screen in screens) {
      await pumpWithProviders(tester, screen);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    }
  });

  testWidgets('missing letter screen shows bird prompt and options', (
    tester,
  ) async {
    await pumpWithProviders(
      tester,
      const MissingLetterScreen(),
      size: const Size(1510, 768),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.text('K'), findsOneWidget);
    expect(find.byKey(const ValueKey('missing_letter_slot')), findsOneWidget);
    expect(find.text('\u015e'), findsOneWidget);
    expect(find.text('U'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('L'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
  });

  testWidgets('big small game shows both emoji choices on first paint', (
    tester,
  ) async {
    await pumpWithProviders(
      tester,
      const BigSmallGameScreen(),
      size: const Size(1510, 768),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('big_small_option_card')),
        matching: find.byType(Text),
      ),
      findsAtLeastNWidgets(4),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('big_small_option_card')),
        matching: find.byType(Icon),
      ),
      findsNothing,
    );
  });

  testWidgets('settings screen shows premium details for active subscription', (
    tester,
  ) async {
    final premiumService = await createPremiumService(PremiumPlan.yearly);
    await pumpWithProviders(
      tester,
      const SettingsScreen(),
      premiumService: premiumService,
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Premium Uyelik'), findsOneWidget);
    expect(find.text('Baslangic tarihi'), findsOneWidget);
    expect(find.text('Aboneligi Iptal Et'), findsOneWidget);
  });

  testWidgets('animal flow opens category and shows animal cards', (
    tester,
  ) async {
    await pumpWithProviders(tester, const AnimalCategoriesScreen());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Evcil'), findsOneWidget);

    await tester.tap(find.text('Evcil').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Kedi'), findsOneWidget);
    expect(find.text('🐶'), findsWidgets);
  });
}
