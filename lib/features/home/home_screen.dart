import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/classes/classes_screen.dart';
import 'package:mini_kasif/features/games/games_screen.dart';
import 'package:mini_kasif/features/learn/learn_screen.dart';
import 'package:mini_kasif/features/settings/settings_screen.dart';
import 'package:mini_kasif/shared/widgets/menu_card.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/rounded_icon_badge.dart';
import 'package:mini_kasif/shared/widgets/settings_button.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    final cards = [
      _HomeCategory(
        title: 'Öğren',
        subtitle: 'Sesler, hayvanlar, sayılar ve daha fazlası',
        colors: AppColors.learnGradient,
        icon: Icons.auto_stories_rounded,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const LearnScreen())),
      ),
      _HomeCategory(
        title: 'Sınıflar',
        subtitle: 'Ders alanlarını keşfet ve etkinlik seç',
        colors: AppColors.classesGradient,
        icon: Icons.school_rounded,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ClassesScreen())),
      ),
      _HomeCategory(
        title: 'Oyunlar',
        subtitle: 'Mini oyunlarla eğlenirken pekiştir',
        colors: AppColors.gamesGradient,
        icon: Icons.extension_rounded,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const GamesScreen())),
      ),
    ];

    return MiniKasifScaffold(
      title: 'Mini Kaşif',
      subtitle: 'Bugün ne keşfetmek istersin?',
      trailing: SettingsButton(
        onTap: () {
          audio.playTap();
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
        },
      ),
      scrollable: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 920;
          final cardHeight = isWide ? 310.0 : 280.0;

          if (isWide) {
            return Row(
              children: cards
                  .map(
                    (card) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: MenuCard(
                          title: card.title,
                          subtitle: card.subtitle,
                          colors: card.colors,
                          iconChild: RoundedIconBadge(
                            size: 96,
                            icon: card.icon,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.72,
                            ),
                            iconSize: 42,
                          ),
                          onTap: () {
                            audio.playTap();
                            card.onTap();
                          },
                          height: cardHeight,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: cards
                    .map(
                      (card) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSizes.gridSpacing,
                        ),
                        child: MenuCard(
                          title: card.title,
                          subtitle: card.subtitle,
                          colors: card.colors,
                          iconChild: RoundedIconBadge(
                            size: 88,
                            icon: card.icon,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.72,
                            ),
                            iconSize: 40,
                          ),
                          onTap: () {
                            audio.playTap();
                            card.onTap();
                          },
                          height: 220,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HomeCategory {
  const _HomeCategory({
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;
  final VoidCallback onTap;
}
