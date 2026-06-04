import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class WhichColorScreen extends StatefulWidget {
  const WhichColorScreen({super.key});

  @override
  State<WhichColorScreen> createState() => _WhichColorScreenState();
}

class _WhichColorScreenState extends State<WhichColorScreen> {
  final List<_ColorRound> _rounds = const [
    _ColorRound(
      prompt: 'Kirmizi rengi bul',
      answer: 'Kirmizi',
      splashColor: Color(0xFFFF6B6B),
      options: [
        _ColorOption('Kirmizi', Color(0xFFFF6B6B)),
        _ColorOption('Mavi', Color(0xFF69A7FF)),
        _ColorOption('Sari', Color(0xFFF6C14A)),
      ],
    ),
    _ColorRound(
      prompt: 'Yesil rengi bul',
      answer: 'Yesil',
      splashColor: Color(0xFF6DCB78),
      options: [
        _ColorOption('Mor', Color(0xFFAF79FF)),
        _ColorOption('Yesil', Color(0xFF6DCB78)),
        _ColorOption('Turuncu', Color(0xFFFFA04D)),
      ],
    ),
    _ColorRound(
      prompt: 'Mavi rengi bul',
      answer: 'Mavi',
      splashColor: Color(0xFF69A7FF),
      options: [
        _ColorOption('Pembe', Color(0xFFFF90B5)),
        _ColorOption('Mavi', Color(0xFF69A7FF)),
        _ColorOption('Yesil', Color(0xFF6DCB78)),
      ],
    ),
  ];

  int _index = 0;
  bool _showCelebration = false;
  bool _isComplete = false;

  Future<void> _pick(String value) async {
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

  void _restart() {
    setState(() {
      _index = 0;
      _showCelebration = false;
      _isComplete = false;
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
                      title: 'Hangi Renk?',
                      subtitle: 'Soylenen renge dokun ve dogru secimi yap.',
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
                    const SizedBox(height: 18),
                    CuteCard(
                      title: round.prompt,
                      subtitle: 'Ortadaki buyuk renk ipucu verir.',
                      showArrow: false,
                      gradientColors: const [
                        Color(0xFFFFFFFF),
                        Color(0xFFF8FBFF),
                      ],
                      footer: Center(
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: round.splashColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: round.splashColor.withValues(
                                  alpha: 0.34,
                                ),
                                blurRadius: 22,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: Row(
                        children: round.options
                            .map(
                              (option) => Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: CuteCard(
                                    title: option.label,
                                    subtitle: 'Bu rengi sec',
                                    showArrow: false,
                                    gradientColors: const [
                                      Color(0xFFFFFFFF),
                                      Color(0xFFF9FCFF),
                                    ],
                                    footer: Container(
                                      height: 84,
                                      decoration: BoxDecoration(
                                        color: option.color,
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    onTap: () => _pick(option.label),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
                CelebrationBurst(active: _showCelebration),
                if (_isComplete)
                  _GameCompleteOverlay(
                    title: 'Super!',
                    message: 'Tum renkleri dogru sectin.',
                    onReplay: () {
                      audio.playTap();
                      _restart();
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

class _ColorRound {
  const _ColorRound({
    required this.prompt,
    required this.answer,
    required this.splashColor,
    required this.options,
  });

  final String prompt;
  final String answer;
  final Color splashColor;
  final List<_ColorOption> options;
}

class _ColorOption {
  const _ColorOption(this.label, this.color);

  final String label;
  final Color color;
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
