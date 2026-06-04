import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:mini_kasif/shared/widgets/storybook_selection.dart';
import 'package:provider/provider.dart';

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key, this.rows = 2, this.columns = 4});

  final int rows;
  final int columns;

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  final Random _random = Random();

  late List<_MemoryCardModel> _cards;
  final List<int> _openedIndexes = [];
  bool _busy = false;
  bool _showCelebration = false;

  @override
  void initState() {
    super.initState();
    _setupGame();
  }

  void _setupGame() {
    final pairCount = (widget.rows * widget.columns) ~/ 2;
    final sourceIcons = <IconData>[
      Icons.calculate_rounded,
      Icons.abc_rounded,
      Icons.auto_awesome_rounded,
      Icons.sports_esports_rounded,
      Icons.pets_rounded,
      Icons.music_note_rounded,
      Icons.palette_rounded,
      Icons.rocket_launch_rounded,
      Icons.star_rounded,
      Icons.favorite_rounded,
      Icons.park_rounded,
      Icons.icecream_rounded,
    ];
    final selectedIcons = sourceIcons.take(pairCount).toList();
    final icons = [...selectedIcons, ...selectedIcons]..shuffle(_random);

    _cards = List.generate(
      icons.length,
      (index) => _MemoryCardModel(icon: icons[index]),
    );
    _openedIndexes.clear();
    _busy = false;
    _showCelebration = false;
  }

  Future<void> _onCardTapped(int index) async {
    final audio = context.read<AudioSettingsService>();

    if (_busy || _cards[index].isMatched || _cards[index].isVisible) {
      return;
    }

    audio.playTap();
    setState(() {
      _cards[index].isVisible = true;
      _openedIndexes.add(index);
    });

    if (_openedIndexes.length < 2) {
      return;
    }

    _busy = true;
    await Future.delayed(const Duration(milliseconds: 650));

    final first = _openedIndexes[0];
    final second = _openedIndexes[1];

    if (_cards[first].icon == _cards[second].icon) {
      _cards[first].isMatched = true;
      _cards[second].isMatched = true;
      audio.playSuccess();
      _triggerCelebration();
    } else {
      _cards[first].isVisible = false;
      _cards[second].isVisible = false;
      audio.playError();
    }

    _openedIndexes.clear();
    _busy = false;
    setState(() {});
  }

  Future<void> _triggerCelebration() async {
    setState(() => _showCelebration = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) {
      setState(() => _showCelebration = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final matchedCount = _cards.where((card) => card.isMatched).length ~/ 2;
    final totalPairs = (widget.rows * widget.columns) ~/ 2;
    final isComplete = matchedCount == totalPairs;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Stack(
              children: [
                Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: BackButtonWidget(
                            onTap: () {
                              audio.playBack();
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 72),
                          child: StorybookOutlinedTitle(
                            text: 'Kart Eslestirme',
                            size: 54,
                            outlineColor: Color(0xFFB05AE2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _ProgressPill(
                      label: 'Eslesen kartlar: $matchedCount / $totalPairs',
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final spacing = widget.columns >= 6 ? 16.0 : 18.0;
                          final gridMetrics = _gridMetrics(
                            availableWidth: min(constraints.maxWidth, 650),
                            availableHeight: constraints.maxHeight - 24,
                            spacing: spacing,
                          );

                          return Center(
                            child: _MemoryGrid(
                              cards: _cards,
                              columns: widget.columns,
                              spacing: gridMetrics.spacing,
                              cardSize: gridMetrics.cardSize,
                              gridWidth: gridMetrics.gridWidth,
                              gridHeight: gridMetrics.gridHeight,
                              onCardTapped: _onCardTapped,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                if (isComplete)
                  Positioned(
                    bottom: 8,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: FilledButton(
                        onPressed: () {
                          audio.playTap();
                          setState(_setupGame);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFB765E8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 26,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('Yeniden Oyna'),
                      ),
                    ),
                  ),
                CelebrationBurst(active: _showCelebration || isComplete),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _GridMetrics _gridMetrics({
    required double availableWidth,
    required double availableHeight,
    required double spacing,
  }) {
    final maxCardWidth =
        (availableWidth - (spacing * (widget.columns - 1))) / widget.columns;
    final maxCardHeight =
        (availableHeight - (spacing * (widget.rows - 1))) / widget.rows;
    final minimumSize = widget.rows * widget.columns > 8 ? 62.0 : 82.0;
    final cappedSize = widget.rows * widget.columns > 8 ? 110.0 : 138.0;
    final cardSize = max(
      minimumSize,
      min(cappedSize, min(maxCardWidth, maxCardHeight)),
    );

    return _GridMetrics(
      spacing: spacing,
      cardSize: cardSize,
      gridWidth: (cardSize * widget.columns) + (spacing * (widget.columns - 1)),
      gridHeight: (cardSize * widget.rows) + (spacing * (widget.rows - 1)),
    );
  }
}

class _MemoryGrid extends StatelessWidget {
  const _MemoryGrid({
    required this.cards,
    required this.columns,
    required this.spacing,
    required this.cardSize,
    required this.gridWidth,
    required this.gridHeight,
    required this.onCardTapped,
  });

  final List<_MemoryCardModel> cards;
  final int columns;
  final double spacing;
  final double cardSize;
  final double gridWidth;
  final double gridHeight;
  final ValueChanged<int> onCardTapped;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: gridWidth,
      height: gridHeight,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: cards.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          childAspectRatio: 1,
        ),
        itemBuilder: (context, index) {
          final card = cards[index];
          final radius = min(28.0, cardSize * 0.22);

          return GestureDetector(
            onTap: () => onCardTapped(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: card.isVisible || card.isMatched
                      ? const [Color(0xFFE4F7FB), Color(0xFFC9E9F7)]
                      : const [Color(0xFFA3CDEE), Color(0xFF86BAE9)],
                ),
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.68),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x334B78A8),
                    blurRadius: 16,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  if (card.isVisible || card.isMatched)
                    Positioned(
                      left: 10,
                      right: 10,
                      top: 10,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(radius - 8),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.28),
                              Colors.white.withValues(alpha: 0.08),
                            ],
                          ),
                        ),
                        child: SizedBox(height: cardSize * 0.42),
                      ),
                    ),
                  Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: card.isVisible || card.isMatched
                          ? Icon(
                              card.icon,
                              key: ValueKey(
                                'open-$index-${card.icon.codePoint}',
                              ),
                              size: cardSize * 0.38,
                              color: AppColors.ink,
                            )
                          : const SizedBox(key: ValueKey('closed')),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GridMetrics {
  const _GridMetrics({
    required this.spacing,
    required this.cardSize,
    required this.gridWidth,
    required this.gridHeight,
  });

  final double spacing;
  final double cardSize;
  final double gridWidth;
  final double gridHeight;
}

class _MemoryCardModel {
  _MemoryCardModel({required this.icon});

  final IconData icon;
  bool isVisible = false;
  bool isMatched = false;
}

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTextStyles.body(weight: FontWeight.w800),
      ),
    );
  }
}
