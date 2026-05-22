import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/games/coloring_screen.dart';
import 'package:mini_kasif/features/games/memory_mode_screen.dart';
import 'package:mini_kasif/features/games/missing_letter_screen.dart';
import 'package:mini_kasif/features/games/shadow_game_screen.dart';
import 'package:mini_kasif/shared/widgets/storybook_selection.dart';
import 'package:provider/provider.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  static final List<_GameTopic> _games = [
    _GameTopic(
      title: 'Eşleştirme',
      icon: Icons.grid_view_rounded,
      colors: AppColors.gameMemory,
      screen: const MemoryModeScreen(),
      illustration: const _MemoryIllustration(),
    ),
    _GameTopic(
      title: 'Bulmaca',
      icon: Icons.extension_rounded,
      colors: AppColors.homeLearn,
      illustration: const _PuzzleIllustration(),
    ),
    _GameTopic(
      title: 'Boyama',
      icon: Icons.palette_rounded,
      colors: AppColors.gameColor,
      screen: const ColoringScreen(),
      illustration: const _PaintIllustration(),
    ),
    _GameTopic(
      title: 'Gölgeyi Bul',
      icon: Icons.blur_on_rounded,
      colors: AppColors.gameShadow,
      screen: const ShadowGameScreen(),
      illustration: const _ShadowIllustration(),
    ),
    _GameTopic(
      title: 'Eksik Harf',
      icon: Icons.spellcheck_rounded,
      colors: AppColors.gameLetter,
      screen: const MissingLetterScreen(),
      illustration: const _LetterIllustration(),
    ),
    _GameTopic(
      title: 'Hafıza Oyunu',
      icon: Icons.psychology_alt_rounded,
      colors: AppColors.homeGames,
      illustration: const _BrainIllustration(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return StorybookSelectionLayout(
      title: 'Oyunlar',
      titleOutlineColor: const Color(0xFF4F88E8),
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
        children: _games.map((game) {
          return StorybookCard(
            title: game.title,
            titleSize: 16,
            illustration: game.illustration,
            onTap: () {
              audio.playTap();

              if (game.screen case final screen?) {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => screen));
                return;
              }

              _showComingSoon(context, game.title);
            },
          );
        }).toList(),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String title) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$title yakında geliyor!', style: AppTextStyles.pageTitle),
              const SizedBox(height: 8),
              Text(
                'Bu oyun alanı hazırlandığında burada açılacak.',
                style: AppTextStyles.body(),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Tamam'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GameTopic {
  const _GameTopic({
    required this.title,
    required this.icon,
    required this.colors,
    required this.illustration,
    this.screen,
  });

  final String title;
  final IconData icon;
  final List<Color> colors;
  final Widget illustration;
  final Widget? screen;
}

class _MemoryIllustration extends StatelessWidget {
  const _MemoryIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _CardSquare(
            offset: const Offset(-14, -8),
            color: const Color(0xFFE3EEF8),
          ),
          _CardSquare(
            offset: const Offset(14, -8),
            color: const Color(0xFFF53333),
          ),
          _CardSquare(
            offset: const Offset(-14, 16),
            color: const Color(0xFFF53333),
          ),
          _CardSquare(
            offset: const Offset(14, 16),
            color: const Color(0xFFE3EEF8),
          ),
        ],
      ),
    );
  }
}

class _CardSquare extends StatelessWidget {
  const _CardSquare({required this.offset, required this.color});

  final Offset offset;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: offset,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }
}

class _PuzzleIllustration extends StatelessWidget {
  const _PuzzleIllustration();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -math.pi / 18,
      child: const Icon(
        Icons.extension_rounded,
        size: 58,
        color: Color(0xFFF6AD46),
      ),
    );
  }
}

class _PaintIllustration extends StatelessWidget {
  const _PaintIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 86,
      height: 86,
      child: Stack(
        alignment: Alignment.center,
        children: const [
          Icon(Icons.palette_rounded, size: 58, color: Color(0xFF9C74F7)),
          Positioned(
            right: 10,
            bottom: 18,
            child: Icon(
              Icons.brush_rounded,
              size: 24,
              color: Color(0xFFEF8C45),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShadowIllustration extends StatelessWidget {
  const _ShadowIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: const Offset(-8, 4),
            child: Icon(
              Icons.pets_rounded,
              size: 42,
              color: Colors.black.withValues(alpha: 0.18),
            ),
          ),
          Transform.translate(
            offset: Offset(8, -4),
            child: Icon(Icons.pets_rounded, size: 42, color: Color(0xFF5E94FF)),
          ),
        ],
      ),
    );
  }
}

class _LetterIllustration extends StatelessWidget {
  const _LetterIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _LetterTile(
            letter: 'A',
            color: const Color(0xFF69C4FF),
            offset: const Offset(-22, 8),
          ),
          _LetterTile(
            letter: '?',
            color: const Color(0xFFF6C14A),
            offset: const Offset(0, -2),
          ),
          _LetterTile(
            letter: 'C',
            color: const Color(0xFFFF8DB1),
            offset: const Offset(22, 8),
          ),
        ],
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({
    required this.letter,
    required this.color,
    required this.offset,
  });

  final String letter;
  final Color color;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: offset,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            letter,
            style: GoogleFonts.fredoka(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _BrainIllustration extends StatelessWidget {
  const _BrainIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: const [
          Icon(
            Icons.psychology_alt_rounded,
            size: 56,
            color: Color(0xFF6F86FF),
          ),
          Positioned(
            right: 8,
            top: 16,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 18,
              color: Color(0xFFF7C84B),
            ),
          ),
        ],
      ),
    );
  }
}
