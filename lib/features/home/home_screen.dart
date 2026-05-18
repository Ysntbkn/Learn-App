import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/classes/classes_screen.dart';
import 'package:mini_kasif/features/games/games_screen.dart';
import 'package:mini_kasif/features/learn/learn_screen.dart';
import 'package:mini_kasif/features/settings/settings_screen.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/playful_menu_tile.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape =
                    constraints.maxWidth > constraints.maxHeight;

                return Column(
                  children: [
                    TopBar(
                      title: 'Merhaba!',
                      subtitle: 'Bugün ne öğrenmek istersin?',
                      leading: const _MascotSun(),
                      centerTitle: true,
                      titleStyle: AppTextStyles.heroTitle.copyWith(
                        fontSize: isLandscape ? 32 : 28,
                        color: const Color(0xFF4B6CFF),
                      ),
                      subtitleStyle: AppTextStyles.body(
                        size: 13,
                        color: AppColors.ink,
                      ),
                      onSettingsTap: () {
                        audio.playTap();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                    const Spacer(),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 18,
                      runSpacing: 18,
                      children: [
                        PlayfulMenuTile(
                          title: 'Öğren',
                          colors: AppColors.homeLearn,
                          width: isLandscape ? 130 : 146,
                          height: isLandscape ? 154 : 164,
                          icon: Icons.menu_book_rounded,
                          onTap: () {
                            audio.playTap();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const LearnScreen(),
                              ),
                            );
                          },
                        ),
                        PlayfulMenuTile(
                          title: 'Sınıflar',
                          colors: AppColors.homeClasses,
                          width: isLandscape ? 130 : 146,
                          height: isLandscape ? 154 : 164,
                          icon: Icons.school_rounded,
                          onTap: () {
                            audio.playTap();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ClassesScreen(),
                              ),
                            );
                          },
                        ),
                        PlayfulMenuTile(
                          title: 'Oyunlar',
                          colors: AppColors.homeGames,
                          width: isLandscape ? 130 : 146,
                          height: isLandscape ? 154 : 164,
                          icon: Icons.sports_esports_rounded,
                          onTap: () {
                            audio.playTap();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const GamesScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const Spacer(),
                    const SizedBox(height: 12),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MascotSun extends StatelessWidget {
  const _MascotSun();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [AppColors.sunshine, AppColors.peach],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.sunshine.withValues(alpha: 0.35),
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.wb_sunny_rounded, color: Colors.white, size: 40),
          Positioned(
            bottom: 15,
            child: Icon(
              Icons.sentiment_very_satisfied_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}
