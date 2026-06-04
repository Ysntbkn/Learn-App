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

class MissingLetterScreen extends StatefulWidget {
  const MissingLetterScreen({super.key});

  @override
  State<MissingLetterScreen> createState() => _MissingLetterScreenState();
}

class _MissingLetterScreenState extends State<MissingLetterScreen> {
  final List<_LetterRound> _rounds = const [
    _LetterRound(
      maskedWord: 'E_MA',
      answer: 'L',
      options: ['L', 'A', 'K'],
      solvedWord: 'ELMA',
    ),
    _LetterRound(
      maskedWord: 'U_AK',
      answer: 'C',
      options: ['C', 'B', 'S'],
      solvedWord: 'UCAK',
    ),
    _LetterRound(
      maskedWord: 'K_K',
      answer: 'E',
      options: ['E', 'A', 'I'],
      solvedWord: 'KEK',
    ),
  ];

  int _index = 0;
  String? _selected;
  bool _showCelebration = false;
  bool _isComplete = false;

  Future<void> _pick(String value) async {
    if (_isComplete) {
      return;
    }

    final audio = context.read<AudioSettingsService>();
    final round = _rounds[_index];

    setState(() => _selected = value);

    if (value == round.answer) {
      audio.playSuccess();
      setState(() => _showCelebration = true);
      await Future.delayed(const Duration(milliseconds: 950));
      if (!mounted) {
        return;
      }

      setState(() {
        _showCelebration = false;
        _selected = null;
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
      _selected = null;
      _showCelebration = false;
      _isComplete = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final round = _rounds[_index];
    final isCorrect = _selected == round.answer;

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
                      title: 'Eksik Harf',
                      subtitle: 'Kelimeyi tamamlayan dogru harfi sec.',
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
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 26,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Column(
                        children: [
                          Text(
                            isCorrect ? round.solvedWord : round.maskedWord,
                            style: AppTextStyles.heroTitle.copyWith(
                              fontSize: 48,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Boslugu tamamla ve kelimeyi bul.',
                            style: AppTextStyles.body(size: 16),
                          ),
                        ],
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
                                    title: option,
                                    subtitle: 'Bu harfi dene',
                                    gradientColors: option == _selected
                                        ? (option == round.answer
                                              ? const [
                                                  Color(0xFFBFF6C2),
                                                  Color(0xFF73D891),
                                                ]
                                              : const [
                                                  Color(0xFFFFD3D3),
                                                  Color(0xFFFF9B9B),
                                                ])
                                        : const [
                                            Color(0xFFFFFFFF),
                                            Color(0xFFF6FBFF),
                                          ],
                                    leading: Center(
                                      child: Text(
                                        option,
                                        style: AppTextStyles.heroTitle.copyWith(
                                          fontSize: 34,
                                        ),
                                      ),
                                    ),
                                    showArrow: false,
                                    alignment: CrossAxisAlignment.center,
                                    onTap: () => _pick(option),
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
                    title: 'Aferin!',
                    message: 'Tum kelimeleri dogru tamamladin.',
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

class _LetterRound {
  const _LetterRound({
    required this.maskedWord,
    required this.answer,
    required this.options,
    required this.solvedWord,
  });

  final String maskedWord;
  final String answer;
  final List<String> options;
  final String solvedWord;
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
