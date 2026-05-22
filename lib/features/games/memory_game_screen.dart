import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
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
  int _attempts = 0;
  int _score = 0;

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
    _attempts = 0;
    _score = 0;
  }

  Future<void> _onCardTapped(int index) async {
    final audio = context.read<AudioSettingsService>();

    if (_busy || _cards[index].isMatched || _cards[index].isVisible) return;

    audio.playTap();
    setState(() {
      _cards[index].isVisible = true;
      _openedIndexes.add(index);
    });

    if (_openedIndexes.length < 2) return;

    _busy = true;
    _attempts += 1;
    await Future.delayed(const Duration(milliseconds: 650));

    final first = _openedIndexes[0];
    final second = _openedIndexes[1];

    if (_cards[first].icon == _cards[second].icon) {
      _cards[first].isMatched = true;
      _cards[second].isMatched = true;
      _score += 25;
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
    final screenSize = MediaQuery.sizeOf(context);
    final isLandscape = screenSize.width > screenSize.height;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Stack(
              children: [
                Column(
                  children: [
                    TopBar(
                      title: 'Kart E\u015fle\u015ftirme',
                      subtitle: null,
                      showBack: true,
                      centerTitle: true,
                      titleStyle: AppTextStyles.heroTitle.copyWith(
                        fontSize: isLandscape ? 28 : 24,
                        color: const Color(0xFFE471E0),
                      ),
                      onBackTap: () {
                        audio.playTap();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          const gridSpacing = 14.0;
                          final denseBoard =
                              constraints.maxHeight < 420 ||
                              (widget.rows >= 3 && constraints.maxHeight < 520);
                          final useVerticalLayout =
                              constraints.maxWidth < 760 ||
                              constraints.maxHeight < 420 ||
                              (widget.rows >= 3 && constraints.maxHeight < 560);

                          if (useVerticalLayout) {
                            final boardHeight = denseBoard ? 176.0 : 206.0;
                            final contentGap = denseBoard ? 12.0 : 16.0;
                            final availableGridHeight = max(
                              160.0,
                              constraints.maxHeight - boardHeight - contentGap,
                            );
                            final gridMetrics = _gridMetrics(
                              availableWidth: constraints.maxWidth,
                              availableHeight: availableGridHeight,
                              spacing: gridSpacing,
                            );

                            return Column(
                              children: [
                                SizedBox(
                                  height: boardHeight,
                                  child: _ScoreBoard(
                                    score: _score,
                                    attempts: _attempts,
                                    matchedCount: matchedCount,
                                    totalPairs: totalPairs,
                                    isComplete: isComplete,
                                    onRestart: () {
                                      audio.playTap();
                                      setState(_setupGame);
                                    },
                                  ),
                                ),
                                SizedBox(height: contentGap),
                                Expanded(
                                  child: Center(
                                    child: _MemoryGrid(
                                      cards: _cards,
                                      columns: widget.columns,
                                      spacing: gridSpacing,
                                      cardSize: gridMetrics.cardSize,
                                      gridWidth: gridMetrics.gridWidth,
                                      gridHeight: gridMetrics.gridHeight,
                                      onCardTapped: _onCardTapped,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }

                          final boardWidth = denseBoard ? 150.0 : 170.0;
                          final contentGap = denseBoard ? 12.0 : 18.0;
                          final usableGridWidth =
                              constraints.maxWidth - boardWidth - contentGap;
                          final gridMetrics = _gridMetrics(
                            availableWidth: usableGridWidth,
                            availableHeight: constraints.maxHeight,
                            spacing: gridSpacing,
                          );

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: boardWidth,
                                child: _ScoreBoard(
                                  score: _score,
                                  attempts: _attempts,
                                  matchedCount: matchedCount,
                                  totalPairs: totalPairs,
                                  isComplete: isComplete,
                                  onRestart: () {
                                    audio.playTap();
                                    setState(_setupGame);
                                  },
                                ),
                              ),
                              SizedBox(width: contentGap),
                              Expanded(
                                child: Center(
                                  child: _MemoryGrid(
                                    cards: _cards,
                                    columns: widget.columns,
                                    spacing: gridSpacing,
                                    cardSize: gridMetrics.cardSize,
                                    gridWidth: gridMetrics.gridWidth,
                                    gridHeight: gridMetrics.gridHeight,
                                    onCardTapped: _onCardTapped,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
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
    final minimumSize = widget.rows * widget.columns > 8 ? 32.0 : 40.0;
    final cardSize = max(minimumSize, min(maxCardWidth, maxCardHeight));

    return _GridMetrics(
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
          final radius = min(24.0, cardSize * 0.24);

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
                      ? const [Color(0xFFF6F7FF), Color(0xFFBEDCFF)]
                      : const [Color(0xFFBFE6FF), Color(0xFF8FCAFF)],
                ),
                borderRadius: BorderRadius.circular(radius),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 18,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: card.isVisible || card.isMatched
                      ? Icon(
                          card.icon,
                          key: ValueKey('open-$index-${card.icon.codePoint}'),
                          size: cardSize * 0.34,
                          color: AppColors.ink,
                        )
                      : const SizedBox(key: ValueKey('closed')),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ScoreBoard extends StatelessWidget {
  const _ScoreBoard({
    required this.score,
    required this.attempts,
    required this.matchedCount,
    required this.totalPairs,
    required this.isComplete,
    required this.onRestart,
  });

  final int score;
  final int attempts;
  final int matchedCount;
  final int totalPairs;
  final bool isComplete;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 360;
        final ultraCompact = constraints.maxHeight < 260;
        final verticalPadding = ultraCompact
            ? 6.0
            : compact
            ? 8.0
            : 12.0;

        return Container(
          padding: EdgeInsets.fromLTRB(
            ultraCompact
                ? 10
                : compact
                ? 12
                : 16,
            ultraCompact
                ? 10
                : compact
                ? 12
                : 18,
            ultraCompact
                ? 10
                : compact
                ? 12
                : 16,
            ultraCompact
                ? 10
                : compact
                ? 12
                : 16,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF7FE), Color(0xFFEFD8FF)],
            ),
            borderRadius: BorderRadius.circular(compact ? 22 : 28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x332A5C7A),
                blurRadius: 18,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Skor Board',
                  style: AppTextStyles.pageTitle.copyWith(
                    fontSize: ultraCompact
                        ? 16
                        : compact
                        ? 20
                        : 24,
                    color: const Color(0xFF8E45C5),
                  ),
                ),
                SizedBox(height: verticalPadding),
                _BoardStat(
                  label: 'Skor',
                  value: '$score',
                  compact: compact,
                  ultraCompact: ultraCompact,
                ),
                SizedBox(height: verticalPadding),
                _BoardStat(
                  label: 'E\u015fle\u015fen',
                  value: '$matchedCount/$totalPairs',
                  compact: compact,
                  ultraCompact: ultraCompact,
                ),
                SizedBox(height: verticalPadding),
                _BoardStat(
                  label: 'Deneme',
                  value: '$attempts',
                  compact: compact,
                  ultraCompact: ultraCompact,
                ),
                SizedBox(height: verticalPadding),
                Text(
                  isComplete ? 'Hepsi tamam!' : 'Kartlari eslestir.',
                  style: AppTextStyles.body(
                    size: ultraCompact
                        ? 10
                        : compact
                        ? 12
                        : 14,
                    weight: FontWeight.w700,
                    color: const Color(0xFF5A3B75),
                  ),
                ),
                SizedBox(height: verticalPadding),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onRestart,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFB765E8),
                      padding: EdgeInsets.symmetric(
                        vertical: ultraCompact
                            ? 7
                            : compact
                            ? 9
                            : 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          ultraCompact
                              ? 12
                              : compact
                              ? 14
                              : 18,
                        ),
                      ),
                    ),
                    child: Text(
                      'Yeniden Oyna',
                      style: AppTextStyles.body(
                        size: ultraCompact
                            ? 10
                            : compact
                            ? 12
                            : 14,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BoardStat extends StatelessWidget {
  const _BoardStat({
    required this.label,
    required this.value,
    required this.compact,
    required this.ultraCompact,
  });

  final String label;
  final String value;
  final bool compact;
  final bool ultraCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: ultraCompact
            ? 8
            : compact
            ? 10
            : 14,
        vertical: ultraCompact
            ? 6
            : compact
            ? 8
            : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(
          ultraCompact
              ? 12
              : compact
              ? 14
              : 18,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.body(
              size: ultraCompact
                  ? 9
                  : compact
                  ? 10
                  : 12,
              weight: FontWeight.w700,
              color: const Color(0xFF8D6AA8),
            ),
          ),
          SizedBox(
            height: ultraCompact
                ? 0
                : compact
                ? 0
                : 2,
          ),
          Text(
            value,
            style: AppTextStyles.pageTitle.copyWith(
              fontSize: ultraCompact
                  ? 15
                  : compact
                  ? 18
                  : 22,
              color: const Color(0xFF2A355A),
            ),
          ),
        ],
      ),
    );
  }
}

class _GridMetrics {
  const _GridMetrics({
    required this.cardSize,
    required this.gridWidth,
    required this.gridHeight,
  });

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
