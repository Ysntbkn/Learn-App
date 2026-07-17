import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:provider/provider.dart';

class MissingLetterScreen extends StatefulWidget {
  const MissingLetterScreen({super.key});

  @override
  State<MissingLetterScreen> createState() => _MissingLetterScreenState();
}

class _MissingLetterScreenState extends State<MissingLetterScreen> {
  static const _rounds = [
    _LetterRound(
      emoji: '\u{1F426}',
      word: 'KU\u015e',
      missingIndex: 1,
      options: ['U', 'B', 'L'],
    ),
    _LetterRound(
      emoji: '\u{1F339}',
      word: 'G\u00dcL',
      missingIndex: 1,
      options: ['\u00dc', 'A', 'O'],
    ),
    _LetterRound(
      emoji: '\u{1F9F8}',
      word: 'AYI',
      missingIndex: 1,
      options: ['Y', 'K', 'M'],
    ),
    _LetterRound(
      emoji: '\u{1F431}',
      word: 'KED\u0130',
      missingIndex: 1,
      options: ['E', 'A', 'O'],
    ),
    _LetterRound(
      emoji: '\u{1F436}',
      word: 'K\u00d6PEK',
      missingIndex: 1,
      options: ['\u00d6', 'U', 'A'],
    ),
    _LetterRound(
      emoji: '\u{1F41F}',
      word: 'BALIK',
      missingIndex: 2,
      options: ['L', 'R', 'T'],
    ),
    _LetterRound(
      emoji: '\u{1F34E}',
      word: 'ELMA',
      missingIndex: 0,
      options: ['E', 'A', 'O'],
    ),
    _LetterRound(
      emoji: '\u{1F34C}',
      word: 'MUZ',
      missingIndex: 1,
      options: ['U', 'I', 'A'],
    ),
    _LetterRound(
      emoji: '\u{1F353}',
      word: '\u00c7\u0130LEK',
      missingIndex: 0,
      options: ['\u00c7', 'C', 'S'],
    ),
    _LetterRound(
      emoji: '\u{1F697}',
      word: 'ARABA',
      missingIndex: 2,
      options: ['A', 'E', 'I'],
    ),
    _LetterRound(
      emoji: '\u{1F3E0}',
      word: 'EV',
      missingIndex: 1,
      options: ['V', 'L', 'N'],
    ),
    _LetterRound(
      emoji: '\u{2600}\u{FE0F}',
      word: 'G\u00dcNE\u015e',
      missingIndex: 1,
      options: ['\u00dc', 'U', 'I'],
    ),
    _LetterRound(
      emoji: '\u{1F319}',
      word: 'AY',
      missingIndex: 1,
      options: ['Y', 'V', 'L'],
    ),
    _LetterRound(
      emoji: '\u{2B50}',
      word: 'YILDIZ',
      missingIndex: 1,
      options: ['I', 'A', 'O'],
    ),
    _LetterRound(
      emoji: '\u{1F3C0}',
      word: 'TOP',
      missingIndex: 1,
      options: ['O', 'A', 'E'],
    ),
    _LetterRound(
      emoji: '\u{1F4DA}',
      word: 'K\u0130TAP',
      missingIndex: 1,
      options: ['\u0130', 'I', 'E'],
    ),
    _LetterRound(
      emoji: '\u{1F338}',
      word: '\u00c7\u0130\u00c7EK',
      missingIndex: 2,
      options: ['\u00c7', 'S', 'K'],
    ),
    _LetterRound(
      emoji: '\u{1F410}',
      word: 'KE\u00c7\u0130',
      missingIndex: 2,
      options: ['\u00c7', 'C', 'S'],
    ),
  ];

  final math.Random _random = math.Random();

  late List<int> _roundOrder;
  late List<String> _currentOptions;
  int _roundPosition = 0;
  String? _selected;
  final Set<int> _filledMissingIndices = <int>{};
  bool _showCelebration = false;
  bool _showSolvedWord = false;

  _LetterRound get _round => _rounds[_roundOrder[_roundPosition]];
  int get _activeMissingIndex => _round.missingIndices.firstWhere(
    (index) => !_filledMissingIndices.contains(index),
    orElse: () => _round.missingIndices.first,
  );
  String get _currentAnswer => _round.letterAt(_activeMissingIndex);

  @override
  void initState() {
    super.initState();
    _roundOrder = List<int>.generate(_rounds.length, (index) => index)
      ..shuffle(_random);
    _currentOptions = _shuffledOptionsFor(_round, _currentAnswer);
  }

