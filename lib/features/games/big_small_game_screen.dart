import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:provider/provider.dart';

class BigSmallGameScreen extends StatefulWidget {
  const BigSmallGameScreen({super.key});

  @override
  State<BigSmallGameScreen> createState() => _BigSmallGameScreenState();
}

class _BigSmallGameScreenState extends State<BigSmallGameScreen> {
  static const _pairs = [
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F69A}'),
      small: _SizeObjectData(emoji: '\u{1F697}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F418}'),
      small: _SizeObjectData(emoji: '\u{1F431}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F68C}'),
      small: _SizeObjectData(emoji: '\u{1F6B2}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F40B}'),
      small: _SizeObjectData(emoji: '\u{1F41F}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F3E0}'),
      small: _SizeObjectData(emoji: '\u{26FA}\u{FE0F}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{2708}\u{FE0F}'),
      small: _SizeObjectData(emoji: '\u{1F426}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F333}'),
      small: _SizeObjectData(emoji: '\u{1F33C}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{2600}\u{FE0F}'),
      small: _SizeObjectData(emoji: '\u{2B50}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F40A}'),
      small: _SizeObjectData(emoji: '\u{1F41F}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F43B}'),
      small: _SizeObjectData(emoji: '\u{1F42D}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F434}'),
      small: _SizeObjectData(emoji: '\u{1F34E}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F42E}'),
      small: _SizeObjectData(emoji: '\u{1F430}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F42F}'),
      small: _SizeObjectData(emoji: '\u{1F438}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F686}'),
      small: _SizeObjectData(emoji: '\u{1F6B2}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F6A2}'),
      small: _SizeObjectData(emoji: '\u{26F5}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F69C}'),
      small: _SizeObjectData(emoji: '\u{1F6B2}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F349}'),
      small: _SizeObjectData(emoji: '\u{1F352}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F383}'),
      small: _SizeObjectData(emoji: '\u{1F344}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{26F0}\u{FE0F}'),
      small: _SizeObjectData(emoji: '\u{26BD}'),
    ),
    _SizePair(
      big: _SizeObjectData(emoji: '\u{1F4BB}'),
      small: _SizeObjectData(emoji: '\u{1F4F1}'),
    ),
  ];

  final math.Random _random = math.Random();

  late List<_SizeRound> _rounds;
  int _index = 0;
  bool _bigOnLeft = true;
  _ChoiceSide? _selectedSide;
  bool _locked = false;
  bool _showCelebration = false;
  bool _isComplete = false;
  int _emojiPaintVersion = 0;

  _SizeRound get _round => _rounds[_index];

  @override
  void initState() {
    super.initState();
    _restartRounds();
  }

  void _restartRounds() {
    _rounds = _buildRounds();
    _index = 0;
    _selectedSide = null;
    _locked = false;
    _showCelebration = false;
    _isComplete = false;
    _prepareRound();
    _scheduleEmojiRepaints();
  }

  void _scheduleEmojiRepaints() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      for (final delay in const [
        Duration(milliseconds: 40),
        Duration(milliseconds: 160),
      ]) {
        await Future<void>.delayed(delay);
        if (!mounted) return;
        setState(() => _emojiPaintVersion++);
      }
    });
  }

  List<_SizeRound> _buildRounds() {
    final pairs = List<_SizePair>.of(_pairs)..shuffle(_random);
    return List<_SizeRound>.generate(pairs.length, (index) {
      return _SizeRound(
        pair: pairs[index],
        target: index.isEven ? _SizeTarget.big : _SizeTarget.small,
      );
    })..shuffle(_random);
  }

  void _prepareRound() {
    _bigOnLeft = _random.nextBool();
  }

  Future<void> _pick(_ChoiceSide side) async {
    if (_locked || _isComplete) return;

    final audio = context.read<AudioSettingsService>();
    final correct = _isCorrect(side);

    setState(() => _selectedSide = side);

    if (!correct) {
      audio.playError();
      await HapticFeedback.lightImpact();
      await Future<void>.delayed(const Duration(milliseconds: 330));
      if (mounted && !_locked) {
        setState(() => _selectedSide = null);
      }
      return;
    }

    audio.playSuccess();
    setState(() {
      _locked = true;
      _showCelebration = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 920));
    if (!mounted) return;

    setState(() {
      _selectedSide = null;
      _showCelebration = false;
      _locked = false;
      if (_index == _rounds.length - 1) {
        _isComplete = true;
      } else {
        _index++;
        _prepareRound();
        _emojiPaintVersion++;
      }
    });
  }

  bool _isCorrect(_ChoiceSide side) {
    final sideIsBig = side == _ChoiceSide.left ? _bigOnLeft : !_bigOnLeft;
    return _round.target == _SizeTarget.big ? sideIsBig : !sideIsBig;
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final selectedCorrect = _selectedSide != null && _isCorrect(_selectedSide!);

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                left: AppSizes.screenPadding,
                top: AppSizes.screenPadding,
                child: BackButtonWidget(
                  onTap: () {
                    audio.playBack();
                    Navigator.of(context).pop();
                  },
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 28, 28, 28),
                    child: Column(
                      children: [
                        _SizePrompt(target: _round.target),
                        const SizedBox(height: 6),
                        _LearningHint(
                          visible: selectedCorrect,
                          target: _round.target,
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: _SizeChoices(
                            pair: _round.pair,
                            bigOnLeft: _bigOnLeft,
                            selectedSide: _selectedSide,
                            isCorrect: _isCorrect,
                            onPick: _pick,
                            emojiPaintVersion: _emojiPaintVersion,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              CelebrationBurst(active: _showCelebration),
              if (_isComplete)
                _BigSmallCompleteOverlay(
                  onReplay: () {
                    audio.playTap();
                    setState(_restartRounds);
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
    );
  }
}

enum _SizeTarget { big, small }

enum _ChoiceSide { left, right }

class _SizeObjectData {
  const _SizeObjectData({required this.emoji});

  final String emoji;
}

class _SizePair {
  const _SizePair({required this.big, required this.small});

  final _SizeObjectData big;
  final _SizeObjectData small;
}

class _SizeRound {
  const _SizeRound({required this.pair, required this.target});

  final _SizePair pair;
  final _SizeTarget target;
}

class _SizePrompt extends StatelessWidget {
  const _SizePrompt({required this.target});

  final _SizeTarget target;

  @override
  Widget build(BuildContext context) {
    final word = target == _SizeTarget.big ? 'BUYUK' : 'KUCUK';
    final color = target == _SizeTarget.big
        ? const Color(0xFFFF9516)
        : const Color(0xFF4D96FF);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFF0F4FA), width: 1.6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x223A5D8B),
            blurRadius: 18,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            word,
            style: AppTextStyles.pageTitle.copyWith(
              color: color,
              fontSize: 36,
              height: 1,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'olani bul',
            style: AppTextStyles.cardTitle.copyWith(
              color: AppColors.ink,
              fontSize: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class _LearningHint extends StatelessWidget {
  const _LearningHint({required this.visible, required this.target});

  final bool visible;
  final _SizeTarget target;

  @override
  Widget build(BuildContext context) {
    final text = target == _SizeTarget.big
        ? 'BUYUK daha cok yer kaplar.'
        : 'KUCUK daha az yer kaplar.';

    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 160),
      child: SizedBox(
        height: 32,
        child: Center(
          child: Text(
            text,
            style: AppTextStyles.cardTitle.copyWith(
              color: AppColors.ink,
              fontSize: 20,
            ),
          ),
        ),
      ),
    );
  }
}

class _SizeChoices extends StatelessWidget {
  const _SizeChoices({
    required this.pair,
    required this.bigOnLeft,
    required this.selectedSide,
    required this.isCorrect,
    required this.onPick,
    required this.emojiPaintVersion,
  });

  final _SizePair pair;
  final bool bigOnLeft;
  final _ChoiceSide? selectedSide;
  final bool Function(_ChoiceSide side) isCorrect;
  final ValueChanged<_ChoiceSide> onPick;
  final int emojiPaintVersion;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final cardWidth = compact ? 230.0 : 300.0;
        final cardHeight = compact ? 250.0 : 310.0;
        final objectSize = compact ? 118.0 : 150.0;
        final gap = compact ? 22.0 : 44.0;
        final leftObject = bigOnLeft ? pair.big : pair.small;
        final rightObject = bigOnLeft ? pair.small : pair.big;

        return Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SizeOptionCard(
                object: leftObject,
                selected: selectedSide == _ChoiceSide.left,
                correct: isCorrect(_ChoiceSide.left),
                cardWidth: cardWidth,
                cardHeight: cardHeight,
                objectSize: objectSize,
                emojiPaintVersion: emojiPaintVersion,
                onTap: () => onPick(_ChoiceSide.left),
              ),
              SizedBox(width: gap),
              _SizeOptionCard(
                object: rightObject,
                selected: selectedSide == _ChoiceSide.right,
                correct: isCorrect(_ChoiceSide.right),
                cardWidth: cardWidth,
                cardHeight: cardHeight,
                objectSize: objectSize,
                emojiPaintVersion: emojiPaintVersion,
                onTap: () => onPick(_ChoiceSide.right),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SizeOptionCard extends StatelessWidget {
  const _SizeOptionCard({
    required this.object,
    required this.selected,
    required this.correct,
    required this.cardWidth,
    required this.cardHeight,
    required this.objectSize,
    required this.emojiPaintVersion,
    required this.onTap,
  });

  final _SizeObjectData object;
  final bool selected;
  final bool correct;
  final double cardWidth;
  final double cardHeight;
  final double objectSize;
  final int emojiPaintVersion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? (correct ? const Color(0xFF1EAD55) : const Color(0xFFE53935))
        : Colors.white;

    return GestureDetector(
      key: const ValueKey('big_small_option_card'),
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.04 : 1,
        duration: const Duration(milliseconds: 140),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: cardWidth,
          height: cardHeight,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: borderColor, width: selected ? 5 : 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x223A5D8B),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Center(
              child: _SizeObject(
                key: ValueKey('${object.emoji}-$emojiPaintVersion'),
                object: object,
                size: objectSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SizeObject extends StatelessWidget {
  const _SizeObject({super.key, required this.object, required this.size});

  final _SizeObjectData object;
  final double size;

  static const _emojiFontFallback = [
    'Segoe UI Emoji',
    'Apple Color Emoji',
    'Noto Color Emoji',
    'Twemoji Mozilla',
    'EmojiOne Color',
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(
          offset: Offset(0, size * 0.08),
          child: Opacity(
            opacity: 0.16,
            child: Text(
              object.emoji,
              style: TextStyle(
                fontSize: size * 1.04,
                fontFamilyFallback: _emojiFontFallback,
                height: 1,
              ),
            ),
          ),
        ),
        Text(
          object.emoji,
          style: TextStyle(
            fontSize: size,
            fontFamilyFallback: _emojiFontFallback,
            height: 1,
          ),
        ),
        Positioned(
          top: size * 0.18,
          left: size * 0.24,
          child: Container(
            width: size * 0.18,
            height: size * 0.08,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.48),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ],
    );
  }
}

class _BigSmallCompleteOverlay extends StatelessWidget {
  const _BigSmallCompleteOverlay({
    required this.onReplay,
    required this.onExit,
  });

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
                Text('Harika!', style: AppTextStyles.pageTitle),
                const SizedBox(height: 10),
                Text(
                  'Buyuk ve kucuk farkini cok guzel buldun.',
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
