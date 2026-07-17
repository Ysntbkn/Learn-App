import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:provider/provider.dart';

enum MathOperation { addition, subtraction, multiplication, division }

class NumbersScreen extends StatefulWidget {
  const NumbersScreen({
    super.key,
    this.initialOperation = MathOperation.addition,
    this.lessonMode = false,
    this.roundLimit,
    this.guidedMode = false,
  });

  final MathOperation initialOperation;
  final bool lessonMode;
  final int? roundLimit;
  final bool guidedMode;

  @override
  State<NumbersScreen> createState() => _NumbersScreenState();
}

class _NumbersScreenState extends State<NumbersScreen>
    with SingleTickerProviderStateMixin {
  final math.Random _random = math.Random();
  late final AnimationController _shakeController;

  late MathOperation _operation;
  late _MathRound _round;
  int? _selectedAnswer;
  int? _shakingAnswer;
  int? _lastSubtractionAnswer;
  String? _lastProblemKey;
  bool _answerLocked = false;
  bool _lastAnswerCorrect = false;
  int _lessonStep = 0;
  int _completedRounds = 0;

  void _nextLessonStep() {
    context.read<AudioSettingsService>().playTap();
    if (_lessonStep == 19) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _lessonStep++;
      _round = _buildRound();
    });
  }

  @override
  void initState() {
    super.initState();
    _operation = widget.initialOperation;
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _round = _buildRound();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  _MathRound _buildRound() {
    late _MathProblem problem;
    for (var attempt = 0; attempt < 8; attempt++) {
      problem = switch (_operation) {
        MathOperation.addition => _buildAdditionProblem(),
        MathOperation.subtraction => _buildSubtractionProblem(),
        MathOperation.multiplication => _buildMultiplicationProblem(),
        MathOperation.division => _buildDivisionProblem(),
      };
      final key = '${problem.first}:${problem.second}:${problem.operation}';
      if (key != _lastProblemKey || attempt == 7) {
        _lastProblemKey = key;
        break;
      }
    }

    return _MathRound(problem: problem, options: _buildOptions(problem.answer));
  }

  _MathProblem _buildAdditionProblem() {
    final left = 1 + _random.nextInt(5);
    final right = 1 + _random.nextInt(5);
    final answer = left + right;

    return _MathProblem(
      operation: MathOperation.addition,
      first: left,
      second: right,
      answer: answer,
      emoji: _randomEmoji(),
      story: '$left nesne ile $right nesne birlesirse kac nesne olur?',
      lesson: 'Toplama, iki grubu bir araya getirip hepsini saymaktir.',
      equation: '$left + $right = ?',
    );
  }

  _MathProblem _buildSubtractionProblem() {
    var answer = 1 + _random.nextInt(8);
    if (_lastSubtractionAnswer != null) {
      for (var i = 0; i < 4 && answer == _lastSubtractionAnswer; i++) {
        answer = 1 + _random.nextInt(8);
      }
    }
    _lastSubtractionAnswer = answer;

    final taken = 1 + _random.nextInt(10 - answer);
    final start = answer + taken;

    return _MathProblem(
      operation: MathOperation.subtraction,
      first: start,
      second: taken,
      answer: answer,
      emoji: _randomEmoji(),
      story: '$start nesne vardi, $taken tanesi ayrildi. Kac nesne kaldi?',
      lesson: 'Cikarma, bir gruptan bir miktari ayirip kalani saymaktir.',
      equation: '$start - $taken = ?',
    );
  }

  _MathProblem _buildMultiplicationProblem() {
    final groups = 2 + _random.nextInt(3);
    final each = 2 + _random.nextInt(3);
    final answer = groups * each;

    return _MathProblem(
      operation: MathOperation.multiplication,
      first: groups,
      second: each,
      answer: answer,
      emoji: _randomEmoji(),
      story: '$groups grupta $each nesne var. Toplam kac nesne var?',
      lesson: 'Carpma, ayni sayidaki gruplari hizli toplamaktir.',
      equation: '$groups x $each = ?',
    );
  }

  _MathProblem _buildDivisionProblem() {
    final groups = 2 + _random.nextInt(3);
    final each = 2 + _random.nextInt(3);
    final total = groups * each;

    return _MathProblem(
      operation: MathOperation.division,
      first: total,
      second: groups,
      answer: each,
      emoji: _randomEmoji(),
      story:
          '$total nesneyi $groups gruba esit paylastir. Her grupta kac nesne olur?',
      lesson: 'Bolme, bir grubu esit parcalara ayirmaktir.',
      equation: '$total / $groups = ?',
    );
  }

  List<int> _buildOptions(int answer) {
    final options = <int>{answer};
    final offsets = [-4, -3, -2, -1, 1, 2, 3, 4, 5]..shuffle(_random);

    for (final offset in offsets) {
      final option = answer + offset;
      if (option > 0) {
        options.add(option);
      }
      if (options.length == 3) {
        break;
      }
    }

    while (options.length < 3) {
      options.add(1 + _random.nextInt(math.max(12, answer + 6)));
    }

    final result = options.toList()..shuffle(_random);
    assert(result.contains(answer));
    return result;
  }

  String _randomEmoji() {
    const emojis = [
      '\u{1F34E}',
      '\u{26BD}',
      '\u{1F3C0}',
      '\u{1F34A}',
      '\u{2B50}',
      '\u{1F7E1}',
    ];
    return emojis[_random.nextInt(emojis.length)];
  }

  Future<void> _handleAnswer(AudioSettingsService audio, int answer) async {
    if (_answerLocked) {
      return;
    }

    final isCorrect = answer == _round.problem.answer;
    setState(() {
      _selectedAnswer = answer;
      _shakingAnswer = null;
      _answerLocked = true;
      _lastAnswerCorrect = isCorrect;
    });

    if (isCorrect) {
      await audio.playSuccess();
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) {
        return;
      }
      if (widget.roundLimit != null &&
          _completedRounds + 1 >= widget.roundLimit!) {
        Navigator.of(context).pop(true);
        return;
      }
      setState(() {
        _completedRounds++;
        _round = _buildRound();
        _selectedAnswer = null;
        _shakingAnswer = null;
        _answerLocked = false;
        _lastAnswerCorrect = false;
      });
      return;
    }

    setState(() => _shakingAnswer = answer);
    await _shakeController.forward(from: 0);
    await audio.playError();
    await HapticFeedback.lightImpact();
    if (widget.guidedMode && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Birlikte bakalım: doğru cevap ${_round.problem.answer}. Bir kez daha dene.',
          ),
          duration: const Duration(milliseconds: 1200),
        ),
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) {
      return;
    }
    setState(() {
      _selectedAnswer = null;
      _shakingAnswer = null;
      _answerLocked = false;
      _lastAnswerCorrect = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    if (widget.lessonMode) {
      final problem = _round.problem;
      return Scaffold(
        backgroundColor: const Color(0xFF2F7B2D),
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: BackButtonWidget(
                    onTap: () {
                      audio.playBack();
                      Navigator.of(context).pop(false);
                    },
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 680),
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF9E8),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: const Color(0xFFFFD166),
                          width: 4,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Ders ${_lessonStep + 1}/20',
                            style: AppTextStyles.badge,
                          ),
                          const SizedBox(height: 18),
                          Text(
                            problem.lesson,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.heroTitle.copyWith(
                              fontSize: 24,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            '${problem.first} ${_symbolFor(problem.operation)} ${problem.second} = ${problem.answer}',
                            style: AppTextStyles.heroTitle.copyWith(
                              fontSize: 38,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            problem.story,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(
                              size: 18,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 26),
                          FilledButton.icon(
                            onPressed: _nextLessonStep,
                            icon: Icon(
                              _lessonStep == 19
                                  ? Icons.flag_rounded
                                  : Icons.arrow_forward_rounded,
                            ),
                            label: Text(
                              _lessonStep == 19
                                  ? 'Dersi Tamamla'
                                  : 'Sonraki Örnek',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF2F7B2D),
      body: Stack(
        children: [
          Positioned.fill(
            child: _ChalkboardLesson(
              round: _round,
              selectedAnswer: _selectedAnswer,
              shakingAnswer: _shakingAnswer,
              lastAnswerCorrect: _lastAnswerCorrect,
              shakeController: _shakeController,
              onAnswer: (answer) => _handleAnswer(audio, answer),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 16, top: 14),
              child: Align(
                alignment: Alignment.topLeft,
                child: BackButtonWidget(
                  onTap: () {
                    audio.playBack();
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _symbolFor(MathOperation operation) => switch (operation) {
  MathOperation.addition => '+',
  MathOperation.subtraction => '−',
  MathOperation.multiplication => '×',
  MathOperation.division => '÷',
};

class _ChalkboardLesson extends StatelessWidget {
  const _ChalkboardLesson({
    required this.round,
    required this.selectedAnswer,
    required this.shakingAnswer,
    required this.lastAnswerCorrect,
    required this.shakeController,
    required this.onAnswer,
  });

  final _MathRound round;
  final int? selectedAnswer;
  final int? shakingAnswer;
  final bool lastAnswerCorrect;
  final AnimationController shakeController;
  final ValueChanged<int> onAnswer;

  @override
  Widget build(BuildContext context) {
    final problem = round.problem;

    return LayoutBuilder(
      builder: (context, constraints) {
        final useSideAnswers = constraints.maxWidth >= 520;
        final compact = !useSideAnswers;
        final tightHeight = constraints.maxHeight < 520;
        final boardPadding = compact
            ? EdgeInsets.fromLTRB(
                tightHeight ? 12 : 18,
                tightHeight ? 12 : 18,
                tightHeight ? 12 : 18,
                tightHeight ? 12 : 18,
              )
            : EdgeInsets.fromLTRB(
                tightHeight ? 30 : 54,
                tightHeight ? 22 : 36,
                tightHeight ? 30 : 54,
                tightHeight ? 22 : 38,
              );

        return DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF2F7B2D),
            border: Border.all(color: const Color(0xFF154D1D), width: 8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4A000000),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _ChalkTexturePainter(),
            child: Padding(
              padding: boardPadding,
              child: !useSideAnswers
                  ? Column(
                      children: [
                        _EquationRow(problem: problem, compact: true),
                        SizedBox(height: tightHeight ? 8 : 14),
                        Expanded(child: _ObjectStage(problem: problem)),
                        SizedBox(height: tightHeight ? 8 : 14),
                        _AnswerChoices(
                          options: round.options,
                          selectedAnswer: selectedAnswer,
                          shakingAnswer: shakingAnswer,
                          correctAnswer: problem.answer,
                          lastAnswerCorrect: lastAnswerCorrect,
                          shakeController: shakeController,
                          onAnswer: onAnswer,
                          compact: true,
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              _EquationRow(
                                problem: problem,
                                compact: tightHeight,
                              ),
                              SizedBox(height: tightHeight ? 12 : 24),
                              Expanded(child: _ObjectStage(problem: problem)),
                            ],
                          ),
                        ),
                        SizedBox(width: tightHeight ? 30 : 54),
                        SizedBox(
                          width: math.min(
                            tightHeight ? 148 : 180,
                            constraints.maxWidth * 0.18,
                          ),
                          child: _AnswerChoices(
                            options: round.options,
                            selectedAnswer: selectedAnswer,
                            shakingAnswer: shakingAnswer,
                            correctAnswer: problem.answer,
                            lastAnswerCorrect: lastAnswerCorrect,
                            shakeController: shakeController,
                            onAnswer: onAnswer,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _EquationRow extends StatelessWidget {
  const _EquationRow({required this.problem, this.compact = false});

  final _MathProblem problem;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final fontSize = compact ? 46.0 : 82.0;
    final gap = compact ? 18.0 : 54.0;
    final operator = _operatorSymbol(problem.operation);

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _EquationText(
            '${problem.first}',
            color: Colors.yellow,
            size: fontSize,
          ),
          SizedBox(width: gap),
          _EquationText(operator, color: Colors.white, size: fontSize * 0.78),
          SizedBox(width: gap),
          _EquationText(
            '${problem.second}',
            color: Colors.yellow,
            size: fontSize,
          ),
          SizedBox(width: gap),
          _EquationText('=', color: Colors.white, size: fontSize * 0.78),
          SizedBox(width: gap),
          _EquationText('?', color: Colors.white, size: fontSize),
        ],
      ),
    );
  }
}

class _EquationText extends StatelessWidget {
  const _EquationText(this.text, {required this.color, required this.size});

  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.heroTitle.copyWith(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w500,
        height: 1,
        shadows: const [
          Shadow(
            color: Color(0x33000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
    );
  }
}

class _ObjectStage extends StatelessWidget {
  const _ObjectStage({required this.problem});

  final _MathProblem problem;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF165A13),
          borderRadius: BorderRadius.circular(34),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxWidth < 620 || constraints.maxHeight < 260;
            return Padding(
              padding: EdgeInsets.all(compact ? 16 : 32),
              child: Center(
                child: switch (problem.operation) {
                  MathOperation.addition => _StageTwoSides(
                    leftCount: problem.first,
                    rightCount: problem.second,
                    leftMuted: false,
                    rightMuted: false,
                    compact: compact,
                    emoji: problem.emoji,
                  ),
                  MathOperation.subtraction => _StageTwoSides(
                    leftCount: problem.answer,
                    rightCount: problem.second,
                    leftMuted: false,
                    rightMuted: true,
                    compact: compact,
                    emoji: problem.emoji,
                  ),
                  MathOperation.multiplication => _StageGroups(
                    groups: problem.first,
                    each: problem.second,
                    compact: compact,
                    emoji: problem.emoji,
                  ),
                  MathOperation.division => _StageDivision(
                    groups: problem.second,
                    each: problem.answer,
                    compact: compact,
                    emoji: problem.emoji,
                  ),
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StageTwoSides extends StatelessWidget {
  const _StageTwoSides({
    required this.leftCount,
    required this.rightCount,
    required this.leftMuted,
    required this.rightMuted,
    required this.compact,
    required this.emoji,
  });

  final int leftCount;
  final int rightCount;
  final bool leftMuted;
  final bool rightMuted;
  final bool compact;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Center(
            child: _FruitPileBox(
              compact: compact,
              child: _FruitPile(
                count: leftCount,
                muted: leftMuted,
                compact: compact,
                emoji: emoji,
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: _FruitPileBox(
              compact: compact,
              child: _FruitPile(
                count: rightCount,
                muted: rightMuted,
                compact: compact,
                emoji: emoji,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StageGroups extends StatelessWidget {
  const _StageGroups({
    required this.groups,
    required this.each,
    required this.compact,
    required this.emoji,
  });

  final int groups;
  final int each;
  final bool compact;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      spacing: compact ? 14 : 30,
      runSpacing: compact ? 14 : 24,
      children: List.generate(
        groups,
        (_) => _FruitPileBox(
          compact: compact,
          child: _FruitPile(
            count: each,
            muted: false,
            compact: compact,
            emoji: emoji,
          ),
        ),
      ),
    );
  }
}

class _StageDivision extends StatelessWidget {
  const _StageDivision({
    required this.groups,
    required this.each,
    required this.compact,
    required this.emoji,
  });

  final int groups;
  final int each;
  final bool compact;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      spacing: compact ? 14 : 28,
      runSpacing: compact ? 14 : 24,
      children: List.generate(
        groups,
        (_) => _FruitPileBox(
          compact: compact,
          child: _FruitPile(
            count: each,
            muted: false,
            compact: compact,
            emoji: emoji,
          ),
        ),
      ),
    );
  }
}

class _FruitPileBox extends StatelessWidget {
  const _FruitPileBox({required this.compact, required this.child});

  final bool compact;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 8 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFF236F1F),
        borderRadius: BorderRadius.circular(26),
      ),
      child: child,
    );
  }
}

class _FruitPile extends StatelessWidget {
  const _FruitPile({
    required this.count,
    required this.muted,
    required this.compact,
    required this.emoji,
  });

  final int count;
  final bool muted;
  final bool compact;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 42.0 : 62.0;

    return Wrap(
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      spacing: compact ? 6 : 10,
      runSpacing: compact ? 6 : 10,
      children: List.generate(
        count,
        (_) => SizedBox(
          width: size,
          height: size,
          child: Opacity(
            opacity: muted ? 0.32 : 1,
            child: FittedBox(
              fit: BoxFit.contain,
              child: Text(
                emoji,
                textAlign: TextAlign.center,
                style: const TextStyle(height: 1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnswerChoices extends StatelessWidget {
  const _AnswerChoices({
    required this.options,
    required this.selectedAnswer,
    required this.shakingAnswer,
    required this.correctAnswer,
    required this.lastAnswerCorrect,
    required this.shakeController,
    required this.onAnswer,
    this.compact = false,
  });

  final List<int> options;
  final int? selectedAnswer;
  final int? shakingAnswer;
  final int correctAnswer;
  final bool lastAnswerCorrect;
  final AnimationController shakeController;
  final ValueChanged<int> onAnswer;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final answers = options.take(3).toList(growable: false);
        final gap = compact
            ? math.min(10.0, constraints.maxWidth * 0.025)
            : math.min(28.0, constraints.maxHeight * 0.06);
        final buttonWidth = compact
            ? ((constraints.maxWidth - (gap * 2)) / 3).clamp(58.0, 92.0)
            : constraints.maxWidth.clamp(86.0, 154.0);
        final buttonHeight = compact
            ? constraints.maxHeight.clamp(58.0, 76.0)
            : ((constraints.maxHeight - (gap * 2)) / 3).clamp(62.0, 136.0);
        final fontSize = math.min(buttonWidth, buttonHeight) * 0.46;
        final borderWidth = math.max(4.0, math.min(9.0, buttonHeight * 0.07));

        Widget buildChild(int answer) {
          final selected = selectedAnswer == answer;
          final correct =
              selected && answer == correctAnswer && lastAnswerCorrect;
          final wrong =
              selected && answer != correctAnswer && !lastAnswerCorrect;

          return AnimatedBuilder(
            animation: shakeController,
            builder: (context, child) {
              final dx = shakingAnswer == answer
                  ? math.sin(shakeController.value * math.pi * 8) * 8
                  : 0.0;
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: _BoardAnswerButton(
              answer: answer,
              correct: correct,
              wrong: wrong,
              width: buttonWidth,
              height: buttonHeight,
              fontSize: fontSize,
              borderWidth: borderWidth,
              onTap: () => onAnswer(answer),
            ),
          );
        }

        if (compact) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < answers.length; i++) ...[
                buildChild(answers[i]),
                if (i != answers.length - 1) SizedBox(width: gap),
              ],
            ],
          );
        }

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < answers.length; i++) ...[
              buildChild(answers[i]),
              if (i != answers.length - 1) SizedBox(height: gap),
            ],
          ],
        );
      },
    );
  }
}

class _BoardAnswerButton extends StatelessWidget {
  const _BoardAnswerButton({
    required this.answer,
    required this.correct,
    required this.wrong,
    required this.width,
    required this.height,
    required this.fontSize,
    required this.borderWidth,
    required this.onTap,
  });

  final int answer;
  final bool correct;
  final bool wrong;
  final double width;
  final double height;
  final double fontSize;
  final double borderWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = correct
        ? const Color(0xFF88E25E)
        : wrong
        ? const Color(0xFFFF7777)
        : const Color(0xFF56B53E);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Ink(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xFFDDF5FF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 12,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '$answer',
              style: AppTextStyles.heroTitle.copyWith(
                color: Colors.black,
                fontSize: fontSize,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChalkTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 6; i++) {
      final y = size.height * (0.18 + (i * 0.11));
      final path = Path()
        ..moveTo(size.width * 0.16, y)
        ..cubicTo(
          size.width * 0.34,
          y - 36,
          size.width * 0.54,
          y + 42,
          size.width * 0.82,
          y - 14,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MathRound {
  const _MathRound({required this.problem, required this.options});

  final _MathProblem problem;
  final List<int> options;
}

class _MathProblem {
  const _MathProblem({
    required this.operation,
    required this.first,
    required this.second,
    required this.answer,
    required this.emoji,
    required this.story,
    required this.lesson,
    required this.equation,
  });

  final MathOperation operation;
  final int first;
  final int second;
  final int answer;
  final String emoji;
  final String story;
  final String lesson;
  final String equation;
}

String _operatorSymbol(MathOperation operation) {
  return switch (operation) {
    MathOperation.addition => '+',
    MathOperation.subtraction => '-',
    MathOperation.multiplication => 'x',
    MathOperation.division => '/',
  };
}
