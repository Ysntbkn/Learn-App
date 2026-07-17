import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/games/big_small_game_screen.dart';
import 'package:mini_kasif/features/games/coloring_selection_screen.dart';
import 'package:mini_kasif/features/games/duck_trampoline_screen.dart';
import 'package:mini_kasif/features/games/flag_quiz_screen.dart';
import 'package:mini_kasif/features/games/memory_mode_screen.dart';
import 'package:mini_kasif/features/games/missing_letter_screen.dart';
import 'package:mini_kasif/features/games/puzzle_screen.dart';
import 'package:mini_kasif/features/games/shadow_game_screen.dart';
import 'package:mini_kasif/features/games/which_color_screen.dart';
import 'package:mini_kasif/features/games/word_hunt_screen.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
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
      title: 'Puzzle',
      icon: Icons.extension_rounded,
      colors: AppColors.homeLearn,
      assetPath: '$_assetFolder/bulmaca.png',
      screen: const PuzzleScreen(),
    ),
    _GameTopic(
      title: 'Boyama',
      icon: Icons.palette_rounded,
      colors: AppColors.gameColor,
      assetPath: '$_assetFolder/boyama.png',
      screen: const ColoringSelectionScreen(),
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
      title: 'Kelime Avi',
      icon: Icons.travel_explore_rounded,
      colors: AppColors.classEnglish,
      assetPath: '$_assetFolder/kelime av\u0131.png',
      screen: const WordHuntScreen(),
    ),
    _GameTopic(
      title: 'Buyuk Kucuk',
      icon: Icons.photo_size_select_large_rounded,
      colors: AppColors.classMath,
      assetPath:
          'assets/\u00d6\u011fren/b\u00fcy\u00fck k\u00fc\u00e7\u00fck.png',
      screen: const BigSmallGameScreen(),
    ),
    _GameTopic(
      title: 'Hangi Renk?',
      icon: Icons.color_lens_rounded,
      colors: AppColors.gameColor,
      assetPath: '$_assetFolder/hangi renk.png',
      screen: const WhichColorScreen(),
    ),
    _GameTopic(
      title: 'Ordek Ziplat',
      icon: Icons.egg_rounded,
      colors: AppColors.gameMemory,
      assetPath: 'assets/\u00d6\u011fren/\u00f6rdek z\u0131plat.png',
      screen: const DuckTrampolineScreen(),
    ),
    _GameTopic(
      title: 'Bayraklar',
      icon: Icons.flag_rounded,
      colors: AppColors.classTurkish,
      emoji: '\u{1F1F9}\u{1F1F7}',
      screen: const FlagQuizScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: AnimatedBackground(
        assetPath: 'assets/anaysafa/arkaplan.webp',
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, viewport) {
              return Stack(
                children: [
                  Positioned(
                    left: 10,
                    top: 8,
                    child: BackButtonWidget(
                      onTap: () {
                        audio.playBack();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1500),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 62,
                          vertical: 24,
                        ),
                        child: LayoutBuilder(
                          builder: (context, gridConstraints) {
                            const columns = 5;
                            final rows = (_games.length / columns).ceil();
                            const spacing = 14.0;
                            const runSpacing = 18.0;
                            final tileWidth =
                                (gridConstraints.maxWidth -
                                    (spacing * (columns - 1))) /
                                columns;
                            final tileHeight =
                                (gridConstraints.maxHeight -
                                    (runSpacing * (rows - 1))) /
                                rows;
                            final tileSize = tileWidth < tileHeight
                                ? tileWidth
                                : tileHeight;
                            final gridWidth =
                                (tileSize * columns) +
                                (spacing * (columns - 1));
                            final gridHeight =
                                (tileSize * rows) + (runSpacing * (rows - 1));

                            return Center(
                              child: SizedBox(
                                width: gridWidth,
                                height: gridHeight,
                                child: StorybookWrapGrid(
                                  minTileWidth: 90,
                                  maxColumns: columns,
                                  fixedColumns: columns,
                                  spacing: spacing,
                                  runSpacing: runSpacing,
                                  tileHeight: tileSize,
                                  maxTileWidth: tileSize,
                                  padding: EdgeInsets.zero,
                                  children: _games.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final game = entry.value;

                                    return _GameTopicCard(
                                      title: game.title,
                                      revealIndex: index,
                                      illustration: game.assetPath != null
                                          ? _GameAssetIllustration(
                                              assetPath: game.assetPath!,
                                              fallbackIcon: game.icon,
                                            )
                                          : game.emoji != null
                                          ? _GameEmojiIllustration(
                                              emoji: game.emoji!,
                                            )
                                          : _GameIconIllustration(
                                              icon: game.icon,
                                            ),
                                      onTap: () async {
                                        audio.playTap();

                                        if (game.screen case final screen?) {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) => screen,
                                            ),
                                          );
                                          return;
                                        }

                                        _showComingSoon(context, game.title);
                                      },
                                    );
                                  }).toList(),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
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
    this.assetPath,
    this.emoji,
    this.screen,
  });

  final String title;
  final IconData icon;
  final List<Color> colors;
  final String? assetPath;
  final String? emoji;
  final Widget? screen;
}

class _GameTopicCard extends StatefulWidget {
  const _GameTopicCard({
    required this.title,
    required this.illustration,
    required this.onTap,
    required this.revealIndex,
  });

  final String title;
  final Widget illustration;
  final VoidCallback onTap;
  final int revealIndex;

  @override
  State<_GameTopicCard> createState() => _GameTopicCardState();
}

class _GameTopicCardState extends State<_GameTopicCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 380 + (widget.revealIndex * 35)),
      curve: Curves.easeOutBack,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 22),
            child: Transform.scale(scale: 0.92 + (value * 0.08), child: child),
          ),
        );
      },
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1,
          duration: const Duration(milliseconds: 120),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final shortest = constraints.biggest.shortestSide;
              final radius = (shortest * 0.15).clamp(12.0, 28.0);
              final titleSize = (shortest * 0.12).clamp(10.0, 18.0);
              final verticalPadding = (shortest * 0.10).clamp(6.0, 18.0);
              final horizontalPadding = (shortest * 0.07).clamp(5.0, 12.0);

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(
                          color: const Color(0xFFF0F4FA),
                          width: 1.6,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x223A5D8B),
                            blurRadius: 18,
                            offset: Offset(0, 9),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        verticalPadding,
                        horizontalPadding,
                        verticalPadding * 0.78,
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth * 0.82,
                                  maxHeight: constraints.maxHeight * 0.66,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.contain,
                                  child: widget.illustration,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: (shortest * 0.04).clamp(3.0, 8.0)),
                          Text(
                            widget.title,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardTitle.copyWith(
                              color: const Color(0xFFFF9516),
                              fontSize: titleSize,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GameAssetIllustration extends StatelessWidget {
  const _GameAssetIllustration({
    required this.assetPath,
    required this.fallbackIcon,
  });

  final String assetPath;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => _GameIconIllustration(icon: fallbackIcon),
      ),
    );
  }
}

class _GameIconIllustration extends StatelessWidget {
  const _GameIconIllustration({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 128,
      height: 128,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E3),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22FF9516),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Icon(icon, color: const Color(0xFFFF9516), size: 72),
    );
  }
}

class _GameEmojiIllustration extends StatelessWidget {
  const _GameEmojiIllustration({required this.emoji});

  final String emoji;

  static const _emojiFontFallback = [
    'Segoe UI Emoji',
    'Apple Color Emoji',
    'Noto Color Emoji',
    'Twemoji Mozilla',
    'EmojiOne Color',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 128,
      height: 128,
      child: Center(
        child: Text(
          emoji,
          style: const TextStyle(
            fontSize: 92,
            height: 1,
            fontFamilyFallback: _emojiFontFallback,
          ),
        ),
      ),
    );
  }
}
