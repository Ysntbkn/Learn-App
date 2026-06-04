import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/premium_service.dart';
import 'package:mini_kasif/features/games/coloring_screen.dart';
import 'package:mini_kasif/features/games/memory_mode_screen.dart';
import 'package:mini_kasif/features/games/missing_letter_screen.dart';
import 'package:mini_kasif/features/games/shape_match_screen.dart';
import 'package:mini_kasif/features/games/shadow_game_screen.dart';
import 'package:mini_kasif/features/games/which_color_screen.dart';
import 'package:mini_kasif/shared/widgets/premium_access_sheet.dart';
import 'package:mini_kasif/shared/widgets/storybook_selection.dart';
import 'package:provider/provider.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  static const _assetFolder = 'assets/oyunlar';

  static final List<_GameTopic> _games = [
    _GameTopic(
      title: 'Eslestirme',
      icon: Icons.grid_view_rounded,
      colors: AppColors.gameMemory,
      assetPath: '$_assetFolder/e\u015fle\u015ftir.png',
      screen: const MemoryModeScreen(),
    ),
    _GameTopic(
      title: 'Bulmaca',
      icon: Icons.extension_rounded,
      colors: AppColors.homeLearn,
      assetPath: '$_assetFolder/bulmaca.png',
      isPremiumLocked: true,
    ),
    _GameTopic(
      title: 'Boyama',
      icon: Icons.palette_rounded,
      colors: AppColors.gameColor,
      assetPath: '$_assetFolder/boyama.png',
      screen: const ColoringScreen(),
    ),
    _GameTopic(
      title: 'Golgeyi Bul',
      icon: Icons.blur_on_rounded,
      colors: AppColors.gameShadow,
      assetPath: '$_assetFolder/g\u00f6lgeyi bul.png',
      screen: const ShadowGameScreen(),
    ),
    _GameTopic(
      title: 'Eksik Harf',
      icon: Icons.spellcheck_rounded,
      colors: AppColors.gameLetter,
      assetPath: '$_assetFolder/eksik harf.png',
      screen: const MissingLetterScreen(),
    ),
    _GameTopic(
      title: 'Hangi Renk?',
      icon: Icons.color_lens_rounded,
      colors: AppColors.gameColor,
      assetPath: '$_assetFolder/hangi renk.png',
      screen: const WhichColorScreen(),
    ),
    _GameTopic(
      title: 'Sekli Bul',
      icon: Icons.category_rounded,
      colors: AppColors.homeGames,
      assetPath: '$_assetFolder/\u015fekli bul.png',
      screen: const ShapeMatchScreen(),
    ),
    _GameTopic(
      title: 'Hafiza Oyunu',
      icon: Icons.psychology_alt_rounded,
      colors: AppColors.homeGames,
      assetPath: '$_assetFolder/hafiza oyunu.png',
      isPremiumLocked: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final premium = context.watch<PremiumService>();

    return StorybookSelectionLayout(
      title: 'Oyunlar',
      titleOutlineColor: const Color(0xFF4F88E8),
      backgroundAssetPath: 'assets/oyunlar/oyunlar arkplann.webp',
      onBackTap: () {
        audio.playBack();
        Navigator.of(context).pop();
      },
      contentMaxWidth: 940,
      child: StorybookWrapGrid(
        minTileWidth: 200,
        maxColumns: 4,
        fixedColumns: 4,
        spacing: 20,
        runSpacing: 24,
        tileHeight: 226,
        maxTileWidth: 202,
        padding: const EdgeInsets.fromLTRB(34, 0, 34, 18),
        children: _games.asMap().entries.map((entry) {
          final index = entry.key;
          final game = entry.value;
          final isLocked = game.isPremiumLocked && !premium.isPremium;

          return StorybookCard(
            title: game.title,
            colors: game.colors,
            titleSize: 18,
            revealIndex: index,
            illustration: _GameAssetIllustration(assetPath: game.assetPath),
            isLocked: isLocked,
            onTap: () async {
              audio.playTap();

              if (isLocked) {
                final purchased = await showPremiumAccessSheet(
                  context,
                  title: 'Oyun Paketi Premium',
                  message:
                      'Bu oyun paketi premium ile acilir. Ucretsiz oyunlarla hemen baslayabilir veya tum paketleri acabilirsin.',
                );
                if (!mounted) {
                  return;
                }
                if (purchased == true) {
                  setState(() {});
                }
                return;
              }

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
              Text('$title yakinda geliyor!', style: AppTextStyles.pageTitle),
              const SizedBox(height: 8),
              Text(
                'Bu oyun alani tamamlandiginda burada acilacak.',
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
    required this.assetPath,
    this.screen,
    this.isPremiumLocked = false,
  });

  final String title;
  final IconData icon;
  final List<Color> colors;
  final String assetPath;
  final Widget? screen;
  final bool isPremiumLocked;
}

class _GameAssetIllustration extends StatelessWidget {
  const _GameAssetIllustration({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 126,
      height: 126,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
