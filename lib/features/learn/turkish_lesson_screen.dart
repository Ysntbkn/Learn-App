import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:provider/provider.dart';

enum TurkishLessonKind { reading, letters, antonyms, synonyms }

class TurkishLessonScreen extends StatefulWidget {
  const TurkishLessonScreen({
    super.key,
    required this.kind,
    this.quizMode = false,
    this.quizRoundCount = 7,
    this.assessmentMode = false,
    this.guidedMode = false,
  });

  final TurkishLessonKind kind;
  final bool quizMode;
  final int quizRoundCount;
  final bool assessmentMode;
  final bool guidedMode;

  @override
  State<TurkishLessonScreen> createState() => _TurkishLessonScreenState();
}

class _TurkishLessonScreenState extends State<TurkishLessonScreen> {
  bool _quizStarted = false;
  int _teachingIndex = 0;
  int _roundIndex = 0;
  int? _selectedIndex;
  int _score = 0;
  late final List<_TurkishLessonRound> _rounds;

  _TurkishLessonData get _lesson => _lessonFor(widget.kind);
  List<_TurkishLessonRound> get _teachingRounds =>
      List<_TurkishLessonRound>.generate(
        20,
        (index) => _lesson.rounds[index % _lesson.rounds.length],
      );
  _TurkishLessonRound get _round => _rounds[_roundIndex];
  bool get _answered => _selectedIndex != null;
  bool get _isCorrect => _selectedIndex == _round.answerIndex;

  Future<void> _nextTeachingCard() async {
    context.read<AudioSettingsService>().playTap();
    if (_teachingIndex < _teachingRounds.length - 1) {
      setState(() => _teachingIndex++);
      return;
    }
    Navigator.of(context).pop(true);
    /*await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        icon: Icon(
          Icons.lock_open_rounded,
          color: _lesson.colors.last,
          size: 60,
        ),
        title: const Text('Hedef tamamlandı!'),
        content: const Text(
          'Öğrenme adımlarını bitirdin. Quiz artık açık!',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton.icon(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              setState(() => _quizStarted = true);
            },
            icon: const Icon(Icons.quiz_rounded),
            label: const Text('Quizi Başlat'),
          ),
        ],
      ),
    );*/
  }

  @override
  void initState() {
    super.initState();
    _quizStarted = widget.quizMode;
    _rounds = _buildTurkishRounds(
      _lessonFor(widget.kind).rounds,
      widget.quizRoundCount,
      hardMode: widget.assessmentMode,
    )..shuffle();
  }

