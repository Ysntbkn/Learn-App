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
      answer: 'Ç',
      options: ['Ç', 'B', 'S'],
      solvedWord: 'UÇAK',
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

  Future<void> _pick(String value) async {
    final audio = context.read<AudioSettingsService>();
    final round = _rounds[_index];

    setState(() => _selected = value);

    if (value == round.answer) {
      audio.playSuccess();
      setState(() => _showCelebration = true);
      await Future.delayed(const Duration(milliseconds: 950));
      if (!mounted) return;
      setState(() {
        _showCelebration = false;
        _selected = null;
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
                      subtitle: 'Kelimeyi tamamlayan doğru harfi seç.',
                      showBack: true,
                      onBackTap: () {
                        audio.playTap();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 22),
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
                            'Boşluğu tamamla ve kelimeyi bul.',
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
