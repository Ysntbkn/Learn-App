import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/games/coloring_screen.dart';
import 'package:mini_kasif/features/games/memory_game_screen.dart';
import 'package:mini_kasif/features/games/missing_letter_screen.dart';
import 'package:mini_kasif/features/games/shadow_game_screen.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/category_grid.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    final games = [
      _GameCardData(
        'Kart Eşleştirme',
        'Hafıza kartlarını aç ve eşlerini bul.',
        AppColors.gameMemory,
        Icons.grid_view_rounded,
        const MemoryGameScreen(),
      ),
      _GameCardData(
        'Gölgeyi Bul',
        'Doğru şekli gölgesiyle eşleştir.',
        AppColors.gameShadow,
        Icons.dark_mode_rounded,
        const ShadowGameScreen(),
      ),
      _GameCardData(
        'Eksik Harf',
        'Kelimedeki boş harfi tamamla.',
        AppColors.gameLetter,
        Icons.spellcheck_rounded,
        const MissingLetterScreen(),
      ),
      _GameCardData(
        'Puzzle Tamamla',
        'Parçaları sürükle ve resmi tamamla.',
        AppColors.homeLearn,
        Icons.extension_rounded,
        null,
      ),
      _GameCardData(
        'Boyama Oyunu',
        'Büyük renk düğmeleriyle çizimini boya.',
        AppColors.gameColor,
        Icons.brush_rounded,
        const ColoringScreen(),
      ),
      _GameCardData(
        'Hafıza Oyunu',
        'Sıralamayı aklında tut ve tekrarla.',
        AppColors.homeGames,
        Icons.psychology_alt_rounded,
        null,
      ),
      _GameCardData(
        'Rengi Bul',
        'Doğru rengi hızlıca seç.',
        AppColors.homeClasses,
        Icons.color_lens_rounded,
        null,
      ),
      _GameCardData(
        'Sesi Tahmin Et',
        'Sesleri dinle ve kime ait olduğunu bul.',
        AppColors.classMusic,
        Icons.hearing_rounded,
        null,
      ),
    ];

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TopBar(
                  title: 'Oyunlar',
                  subtitle: 'Eğlenirken öğrenmek için bir oyun seç.',
                  showBack: true,
                  onBackTap: () {
                    audio.playTap();
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: 20),
                CategoryGrid(
                  children: games
                      .map(
                        (game) => CuteCard(
                          title: game.title,
                          subtitle: game.description,
                          gradientColors: game.colors,
                          leading: _GameIcon(icon: game.icon),
                          onTap: () {
                            audio.playTap();

                            if (game.screen != null) {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => game.screen!),
                              );
                            } else {
                              _showComingSoon(context, game.title);
                            }
                          },
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ),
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
                'Bu örnek sürümde dört ana oyun hazır. Diğer oyun kartları için genişletilebilir alan bırakıldı.',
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

class _GameCardData {
  const _GameCardData(
    this.title,
    this.description,
    this.colors,
    this.icon,
    this.screen,
  );

  final String title;
  final String description;
  final List<Color> colors;
  final IconData icon;
  final Widget? screen;
}

class _GameIcon extends StatelessWidget {
  const _GameIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, color: AppColors.ink, size: 30),
    );
  }
}
