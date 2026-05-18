import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class ShadowGameScreen extends StatefulWidget {
  const ShadowGameScreen({super.key});

  @override
  State<ShadowGameScreen> createState() => _ShadowGameScreenState();
}

class _ShadowGameScreenState extends State<ShadowGameScreen> {
  final List<_ShadowRound> _rounds = const [
    _ShadowRound(
      targetIcon: Icons.pets_rounded,
      answer: 'Kedi',
      options: [
        _ShadowOption('Kuş', Icons.flutter_dash_rounded),
        _ShadowOption('Kedi', Icons.pets_rounded),
        _ShadowOption('Balık', Icons.set_meal_rounded),
      ],
    ),
    _ShadowRound(
      targetIcon: Icons.directions_car_filled_rounded,
      answer: 'Araba',
      options: [
        _ShadowOption('Araba', Icons.directions_car_filled_rounded),
        _ShadowOption('Uçak', Icons.airplanemode_active_rounded),
        _ShadowOption('Otobüs', Icons.directions_bus_rounded),
      ],
    ),
    _ShadowRound(
      targetIcon: Icons.local_florist_rounded,
      answer: 'Çiçek',
      options: [
        _ShadowOption('Ağaç', Icons.park_rounded),
        _ShadowOption('Yıldız', Icons.star_rounded),
        _ShadowOption('Çiçek', Icons.local_florist_rounded),
      ],
    ),
  ];

  int _index = 0;
  bool _showCelebration = false;

  Future<void> _checkAnswer(String value) async {
    final audio = context.read<AudioSettingsService>();
    final round = _rounds[_index];

    if (value == round.answer) {
      audio.playSuccess();
      setState(() => _showCelebration = true);
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() {
        _showCelebration = false;
        _index = (_index + 1) % _rounds.length;
      });
    } else {
      audio.playError();
      await HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final round = _rounds[_index];

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TopBar(
                      title: 'Gölgeyi Bul',
                      subtitle: 'Soldaki gölgeye en uygun şekli seç.',
                      showBack: true,
                      onBackTap: () {
                        audio.playTap();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(right: 14),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(32),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    round.targetIcon,
                                    size: 130,
                                    color: Colors.black.withValues(alpha: 0.72),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Bu gölge hangisi?',
                                    style: AppTextStyles.pageTitle,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: round.options
                                  .map(
                                    (option) => Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: CuteCard(
                                          title: option.label,
                                          subtitle: 'Doğru şekli dikkatle bul.',
                                          gradientColors: const [
                                            Color(0xFFFFFFFF),
                                            Color(0xFFF7FBFF),
                                          ],
                                          leading: Container(
                                            width: 58,
                                            height: 58,
                                            decoration: BoxDecoration(
                                              color: AppColors.sunshine
                                                  .withValues(alpha: 0.2),
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                            ),
                                            child: Icon(
                                              option.icon,
                                              color: AppColors.ink,
                                              size: 30,
                                            ),
                                          ),
                                          onTap: () =>
                                              _checkAnswer(option.label),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                CelebrationBurst(active: _showCelebration),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShadowRound {
  const _ShadowRound({
    required this.targetIcon,
    required this.answer,
    required this.options,
  });

  final IconData targetIcon;
  final String answer;
  final List<_ShadowOption> options;
}

class _ShadowOption {
  const _ShadowOption(this.label, this.icon);

  final String label;
  final IconData icon;
}