  Future<void> _pick(String value) async {
    if (_showSolvedWord) return;

    final audio = context.read<AudioSettingsService>();
    setState(() => _selected = value);

    if (value == _currentAnswer) {
      audio.playSuccess();
      final completedIndex = _activeMissingIndex;
      setState(() {
        _filledMissingIndices.add(completedIndex);
        _showCelebration = true;
      });

      final roundComplete = _round.missingIndices.every(
        _filledMissingIndices.contains,
      );
      if (!roundComplete) {
        await Future<void>.delayed(const Duration(milliseconds: 360));
        if (!mounted) return;
        setState(() {
          _selected = null;
          _showCelebration = false;
          _currentOptions = _shuffledOptionsFor(_round, _currentAnswer);
        });
        return;
      }

      setState(() => _showSolvedWord = true);
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;

      setState(() {
        _advanceRound();
        _selected = null;
        _filledMissingIndices.clear();
        _showCelebration = false;
        _showSolvedWord = false;
      });
      return;
    }

    audio.playError();
    await HapticFeedback.lightImpact();
  }

  void _advanceRound() {
    _roundPosition++;
    if (_roundPosition >= _roundOrder.length) {
      _roundOrder.shuffle(_random);
      _roundPosition = 0;
    }
    _filledMissingIndices.clear();
    _currentOptions = _shuffledOptionsFor(_round, _currentAnswer);
  }

  List<String> _shuffledOptionsFor(_LetterRound round, String answer) {
    const distractors = [
      'A',
      'E',
      'I',
      '\u0130',
      'O',
      '\u00d6',
      'U',
      '\u00dc',
      'B',
      'K',
      'L',
      'M',
      'R',
      'S',
      'T',
      'Y',
      'Z',
      '\u00c7',
      '\u015e',
    ];
    final options = <String>[answer];
    for (final option in [...round.options, ...distractors]) {
      if (option != answer && !options.contains(option)) {
        options.add(option);
      }
      if (options.length == 3) break;
    }
    options.shuffle(_random);
    return options;
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      backgroundColor: const Color(0xFFEFEFEF),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: _MissingLetterBoard(
                round: _round,
                options: _currentOptions,
                activeAnswer: _currentAnswer,
                filledMissingIndices: _filledMissingIndices,
                showSolvedWord: _showSolvedWord,
                selected: _selected,
                onPick: _pick,
              ),
            ),
            Positioned(
              left: 10,
              top: 12,
              child: BackButtonWidget(
                onTap: () {
                  audio.playBack();
                  Navigator.of(context).pop();
                },
              ),
            ),
            CelebrationBurst(active: _showCelebration),
          ],
        ),
      ),
    );
  }
}

class _LetterRound {
  const _LetterRound({
    required this.emoji,
    required this.word,
    required this.missingIndex,
    required this.options,
  });

  final String emoji;
  final String word;
  final int missingIndex;
  final List<String> options;

  List<int> get missingIndices {
    final length = word.characters.length;
    if (length < 5) return [missingIndex];

    final secondIndex = _secondMissingIndex(length);
    final indices = [missingIndex, secondIndex]..sort();
    return indices;
  }

  String letterAt(int index) => word.characters.elementAt(index);

  int _secondMissingIndex(int length) {
    final preferred = length >= 5 ? 3 : length - 1;
    if (preferred != missingIndex && preferred < length) return preferred;
    final fallback = missingIndex == 1 ? length - 2 : 1;
    if (fallback >= 0 && fallback < length && fallback != missingIndex) {
      return fallback;
    }
    return (missingIndex + 1) % length;
  }
}

class _MissingLetterBoard extends StatelessWidget {
  const _MissingLetterBoard({
    required this.round,
    required this.options,
    required this.activeAnswer,
    required this.filledMissingIndices,
    required this.showSolvedWord,
    required this.selected,
    required this.onPick,
  });

  final _LetterRound round;
  final List<String> options;
  final String activeAnswer;
  final Set<int> filledMissingIndices;
  final bool showSolvedWord;
  final String? selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 760;
        if (isCompact) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: SizedBox(
                  width: 230,
                  height: 200,
                  child: _PromptEmoji(emoji: round.emoji),
                ),
              ),
              const SizedBox(height: 26),
              _WordText(
                round: round,
                filledMissingIndices: filledMissingIndices,
                showSolvedWord: showSolvedWord,
                fontSize: 50,
              ),
              const SizedBox(height: 34),
              SizedBox(
                width: 310,
                child: _Options(
                  answer: activeAnswer,
                  options: options,
                  selected: selected,
                  onPick: onPick,
                  maxTileWidth: 82,
                ),
              ),
            ],
          );
        }

        final boardWidth = (constraints.maxWidth * 0.82).clamp(900.0, 1360.0);
        final boardHeight = (constraints.maxHeight * 0.8).clamp(420.0, 580.0);

        return Center(
          child: SizedBox(
            width: boardWidth,
            height: boardHeight,
            child: Row(
              children: [
                Expanded(
                  flex: 44,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 54),
                      child: SizedBox(
                        width: 480,
                        height: 380,
                        child: _PromptEmoji(emoji: round.emoji),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 56,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: boardHeight * 0.25,
                        child: _WordText(
                          round: round,
                          filledMissingIndices: filledMissingIndices,
                          showSolvedWord: showSolvedWord,
                          fontSize: 68,
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 22,
                        child: _Options(
                          answer: activeAnswer,
                          options: options,
                          selected: selected,
                          onPick: onPick,
                          maxTileWidth: 94,
                        ),
                      ),
                    ],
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

class _PromptEmoji extends StatelessWidget {
  const _PromptEmoji({required this.emoji});

  final String emoji;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: Text(
        emoji,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 220, height: 1),
      ),
    );
  }
}

class _WordText extends StatelessWidget {
  const _WordText({
    required this.round,
    required this.filledMissingIndices,
    required this.showSolvedWord,
    required this.fontSize,
  });

  final _LetterRound round;
  final Set<int> filledMissingIndices;
  final bool showSolvedWord;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: showSolvedWord
          ? _SolvedWord(text: round.word, fontSize: fontSize)
          : _MaskedWord(
              round: round,
              filledMissingIndices: filledMissingIndices,
              fontSize: fontSize,
            ),
    );
  }
}

