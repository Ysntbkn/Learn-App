import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:provider/provider.dart';

class ShadowGameScreen extends StatefulWidget {
  const ShadowGameScreen({super.key});

  @override
  State<ShadowGameScreen> createState() => _ShadowGameScreenState();
}

class _ShadowGameScreenState extends State<ShadowGameScreen> {
  static const List<_ShadowRound> _roundTemplates = [
    _ShadowRound(
      targetEmoji: '🐱',
      answer: 'Kedi',
      options: [
        _ShadowOption('Kus', '🐦'),
        _ShadowOption('Kedi', '🐱'),
        _ShadowOption('Balik', '🐟'),
      ],
    ),
    _ShadowRound(
      targetEmoji: '🚗',
      shadowOffset: Offset(0, -34),
      answer: 'Araba',
      options: [
        _ShadowOption('Araba', '🚗'),
        _ShadowOption('Ucak', '✈️'),
        _ShadowOption('Otobus', '🚌'),
      ],
    ),
    _ShadowRound(
      targetEmoji: '🌸',
      answer: 'Cicek',
      options: [
        _ShadowOption('Agac', '🌳'),
        _ShadowOption('Yildiz', '⭐'),
        _ShadowOption('Cicek', '🌸'),
      ],
    ),
    _ShadowRound(
      targetEmoji: '🍎',
      answer: 'Elma',
      options: [
        _ShadowOption('Muz', '🍌'),
        _ShadowOption('Elma', '🍎'),
        _ShadowOption('Uzum', '🍇'),
      ],
    ),
    _ShadowRound(
      targetEmoji: '🐶',
      answer: 'Kopek',
      options: [
        _ShadowOption('Kopek', '🐶'),
        _ShadowOption('Tavsan', '🐰'),
        _ShadowOption('Ayi', '🐻'),
      ],
    ),
    _ShadowRound(
      targetEmoji: '🚀',
      answer: 'Roket',
      options: [
        _ShadowOption('Gezegen', '🪐'),
        _ShadowOption('Roket', '🚀'),
        _ShadowOption('Balon', '🎈'),
      ],
    ),
    _ShadowRound(
      targetEmoji: '⚽',
      answer: 'Top',
      options: [
        _ShadowOption('Top', '⚽'),
        _ShadowOption('Zar', '🎲'),
        _ShadowOption('Hediye', '🎁'),
      ],
    ),
    _ShadowRound(
      targetEmoji: '🦋',
      answer: 'Kelebek',
      options: [
        _ShadowOption('Ari', '🐝'),
        _ShadowOption('Kelebek', '🦋'),
        _ShadowOption('Kaplumbaga', '🐢'),
      ],
    ),
    _ShadowRound(
      targetEmoji: '🏠',
      answer: 'Ev',
      options: [
        _ShadowOption('Kale', '🏰'),
        _ShadowOption('CadIr', '⛺'),
        _ShadowOption('Ev', '🏠'),
      ],
    ),
    _ShadowRound(
      targetEmoji: '☀️',
      answer: 'Gunes',
      options: [
        _ShadowOption('Ay', '🌙'),
        _ShadowOption('Bulut', '☁️'),
        _ShadowOption('Gunes', '☀️'),
      ],
    ),
    _ShadowRound(
      targetEmoji: '🎵',
      answer: 'Nota',
      options: [
        _ShadowOption('Kalp', '❤️'),
        _ShadowOption('Nota', '🎵'),
        _ShadowOption('Cicek', '🌼'),
      ],
    ),
  ];

  late List<_ShadowRound> _rounds;
  int _index = 0;
  bool _showCelebration = false;
  bool _isComplete = false;
  bool _revealAnswer = false;

  @override
  void initState() {
    super.initState();
    _rounds = _buildShuffledRounds();
  }

  List<_ShadowRound> _buildShuffledRounds() {
    final random = math.Random();
    final rounds =
        _roundTemplates
            .map((round) {
              final options = [...round.options]..shuffle(random);
              return round.copyWith(options: options);
            })
            .toList(growable: false)
          ..shuffle(random);

    return rounds;
  }

  Future<void> _checkAnswer(String value) async {
    if (_isComplete || _revealAnswer) {
      return;
    }

    final audio = context.read<AudioSettingsService>();
    final round = _rounds[_index];

    if (value == round.answer) {
      audio.playSuccess();
      setState(() {
        _showCelebration = true;
        _revealAnswer = true;
      });
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) {
        return;
      }

      setState(() {
        _showCelebration = false;
        _revealAnswer = false;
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
      _rounds = _buildShuffledRounds();
      _index = 0;
      _isComplete = false;
      _showCelebration = false;
      _revealAnswer = false;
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
                Positioned.fill(
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final shadowSize = math
                                .min(
                                  constraints.maxWidth * 0.92,
                                  constraints.maxHeight * 0.92,
                                )
                                .clamp(340.0, 460.0);
                            final targetStyle = TextStyle(
                              fontSize: shadowSize * 0.82,
                              height: 1,
                            );

                            return Center(
                              child: Transform.translate(
                                offset: Offset(
                                  44 + round.shadowOffset.dx,
                                  round.shadowOffset.dy,
                                ),
                                child: SizedBox(
                                  width: shadowSize,
                                  height: shadowSize,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 220),
                                    child: _revealAnswer
                                        ? Center(
                                            key: const ValueKey('answer'),
                                            child: Text(
                                              round.targetEmoji,
                                              style: targetStyle,
                                            ),
                                          )
                                        : ColorFiltered(
                                            key: const ValueKey('shadow'),
                                            colorFilter: const ColorFilter.mode(
                                              Colors.black,
                                              BlendMode.srcIn,
                                            ),
                                            child: Center(
                                              child: Text(
                                                round.targetEmoji,
                                                style: targetStyle,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: round.options.map((option) {
                              final isLast = option == round.options.last;

                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: isLast ? 0 : 10,
                                ),
                                child: _ShadowOptionTile(
                                  emoji: option.emoji,
                                  onTap: () => _checkAnswer(option.label),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                BackButtonWidget(
                  onTap: () {
                    audio.playBack();
                    Navigator.of(context).pop();
                  },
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
    required this.targetEmoji,
    required this.answer,
    required this.options,
    this.shadowOffset = Offset.zero,
  });

  final String targetEmoji;
  final String answer;
  final List<_ShadowOption> options;
  final Offset shadowOffset;

  _ShadowRound copyWith({List<_ShadowOption>? options}) {
    return _ShadowRound(
      targetEmoji: targetEmoji,
      answer: answer,
      options: options ?? this.options,
      shadowOffset: shadowOffset,
    );
  }
}

class _ShadowOption {
  const _ShadowOption(this.label, this.emoji);

  final String label;
  final String emoji;
}

class _ShadowOptionTile extends StatefulWidget {
  const _ShadowOptionTile({required this.emoji, required this.onTap});

  final String emoji;
  final VoidCallback onTap;

  @override
  State<_ShadowOptionTile> createState() => _ShadowOptionTileState();
}

class _ShadowOptionTileState extends State<_ShadowOptionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF0F4FA), width: 1.6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x223A5D8B),
                blurRadius: 18,
                offset: Offset(0, 9),
              ),
            ],
          ),
          child: Center(
            child: SizedBox(
              width: 68,
              height: 68,
              child: FittedBox(
                fit: BoxFit.contain,
                child: Text(widget.emoji, style: const TextStyle(height: 1)),
              ),
            ),
          ),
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
