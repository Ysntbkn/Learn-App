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

class WordHuntScreen extends StatefulWidget {
  const WordHuntScreen({super.key});

  @override
  State<WordHuntScreen> createState() => _WordHuntScreenState();
}

class _WordHuntScreenState extends State<WordHuntScreen>
    with SingleTickerProviderStateMixin {
  static const _roundTemplates = [
    _WordRound(
      targetLetter: 'A',
      answer: 'ARABA',
      distractors: ['KEDI', 'TOP', 'EV', 'SUT', 'FIL', 'MUZ', 'KUS'],
    ),
    _WordRound(
      targetLetter: 'E',
      answer: 'ELMA',
      distractors: ['MUZ', 'ARI', 'TOP', 'KUS', 'FIL', 'BALON', 'AYI'],
    ),
    _WordRound(
      targetLetter: 'K',
      answer: 'KEDI',
      distractors: ['BALON', 'ELMA', 'AYI', 'TOP', 'MUZ', 'ARI', 'SUT'],
    ),
    _WordRound(
      targetLetter: 'M',
      answer: 'MUZ',
      distractors: ['KEDI', 'ARI', 'EV', 'TOP', 'BALON', 'KUS', 'FIL'],
    ),
    _WordRound(
      targetLetter: 'T',
      answer: 'TOP',
      distractors: ['ELMA', 'KEDI', 'ARI', 'EV', 'MUZ', 'BALON', 'KUS'],
    ),
    _WordRound(
      targetLetter: 'B',
      answer: 'BALON',
      distractors: ['KUS', 'ELMA', 'TOP', 'KEDI', 'ARI', 'MUZ', 'FIL'],
    ),
    _WordRound(
      targetLetter: 'S',
      answer: 'SUT',
      distractors: ['ARI', 'ELMA', 'TOP', 'EV', 'KEDI', 'MUZ', 'FIL'],
    ),
    _WordRound(
      targetLetter: 'R',
      answer: 'ARI',
      distractors: ['KEDI', 'TOP', 'EV', 'MUZ', 'SUT', 'FIL', 'BALON'],
    ),
    _WordRound(
      targetLetter: 'C',
      answer: 'CICEK',
      distractors: ['ARABA', 'ELMA', 'TOP', 'MUZ', 'BALON', 'AYI', 'SUT'],
    ),
    _WordRound(
      targetLetter: 'G',
      answer: 'GUNES',
      distractors: ['ARABA', 'ELMA', 'TOP', 'MUZ', 'BALON', 'KEDI', 'ARI'],
    ),
    _WordRound(
      targetLetter: 'P',
      answer: 'KITAP',
      distractors: ['ELMA', 'ARI', 'MUZ', 'EV', 'BALON', 'KUS', 'FIL'],
    ),
    _WordRound(
      targetLetter: 'F',
      answer: 'FIL',
      distractors: ['ARABA', 'KEDI', 'TOP', 'MUZ', 'SUT', 'ARI', 'EV'],
    ),
    _WordRound(
      targetLetter: 'V',
      answer: 'EV',
      distractors: ['ARABA', 'ELMA', 'KEDI', 'TOP', 'MUZ', 'SUT', 'ARI'],
    ),
    _WordRound(
      targetLetter: 'Y',
      answer: 'AYI',
      distractors: ['ELMA', 'KEDI', 'TOP', 'MUZ', 'SUT', 'ARI', 'BALON'],
    ),
    _WordRound(
      targetLetter: 'D',
      answer: 'DENIZ',
      distractors: ['ARABA', 'ELMA', 'TOP', 'MUZ', 'BALON', 'KUS', 'ARI'],
    ),
    _WordRound(
      targetLetter: 'Z',
      answer: 'YILDIZ',
      distractors: ['ARABA', 'ELMA', 'KEDI', 'TOP', 'BALON', 'KUS', 'ARI'],
    ),
    _WordRound(
      targetLetter: 'O',
      answer: 'OKUL',
      distractors: ['ARABA', 'ELMA', 'KEDI', 'MUZ', 'SUT', 'ARI', 'EV'],
    ),
    _WordRound(
      targetLetter: 'N',
      answer: 'NAR',
      distractors: ['ELMA', 'KEDI', 'TOP', 'MUZ', 'SUT', 'ARI', 'EV'],
    ),
    _WordRound(
      targetLetter: 'H',
      answer: 'HAVUC',
      distractors: ['ELMA', 'KEDI', 'TOP', 'MUZ', 'BALON', 'SUT', 'ARI'],
    ),
    _WordRound(
      targetLetter: 'L',
      answer: 'LAMBA',
      distractors: ['KEDI', 'TOP', 'MUZ', 'SUT', 'ARI', 'EV', 'KUS'],
    ),
  ];

  final math.Random _random = math.Random();

  late final AnimationController _floatController;
  late List<_WordRound> _rounds;
  late List<String> _options;
  late List<_FloatSpec> _floatSpecs;
  late List<int> _paintOrder;
  double _roundProgressOffset = 0;
  int _index = 0;
  String? _selectedWord;
  bool _showCelebration = false;
  bool _locked = false;
  bool _isComplete = false;

  _WordRound get _round => _rounds[_index];

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7200),
    )..repeat();
    _rounds = List<_WordRound>.of(_roundTemplates)..shuffle(_random);
    _prepareRound();
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  void _prepareRound() {
    _options = [_round.answer, ..._round.distractors]..shuffle(_random);
    _roundProgressOffset = _random.nextDouble();
    final anchors = _buildRoundAnchors(_options.length);
    final colorOffset = _random.nextInt(_balloonColors.length);
    final speedOffset = _random.nextInt(2);
    _paintOrder = List<int>.generate(_options.length, (index) => index)
      ..shuffle(_random);
    _moveAnswerBehindTopLayer();

    _floatSpecs = List<_FloatSpec>.generate(_options.length, (index) {
      final anchor = anchors[index];
      return _FloatSpec(
        xFactor: anchor.dx,
        yFactor: anchor.dy,
        phase: _random.nextDouble() * math.pi * 2,
        speed: 1.0 + ((index + speedOffset) % 2),
        sway: 9 + (_random.nextDouble() * 16),
        lift: 10 + (_random.nextDouble() * 18),
        tilt: 0.04 + (_random.nextDouble() * 0.07),
        sizeScale: 0.9 + (_random.nextDouble() * 0.16),
        color: _balloonColors[(index + colorOffset) % _balloonColors.length],
      );
    });
  }

  void _moveAnswerBehindTopLayer() {
    final answerIndex = _options.indexOf(_round.answer);
    final topLayerIndex = _paintOrder.length - 1;

    if (answerIndex < 0 ||
        _paintOrder.length < 2 ||
        _paintOrder[topLayerIndex] != answerIndex) {
      return;
    }

    final swapIndex = _random.nextInt(topLayerIndex);
    _paintOrder[topLayerIndex] = _paintOrder[swapIndex];
    _paintOrder[swapIndex] = answerIndex;
  }

  List<Offset> _buildRoundAnchors(int count) {
    const columns = 4;
    const rows = 2;
    final cells = List<int>.generate(columns * rows, (index) => index)
      ..shuffle(_random);

    return List<Offset>.generate(count, (index) {
      final cell = cells[index % cells.length];
      final column = cell % columns;
      final row = cell ~/ columns;
      final x = (column + 0.14 + (_random.nextDouble() * 0.56)) / columns;
      final y = (row + 0.12 + (_random.nextDouble() * 0.56)) / rows;

      return Offset(
        x.clamp(0.02, 0.88).toDouble(),
        y.clamp(0.02, 0.82).toDouble(),
      );
    }, growable: false);
  }

  Future<void> _pick(String word) async {
    if (_locked || _isComplete) return;

    final audio = context.read<AudioSettingsService>();
    setState(() => _selectedWord = word);

    if (word == _round.answer) {
      audio.playSuccess();
      setState(() {
        _locked = true;
        _showCelebration = true;
      });

      await Future<void>.delayed(const Duration(milliseconds: 760));
      if (!mounted) return;

      setState(() {
        _showCelebration = false;
        _selectedWord = null;
        _locked = false;
        if (_index == _rounds.length - 1) {
          _isComplete = true;
        } else {
          _index++;
          _prepareRound();
        }
      });
      return;
    }

    audio.playError();
    await HapticFeedback.lightImpact();
  }

  void _restartGame() {
    setState(() {
      _rounds = List<_WordRound>.of(_roundTemplates)..shuffle(_random);
      _index = 0;
      _selectedWord = null;
      _showCelebration = false;
      _locked = false;
      _isComplete = false;
      _prepareRound();
    });
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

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
                    padding: const EdgeInsets.fromLTRB(28, 24, 28, 26),
                    child: Column(
                      children: [
                        _TargetLetterCard(letter: _round.targetLetter),
                        const SizedBox(height: 8),
                        Expanded(
                          child: _FloatingWordField(
                            controller: _floatController,
                            options: _options,
                            specs: _floatSpecs,
                            paintOrder: _paintOrder,
                            progressOffset: _roundProgressOffset,
                            selectedWord: _selectedWord,
                            answer: _round.answer,
                            onPick: _pick,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              CelebrationBurst(active: _showCelebration),
              if (_isComplete)
                _WordHuntCompleteOverlay(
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
    );
  }
}

const _balloonColors = [
  Color(0xFFFFC5D1),
  Color(0xFFFFE08A),
  Color(0xFFB8E8FF),
  Color(0xFFCFF2B2),
  Color(0xFFD7CCFF),
  Color(0xFFFFC79F),
  Color(0xFFAEEBDF),
  Color(0xFFFFD6F0),
];

class _WordRound {
  const _WordRound({
    required this.targetLetter,
    required this.answer,
    required this.distractors,
  });

  final String targetLetter;
  final String answer;
  final List<String> distractors;
}

class _FloatSpec {
  const _FloatSpec({
    required this.xFactor,
    required this.yFactor,
    required this.phase,
    required this.speed,
    required this.sway,
    required this.lift,
    required this.tilt,
    required this.sizeScale,
    required this.color,
  });

  final double xFactor;
  final double yFactor;
  final double phase;
  final double speed;
  final double sway;
  final double lift;
  final double tilt;
  final double sizeScale;
  final Color color;
}

class _TargetLetterCard extends StatelessWidget {
  const _TargetLetterCard({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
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
            letter,
            style: AppTextStyles.pageTitle.copyWith(
              color: const Color(0xFFFF9516),
              fontSize: 42,
              height: 1,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'harfini bul',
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

class _FloatingWordField extends StatelessWidget {
  const _FloatingWordField({
    required this.controller,
    required this.options,
    required this.specs,
    required this.paintOrder,
    required this.progressOffset,
    required this.selectedWord,
    required this.answer,
    required this.onPick,
  });

  final AnimationController controller;
  final List<String> options;
  final List<_FloatSpec> specs;
  final List<int> paintOrder;
  final double progressOffset;
  final String? selectedWord;
  final String answer;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        final width = compact ? 108.0 : 140.0;
        final height = compact ? 82.0 : 98.0;

        return Stack(
          children: [
            for (final i in paintOrder)
              _FloatingWordBalloon(
                controller: controller,
                progressOffset: progressOffset,
                word: options[i],
                selected: selectedWord == options[i],
                correct: selectedWord == options[i] && options[i] == answer,
                spec: specs[i],
                width: width,
                height: height,
                fieldWidth: constraints.maxWidth,
                fieldHeight: constraints.maxHeight,
                onTap: () => onPick(options[i]),
              ),
          ],
        );
      },
    );
  }
}

class _FloatingWordBalloon extends StatelessWidget {
  const _FloatingWordBalloon({
    required this.controller,
    required this.progressOffset,
    required this.word,
    required this.selected,
    required this.correct,
    required this.spec,
    required this.width,
    required this.height,
    required this.fieldWidth,
    required this.fieldHeight,
    required this.onTap,
  });

  final AnimationController controller;
  final double progressOffset;
  final String word;
  final bool selected;
  final bool correct;
  final _FloatSpec spec;
  final double width;
  final double height;
  final double fieldWidth;
  final double fieldHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const stringHeight = 36.0;
    final scaledWidth = width * spec.sizeScale;
    final scaledHeight = height * spec.sizeScale;
    final totalHeight = scaledHeight + stringHeight;
    final horizontalRoom = math.max(0.0, fieldWidth - scaledWidth);
    final verticalRoom = math.max(0.0, fieldHeight - totalHeight);
    final travelX = math.min(spec.sway + 5, horizontalRoom / 2);
    final travelY = math.min(spec.lift + 5, verticalRoom / 2);
    final baseLeft = ((fieldWidth - scaledWidth) * spec.xFactor)
        .clamp(travelX, math.max(travelX, horizontalRoom - travelX))
        .toDouble();
    final baseTop = ((fieldHeight - totalHeight) * spec.yFactor)
        .clamp(travelY, math.max(travelY, verticalRoom - travelY))
        .toDouble();
    final borderColor = selected
        ? (correct ? const Color(0xFF1EAD55) : const Color(0xFFE53935))
        : Colors.white;
    final balloon = RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: correct
            ? _BalloonPopEffect(
                color: spec.color,
                borderColor: borderColor,
                word: word,
                width: scaledWidth,
                height: totalHeight,
                bodyHeight: scaledHeight,
              )
            : AnimatedScale(
                scale: selected ? 1.08 : 1,
                duration: const Duration(milliseconds: 140),
                child: _BalloonVisual(
                  color: spec.color,
                  borderColor: borderColor,
                  word: word,
                  width: scaledWidth,
                  height: totalHeight,
                  bodyHeight: scaledHeight,
                ),
              ),
      ),
    );

    return Positioned(
      left: baseLeft,
      top: baseTop,
      child: AnimatedBuilder(
        animation: controller,
        child: balloon,
        builder: (context, child) {
          final progress = (controller.value + progressOffset) % 1;
          final wave = (progress * math.pi * 2 * spec.speed) + spec.phase;
          final liftWave =
              (progress * math.pi * 2 * (spec.speed + 1)) +
              spec.phase +
              (math.pi / 3);
          final driftWave =
              (progress * math.pi * 2 * (spec.speed + 2)) +
              spec.phase +
              (math.pi / 5);
          final dx = (math.sin(wave) * spec.sway) + (math.sin(driftWave) * 4);
          final dy = (math.cos(liftWave) * spec.lift) + (math.sin(wave) * 5);
          final rotation = math.sin(driftWave) * spec.tilt;

          return Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.rotate(angle: rotation, child: child),
          );
        },
      ),
    );
  }
}

