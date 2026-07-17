import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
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
  static const List<List<String>> _emojiDecks = [
    ['🚗', '🚌', '🚂', '🚀', '🚲', '🚜', '🏍️', '✈️', '🚢', '🚁'],
    ['🐶', '🐱', '🦁', '🐼', '🐸', '🐵', '🐰', '🐨', '🦊', '🐯'],
    ['🍎', '🍌', '🍇', '🍉', '🍓', '🍍', '🍒', '🥝', '🍊', '🥥'],
    ['⚽', '🏀', '🏈', '🎾', '🏐', '⚾', '🥎', '🎱', '🏓', '🏸'],
    ['🌞', '🌈', '⭐', '☁️', '🌙', '❄️', '⚡', '🔥', '🌊', '🌪️'],
    ['🎸', '🎹', '🥁', '🎺', '🎻', '🎷', '🪘', '🎤', '🎧', '🎼'],
    ['🧩', '🎲', '🪀', '🧸', '🎯', '🎳', '🛝', '🎮', '🪁', '♟️'],
    ['🍕', '🍔', '🍟', '🌭', '🍿', '🧁', '🍩', '🍪', '🍭', '🍦'],
    ['🌷', '🌻', '🌵', '🌴', '🍀', '🌺', '🪻', '🌹', '🌼', '🌸'],
    ['👑', '🎒', '🕶️', '⌚', '🎈', '🎁', '💎', '🪄', '🧠', '📚'],
  ];

  late List<_MemoryCardModel> _cards;
  final List<int> _openedIndexes = [];
  Timer? _timer;
  bool _busy = false;
  bool _showCelebration = false;
  int _elapsedSeconds = 0;
  int _score = 0;
  int _currentDeckIndex = -1;

  @override
  void initState() {
    super.initState();
    _setupGame();
  }

  void _setupGame() {
    final pairCount = (widget.rows * widget.columns) ~/ 2;
    _currentDeckIndex = _nextDeckIndex();
    final sourceDeck = _emojiDecks[_currentDeckIndex];
    final selectedEmojis = sourceDeck.take(pairCount).toList();
    final emojis = [...selectedEmojis, ...selectedEmojis]..shuffle(_random);

    _cards = List.generate(
      emojis.length,
      (index) => _MemoryCardModel(emoji: emojis[index]),
    );
    _openedIndexes.clear();
    _busy = false;
    _showCelebration = false;
    _elapsedSeconds = 0;
    _score = 0;
    _startTimer();
  }

  int _nextDeckIndex() {
    if (_emojiDecks.length <= 1) {
      return 0;
    }

    var nextIndex = _random.nextInt(_emojiDecks.length);
    while (nextIndex == _currentDeckIndex) {
      nextIndex = _random.nextInt(_emojiDecks.length);
    }
    return nextIndex;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _elapsedSeconds++;
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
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

    if (_cards[first].emoji == _cards[second].emoji) {
      _cards[first].isMatched = true;
      _cards[second].isMatched = true;
      _score += 100;
      audio.playSuccess();
      _triggerCelebration();
    } else {
      _cards[first].isVisible = false;
      _cards[second].isVisible = false;
      audio.playError();
    }

    _openedIndexes.clear();
    _busy = false;
    if (_cards.every((card) => card.isMatched)) {
      _stopTimer();
    }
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
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final totalPairs = (widget.rows * widget.columns) ~/ 2;
    final isComplete =
        _cards.where((card) => card.isMatched).length ~/ 2 == totalPairs;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Stack(
              children: [
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final spacing = widget.columns >= 6 ? 16.0 : 18.0;
                      final gridMetrics = _gridMetrics(
                        availableWidth: min(constraints.maxWidth, 600),
                        availableHeight: constraints.maxHeight - 12,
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BackButtonWidget(
                      onTap: () {
                        audio.playBack();
                        Navigator.of(context).pop();
                      },
                    ),
                    const Spacer(),
                    _MemoryStatusBoard(
                      elapsedSeconds: _elapsedSeconds,
                      score: _score,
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
    final isSixColumnMode = widget.columns >= 6;
    final minimumSize = isSixColumnMode ? 52.0 : 76.0;
    final cappedSize = isSixColumnMode ? 90.0 : 124.0;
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

String _formatElapsed(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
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
          final isOpen = card.isVisible || card.isMatched;

          return GestureDetector(
            onTap: () => onCardTapped(index),
            child: _MemoryFlipTile(
              radius: radius,
              cardSize: cardSize,
              isOpen: isOpen,
              emoji: card.emoji,
            ),
          );
        },
      ),
    );
  }
}

class _MemoryFlipTile extends StatelessWidget {
  const _MemoryFlipTile({
    required this.radius,
    required this.cardSize,
    required this.isOpen,
    required this.emoji,
  });

  final double radius;
  final double cardSize;
  final bool isOpen;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: isOpen ? 1 : 0),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeInOutCubic,
      builder: (context, value, child) {
        final angle = value * pi;
        final showFront = angle >= pi / 2;
        final transform = Matrix4.identity()
          ..setEntry(3, 2, 0.0012)
          ..rotateY(angle);

        return Transform(
          alignment: Alignment.center,
          transform: transform,
          child: showFront
              ? Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY(pi),
                  child: _MemoryCardFace(
                    radius: radius,
                    cardSize: cardSize,
                    isFront: true,
                    emoji: emoji,
                  ),
                )
              : _MemoryCardFace(
                  radius: radius,
                  cardSize: cardSize,
                  isFront: false,
                ),
        );
      },
    );
  }
}

class _MemoryCardFace extends StatelessWidget {
  const _MemoryCardFace({
    required this.radius,
    required this.cardSize,
    required this.isFront,
    this.emoji,
  });

  final double radius;
  final double cardSize;
  final bool isFront;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isFront
              ? const [Color(0xFFE8F8FF), Color(0xFFCBEAF8)]
              : const [Color(0xFFA3CDEE), Color(0xFF86BAE9)],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.7),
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
          if (isFront)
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
                      Colors.white.withValues(alpha: 0.32),
                      Colors.white.withValues(alpha: 0.1),
                    ],
                  ),
                ),
                child: SizedBox(height: cardSize * 0.42),
              ),
            )
          else
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(cardSize * 0.18),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius - 6),
                    color: Colors.white.withValues(alpha: 0.16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.24),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '?',
                      style: TextStyle(
                        fontSize: cardSize * 0.34,
                        fontWeight: FontWeight.w900,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (isFront)
            Center(
              child: Text(
                emoji ?? '',
                style: TextStyle(fontSize: cardSize * 0.42, height: 1),
              ),
            ),
        ],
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
  _MemoryCardModel({required this.emoji});

  final String emoji;
  bool isVisible = false;
  bool isMatched = false;
}

class _MemoryStatusBoard extends StatelessWidget {
  const _MemoryStatusBoard({required this.elapsedSeconds, required this.score});

  final int elapsedSeconds;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _StatusPill(title: 'Saniye', value: _formatElapsed(elapsedSeconds)),
        const SizedBox(height: 8),
        _StatusPill(title: 'Skor', value: score.toString()),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x223A5D8B),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: AppTextStyles.body(
              size: 11,
              weight: FontWeight.w700,
            ).copyWith(color: const Color(0xFF7A8796)),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.pageTitle.copyWith(
              fontSize: 17,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
