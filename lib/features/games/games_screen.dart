import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/games/coloring_screen.dart';
import 'package:mini_kasif/features/games/memory_mode_screen.dart';
import 'package:mini_kasif/features/games/missing_letter_screen.dart';
import 'package:mini_kasif/features/games/shadow_game_screen.dart';
import 'package:mini_kasif/shared/widgets/category_grid.dart';
import 'package:mini_kasif/shared/widgets/menu_card.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/rounded_icon_badge.dart';
import 'package:provider/provider.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final games = [
      _GameCardData(
        title: 'Eşleştirme',
        description: 'Kartları bul ve farklı zorluklarla hafızanı dene.',
        icon: Icons.grid_view_rounded,
        colors: AppColors.gameMemory,
        screen: const MemoryModeScreen(),
      ),
      _GameCardData(
        title: 'Bulmaca',
        description: 'Parçaları bir araya getir ve resmi tamamla.',
        icon: Icons.extension_rounded,
        colors: AppColors.homeLearn,
      ),
      _GameCardData(
        title: 'Boyama',
        description: 'Renkleri seç, sahneleri boyayarak eğlen.',
        icon: Icons.palette_rounded,
        colors: AppColors.gameColor,
        screen: const ColoringScreen(),
      ),
      _GameCardData(
        title: 'Gölgeyi Bul',
        description: 'Doğru gölgeyi seç ve dikkatini güçlendir.',
        icon: Icons.blur_on_rounded,
        colors: AppColors.gameShadow,
        screen: const ShadowGameScreen(),
      ),
      _GameCardData(
        title: 'Eksik Harf',
        description: 'Kelimedeki boşluğu tamamlayıp doğru harfi bul.',
        icon: Icons.spellcheck_rounded,
        colors: AppColors.gameLetter,
        screen: const MissingLetterScreen(),
      ),
      _GameCardData(
        title: 'Hafıza Oyunu',
        description: 'Kartları sırayla hatırla ve aynı çiftleri bul.',
        icon: Icons.psychology_alt_rounded,
        colors: AppColors.homeGames,
      ),
    ];

    return MiniKasifScaffold(
      title: 'Oyunlar',
      subtitle: 'Bir oyun seç ve öğrenirken eğlenmeye devam et.',
      showBack: true,
      onBackTap: () {
        audio.playTap();
        Navigator.of(context).pop();
      },
      child: CategoryGrid(
        minTileWidth: 210,
        maxCrossAxisCount: 4,
        childAspectRatio: 1.04,
        children: games.map((game) {
          return MenuCard(
            title: game.title,
            subtitle: game.description,
            colors: game.colors,
            iconChild: RoundedIconBadge(icon: game.icon),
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
                'Bu oyun alanı hazırlandı; istersen bir sonraki adımda bunu da gerçek mini oyuna çevirebiliriz.',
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
  const _GameCardData({
    required this.title,
    required this.description,
    required this.icon,
    required this.colors,
    this.screen,
  });

  final String title;
  final String description;
  final IconData icon;
  final List<Color> colors;
  final Widget? screen;
}