class _BalloonVisual extends StatelessWidget {
  const _BalloonVisual({
    required this.color,
    required this.borderColor,
    required this.word,
    required this.width,
    required this.height,
    required this.bodyHeight,
  });

  final Color color;
  final Color borderColor;
  final String word;
  final double width;
  final double height;
  final double bodyHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            size: Size(width, height),
            painter: _BalloonPainter(color: color, borderColor: borderColor),
          ),
          Positioned(
            top: bodyHeight * 0.19,
            left: width * 0.12,
            right: width * 0.12,
            height: bodyHeight * 0.50,
            child: Center(child: _BalloonWord(word: word)),
          ),
        ],
      ),
    );
  }
}

class _BalloonPopEffect extends StatelessWidget {
  const _BalloonPopEffect({
    required this.color,
    required this.borderColor,
    required this.word,
    required this.width,
    required this.height,
    required this.bodyHeight,
  });

  final Color color;
  final Color borderColor;
  final String word;
  final double width;
  final double height;
  final double bodyHeight;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, progress, child) {
        final inflate = progress < 0.28
            ? Curves.easeOutBack.transform((progress / 0.28).clamp(0.0, 1.0))
            : 1.0;
        final balloonFade = progress < 0.34
            ? (1.0 -
                  Curves.easeOut.transform((progress / 0.34).clamp(0.0, 1.0)))
            : 0.0;

        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              if (balloonFade > 0)
                Opacity(
                  opacity: balloonFade,
                  child: Transform.scale(
                    scale: 1 + (inflate * 0.22),
                    child: _BalloonVisual(
                      color: color,
                      borderColor: borderColor,
                      word: word,
                      width: width,
                      height: height,
                      bodyHeight: bodyHeight,
                    ),
                  ),
                ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _BalloonBurstPainter(
                    color: color,
                    progress: progress,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BalloonBurstPainter extends CustomPainter {
  const _BalloonBurstPainter({required this.color, required this.progress});

  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.08) return;

    final burstProgress = ((progress - 0.08) / 0.92).clamp(0.0, 1.0);
    final eased = Curves.easeOutCubic.transform(burstProgress);
    final fade = 1 - Curves.easeIn.transform(burstProgress);
    final center = Offset(size.width * 0.50, size.height * 0.34);
    final maxRadius = math.min(size.width, size.height) * 0.56;

    final fragmentPaint = Paint()
      ..color = color.withValues(alpha: 0.88 * fade)
      ..style = PaintingStyle.fill;
    final shinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.86 * fade)
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = Color.lerp(color, AppColors.ink, 0.24)!.withValues(alpha: fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 14; i++) {
      final angle = (-math.pi / 2) + (i * math.pi * 2 / 14);
      final radius = maxRadius * (0.36 + ((i % 4) * 0.08)) * eased;
      final offset = Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      final particleCenter = center + offset;
      final particleSize = size.width * (0.025 + ((i % 3) * 0.008));

      canvas.save();
      canvas.translate(particleCenter.dx, particleCenter.dy);
      canvas.rotate(angle + (eased * 1.4));
      final shard = Path()
        ..moveTo(0, -particleSize * 1.35)
        ..lineTo(particleSize * 0.9, particleSize * 0.55)
        ..lineTo(-particleSize * 0.85, particleSize * 0.72)
        ..close();
      canvas.drawPath(shard, i.isEven ? fragmentPaint : shinePaint);
      canvas.restore();
    }

    for (var i = 0; i < 8; i++) {
      final angle = (i * math.pi * 2 / 8) + (math.pi / 8);
      final start =
          center +
          Offset(
            math.cos(angle) * maxRadius * 0.12 * eased,
            math.sin(angle) * maxRadius * 0.12 * eased,
          );
      final end =
          center +
          Offset(
            math.cos(angle) *
                maxRadius *
                (0.46 + (i.isEven ? 0.08 : 0)) *
                eased,
            math.sin(angle) *
                maxRadius *
                (0.46 + (i.isEven ? 0.08 : 0)) *
                eased,
          );
      canvas.drawLine(start, end, strokePaint);
    }

    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;
    canvas.drawCircle(center, maxRadius * 0.42 * eased, ringPaint);
  }

  @override
  bool shouldRepaint(_BalloonBurstPainter oldDelegate) {
    return color != oldDelegate.color || progress != oldDelegate.progress;
  }
}

