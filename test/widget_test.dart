import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/language_service.dart';
import 'package:mini_kasif/features/animals/animal_categories_screen.dart';
import 'package:mini_kasif/features/classes/class_detail_screen.dart';
import 'package:mini_kasif/features/classes/classes_screen.dart';
import 'package:mini_kasif/features/games/coloring_screen.dart';
import 'package:mini_kasif/features/games/games_screen.dart';
import 'package:mini_kasif/features/games/memory_game_screen.dart';
import 'package:mini_kasif/features/games/memory_mode_screen.dart';
import 'package:mini_kasif/features/games/missing_letter_screen.dart';
import 'package:mini_kasif/features/games/shadow_game_screen.dart';
import 'package:mini_kasif/features/home/home_screen.dart';
import 'package:mini_kasif/features/learn/learn_detail_screen.dart';
import 'package:mini_kasif/features/learn/learn_screen.dart';
import 'package:mini_kasif/features/music/music_sounds_screen.dart';
import 'package:mini_kasif/features/settings/settings_screen.dart';
import 'package:provider/provider.dart';

void main() {
  Future<void> pumpWithProviders(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1600, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AudioSettingsService()),
          ChangeNotifierProvider(create: (_) => LanguageService()),
        ],
        child: MaterialApp(home: child),
      ),
    );
  }

  testWidgets('home screen shows no back button', (tester) async {
    await pumpWithProviders(tester, const HomeScreen());
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Mini Kaşif'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
  });

  testWidgets('all non-home screens show a back button', (tester) async {
    final screens = <Widget>[
      const LearnScreen(),
      const ClassesScreen(),
      const GamesScreen(),
      const SettingsScreen(),
      const MemoryGameScreen(),
      const MemoryModeScreen(),
      const MissingLetterScreen(),
      const ShadowGameScreen(),
      const ColoringScreen(),
      const LearnDetailScreen(
        title: 'Alfabe',
        icon: Icons.abc_rounded,
        colors: [Color(0xFFFF98A3), Color(0xFFFF7A77)],
        examples: ['A', 'B', 'C'],
        fact: 'Harfler kelimeleri olusturur.',
      ),
      const AnimalCategoriesScreen(),
      const MusicSoundsScreen(),
      const ClassDetailScreen(
        title: 'Matematik',
        icon: Icons.calculate_rounded,
        colors: [Color(0xFFFFD56B), Color(0xFFFFA14B)],
        description: 'Sayilari oyunla kesfet.',
        activities: ['Toplama', 'Cikarma'],
      ),
    ];

    for (final screen in screens) {
      await pumpWithProviders(tester, screen);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    }
  });

  testWidgets('music sounds flow opens piano and updates active note', (
    tester,
  ) async {
    await pumpWithProviders(tester, const MusicSoundsScreen());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Mini Piyano'), findsOneWidget);

    await tester.tap(find.text('Mini Piyano').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('S\u0131radaki nota:'), findsOneWidget);
    expect(find.text('Do'), findsWidgets);

    await tester.tap(find.text('Sol').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.textContaining('S\u0131radaki nota: Sol'), findsOneWidget);
  });

  testWidgets('animal flow opens category and shows animal cards', (
    tester,
  ) async {
    await pumpWithProviders(tester, const AnimalCategoriesScreen());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Evcil Hayvanlar'), findsOneWidget);

    await tester.tap(find.text('Evcil Hayvanlar').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Kedi'), findsOneWidget);
    expect(find.text('Köpek'), findsOneWidget);
  });

  testWidgets('memory mode flow opens matching board from 3x4 tile', (
    tester,
  ) async {
    await pumpWithProviders(tester, const MemoryModeScreen());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('3x4'), findsOneWidget);

    await tester.tap(find.text('3x4').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Kart E\u015fle\u015ftirme'), findsOneWidget);
    expect(find.text('0/6'), findsOneWidget);
  });

  testWidgets('memory board does not overflow on compact 3x6 layout', (
    tester,
  ) async {
    await pumpWithProviders(
      tester,
      const MemoryGameScreen(rows: 3, columns: 6),
      size: const Size(844, 390),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Kart E\u015fle\u015ftirme'), findsOneWidget);
    expect(find.text('0/9'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
