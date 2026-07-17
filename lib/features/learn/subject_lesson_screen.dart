import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:provider/provider.dart';

class SubjectLessonScreen extends StatefulWidget {
  const SubjectLessonScreen({
    super.key,
    required this.subject,
    required this.activity,
    this.quizMode = false,
    this.quizRoundCount = 7,
    this.assessmentMode = false,
  });

  final String subject;
  final String activity;
  final bool quizMode;
  final int quizRoundCount;
  final bool assessmentMode;

  @override
  State<SubjectLessonScreen> createState() => _SubjectLessonScreenState();
}

class _SubjectLessonScreenState extends State<SubjectLessonScreen> {
  bool _quizStarted = false;
  int _teachingIndex = 0;
  int _roundIndex = 0;
  int _score = 0;
  int? _selectedIndex;
  late final List<LessonRound> _rounds;

  LessonData get _lesson => lessons[widget.activity]!;
  List<LessonRound> get _teachingRounds => List<LessonRound>.generate(
    20,
    (index) => _lesson.rounds[index % _lesson.rounds.length],
  );
  LessonRound get _round => _rounds[_roundIndex];
  bool get _answered => _selectedIndex != null;

  Future<void> _nextTeachingCard() async {
    context.read<AudioSettingsService>().playTap();
    final teachingRounds = _teachingRounds;
    if (_teachingIndex < teachingRounds.length - 1) {
      setState(() => _teachingIndex++);
      return;
    }

    Navigator.of(context).pop(true);
    /*await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        icon: Icon(Icons.lock_open_rounded, color: _lesson.accent, size: 60),
        title: const Text('Hedef tamamlandı!'),
        content: const Text(
          'Tüm öğrenme kartlarını bitirdin. Şimdi öğrendiklerini mini quizde gösterme zamanı!',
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
    _rounds = _buildRounds(
      lessons[widget.activity]!.rounds,
      widget.quizRoundCount,
      hardMode: widget.assessmentMode,
    )..shuffle();
  }

  Future<void> _selectAnswer(int index) async {
    if (_answered) return;
    final correct = index == _round.answerIndex;
    setState(() {
      _selectedIndex = index;
      if (correct) _score++;
    });
    final audio = context.read<AudioSettingsService>();
    if (correct) {
      await audio.playSuccess();
    } else {
      await audio.playError();
    }

    if (widget.assessmentMode) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (mounted) await _continue();
      return;
    }

    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    await _showAnswerPopup(correct);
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
              _continue();
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size(220, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(
              _roundIndex == _rounds.length - 1 ? 'Dersi Bitir' : 'Devam Et',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _continue() async {
    context.read<AudioSettingsService>().playTap();
    if (_roundIndex < _rounds.length - 1) {
      setState(() {
        _roundIndex++;
        _selectedIndex = null;
      });
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        icon: const Icon(
          Icons.emoji_events_rounded,
          color: Color(0xFFFFA726),
          size: 62,
        ),
        title: Text(
          widget.assessmentMode
              ? 'Değerlendirme Tamamlandı'
              : 'Dersi Tamamladın!',
        ),
        content: Text(
          widget.assessmentMode
              ? (_score >= (_rounds.length * .7).ceil()
                    ? '$_score/${_rounds.length} doğru. Bu konuyu yapabiliyorsun!'
                    : '$_score/${_rounds.length} doğru. Birlikte Yapalım bölümünde biraz daha çalışalım.')
              : '${_rounds.length} sorudan $_score tanesini doğru cevapladın.',
          textAlign: TextAlign.center,
          style: AppTextStyles.body(size: 18, weight: FontWeight.w700),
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
  }

  @override
  Widget build(BuildContext context) {
    final compactLesson = MediaQuery.sizeOf(context).height < 600;
    if (!_quizStarted) {
      final teachingRound = _teachingRounds[_teachingIndex];
      return Scaffold(
        backgroundColor: _lesson.background,
        body: SafeArea(
          child: Column(
            children: [
              _TopBar(
                title: '${_lesson.title} • Öğren',
                current: _teachingIndex + 1,
                total: _teachingRounds.length,
                color: _lesson.accent,
                onBack: () {
                  context.read<AudioSettingsService>().playBack();
                  Navigator.of(context).pop();
                },
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      child: _SubjectTeachingCard(
                        lesson: _lesson,
                        round: teachingRound,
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
    final correct = _selectedIndex == _round.answerIndex;

    return Scaffold(
      backgroundColor: _lesson.background,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              title: _lesson.title,
              current: _roundIndex + 1,
              total: _rounds.length,
              color: _lesson.accent,
              onBack: () {
                context.read<AudioSettingsService>().playBack();
                Navigator.of(context).pop();
              },
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final horizontal = constraints.maxWidth > 720;
                  final lessonCard = _LessonCard(
                    lesson: _lesson,
                    round: _round,
                    assessmentMode: widget.assessmentMode,
                  );
                  final quizCard = _QuizCard(
                    lesson: _lesson,
                    round: _round,
                    selectedIndex: _selectedIndex,
                    correct: correct,
                    onSelect: _selectAnswer,
                  );

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: horizontal
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(flex: 42, child: lessonCard),
                                  const SizedBox(width: 16),
                                  Expanded(flex: 58, child: quizCard),
                                ],
                              )
                            : Column(
                                children: [
                                  Expanded(flex: 4, child: lessonCard),
                                  const SizedBox(height: 14),
                                  Expanded(flex: 6, child: quizCard),
                                ],
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<LessonRound> _buildRounds(
  List<LessonRound> source,
  int count, {
  bool hardMode = false,
}) {
  const prompts = [
    '',
    'Dikkatle düşün: ',
    'Doğru seçeneği bul: ',
    'Bilgini kullan: ',
  ];

  return List<LessonRound>.generate(count, (index) {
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

    return LessonRound(
      emoji: original.emoji,
      heading: original.heading,
      teaching: original.teaching,
      question: question,
      options: options,
      answerIndex: answerIndex,
      explanation: original.explanation,
    );
  });
}

class _SubjectTeachingCard extends StatelessWidget {
  const _SubjectTeachingCard({
    required this.lesson,
    required this.round,
    required this.compact,
    required this.step,
    required this.isLast,
    required this.onNext,
  });

  final LessonData lesson;
  final LessonRound round;
  final bool compact;
  final int step;
  final bool isLast;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final visual = Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [lesson.accent.withValues(alpha: .72), lesson.accent],
              ),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  round.emoji,
                  style: TextStyle(fontSize: compact ? 62 : 112),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .9),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'KEŞFET • $step. ADIM',
                    style: AppTextStyles.badge,
                  ),
                ),
              ],
            ),
          );
          final text = Padding(
            padding: EdgeInsets.all(compact ? 16 : 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  round.heading,
                  style: AppTextStyles.heroTitle.copyWith(
                    color: AppColors.ink,
                    fontSize: compact ? 24 : 34,
                  ),
                ),
                SizedBox(height: compact ? 8 : 16),
                Text(
                  round.teaching.isNotEmpty
                      ? round.teaching
                      : round.explanation,
                  textAlign: TextAlign.left,
                  style: AppTextStyles.body(
                    size: compact ? 16 : 21,
                    weight: FontWeight.w600,
                  ).copyWith(height: 1.35),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: lesson.accent.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.volume_up_rounded, color: lesson.accent),
                      const SizedBox(width: 9),
                      const Expanded(
                        child: Text('Kelimeye dokunup yüksek sesle tekrar et.'),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: compact ? 10 : 18),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: onNext,
                    style: FilledButton.styleFrom(
                      backgroundColor: lesson.accent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 15,
                      ),
                    ),
                    icon: Icon(
                      isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded,
                    ),
                    label: Text(isLast ? 'Keşfi Tamamla' : 'Devam Et'),
                  ),
                ),
              ],
            ),
          );
          if (constraints.maxWidth < 680) {
            return Column(
              children: [
                SizedBox(height: compact ? 125 : 190, child: visual),
                Expanded(child: text),
              ],
            );
          }
          return Row(
            children: [
              Expanded(flex: 4, child: visual),
              Expanded(flex: 6, child: text),
            ],
          );
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.current,
    required this.total,
    required this.color,
    required this.onBack,
  });

  final String title;
  final int current;
  final int total;
  final Color color;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 18, 10),
      child: Row(
        children: [
          BackButtonWidget(onTap: onBack),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.pageTitle.copyWith(fontSize: 25),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 8,
                    value: current / total,
                    backgroundColor: Colors.white.withValues(alpha: 0.75),
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Chip(
            backgroundColor: Colors.white,
            label: Text('$current/$total', style: AppTextStyles.badge),
          ),
        ],
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.round,
    required this.assessmentMode,
  });

  final LessonData lesson;
  final LessonRound round;
  final bool assessmentMode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(lesson.accent),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: assessmentMode
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.psychology_alt_rounded,
                      color: lesson.accent,
                      size: 84,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'İpucu yok\nKendi bilgini kullan',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.cardTitle,
                    ),
                  ],
                )
              : Text(
                  round.emoji,
                  semanticsLabel: round.heading,
                  style: const TextStyle(fontSize: 132),
                ),
        ),
      ),
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({
    required this.lesson,
    required this.round,
    required this.selectedIndex,
    required this.correct,
    required this.onSelect,
  });

  final LessonData lesson;
  final LessonRound round;
  final int? selectedIndex;
  final bool correct;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final answered = selectedIndex != null;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(const Color(0xFFE5EDF7)),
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
                      _AnswerButton(
                        text: round.options[i],
                        accent: lesson.accent,
                        selected: selectedIndex == i,
                        revealCorrect: answered && i == round.answerIndex,
                        onTap: () => onSelect(i),
                      ),
                      if (i < round.options.length - 1)
                        const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.text,
    required this.accent,
    required this.selected,
    required this.revealCorrect,
    required this.onTap,
  });

  final String text;
  final Color accent;
  final bool selected;
  final bool revealCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final wrong = selected && !revealCorrect;
    final color = revealCorrect
        ? const Color(0xFF1FB480)
        : wrong
        ? const Color(0xFFE94972)
        : accent;
    return Material(
      color: color.withValues(alpha: revealCorrect || wrong ? 0.13 : 0.06),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            children: [
              Icon(
                revealCorrect
                    ? Icons.check_circle_rounded
                    : wrong
                    ? Icons.cancel_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: color,
              ),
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
    );
  }
}

BoxDecoration _cardDecoration(Color border) => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(28),
  border: Border.all(color: border, width: 2.5),
  boxShadow: const [
    BoxShadow(color: Color(0x203A5D8B), blurRadius: 18, offset: Offset(0, 8)),
  ],
);

class LessonData {
  const LessonData({
    required this.title,
    required this.accent,
    required this.background,
    required this.rounds,
  });

  final String title;
  final Color accent;
  final Color background;
  final List<LessonRound> rounds;
}

class LessonRound {
  const LessonRound({
    required this.emoji,
    required this.heading,
    required this.teaching,
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });

  final String emoji;
  final String heading;
  final String teaching;
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;
}

const lessons = <String, LessonData>{
  'Renkler': LessonData(
    title: 'Colors • Renkler',
    accent: Color(0xFFFF9F43),
    background: Color(0xFFFFF6E8),
    rounds: [
      LessonRound(
        emoji: '🔴',
        heading: 'Red',
        teaching: 'Kırmızı renginin İngilizcesi “red”dir.',
        question: 'Kırmızı hangi kelimedir?',
        options: ['Blue', 'Red', 'Green'],
        answerIndex: 1,
        explanation: 'Red, kırmızı demektir.',
      ),
      LessonRound(
        emoji: '🔵',
        heading: 'Blue',
        teaching: 'Mavi renginin İngilizcesi “blue”dur.',
        question: 'Gökyüzünün rengi İngilizce nasıl söylenir?',
        options: ['Blue', 'Yellow', 'Red'],
        answerIndex: 0,
        explanation: 'Blue, mavi demektir.',
      ),
      LessonRound(
        emoji: '🟢',
        heading: 'Green',
        teaching: 'Yeşil renginin İngilizcesi “green”dir.',
        question: 'Green hangi renktir?',
        options: ['Sarı', 'Mor', 'Yeşil'],
        answerIndex: 2,
        explanation: 'Green, yeşil demektir.',
      ),
      LessonRound(
        emoji: '🟡',
        heading: 'Yellow',
        teaching: '',
        question: 'Güneş gibi sarı olan renk İngilizce nasıl söylenir?',
        options: ['Purple', 'Yellow', 'Black'],
        answerIndex: 1,
        explanation: 'Yellow, sarı demektir.',
      ),
      LessonRound(
        emoji: '🟣',
        heading: 'Purple',
        teaching: '',
        question: 'Mor renkli daireyi anlatan İngilizce kelime hangisidir?',
        options: ['Purple', 'White', 'Orange'],
        answerIndex: 0,
        explanation: 'Purple, mor demektir.',
      ),
    ],
  ),
  'Hayvanlar': LessonData(
    title: 'Animals • Hayvanlar',
    accent: Color(0xFF4B9BFF),
    background: Color(0xFFEDF7FF),
    rounds: [
      LessonRound(
        emoji: '🐱',
        heading: 'Cat',
        teaching: 'Kedinin İngilizcesi “cat”tir.',
        question: 'Hangisi kedi demektir?',
        options: ['Dog', 'Bird', 'Cat'],
        answerIndex: 2,
        explanation: 'Cat, kedi demektir.',
      ),
      LessonRound(
        emoji: '🐶',
        heading: 'Dog',
        teaching: 'Köpeğin İngilizcesi “dog”dur.',
        question: 'Dog hangi hayvandır?',
        options: ['Köpek', 'Balık', 'Kuş'],
        answerIndex: 0,
        explanation: 'Dog, köpek demektir.',
      ),
      LessonRound(
        emoji: '🐦',
        heading: 'Bird',
        teaching: 'Kuşun İngilizcesi “bird”dür.',
        question: 'Kuş İngilizce nasıl söylenir?',
        options: ['Fish', 'Bird', 'Cat'],
        answerIndex: 1,
        explanation: 'Bird, kuş demektir.',
      ),
      LessonRound(
        emoji: '🐟',
        heading: 'Fish',
        teaching: '',
        question: 'Suda yüzen balığın İngilizce adı hangisidir?',
        options: ['Rabbit', 'Fish', 'Horse'],
        answerIndex: 1,
        explanation: 'Fish, balık demektir.',
      ),
      LessonRound(
        emoji: '🐰',
        heading: 'Rabbit',
        teaching: '',
        question: 'Uzun kulaklı tavşana İngilizce ne denir?',
        options: ['Rabbit', 'Bird', 'Dog'],
        answerIndex: 0,
        explanation: 'Rabbit, tavşan demektir.',
      ),
    ],
  ),
  'Meyveler': LessonData(
    title: 'Fruits • Meyveler',
    accent: Color(0xFFFF6F9F),
    background: Color(0xFFFFF0F5),
    rounds: [
      LessonRound(
        emoji: '🍎',
        heading: 'Apple',
        teaching: 'Elmanın İngilizcesi “apple”dır.',
        question: 'Apple hangi meyvedir?',
        options: ['Elma', 'Armut', 'Muz'],
        answerIndex: 0,
        explanation: 'Apple, elma demektir.',
      ),
      LessonRound(
        emoji: '🍌',
        heading: 'Banana',
        teaching: 'Muzun İngilizcesi “banana”dır.',
        question: 'Muz hangi kelimedir?',
        options: ['Orange', 'Banana', 'Apple'],
        answerIndex: 1,
        explanation: 'Banana, muz demektir.',
      ),
      LessonRound(
        emoji: '🍊',
        heading: 'Orange',
        teaching: 'Portakalın İngilizcesi “orange”dır.',
        question: 'Orange hangi meyvedir?',
        options: ['Çilek', 'Elma', 'Portakal'],
        answerIndex: 2,
        explanation: 'Orange, portakal demektir.',
      ),
      LessonRound(
        emoji: '🍓',
        heading: 'Strawberry',
        teaching: '',
        question: 'Kırmızı ve küçük çileğin İngilizce adı hangisidir?',
        options: ['Strawberry', 'Banana', 'Pear'],
        answerIndex: 0,
        explanation: 'Strawberry, çilek demektir.',
      ),
      LessonRound(
        emoji: '🍐',
        heading: 'Pear',
        teaching: '',
        question:
            'Armut meyvesini İngilizce söylemek için hangi kelimeyi kullanırız?',
        options: ['Apple', 'Pear', 'Orange'],
        answerIndex: 1,
        explanation: 'Pear, armut demektir.',
      ),
    ],
  ),
  'Selamlasma': LessonData(
    title: 'Greetings • Selamlaşma',
    accent: Color(0xFF48BD79),
    background: Color(0xFFF0FBEF),
    rounds: [
      LessonRound(
        emoji: '👋',
        heading: 'Hello!',
        teaching: 'Birisiyle karşılaşınca “Hello!” diyerek merhaba deriz.',
        question: 'Merhaba demek için hangisini söyleriz?',
        options: ['Hello', 'Goodbye', 'Thanks'],
        answerIndex: 0,
        explanation: 'Hello, merhaba demektir.',
      ),
      LessonRound(
        emoji: '🌞',
        heading: 'Good morning!',
        teaching: 'Sabah selamlaşırken “Good morning!” deriz.',
        question: 'Sabah hangi ifadeyi kullanırız?',
        options: ['Good night', 'Good morning', 'Goodbye'],
        answerIndex: 1,
        explanation: 'Good morning, günaydın demektir.',
      ),
      LessonRound(
        emoji: '👋',
        heading: 'Goodbye!',
        teaching: 'Ayrılırken “Goodbye!” diyerek hoşça kal deriz.',
        question: 'Ayrılırken hangisini söyleriz?',
        options: ['Hello', 'Please', 'Goodbye'],
        answerIndex: 2,
        explanation: 'Goodbye, hoşça kal demektir.',
      ),
      LessonRound(
        emoji: '🙏',
        heading: 'Thank you!',
        teaching: '',
        question:
            'Bir arkadaşın sana yardım ettiğinde teşekkür etmek için ne söylersin?',
        options: ['Thank you', 'Good night', 'Hello'],
        answerIndex: 0,
        explanation: 'Thank you, teşekkür ederim demektir.',
      ),
      LessonRound(
        emoji: '🌙',
        heading: 'Good night!',
        teaching: '',
        question:
            'Gece yatarken iyi geceler demek için hangi ifadeyi kullanırız?',
        options: ['Good morning', 'Good night', 'Goodbye'],
        answerIndex: 1,
        explanation: 'Good night, iyi geceler demektir.',
      ),
    ],
  ),
  'Bitkiler': LessonData(
    title: 'Bitkiler',
    accent: Color(0xFF48BD79),
    background: Color(0xFFF0FBEF),
    rounds: [
      LessonRound(
        emoji: '🌱',
        heading: 'Kök',
        teaching: 'Kök, bitkiyi toprağa bağlar ve topraktan su alır.',
        question: 'Bitkinin topraktan su alan bölümü hangisidir?',
        options: ['Çiçek', 'Kök', 'Yaprak'],
        answerIndex: 1,
        explanation: 'Kökler topraktan su ve mineral alır.',
      ),
      LessonRound(
        emoji: '☀️',
        heading: 'Yaprak',
        teaching: 'Yapraklar güneş ışığını kullanarak bitkiye besin üretir.',
        question: 'Bitkinin besin üretmesine en çok hangi bölüm yardım eder?',
        options: ['Yaprak', 'Kök', 'Tohum'],
        answerIndex: 0,
        explanation: 'Yapraklar güneş ışığıyla besin üretir.',
      ),
      LessonRound(
        emoji: '💧',
        heading: 'Büyümek İçin',
        teaching:
            'Bitkilerin büyümek için suya, ışığa, havaya ve toprağa ihtiyacı vardır.',
        question: 'Hangisi bitkinin büyümesine yardım eder?',
        options: ['Karanlık dolap', 'Plastik oyuncak', 'Su ve güneş'],
        answerIndex: 2,
        explanation: 'Su ve güneş ışığı bitkilerin büyümesi için gereklidir.',
      ),
      LessonRound(
        emoji: '🌸',
        heading: 'Çiçek',
        teaching: '',
        question:
            'Bitkinin renkli ve güzel kokulu bölümü çoğunlukla hangisidir?',
        options: ['Kök', 'Çiçek', 'Gövde'],
        answerIndex: 1,
        explanation: 'Çiçekler çoğunlukla renkli ve güzel kokuludur.',
      ),
      LessonRound(
        emoji: '🌰',
        heading: 'Tohum',
        teaching: '',
        question: 'Yeni bir bitkinin büyümeye başladığı küçük yapı hangisidir?',
        options: ['Tohum', 'Taş', 'Bulut'],
        answerIndex: 0,
        explanation: 'Tohum uygun koşullarda filizlenir.',
      ),
    ],
  ),
  'Hava Durumu': LessonData(
    title: 'Hava Durumu',
    accent: Color(0xFF4B9BFF),
    background: Color(0xFFEDF7FF),
    rounds: [
      LessonRound(
        emoji: '☀️',
        heading: 'Güneşli',
        teaching: 'Gökyüzünde güneşi açıkça gördüğümüzde hava güneşlidir.',
        question: 'Güneşli havada gökyüzünde ne görürüz?',
        options: ['Güneş', 'Kar', 'Şimşek'],
        answerIndex: 0,
        explanation: 'Güneşli havada güneş gökyüzünde görünür.',
      ),
      LessonRound(
        emoji: '🌧️',
        heading: 'Yağmurlu',
        teaching: 'Bulutlardan su damlaları düştüğünde yağmur yağar.',
        question: 'Yağmurlu havada yanımıza ne almalıyız?',
        options: ['Güneş gözlüğü', 'Şemsiye', 'Kızak'],
        answerIndex: 1,
        explanation: 'Şemsiye bizi yağmurdan korur.',
      ),
      LessonRound(
        emoji: '💨',
        heading: 'Rüzgârlı',
        teaching: 'Havanın hızlı hareketine rüzgâr denir.',
        question: 'Ağaç dalları sallanıyorsa hava nasıl olabilir?',
        options: ['Karlı', 'Sisli', 'Rüzgârlı'],
        answerIndex: 2,
        explanation: 'Rüzgâr hareket eden dalları ve yaprakları sallar.',
      ),
      LessonRound(
        emoji: '❄️',
        heading: 'Karlı',
        teaching: '',
        question:
            'Yeryüzü beyaz kar taneleriyle kaplandıysa hava nasıl adlandırılır?',
        options: ['Karlı', 'Güneşli', 'Rüzgârsız'],
        answerIndex: 0,
        explanation: 'Kar taneleri yağıyorsa hava karlıdır.',
      ),
      LessonRound(
        emoji: '☁️',
        heading: 'Bulutlu',
        teaching: '',
        question: 'Güneşin önünü çok sayıda bulut kapattığında hava nasıldır?',
        options: ['Yağmursuz', 'Bulutlu', 'Sıcak'],
        answerIndex: 1,
        explanation: 'Gökyüzünü bulutlar kapladığında hava bulutludur.',
      ),
    ],
  ),
  'Canlilar': LessonData(
    title: 'Canlılar',
    accent: Color(0xFFFFA83D),
    background: Color(0xFFFFF6E8),
    rounds: [
      LessonRound(
        emoji: '🐣',
        heading: 'Canlılar Büyür',
        teaching: 'İnsanlar, hayvanlar ve bitkiler doğar, büyür ve değişir.',
        question: 'Hangisi canlıdır?',
        options: ['Taş', 'Kedi', 'Masa'],
        answerIndex: 1,
        explanation: 'Kedi beslenir, büyür ve hareket eder; canlıdır.',
      ),
      LessonRound(
        emoji: '🥕',
        heading: 'Canlılar Beslenir',
        teaching:
            'Tüm canlılar yaşamlarını sürdürmek için besine ihtiyaç duyar.',
        question: 'Canlılar neden beslenir?',
        options: [
          'Büyümek ve enerji almak için',
          'Renk değiştirmek için',
          'Oyuncak olmak için',
        ],
        answerIndex: 0,
        explanation: 'Besinler canlılara enerji verir ve büyümelerini sağlar.',
      ),
      LessonRound(
        emoji: '🏡',
        heading: 'Yaşam Alanı',
        teaching: 'Canlıların yaşadığı yere yaşam alanı denir.',
        question: 'Balığın yaşam alanı hangisidir?',
        options: ['Çöl', 'Ağaç dalı', 'Su'],
        answerIndex: 2,
        explanation: 'Balıklar suda yaşar ve solungaçlarıyla nefes alır.',
      ),
      LessonRound(
        emoji: '🌬️',
        heading: 'Solunum',
        teaching: '',
        question: 'İnsanların nefes alırken kullandığı temel gaz hangisidir?',
        options: ['Oksijen', 'Duman', 'Buhar'],
        answerIndex: 0,
        explanation: 'İnsanlar ve pek çok canlı solunum için oksijen kullanır.',
      ),
      LessonRound(
        emoji: '🌻',
        heading: 'Bitkiler de Canlıdır',
        teaching: '',
        question: 'Ayçiçeğinin canlı olduğunu gösteren özellik hangisidir?',
        options: ['Taştan yapılması', 'Büyüyüp gelişmesi', 'Hiç değişmemesi'],
        answerIndex: 1,
        explanation: 'Büyüme ve gelişme canlıların ortak özelliklerindendir.',
      ),
    ],
  ),
  'Duyu Organlari': LessonData(
    title: 'Duyu Organları',
    accent: Color(0xFF9568E8),
    background: Color(0xFFF6F0FF),
    rounds: [
      LessonRound(
        emoji: '👀',
        heading: 'Görme',
        teaching: 'Gözlerimizle renkleri, şekilleri ve çevremizi görürüz.',
        question: 'Hangi organımızla görürüz?',
        options: ['Kulak', 'Göz', 'Burun'],
        answerIndex: 1,
        explanation: 'Görme organımız gözdür.',
      ),
      LessonRound(
        emoji: '👂',
        heading: 'İşitme',
        teaching: 'Kulaklarımızla sesleri işitiriz.',
        question: 'Müziği hangi organımızla duyarız?',
        options: ['Kulak', 'Dil', 'Deri'],
        answerIndex: 0,
        explanation: 'İşitme organımız kulaktır.',
      ),
      LessonRound(
        emoji: '👃',
        heading: 'Koklama',
        teaching: 'Burnumuzla çiçek ve yemek gibi şeylerin kokusunu alırız.',
        question: 'Çiçeğin kokusunu hangi organımızla alırız?',
        options: ['Göz', 'El', 'Burun'],
        answerIndex: 2,
        explanation: 'Koku alma organımız burundur.',
      ),
      LessonRound(
        emoji: '👅',
        heading: 'Tatma',
        teaching: '',
        question: 'Bir limonun ekşi olduğunu hangi duyu organımızla anlarız?',
        options: ['Dil', 'Kulak', 'Göz'],
        answerIndex: 0,
        explanation: 'Tat alma organımız dildir.',
      ),
      LessonRound(
        emoji: '✋',
        heading: 'Dokunma',
        teaching: '',
        question: 'Bir oyuncağın yumuşak olduğunu hangi duyumuzla anlarız?',
        options: ['İşitme', 'Dokunma', 'Koklama'],
        answerIndex: 1,
        explanation: 'Derimiz dokunma duyusuyla yüzeyleri hissetmemizi sağlar.',
      ),
    ],
  ),
};