  Future<void> _pickAnswer(int index) async {
    if (_answered) {
      return;
    }

    final audio = context.read<AudioSettingsService>();
    setState(() {
      _selectedIndex = index;
      if (index == _round.answerIndex) _score++;
    });

    if (index == _round.answerIndex) {
      await audio.playSuccess();
    } else {
      await audio.playError();
    }

    if (widget.assessmentMode) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (mounted) _goNext();
      return;
    }

    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    await _showAnswerPopup(index == _round.answerIndex);
  }

  Future<void> _showAnswerPopup(bool correct) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFFFFEFB),
        elevation: 18,
        insetPadding: const EdgeInsets.symmetric(horizontal: 26),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
          side: BorderSide(
            color: (correct ? const Color(0xFF1FB480) : const Color(0xFFE94972))
                .withValues(alpha: 0.35),
            width: 2,
          ),
        ),
        icon: Icon(
          correct ? Icons.check_circle_rounded : Icons.school_rounded,
          color: correct ? const Color(0xFF1FB480) : const Color(0xFFE94972),
          size: 62,
        ),
        iconPadding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
        titleTextStyle: AppTextStyles.cardTitle.copyWith(
          color: correct ? const Color(0xFF159B6B) : const Color(0xFFD94068),
          fontSize: 23,
        ),
        title: Text(correct ? 'Doğru!' : 'Doğru Cevabı Öğrenelim'),
        content: Text(
          correct
              ? _round.explanation
              : 'Doğru cevap: ${_round.options[_round.answerIndex]}\n\n${_round.explanation}',
          textAlign: TextAlign.center,
          style: AppTextStyles.body(size: 15, weight: FontWeight.w700),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
        actions: [
          FilledButton.icon(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _goNext();
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size(220, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('Devam Et'),
          ),
        ],
      ),
    );
  }

  void _goNext() {
    context.read<AudioSettingsService>().playTap();
    if (_roundIndex == _rounds.length - 1) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          icon: const Icon(
            Icons.emoji_events_rounded,
            color: Color(0xFFFFA726),
            size: 62,
          ),
          title: Text(
            widget.assessmentMode
                ? 'Değerlendirme Tamamlandı'
                : 'Quiz tamamlandı!',
          ),
          content: Text(
            widget.assessmentMode
                ? (_score >= (_rounds.length * .7).ceil()
                      ? '$_score/${_rounds.length} doğru. Bu konuyu yapabiliyorsun!'
                      : '$_score/${_rounds.length} doğru. Birlikte Yapalım bölümünde biraz daha çalışalım.')
                : 'Tüm soruları bitirdin. Harika çalıştın!',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop(true);
              },
              icon: const Icon(Icons.check_rounded),
              label: const Text('Bitir'),
            ),
          ],
        ),
      );
      return;
    }
    setState(() {
      _roundIndex++;
      _selectedIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final compactLesson = MediaQuery.sizeOf(context).height < 600;

    if (!_quizStarted) {
      final item = _teachingRounds[_teachingIndex];
      return Scaffold(
        backgroundColor: _lesson.background,
        body: SafeArea(
          child: Column(
            children: [
              _LessonTopBar(
                lesson: _lesson,
                roundIndex: _teachingIndex,
                roundCount: _teachingRounds.length,
                showTitle: true,
                onBack: () {
                  audio.playBack();
                  Navigator.of(context).pop();
                },
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: _TurkishTeachingCard(
                        lesson: _lesson,
                        item: item,
                        compact: compactLesson,
                        step: _teachingIndex + 1,
                        isLast: _teachingIndex == _teachingRounds.length - 1,
                        onNext: _nextTeachingCard,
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
      backgroundColor: _lesson.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                _LessonTopBar(
                  lesson: _lesson,
                  roundIndex: _roundIndex,
                  roundCount: _rounds.length,
                  showTitle: false,
                  onBack: () {
                    audio.playBack();
                    Navigator.of(context).pop();
                  },
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1220),
                        child: SizedBox.expand(
                          child: _LessonBody(
                            lesson: _lesson,
                            round: _round,
                            selectedIndex: _selectedIndex,
                            answered: _answered,
                            isCorrect: _isCorrect,
                            onPickAnswer: _pickAnswer,
                            onNext: _goNext,
                            guidedMode: widget.guidedMode,
                            assessmentMode: widget.assessmentMode,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

List<_TurkishLessonRound> _buildTurkishRounds(
  List<_TurkishLessonRound> source,
  int count, {
  bool hardMode = false,
}) {
  const prompts = [
    '',
    'Dikkatle düşün: ',
    'Doğru seçeneği bul: ',
    'Okuduğun bilgiyi kullan: ',
  ];

  return List<_TurkishLessonRound>.generate(count, (index) {
    final original = source[index % source.length];
    final variant = index ~/ source.length;
    final shift = variant % original.options.length;
    final options = <String>[
      ...original.options.skip(shift),
      ...original.options.take(shift),
    ];
    final answerIndex =
        (original.answerIndex - shift + original.options.length) %
        original.options.length;
    final maskedExplanation = original.explanation.replaceAll(
      RegExp(
        RegExp.escape(original.options[original.answerIndex]),
        caseSensitive: false,
      ),
      '_____',
    );
    final question = hardMode && variant > 0
        ? maskedExplanation != original.explanation
              ? 'Boşluğu doğru seçenekle tamamla: $maskedExplanation'
              : 'İpucu olmadan doğru bilgiyi seç: ${original.question}'
        : '${prompts[variant % prompts.length]}${original.question}';

    return _TurkishLessonRound(
      contextTitle: original.contextTitle,
      contextText: original.contextText,
      question: question,
      options: options,
      answerIndex: answerIndex,
      explanation: original.explanation,
    );
  });
}

class _TurkishTeachingCard extends StatelessWidget {
  const _TurkishTeachingCard({
    required this.lesson,
    required this.item,
    required this.compact,
    required this.step,
    required this.isLast,
    required this.onNext,
  });

  final _TurkishLessonData lesson;
  final _TurkishLessonRound item;
  final bool compact;
  final int step;
  final bool isLast;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final visual = Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: lesson.colors,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            bottom: -30,
            child: Icon(
              lesson.icon,
              size: compact ? 130 : 210,
              color: Colors.white.withValues(alpha: .16),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 16 : 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .88),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'KEŞFET  •  $step. ADIM',
                    style: AppTextStyles.badge,
                  ),
                ),
                Icon(lesson.icon, color: Colors.white, size: compact ? 48 : 76),
                Text(
                  item.contextTitle,
                  style: AppTextStyles.heroTitle.copyWith(
                    color: Colors.white,
                    fontSize: compact ? 24 : 32,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final content = Padding(
      padding: EdgeInsets.all(compact ? 16 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.volume_up_rounded,
                color: lesson.colors.last,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lesson.lessonText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body(
                    size: compact ? 13 : 15,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 10 : 20),
          Text(
            item.contextText,
            textAlign: TextAlign.left,
            style: AppTextStyles.heroTitle.copyWith(
              color: AppColors.ink,
              fontSize: compact ? 19 : 25,
              height: 1.28,
            ),
          ),
          SizedBox(height: compact ? 10 : 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: lesson.colors.first.withValues(alpha: .28),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_rounded, color: lesson.colors.last),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.explanation,
                    style: AppTextStyles.body(
                      size: compact ? 13 : 15,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                backgroundColor: lesson.colors.last,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 15,
                ),
              ),
              icon: Icon(
                isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded,
              ),
              label: Text(isLast ? 'Keşfi Tamamla' : 'Hikâyeye Devam Et'),
            ),
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F28445F),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 720) {
            return Column(
              children: [
                SizedBox(height: compact ? 125 : 190, child: visual),
                Expanded(child: content),
              ],
            );
          }
          return Row(
            children: [
              Expanded(flex: 4, child: visual),
              Expanded(flex: 6, child: content),
            ],
          );
        },
      ),
    );
  }
}

class _LessonTopBar extends StatelessWidget {
  const _LessonTopBar({
    required this.lesson,
    required this.roundIndex,
    required this.roundCount,
    this.showTitle = true,
    required this.onBack,
  });

  final _TurkishLessonData lesson;
  final int roundIndex;
  final int roundCount;
  final bool showTitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final progress = (roundIndex + 1) / roundCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 18, 10),
      child: Row(
        children: [
          BackButtonWidget(onTap: onBack),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showTitle) ...[
                  Text(
                    lesson.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.pageTitle.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: 7),
                ],
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 8,
                    value: progress,
                    backgroundColor: Colors.white.withValues(alpha: 0.72),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      lesson.colors.last,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xFFE8EEF7), width: 1.5),
            ),
            child: Text(
              '${roundIndex + 1}/$roundCount',
              style: AppTextStyles.badge.copyWith(color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonBody extends StatelessWidget {
  const _LessonBody({
    required this.lesson,
    required this.round,
    required this.selectedIndex,
    required this.answered,
    required this.isCorrect,
    required this.onPickAnswer,
    required this.onNext,
    required this.guidedMode,
    required this.assessmentMode,
  });

  final _TurkishLessonData lesson;
  final _TurkishLessonRound round;
  final int? selectedIndex;
  final bool answered;
  final bool isCorrect;
  final ValueChanged<int> onPickAnswer;
  final VoidCallback onNext;
  final bool guidedMode;
  final bool assessmentMode;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= constraints.maxHeight;
        final textPanel = _ReadingTextPanel(
          lesson: lesson,
          round: round,
          guidedMode: guidedMode,
          assessmentMode: assessmentMode,
        );
        final answersPanel = _ReadingAnswersPanel(
          lesson: lesson,
          round: round,
          selectedIndex: selectedIndex,
          answered: answered,
          isCorrect: isCorrect,
          onPickAnswer: onPickAnswer,
          onNext: onNext,
        );

        if (!horizontal && constraints.maxWidth < 700) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [textPanel, const SizedBox(height: 16), answersPanel],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 42, child: textPanel),
            const SizedBox(width: 16),
            Expanded(flex: 58, child: answersPanel),
          ],
        );
      },
    );
  }
}

