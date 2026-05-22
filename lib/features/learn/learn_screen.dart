import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/animals/animal_categories_screen.dart';
import 'package:mini_kasif/features/learn/learn_detail_screen.dart';
import 'package:mini_kasif/features/music/music_sounds_screen.dart';
import 'package:mini_kasif/shared/widgets/storybook_selection.dart';
import 'package:provider/provider.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  static final List<_LearnTopic> _topics = [
    _LearnTopic(
      title: 'Müzik & Sesler',
      colors: AppColors.classMusic,
      icon: Icons.music_note_rounded,
      examples: ['Davul', 'Piyano', 'Kuş sesi'],
      fact: 'Müzik kulağımızı güçlendirir ve ritim duygusu kazandırır.',
      opensMusicFlow: true,
      illustration: const _MusicIllustration(),
    ),
    _LearnTopic(
      title: 'Alfabe',
      colors: AppColors.classTurkish,
      icon: Icons.abc_rounded,
      examples: ['A, B, C', 'Sesli harfler', 'Harf oyunu'],
      fact: 'Harfler kelimelerin yapı taşlarıdır.',
      illustration: const _AlphabetBlocksIllustration(),
    ),
    _LearnTopic(
      title: 'Sayılar',
      colors: AppColors.classMath,
      icon: Icons.pin_rounded,
      examples: ['1-10', 'Sayma', 'Rakam kartları'],
      fact: 'Sayılar her yerde karşımıza çıkar.',
      illustration: const _BigIconIllustration(
        icon: Icons.looks_one_rounded,
        icon2: Icons.looks_two_rounded,
        accent: Color(0xFFF5B642),
        secondaryAccent: Color(0xFF59A7FF),
      ),
    ),
    _LearnTopic(
      title: 'Hayvanlar',
      colors: AppColors.classScience,
      icon: Icons.pets_rounded,
      examples: ['Aslan', 'Tavşan', 'Balık'],
      fact: 'Hayvanlar farklı ortamlarda yaşar.',
      opensAnimalFlow: true,
      illustration: const _BigIconIllustration(
        icon: Icons.pets_rounded,
        accent: Color(0xFFEEA550),
      ),
    ),
    _LearnTopic(
      title: 'Meyveler',
      colors: AppColors.homeLearn,
      icon: Icons.apple_rounded,
      examples: ['Elma', 'Muz', 'Çilek'],
      fact: 'Meyveler vitamin doludur.',
      illustration: const _BigIconIllustration(
        icon: Icons.apple_rounded,
        accent: Color(0xFFE95B54),
      ),
    ),
    _LearnTopic(
      title: 'Sebzeler',
      colors: AppColors.homeClasses,
      icon: Icons.eco_rounded,
      examples: ['Havuç', 'Domates', 'Bezelye'],
      fact: 'Sebzeler sağlıklı büyümeye yardımcı olur.',
      illustration: const _BigIconIllustration(
        icon: Icons.eco_rounded,
        accent: Color(0xFF66B94D),
      ),
    ),
    _LearnTopic(
      title: 'Renkler',
      colors: AppColors.gameColor,
      icon: Icons.palette_rounded,
      examples: ['Kırmızı', 'Mavi', 'Sarı'],
      fact: 'Renkler etrafımızı daha canlı yapar.',
      illustration: const _BigIconIllustration(
        icon: Icons.palette_rounded,
        accent: Color(0xFF9F72FF),
      ),
    ),
    _LearnTopic(
      title: 'Şekiller',
      colors: AppColors.homeGames,
      icon: Icons.category_rounded,
      examples: ['Daire', 'Kare', 'Üçgen'],
      fact: 'Şekillerle nesneleri tanırız.',
      illustration: const _ShapesIllustration(),
    ),
    _LearnTopic(
      title: 'Taşıtlar',
      colors: AppColors.classEnglish,
      icon: Icons.directions_car_filled_rounded,
      examples: ['Araba', 'Uçak', 'Gemi'],
      fact: 'Taşıtlar bizi farklı yerlere götürür.',
      illustration: const _BigIconIllustration(
        icon: Icons.directions_car_filled_rounded,
        accent: Color(0xFF5E94FF),
      ),
    ),
    _LearnTopic(
      title: 'Duygular',
      colors: AppColors.classArt,
      icon: Icons.favorite_rounded,
      examples: ['Mutlu', 'Üzgün', 'Heyecanlı'],
      fact: 'Duygularımızı tanımak çok değerlidir.',
      illustration: const _BigIconIllustration(
        icon: Icons.favorite_rounded,
        accent: Color(0xFFFF7DAE),
      ),
    ),
    _LearnTopic(
      title: 'Aile',
      colors: AppColors.classMusic,
      icon: Icons.family_restroom_rounded,
      examples: ['Anne', 'Baba', 'Kardeş'],
      fact: 'Ailemiz birlikte öğrenip büyüdüğümüz ilk yerdir.',
      illustration: const _BigIconIllustration(
        icon: Icons.family_restroom_rounded,
        accent: Color(0xFF5AC1B0),
      ),
    ),
    _LearnTopic(
      title: 'Uzay',
      colors: AppColors.classScience,
      icon: Icons.rocket_launch_rounded,
      examples: ['Gezegenler', 'Yıldızlar', 'Ay'],
      fact: 'Uzay çok büyük ve keşfedilmeyi bekleyen bir yerdir.',
      illustration: const _BigIconIllustration(
        icon: Icons.rocket_launch_rounded,
        accent: Color(0xFF7177FF),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return StorybookSelectionLayout(
      title: 'Öğren',
      titleOutlineColor: const Color(0xFFB05AE2),
      onBackTap: () {
        audio.playTap();
        Navigator.of(context).pop();
      },
      contentMaxWidth: 1160,
      child: StorybookWrapGrid(
        minTileWidth: 126,
        maxColumns: 6,
        spacing: 16,
        runSpacing: 18,
        tileHeight: 176,
        maxTileWidth: 152,
        padding: const EdgeInsets.only(bottom: 12),
        children: _topics.map((topic) {
          return StorybookCard(
            title: topic.title,
            titleSize: 16,
            illustration: topic.illustration,
            onTap: () {
              audio.playTap();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) {
                    if (topic.opensMusicFlow) return const MusicSoundsScreen();
                    if (topic.opensAnimalFlow) {
                      return const AnimalCategoriesScreen();
                    }
                    return LearnDetailScreen(
                      title: topic.title,
                      icon: topic.icon,
                      colors: topic.colors,
                      examples: topic.examples,
                      fact: topic.fact,
                    );
                  },
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

class _LearnTopic {
  const _LearnTopic({
    required this.title,
    required this.colors,
    required this.icon,
    required this.examples,
    required this.fact,
    required this.illustration,
    this.opensMusicFlow = false,
    this.opensAnimalFlow = false,
  });

  final String title;
  final List<Color> colors;
  final IconData icon;
  final List<String> examples;
  final String fact;
  final Widget illustration;
  final bool opensMusicFlow;
  final bool opensAnimalFlow;
}

class _MusicIllustration extends StatelessWidget {
  const _MusicIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      height: 82,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(
            Icons.surround_sound_rounded,
            size: 56,
            color: Color(0xFF5F87FF),
          ),
          const Positioned(
            top: 6,
            right: 8,
            child: Icon(
              Icons.music_note_rounded,
              size: 20,
              color: Color(0xFFFFA237),
            ),
          ),
          const Positioned(
            bottom: 14,
            left: 6,
            child: Icon(
              Icons.music_note_rounded,
              size: 18,
              color: Color(0xFFAF68F2),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlphabetBlocksIllustration extends StatelessWidget {
  const _AlphabetBlocksIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 72,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: const [
          _Block(letter: 'A', color: Color(0xFF67C5FF), dx: -24),
          _Block(letter: 'B', color: Color(0xFFFF90B5), dx: 0),
          _Block(letter: 'C', color: Color(0xFFF6C14A), dx: 24),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.letter, required this.color, required this.dx});

  final String letter;
  final Color color;
  final double dx;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(dx, 0),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.9), color],
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            letter,
            style: GoogleFonts.fredoka(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _BigIconIllustration extends StatelessWidget {
  const _BigIconIllustration({
    required this.icon,
    required this.accent,
    this.icon2,
    this.secondaryAccent,
  });

  final IconData icon;
  final IconData? icon2;
  final Color accent;
  final Color? secondaryAccent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      height: 82,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (icon2 != null)
            Transform.translate(
              offset: const Offset(-12, 8),
              child: Icon(icon, size: 36, color: accent),
            ),
          Transform.translate(
            offset: icon2 != null ? const Offset(12, -6) : Offset.zero,
            child: Icon(
              icon2 ?? icon,
              size: icon2 != null ? 42 : 58,
              color: secondaryAccent ?? accent,
            ),
          ),
          Positioned(
            bottom: 6,
            right: 6,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.20),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShapesIllustration extends StatelessWidget {
  const _ShapesIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            left: 4,
            bottom: 14,
            child: _Circle(color: Color(0xFFFF7DAE), size: 22),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Transform.rotate(
              angle: math.pi / 6,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: const Color(0xFF67C5FF),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
          const Positioned(
            bottom: 12,
            right: 2,
            child: Icon(
              Icons.change_history_rounded,
              size: 28,
              color: Color(0xFFF5C24C),
            ),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
