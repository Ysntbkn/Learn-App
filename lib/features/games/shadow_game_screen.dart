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
        _ShadowOption('Kus', Icons.flutter_dash_rounded),
        _ShadowOption('Kedi', Icons.pets_rounded),
        _ShadowOption('Balik', Icons.set_meal_rounded),
      ],
    ),
    _ShadowRound(
      targetIcon: Icons.directions_car_filled_rounded,
      answer: 'Araba',
      options: [
        _ShadowOption('Araba', Icons.directions_car_filled_rounded),
        _ShadowOption('Ucak', Icons.airplanemode_active_rounded),
        _ShadowOption('Otobus', Icons.directions_bus_rounded),
      ],
    ),
    _ShadowRound(
      targetIcon: Icons.local_florist_rounded,
      answer: 'Cicek',
      options: [
        _ShadowOption('Agac', Icons.park_rounded),
        _ShadowOption('Yildiz', Icons.star_rounded),
        _ShadowOption('Cicek', Icons.local_florist_rounded),
      ],
    ),
  ];

  int _index = 0;
  bool _showCelebration = false;
  bool _isComplete = false;

  Future<void> _checkAnswer(String value) async {
    if (_isComplete) {
      return;
    }

    final audio = context.read<AudioSettingsService>();
    final round = _rounds[_index];

    if (value == round.answer) {
      audio.playSuccess();
      setState(() => _showCelebration = true);
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) {
        return;
      }

      setState(() {
        _showCelebration = false;
        if (_index == _rounds.length - 1) {
          _isComplete = true;
        } else {
          _index++;
        }
      });
    } else {
      audio.playError();
      await HapticFeedback.lightImpact();
    }
  }

  void _restartGame() {
    setState(() {
      _index = 0;
      _isComplete = false;
      _showCelebration = false;
    });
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
                      title: 'Golgeyi Bul',
                      subtitle: 'Soldaki golgeye en uygun sekli sec.',
                      showBack: true,
                      onBackTap: () {
                        audio.playBack();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 12),
                    _ProgressPill(
                      label: 'Tur ${_index + 1} / ${_rounds.length}',
                    ),
                    const SizedBox(height: 16),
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
                                    'Bu golge hangisi?',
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
                                          subtitle: 'Dogru sekli dikkatle bul.',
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
                if (_isComplete)
                  _GameCompleteOverlay(
                    title: 'Harika!',
                    message: 'Tum golgeleri dogru buldun.',
                    onReplay: () {
                      audio.playTap();
                      _restartGame();
                    },
                    onExit: () {
                      audio.playBack();
                      Navigator.of(context).pop();
                    },
                  ),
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

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppTextStyles.body(weight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _GameCompleteOverlay extends StatelessWidget {
  const _GameCompleteOverlay({
    required this.title,
    required this.message,
    required this.onReplay,
    required this.onExit,
  });

  final String title;
  final String message;
  final VoidCallback onReplay;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.18),
        child: Center(
          child: Container(
            width: 360,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppTextStyles.pageTitle),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: onReplay,
                  child: const Text('Yeniden Oyna'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: onExit,
                  child: const Text('Oyunlara Don'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