class _BalloonPainter extends CustomPainter {
  const _BalloonPainter({required this.color, required this.borderColor});

  final Color color;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bodyHeight = size.height - 36;
    final bodyRect = Rect.fromLTWH(
      size.width * 0.04,
      0,
      size.width * 0.92,
      bodyHeight * 0.88,
    );
    final bodyPath = Path()
      ..moveTo(size.width * 0.50, bodyRect.top)
      ..cubicTo(
        size.width * 0.88,
        bodyHeight * 0.02,
        size.width * 0.99,
        bodyHeight * 0.27,
        size.width * 0.94,
        bodyHeight * 0.52,
      )
      ..cubicTo(
        size.width * 0.90,
        bodyHeight * 0.78,
        size.width * 0.70,
        bodyHeight * 0.90,
        size.width * 0.56,
        bodyHeight * 0.92,
      )
      ..quadraticBezierTo(
        size.width * 0.52,
        bodyHeight * 0.99,
        size.width * 0.50,
        bodyHeight * 0.93,
      )
      ..quadraticBezierTo(
        size.width * 0.48,
        bodyHeight * 0.99,
        size.width * 0.44,
        bodyHeight * 0.92,
      )
      ..cubicTo(
        size.width * 0.30,
        bodyHeight * 0.90,
        size.width * 0.10,
        bodyHeight * 0.78,
        size.width * 0.06,
        bodyHeight * 0.52,
      )
      ..cubicTo(
        size.width * 0.01,
        bodyHeight * 0.27,
        size.width * 0.12,
        bodyHeight * 0.02,
        size.width * 0.50,
        bodyRect.top,
      )
      ..close();