class _MaskedWord extends StatelessWidget {
  const _MaskedWord({
    required this.round,
    required this.filledMissingIndices,
    required this.fontSize,
  });

  final _LetterRound round;
  final Set<int> filledMissingIndices;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final gap = fontSize * 0.22;
    final letters = round.word.characters.toList();

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < letters.length; i++) ...[
          if (round.missingIndices.contains(i) &&
              !filledMissingIndices.contains(i))
            _MissingLetterSlot(fontSize: fontSize)
          else
            _WordGlyph(letters[i], fontSize: fontSize),
          if (i != letters.length - 1) SizedBox(width: gap),
        ],
      ],
    );
  }
}

class _SolvedWord extends StatelessWidget {
  const _SolvedWord({required this.text, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final letters = text.characters.toList();
    final gap = fontSize * 0.12;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < letters.length; i++) ...[
          _WordGlyph(letters[i], fontSize: fontSize),
          if (i != letters.length - 1) SizedBox(width: gap),
        ],
      ],
    );
  }
}

class _WordGlyph extends StatelessWidget {
  const _WordGlyph(this.letter, {required this.fontSize});

  final String letter;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    if (letter == '\u015e') {
      return Semantics(
        label: '\u015e',
        child: SizedBox(
          width: fontSize * 0.82,
          height: fontSize * 1.04,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              ExcludeSemantics(
                child: Text(
                  'S',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: CustomPaint(
                  size: Size(fontSize * 0.24, fontSize * 0.18),
                  painter: const _CedillaPainter(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Text(
      letter,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Colors.black,
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        height: 1.12,
        leadingDistribution: TextLeadingDistribution.even,
      ),
      locale: const Locale('tr', 'TR'),
    );
  }
}

class _CedillaPainter extends CustomPainter {
  const _CedillaPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.22
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.62, size.height * 0.08)
      ..quadraticBezierTo(
        size.width * 0.18,
        size.height * 0.24,
        size.width * 0.44,
        size.height * 0.58,
      )
      ..quadraticBezierTo(
        size.width * 0.66,
        size.height * 0.88,
        size.width * 0.28,
        size.height * 0.92,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MissingLetterSlot extends StatelessWidget {
  const _MissingLetterSlot({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Eksik harf boslugu',
      child: SizedBox(
        key: const ValueKey('missing_letter_slot'),
        width: fontSize * 0.58,
        height: fontSize * 0.58,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: fontSize * 0.36,
            height: 4,
            margin: EdgeInsets.only(bottom: fontSize * 0.12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
      ),
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({
    required this.answer,
    required this.options,
    required this.selected,
    required this.onPick,
    required this.maxTileWidth,
  });

  final String answer;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onPick;
  final double maxTileWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = constraints.maxWidth < 460 ? 16.0 : 44.0;
        final tileWidth = ((constraints.maxWidth - (gap * 2)) / 3).clamp(
          62.0,
          maxTileWidth,
        );

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < options.length; i++) ...[
              _LetterTile(
                letter: options[i],
                width: tileWidth,
                selected: selected == options[i],
                correct: selected == options[i] && options[i] == answer,
                onTap: () => onPick(options[i]),
              ),
              if (i != options.length - 1) SizedBox(width: gap),
            ],
          ],
        );
      },
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({
    required this.letter,
    required this.width,
    required this.selected,
    required this.correct,
    required this.onTap,
  });

  final String letter;
  final double width;
  final bool selected;
  final bool correct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? (correct ? const Color(0xFFE6F8EB) : const Color(0xFFFFE3E3))
        : const Color(0xFFFCF8F3);

    return Material(
      color: color,
      shape: CircleBorder(
        side: BorderSide(
          color: selected ? const Color(0xFF141414) : const Color(0xFFE9D9C9),
          width: selected ? 3 : 2,
        ),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: width,
          height: width,
          child: Transform.translate(
            offset: const Offset(0, -4),
            child: Center(
              child: Text(
                letter,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: width * 0.56,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