class _ReadingTextPanel extends StatefulWidget {
  const _ReadingTextPanel({
    required this.lesson,
    required this.round,
    required this.guidedMode,
    required this.assessmentMode,
  });

  final _TurkishLessonData lesson;
  final _TurkishLessonRound round;
  final bool guidedMode;
  final bool assessmentMode;

  @override
  State<_ReadingTextPanel> createState() => _ReadingTextPanelState();
}

class _ReadingTextPanelState extends State<_ReadingTextPanel> {
  Timer? _hintTimer;
  bool _showHint = false;

  @override
  void initState() {
    super.initState();
    _scheduleHint();
  }

  @override
  void didUpdateWidget(covariant _ReadingTextPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.round != widget.round) _scheduleHint();
  }

  void _scheduleHint() {
    _hintTimer?.cancel();
    _showHint = false;
    if (!widget.guidedMode) return;
    _hintTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showHint = true);
    });
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final round = widget.round;
    final displayText = lesson.icon == Icons.auto_stories_rounded
        ? round.contextText
        : widget.assessmentMode
        ? round.contextText
        : '${lesson.lessonText}\n\n${round.contextText}';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: lesson.colors.first, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F35546F),
            blurRadius: 18,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              child: Text.rich(
                key: ValueKey(_showHint),
                TextSpan(children: _highlightedSpans(displayText, round)),
                style: AppTextStyles.body(
                  size: 20,
                  weight: FontWeight.w700,
                  color: AppColors.ink,
                ).copyWith(height: 1.32),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<InlineSpan> _highlightedSpans(String text, _TurkishLessonRound round) {
    if (!_showHint) return [TextSpan(text: text)];
    final answer = round.options[round.answerIndex].toLowerCase();
    final stems = answer
        .split(RegExp(r'[^a-zA-ZçğıöşüÇĞİÖŞÜ]+'))
        .where((word) => word.length >= 3)
        .map((word) => word.substring(0, word.length > 4 ? 4 : word.length))
        .toSet();
    final spans = <InlineSpan>[];
    final expression = RegExp(r'[a-zA-ZçğıöşüÇĞİÖŞÜ]+');
    var cursor = 0;
    for (final match in expression.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      final word = match.group(0)!;
      final highlighted = stems.any(word.toLowerCase().startsWith);
      spans.add(
        TextSpan(
          text: word,
          style: highlighted
              ? TextStyle(
                  color: widget.lesson.colors.last,
                  backgroundColor: widget.lesson.colors.first.withValues(
                    alpha: .55,
                  ),
                  fontWeight: FontWeight.w900,
                )
              : null,
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
    return spans;
  }
}

class _ReadingAnswersPanel extends StatelessWidget {
  const _ReadingAnswersPanel({
    required this.lesson,
    required this.round,
    required this.selectedIndex,
    required this.answered,
    required this.isCorrect,
    required this.onPickAnswer,
    required this.onNext,
  });

  final _TurkishLessonData lesson;
  final _TurkishLessonRound round;
  final int? selectedIndex;
  final bool answered;
  final bool isCorrect;
  final ValueChanged<int> onPickAnswer;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFEFF4FA), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F35546F),
            blurRadius: 18,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        round.question,
                        style: AppTextStyles.heroTitle.copyWith(
                          color: AppColors.ink,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (var i = 0; i < round.options.length; i++) ...[
                        _AnswerTile(
                          text: round.options[i],
                          state: _answerStateFor(
                            answered: answered,
                            selected: selectedIndex == i,
                            isAnswer: round.answerIndex == i,
                          ),
                          accent: lesson.colors.last,
                          onTap: () => onPickAnswer(i),
                        ),
                        if (i != round.options.length - 1)
                          const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _AnswerState _answerStateFor({
    required bool answered,
    required bool selected,
    required bool isAnswer,
  }) {
    if (!answered) {
      return _AnswerState.idle;
    }
    if (selected && isAnswer) {
      return _AnswerState.correct;
    }
    if (selected) {
      return _AnswerState.wrong;
    }
    if (isAnswer) {
      return _AnswerState.answer;
    }
    return _AnswerState.idle;
  }
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.text,
    required this.state,
    required this.accent,
    required this.onTap,
  });

  final String text;
  final _AnswerState state;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isCorrect =
        state == _AnswerState.correct || state == _AnswerState.answer;
    final isWrong = state == _AnswerState.wrong;
    final fill = isCorrect
        ? const Color(0xFFEAF8EF)
        : isWrong
        ? const Color(0xFFFFEEF2)
        : const Color(0xFFF9FBFE);
    final border = isCorrect
        ? const Color(0xFF1FB480)
        : isWrong
        ? const Color(0xFFE94972)
        : const Color(0xFFE8EEF7);
    final icon = isCorrect
        ? Icons.check_circle_rounded
        : isWrong
        ? Icons.cancel_rounded
        : Icons.radio_button_unchecked_rounded;
    final iconColor = isCorrect
        ? const Color(0xFF1FB480)
        : isWrong
        ? const Color(0xFFE94972)
        : accent;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        borderRadius: BorderRadius.circular(21),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: border, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(icon, color: iconColor, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _AnswerState { idle, correct, wrong, answer }

class _TurkishLessonData {
  const _TurkishLessonData({
    required this.title,
    required this.shortTitle,
    required this.lessonText,
    required this.icon,
    required this.colors,
    required this.background,
    required this.rounds,
  });

  final String title;
  final String shortTitle;
  final String lessonText;
  final IconData icon;
  final List<Color> colors;
  final Color background;
  final List<_TurkishLessonRound> rounds;
}

class _TurkishLessonRound {
  const _TurkishLessonRound({
    required this.contextTitle,
    required this.contextText,
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });

  final String contextTitle;
  final String contextText;
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;
}

_TurkishLessonData _lessonFor(TurkishLessonKind kind) {
  return switch (kind) {
    TurkishLessonKind.reading => _readingLesson,
    TurkishLessonKind.letters => _lettersLesson,
    TurkishLessonKind.antonyms => _antonymsLesson,
    TurkishLessonKind.synonyms => _synonymsLesson,
  };
}

const _readingLesson = _TurkishLessonData(
  title: 'Okuduğunu Anlama',
  shortTitle: 'Metni Anla',
  lessonText:
      'Metni önce dikkatle oku. Sonra kim, nerede, ne yaptı sorularına cevap ara.',
  icon: Icons.auto_stories_rounded,
  colors: [Color(0xFFFFD0D9), Color(0xFFE94972)],
  background: Color(0xFFFFF2F5),
  rounds: [
    _TurkishLessonRound(
      contextTitle: 'Kısa Metin',
      contextText:
          'Ece sabah erkenden uyandı. Çantasına defterini ve kalemini koydu. Okula giderken arkadaşı Ali ile karşılaştı.',
      question: 'Ece çantasına ne koydu?',
      options: ['Defter ve kalem', 'Top ve ip', 'Elma ve sut'],
      answerIndex: 0,
      explanation: 'Metinde Ece çantasına defterini ve kalemini koyuyor.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Kısa Metin',
      contextText:
          'Mert bahçede kırmızı bir top buldu. Topu kardeşiyle paylaştı. İkisi de sırayla oynadı.',
      question: 'Mert topu kiminle paylaştı?',
      options: ['Öğretmeniyle', 'Kardeşiyle', 'Komşusuyla'],
      answerIndex: 1,
      explanation: 'Metinde topu kardeşiyle paylaştığı söyleniyor.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Kısa Metin',
      contextText:
          'Zeynep yağmurlu havada şemsiyesini açtı. Yolda bir kedi gördü ve kediyi ıslanmasın diye saçağın altına götürdü.',
      question: 'Hava nasıldı?',
      options: ['Güneşli', 'Rüzgarlı', 'Yağmurlu'],
      answerIndex: 2,
      explanation: 'Metnin başında havanın yağmurlu olduğu yazıyor.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Kısa Metin',
      contextText:
          'Deniz, hafta sonu dedesiyle parka gitti. Birlikte kuşlara yem verdiler ve göl kenarında yürüdüler.',
      question: 'Deniz parka kiminle gitti?',
      options: ['Dedesiyle', 'Öğretmeniyle', 'Kardeşiyle'],
      answerIndex: 0,
      explanation: 'Metinde Deniz’in dedesiyle parka gittiği söyleniyor.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Kısa Metin',
      contextText:
          'Selin kitaplıktan bir masal kitabı seçti. Eve gelince kitabı odasında dikkatle okudu.',
      question: 'Selin kitaplıktan ne seçti?',
      options: ['Boyama kalemi', 'Masal kitabı', 'Oyuncak bebek'],
      answerIndex: 1,
      explanation: 'Selin kitaplıktan bir masal kitabı seçti.',
    ),
  ],
);

const _lettersLesson = _TurkishLessonData(
  title: 'Harf Bilgisi',
  shortTitle: 'Harfleri Tanı',
  lessonText:
      'Harfler sesleri gösterir. Sesli harfler: A, E, I, İ, O, Ö, U, Ü. Diğerleri sessiz harftir.',
  icon: Icons.abc_rounded,
  colors: [Color(0xFFFFD36B), Color(0xFFFF9A1F)],
  background: Color(0xFFFFF7E6),
  rounds: [
    _TurkishLessonRound(
      contextTitle: 'Bilgi',
      contextText: 'A, E, I, İ, O, Ö, U ve Ü sesli harftir.',
      question: 'Hangisi sesli harftir?',
      options: ['B', 'A', 'K'],
      answerIndex: 1,
      explanation: 'A harfi sesli harftir. B ve K sessiz harftir.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Bilgi',
      contextText: 'Kelime hecelere ayrılırken sesli harfler bize yardım eder.',
      question: 'KA-LEM kelimesinde kaç hece vardır?',
      options: ['1', '2', '3'],
      answerIndex: 1,
      explanation: 'KA-LEM iki parça halinde söylenir, yani iki hecedir.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Bilgi',
      contextText:
          'Sessiz harfler tek başına okunurken yanına sesli harf alır.',
      question: 'Hangisi sessiz harftir?',
      options: ['M', 'E', 'O'],
      answerIndex: 0,
      explanation: 'M sessiz harftir. E ve O sesli harftir.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Bilgi',
      contextText: 'Her hecede en az bir sesli harf bulunur.',
      question: 'AR-KA-DAŞ kelimesinde kaç hece vardır?',
      options: ['2', '3', '4'],
      answerIndex: 1,
      explanation: 'AR-KA-DAŞ üç parça halinde söylenir ve üç hecedir.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Bilgi',
      contextText: 'Alfabemizde 8 sesli ve 21 sessiz harf bulunur.',
      question: 'Hangisi yalnızca sesli harflerden oluşur?',
      options: ['A, E, O', 'B, D, K', 'M, U, T'],
      answerIndex: 0,
      explanation: 'A, E ve O harflerinin üçü de sesli harftir.',
    ),
  ],
);

const _antonymsLesson = _TurkishLessonData(
  title: 'Zıt Anlamlı Kelimeler',
  shortTitle: 'Zıt Anlam',
  lessonText:
      'Anlamları birbirinin tersi olan kelimelere zıt anlamlı kelimeler denir.',
  icon: Icons.compare_arrows_rounded,
  colors: [Color(0xFF9BE77D), Color(0xFF1FB480)],
  background: Color(0xFFF0FBEA),
  rounds: [
    _TurkishLessonRound(
      contextTitle: 'Örnek',
      contextText: 'Büyük ve küçük birbirine zıt anlamlıdır.',
      question: 'Sıcak kelimesinin zıt anlamı hangisidir?',
      options: ['Ilık', 'Soğuk', 'Parlak'],
      answerIndex: 1,
      explanation: 'Sıcak kelimesinin tersi soğuktur.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Örnek',
      contextText: 'Uzun ve kısa birbirine zıt anlamlıdır.',
      question: 'Gece kelimesinin zıt anlamı hangisidir?',
      options: ['Gündüz', 'Akşam', 'Sabah'],
      answerIndex: 0,
      explanation: 'Gece ve gündüz birbirinin tersidir.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Örnek',
      contextText: 'Açık ve kapalı zıt anlamlı kelimelerdir.',
      question: 'Hızlı kelimesinin zıt anlamı hangisidir?',
      options: ['Çabuk', 'Yavaş', 'Koşmak'],
      answerIndex: 1,
      explanation: 'Hızlı kelimesinin tersi yavaştır.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Örnek',
      contextText: 'Ağır ve hafif birbirine zıt anlamlıdır.',
      question: 'Eski kelimesinin zıt anlamı hangisidir?',
      options: ['Yıpranmış', 'Yeni', 'Küçük'],
      answerIndex: 1,
      explanation: 'Eski ve yeni birbirinin zıt anlamlısıdır.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Örnek',
      contextText: 'İleri ve geri birbirine zıt anlamlıdır.',
      question: 'Dolu kelimesinin zıt anlamı hangisidir?',
      options: ['Boş', 'Kapalı', 'Büyük'],
      answerIndex: 0,
      explanation: 'Dolu kelimesinin tersi boştur.',
    ),
  ],
);

const _synonymsLesson = _TurkishLessonData(
  title: 'Eş Anlamlı Kelimeler',
  shortTitle: 'Eş Anlam',
  lessonText:
      'Yazılışı farklı, anlamı aynı ya da çok yakın olan kelimelere eş anlamlı kelimeler denir.',
  icon: Icons.sync_alt_rounded,
  colors: [Color(0xFF7DDCFF), Color(0xFF4B82FF)],
  background: Color(0xFFEFF8FF),
  rounds: [
    _TurkishLessonRound(
      contextTitle: 'Örnek',
      contextText: 'Kırmızı ve al aynı renge yakın anlamda kullanılabilir.',
      question: 'Okul kelimesinin eş anlamlısı hangisidir?',
      options: ['Mektep', 'Sınıf', 'Bahçe'],
      answerIndex: 0,
      explanation: 'Okul ve mektep eş anlamlı kelimelerdir.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Örnek',
      contextText: 'Yanıt ve cevap aynı anlama gelir.',
      question: 'Cevap kelimesinin eş anlamlısı hangisidir?',
      options: ['Soru', 'Yanıt', 'Defter'],
      answerIndex: 1,
      explanation: 'Cevap ve yanıt aynı anlama gelir.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Örnek',
      contextText: 'Doktor ve hekim aynı mesleği anlatır.',
      question: 'Hekim kelimesinin eş anlamlısı hangisidir?',
      options: ['Hasta', 'İlaç', 'Doktor'],
      answerIndex: 2,
      explanation: 'Hekim ve doktor eş anlamlı kelimelerdir.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Örnek',
      contextText: 'Yıl ve sene aynı süreyi anlatan eş anlamlı kelimelerdir.',
      question: 'Misafir kelimesinin eş anlamlısı hangisidir?',
      options: ['Komşu', 'Konuk', 'Arkadaş'],
      answerIndex: 1,
      explanation: 'Misafir ve konuk aynı anlama gelir.',
    ),
    _TurkishLessonRound(
      contextTitle: 'Örnek',
      contextText: 'Kent ve şehir aynı tür yerleşim yerini anlatır.',
      question: 'Siyah kelimesinin eş anlamlısı hangisidir?',
      options: ['Kara', 'Beyaz', 'Koyu'],
      answerIndex: 0,
      explanation: 'Siyah ve kara eş anlamlı kelimelerdir.',
    ),
  ],
);