    final shadowPaint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11);
    canvas.drawPath(bodyPath.shift(const Offset(0, 7)), shadowPaint);

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.48, -0.58),
        radius: 1.18,
        colors: [
          Colors.white.withValues(alpha: 0.86),
          color,
          Color.lerp(color, AppColors.ink, 0.16)!,
        ],
        stops: const [0.0, 0.38, 1.0],
      ).createShader(bodyRect);
    canvas.drawPath(bodyPath, bodyPaint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(bodyPath, borderPaint);

    final shinePaint = Paint()..color = Colors.white.withValues(alpha: 0.45);
    canvas.drawOval(
      Rect.fromLTWH(
        size.width * 0.27,
        bodyHeight * 0.16,
        size.width * 0.18,
        bodyHeight * 0.22,
      ),
      shinePaint,
    );

    final knotPath = Path()
      ..moveTo(size.width * 0.44, bodyHeight * 0.88)
      ..lineTo(size.width * 0.56, bodyHeight * 0.88)
      ..lineTo(size.width * 0.61, bodyHeight * 1.03)
      ..quadraticBezierTo(
        size.width * 0.50,
        bodyHeight * 1.09,
        size.width * 0.39,
        bodyHeight * 1.03,
      )
      ..close();
    final knotPaint = Paint()..color = Color.lerp(color, AppColors.ink, 0.11)!;
    canvas.drawPath(knotPath, knotPaint);
    canvas.drawPath(
      knotPath,
      Paint()
        ..color = borderColor.withValues(alpha: 0.82)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final stringPaint = Paint()
      ..color = AppColors.softInk.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final stringPath = Path()
      ..moveTo(size.width * 0.50, bodyHeight * 1.04)
      ..cubicTo(
        size.width * 0.42,
        bodyHeight * 1.15,
        size.width * 0.58,
        bodyHeight * 1.23,
        size.width * 0.48,
        size.height - 2,
      );
    canvas.drawPath(stringPath, stringPaint);
  }

  @override
  bool shouldRepaint(_BalloonPainter oldDelegate) {
    return color != oldDelegate.color || borderColor != oldDelegate.borderColor;
  }
}

class _BalloonWord extends StatelessWidget {
  const _BalloonWord({required this.word});

  final String word;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        word,
        textAlign: TextAlign.center,
        style: AppTextStyles.cardTitle.copyWith(
          color: AppColors.ink,
          fontSize: 30,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}

class _WordHuntCompleteOverlay extends StatelessWidget {
  const _WordHuntCompleteOverlay({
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
                  'Tum harfleri dogru kelimelerde buldun.',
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
