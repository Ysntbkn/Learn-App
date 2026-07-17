import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/learn/numbers_screen.dart';
import 'package:mini_kasif/features/learn/subject_lesson_screen.dart';
import 'package:mini_kasif/features/learn/turkish_lesson_screen.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/rounded_icon_badge.dart';
import 'package:provider/provider.dart';

class ClassDetailScreen extends StatelessWidget {
  const ClassDetailScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.colors,
    required this.description,
    required this.activities,
  });

  final String title;
  final IconData icon;
  final List<Color> colors;
  final String description;
  final List<String> activities;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    if (title == 'Matematik') {
      return MiniKasifScaffold(
        title: title,
        showTitle: false,
        showBack: true,
        onBackTap: () {
          audio.playBack();
          Navigator.of(context).pop();
        },
        child: Padding(
          padding: const EdgeInsets.only(top: 42),
          child: _MathCategoryGrid(
            onSelected: (operation) {
              audio.playTap();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => _LessonQuizMenu(
                    title: _mathTitle(operation),
                    colors: colors,
                    lessonBuilder: (_) => NumbersScreen(
                      initialOperation: operation,
                      lessonMode: true,
                    ),
                    practiceBuilder: (_) => NumbersScreen(
                      initialOperation: operation,
                      roundLimit: 5,
                      guidedMode: true,
                    ),
                    challengeBuilder: (_) => NumbersScreen(
                      initialOperation: operation,
                      roundLimit: 7,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    if (title == 'Turkce') {
      return MiniKasifScaffold(
        title: title,
        showTitle: false,
        showBack: true,
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
        scrollable: false,
        onBackTap: () {
          audio.playBack();
          Navigator.of(context).pop();
        },
        child: _TurkishActivityMenu(
          onSelected: (kind) {
            audio.playTap();
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => _LessonQuizMenu(
                  title: _turkishTitle(kind),
                  colors: colors,
                  lessonBuilder: (_) => TurkishLessonScreen(kind: kind),
                  practiceBuilder: (_) => TurkishLessonScreen(
                    kind: kind,
                    quizMode: true,
                    quizRoundCount: 5,
                    guidedMode: true,
                  ),
                  challengeBuilder: (_) => TurkishLessonScreen(
                    kind: kind,
                    quizMode: true,
                    quizRoundCount: 7,
                    assessmentMode: true,
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    if (title == 'Ingilizce' || title == 'Fen Bilimleri') {
      return MiniKasifScaffold(
        title: title,
        showTitle: false,
        showBack: true,
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
        scrollable: false,
        onBackTap: () {
          audio.playBack();
          Navigator.of(context).pop();
        },
        child: _SubjectActivityMenu(
          subject: title,
          activities: activities,
          onSelected: (activity) {
            audio.playTap();
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => _LessonQuizMenu(
                  title: activity,
                  colors: colors,
                  lessonBuilder: (_) =>
                      SubjectLessonScreen(subject: title, activity: activity),
                  practiceBuilder: (_) => SubjectLessonScreen(
                    subject: title,
                    activity: activity,
                    quizMode: true,
                    quizRoundCount: 5,
                  ),
                  challengeBuilder: (_) => SubjectLessonScreen(
                    subject: title,
                    activity: activity,
                    quizMode: true,
                    quizRoundCount: 7,
                    assessmentMode: true,
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return MiniKasifScaffold(
      title: title,
      subtitle: description,
      showBack: true,
      onBackTap: () {
        audio.playBack();
        Navigator.of(context).pop();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CuteCard(
            title: 'Bugunku mini ders hazir',
            subtitle: 'Sectigin etkinliklerle adim adim ilerleyebilirsin.',
            gradientColors: colors,
            leading: RoundedIconBadge(icon: icon, size: 74, iconSize: 34),
            showArrow: false,
            footer: FilledButton.icon(
              onPressed: () {
                audio.playTap();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mini ders basliyor...')),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Mini Dersi Baslat'),
            ),
          ),
          const SizedBox(height: AppSizes.sectionGap),
          Text('Etkinlikler', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 12),
          ...activities.map(
            (activity) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: CuteCard(
                title: activity,
                subtitle: _activityDescription(activity),
                gradientColors: const [Color(0xFFFFFFFF), Color(0xFFF5FBFF)],
                leading: _ActivityIcon(label: activity),
                showArrow: false,
                minHeight: 126,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _activityDescription(String activity) {
    switch (activity) {
      case 'Toplama':
        return 'Renkli nesneleri bir araya getirip toplamayi ogren.';
      case 'Cikarma':
        return 'Azalan sayilari kucuk hikayelerle kesfet.';
      case 'Carpma':
        return 'Ayni gruplari sayarak carpmanin mantigini ogren.';
      case 'Bolme':
        return 'Nesneleri esit paylastirip bolmeyi kesfet.';
      case 'Harfleri Tani':
        return 'Sevimli kartlarla harfleri ayirt et.';
      case 'Harf Ciz':
        return 'Parmaginla harf yollarini takip et.';
      case 'Eksik Harfi Bul':
        return 'Kelimedeki eksik sesi tamamla.';
      case 'Kelime Eslestir':
        return 'Gorsel ile kelimeyi bir araya getir.';
      default:
        return 'Bu etkinlik cocuk dostu ornek akis ile hazirlandi.';
    }
  }
}

class _SubjectActivityMenu extends StatelessWidget {
  const _SubjectActivityMenu({
    required this.subject,
    required this.activities,
    required this.onSelected,
  });

  final String subject;
  final List<String> activities;
  final ValueChanged<String> onSelected;

  static const _englishColors = [
    [Color(0xFFFFE09A), Color(0xFFFFA83D)],
    [Color(0xFFB8EAFF), Color(0xFF4B9BFF)],
    [Color(0xFFFFC5D7), Color(0xFFFF6F9F)],
    [Color(0xFFC9F3AE), Color(0xFF48BD79)],
  ];

  static const _scienceColors = [
    [Color(0xFFC9F3AE), Color(0xFF48BD79)],
    [Color(0xFFB8EAFF), Color(0xFF4B9BFF)],
    [Color(0xFFFFE09A), Color(0xFFFFA83D)],
    [Color(0xFFE0C8FF), Color(0xFF9568E8)],
  ];

  static const _englishAssets = <String, String>{
    'Renkler': 'assets/Öğren/İnglizce/renkler.png',
    'Hayvanlar': 'assets/Öğren/İnglizce/hayvanlar.png',
    'Meyveler': 'assets/Öğren/İnglizce/meyveler.png',
    'Selamlasma': 'assets/Öğren/İnglizce/selamlaşma.png',
  };

  IconData _iconFor(String activity) {
    switch (activity) {
      case 'Renkler':
        return Icons.palette_rounded;
      case 'Hayvanlar':
        return Icons.pets_rounded;
      case 'Meyveler':
        return Icons.apple_rounded;
      case 'Selamlasma':
        return Icons.waving_hand_rounded;
      case 'Bitkiler':
        return Icons.eco_rounded;
      case 'Hava Durumu':
        return Icons.wb_sunny_rounded;
      case 'Canlilar':
        return Icons.nature_people_rounded;
      case 'Duyu Organlari':
        return Icons.visibility_rounded;
      default:
        return Icons.school_rounded;
    }
  }

  String _subtitleFor(String activity) {
    switch (activity) {
      case 'Renkler':
        return 'Colors ile renklerin Ingilizcesini ogren.';
      case 'Hayvanlar':
        return 'Sevimli hayvanlarin Ingilizce adlarini kesfet.';
      case 'Meyveler':
        return 'Meyveleri gor, dinle ve Ingilizce soyle.';
      case 'Selamlasma':
        return 'Hello ve goodbye gibi temel ifadeleri ogren.';
      case 'Bitkiler':
        return 'Bitkilerin bolumlerini ve nasil buyuduklerini kesfet.';
      case 'Hava Durumu':
        return 'Gunes, yagmur ve ruzgar olaylarini tani.';
      case 'Canlilar':
        return 'Canlilari ve yasam alanlarini incele.';
      case 'Duyu Organlari':
        return 'Bes duyumuzu ve gorevlerini ogren.';
      default:
        return 'Yeni bilgiler ogren ve eglenceli sorulari cevapla.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = subject == 'Ingilizce' ? _englishColors : _scienceColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isEnglish = subject == 'Ingilizce';
        final compact = constraints.maxHeight < 430;
        final useBookRow = isEnglish && constraints.maxWidth >= 620;
        final gap = compact ? 8.0 : 14.0;
        final gridWidth = math.min(
          constraints.maxWidth,
          isEnglish ? 820.0 : (compact ? 600.0 : 660.0),
        );
        final gridHeight = math.min(
          constraints.maxHeight,
          useBookRow ? 210.0 : (compact ? 260.0 : 360.0),
        );

        return Center(
          child: SizedBox(
            width: gridWidth,
            height: gridHeight,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: useBookRow ? 4 : 2,
                mainAxisSpacing: gap,
                crossAxisSpacing: gap,
                childAspectRatio: isEnglish ? 0.93 : (compact ? 2.35 : 1.9),
              ),
              itemCount: activities.length,
              itemBuilder: (context, index) {
                final activity = activities[index];
                return _SubjectActivityCard(
                  title: activity,
                  subtitle: _subtitleFor(activity),
                  icon: _iconFor(activity),
                  colors: palette[index % palette.length],
                  compact: compact,
                  assetPath: isEnglish ? _englishAssets[activity] : null,
                  onTap: () => onSelected(activity),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _SubjectActivityCard extends StatefulWidget {
  const _SubjectActivityCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.compact,
    this.assetPath,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final bool compact;
  final String? assetPath;
  final VoidCallback onTap;

  @override
  State<_SubjectActivityCard> createState() => _SubjectActivityCardState();
}

class _SubjectActivityCardState extends State<_SubjectActivityCard> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    final radius = widget.compact ? 16.0 : 22.0;

    if (widget.assetPath != null) {
      return AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: widget.onTap,
            onTapDown: (_) => setState(() => _scale = 0.96),
            onTapCancel: () => setState(() => _scale = 1),
            onTapUp: (_) => setState(() => _scale = 1),
            child: Semantics(
              button: true,
              label: widget.title,
              child: Image.asset(
                widget.assetPath!,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
        ),
      );
    }

    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutBack,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _scale = 0.97),
          onTapCancel: () => setState(() => _scale = 1),
          onTapUp: (_) => setState(() => _scale = 1),
          child: Ink(
            padding: EdgeInsets.all(widget.compact ? 10 : 15),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.colors,
              ),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x263A5D8B),
                  blurRadius: 16,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: widget.compact ? 46 : 60,
                  height: widget.compact ? 46 : 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.88),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.icon,
                    color: const Color(0xFF304B6B),
                    size: widget.compact ? 24 : 31,
                  ),
                ),
                SizedBox(width: widget.compact ? 8 : 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(
                          color: const Color(0xFF243C5A),
                          fontSize: widget.compact ? 16 : 20,
                        ),
                      ),
                      if (!widget.compact) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.cardSubtitle.copyWith(
                            color: const Color(0xFF304B6B),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _turkishTitle(TurkishLessonKind kind) => switch (kind) {
  TurkishLessonKind.reading => 'Okuduğunu Anlama',
  TurkishLessonKind.letters => 'Harf Bilgisi',
  TurkishLessonKind.antonyms => 'Zıt Anlamlı Kelimeler',
  TurkishLessonKind.synonyms => 'Eş Anlamlı Kelimeler',
};

String _mathTitle(MathOperation operation) => switch (operation) {
  MathOperation.addition => 'Toplama',
  MathOperation.subtraction => 'Çıkarma',
  MathOperation.multiplication => 'Çarpma',
  MathOperation.division => 'Bölme',
};

class _LessonQuizMenu extends StatefulWidget {
  const _LessonQuizMenu({
    required this.title,
    required this.colors,
    required this.lessonBuilder,
    required this.practiceBuilder,
    required this.challengeBuilder,
  });

  final String title;
  final List<Color> colors;
  final WidgetBuilder lessonBuilder;
  final WidgetBuilder practiceBuilder;
  final WidgetBuilder challengeBuilder;

  @override
  State<_LessonQuizMenu> createState() => _LessonQuizMenuState();
}

class _LessonQuizMenuState extends State<_LessonQuizMenu> {
  bool _lessonCompleted = false;
  bool _practiceCompleted = false;

  Future<void> _openLesson() async {
    context.read<AudioSettingsService>().playTap();
    final completed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: widget.lessonBuilder));
    if (!mounted || completed != true) return;
    setState(() => _lessonCompleted = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ders tamamlandı. Quiz açıldı!')),
    );
  }

  Future<void> _openQuiz() async {
    if (!_lessonCompleted) {
      context.read<AudioSettingsService>().playError();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quizi açmak için önce dersi tamamla.')),
      );
      return;
    }
    context.read<AudioSettingsService>().playTap();
    final completed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: widget.practiceBuilder));
    if (!mounted || completed != true) return;
    setState(() => _practiceCompleted = true);
  }

  void _openChallenge() {
    if (!_practiceCompleted) {
      context.read<AudioSettingsService>().playError();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Önce Birlikte Yapalım bölümünü tamamla.'),
        ),
      );
      return;
    }
    context.read<AudioSettingsService>().playTap();
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: widget.challengeBuilder));
  }

  @override
  Widget build(BuildContext context) {
    return MiniKasifScaffold(
      title: widget.title,
      subtitle: 'Sırayla ilerle: keşfet, birlikte çalış, kendin yap.',
      showBack: true,
      scrollable: false,
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
      onBackTap: () {
        context.read<AudioSettingsService>().playBack();
        Navigator.of(context).pop();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal =
              constraints.maxWidth > 620 ||
              constraints.maxWidth > constraints.maxHeight;
          final lesson = _ModeCard(
            step: 1,
            completed: _lessonCompleted,
            locked: false,
            title: 'Keşfet',
            subtitle: _lessonCompleted
                ? 'Tamamlandı • Tekrar edebilirsin'
                : 'Bilgi kartlarıyla konuyu öğren',
            icon: _lessonCompleted
                ? Icons.check_circle_rounded
                : Icons.menu_book_rounded,
            colors: widget.colors,
            onTap: _openLesson,
          );
          final quiz = _ModeCard(
            step: 2,
            completed: _practiceCompleted,
            locked: !_lessonCompleted,
            title: 'Birlikte Yapalım',
            subtitle: _lessonCompleted
                ? (_practiceCompleted
                      ? 'Tamamlandı • Tekrar çalışabilirsin'
                      : '5 yönlendirmeli görev')
                : 'Keşfet tamamlanınca açılır',
            icon: _lessonCompleted ? Icons.quiz_rounded : Icons.lock_rounded,
            colors: _lessonCompleted
                ? widget.colors.reversed.toList()
                : const [Color(0xFFE8ECF2), Color(0xFFB6C0CE)],
            onTap: _openQuiz,
          );
          final challenge = _ModeCard(
            step: 3,
            completed: false,
            locked: !_practiceCompleted,
            title: 'Ben Yapabilirim',
            subtitle: _practiceCompleted
                ? '7 kısa bağımsız görev'
                : 'Birlikte Yapalım bitince açılır',
            icon: _practiceCompleted
                ? Icons.emoji_events_rounded
                : Icons.lock_rounded,
            colors: _practiceCompleted
                ? widget.colors
                : const [Color(0xFFE8ECF2), Color(0xFFB6C0CE)],
            onTap: _openChallenge,
          );
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: horizontal
                  ? SizedBox(
                      height: math.min(190, constraints.maxHeight),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: lesson),
                          const SizedBox(width: 12),
                          Expanded(child: quiz),
                          const SizedBox(width: 12),
                          Expanded(child: challenge),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(child: lesson),
                        const SizedBox(height: 10),
                        Expanded(child: quiz),
                        const SizedBox(height: 10),
                        Expanded(child: challenge),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.step,
    required this.completed,
    required this.locked,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final int step;
  final bool completed;
  final bool locked;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: locked
                  ? const [Color(0xFFF7F8FA), Color(0xFFE7EBF0)]
                  : colors,
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: locked
                  ? const Color(0xFFD5DBE4)
                  : Colors.white.withValues(alpha: .9),
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F29435C),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .9),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      completed ? '✓' : '$step',
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    locked ? Icons.lock_rounded : icon,
                    color: locked ? const Color(0xFF8793A4) : AppColors.ink,
                    size: 30,
                  ),
                ],
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardTitle.copyWith(fontSize: 19),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardSubtitle.copyWith(
                  color: locked
                      ? const Color(0xFF6F7C8D)
                      : const Color(0xFF29435C),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TurkishActivityMenu extends StatelessWidget {
  const _TurkishActivityMenu({required this.onSelected});

  final ValueChanged<TurkishLessonKind> onSelected;

  static const _items = [
    _TurkishMenuItem(
      title: 'Okuduğunu Anlama',
      subtitle: 'Kısa metni oku, soruları cevapla.',
      icon: Icons.auto_stories_rounded,
      kind: TurkishLessonKind.reading,
      assetPath: 'assets/Öğren/Türkçe/Okuduğunu anlama.webp',
      colors: [Color(0xFFFFD0D9), Color(0xFFE94972)],
    ),
    _TurkishMenuItem(
      title: 'Harf Bilgisi',
      subtitle: 'Sesli, sessiz ve hece bilgisini öğren.',
      icon: Icons.abc_rounded,
      kind: TurkishLessonKind.letters,
      assetPath: 'assets/Öğren/Türkçe/Harf Bilgisi.webp',
      colors: [Color(0xFFFFD36B), Color(0xFFFF9A1F)],
    ),
    _TurkishMenuItem(
      title: 'Zıt Anlamlı Kelimeler',
      subtitle: 'Bir kelimenin ters anlamlısını bul.',
      icon: Icons.compare_arrows_rounded,
      kind: TurkishLessonKind.antonyms,
      assetPath: 'assets/Öğren/Türkçe/zıt anlamlı.webp',
      colors: [Color(0xFF9BE77D), Color(0xFF1FB480)],
    ),
    _TurkishMenuItem(
      title: 'Eş Anlamlı Kelimeler',
      subtitle: 'Aynı anlama gelen kelimeyi seç.',
      icon: Icons.sync_alt_rounded,
      kind: TurkishLessonKind.synonyms,
      assetPath: 'assets/Öğren/Türkçe/eş anlamlı kelimeler.webp',
      colors: [Color(0xFF7DDCFF), Color(0xFF4B82FF)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 680 || constraints.maxHeight < 430;
        final columnSpacing = compact ? 4.0 : 8.0;
        final rowSpacing = compact ? 16.0 : 30.0;
        final topInset = compact ? 8.0 : 22.0;
        final availableHeight = math.max(0.0, constraints.maxHeight - topInset);
        final gridAspectRatio = compact ? 1.28 : 1.36;
        final gridWidth = math.min(
          constraints.maxWidth,
          availableHeight * gridAspectRatio,
        );

        return Padding(
          padding: EdgeInsets.only(top: topInset),
          child: Center(
            child: SizedBox(
              width: gridWidth,
              height: availableHeight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var row = 0; row < 2; row++) ...[
                    Expanded(
                      child: Row(
                        children: [
                          for (var column = 0; column < 2; column++) ...[
                            Expanded(
                              child: _TurkishActivityCard(
                                item: _items[(row * 2) + column],
                                compact: compact,
                                alignment: row == 0
                                    ? Alignment.topCenter
                                    : Alignment.center,
                                onTap: () =>
                                    onSelected(_items[(row * 2) + column].kind),
                              ),
                            ),
                            if (column == 0) SizedBox(width: columnSpacing),
                          ],
                        ],
                      ),
                    ),
                    if (row == 0) SizedBox(height: rowSpacing),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ignore: unused_element
class _TurkishHeroPanel extends StatelessWidget {
  const _TurkishHeroPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 170),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF1B8), Color(0xFFFFC5D1), Color(0xFFB8E8FF)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white, width: 2.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x223A5D8B),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Türkçe Dersleri',
                  style: AppTextStyles.heroTitle.copyWith(
                    color: const Color(0xFF2F4661),
                    fontSize: 40,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Okuma, harf ve kelime anlamı derslerini sırayla keşfet.',
                  style: AppTextStyles.screenSubtitle.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.76),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _TurkishActivityCard extends StatefulWidget {
  const _TurkishActivityCard({
    required this.item,
    required this.compact,
    required this.alignment,
    required this.onTap,
  });

  final _TurkishMenuItem item;
  final bool compact;
  final Alignment alignment;
  final VoidCallback onTap;

  @override
  State<_TurkishActivityCard> createState() => _TurkishActivityCardState();
}

class _TurkishActivityCardState extends State<_TurkishActivityCard> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    final radius = widget.compact ? 18.0 : 24.0;

    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutBack,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _scale = 0.975),
          onTapCancel: () => setState(() => _scale = 1),
          onTapUp: (_) => setState(() => _scale = 1),
          child: Semantics(
            button: true,
            label: widget.item.title,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Image.asset(
                widget.item.assetPath,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
                alignment: widget.alignment,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) {
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.84),
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(
                        color: const Color(0xFFE7EEF8),
                        width: 1.4,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        widget.item.title,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.cardTitle,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TurkishMenuItem {
  const _TurkishMenuItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.kind,
    required this.assetPath,
    required this.colors,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final TurkishLessonKind kind;
  final String assetPath;
  final List<Color> colors;
}

class _MathCategoryGrid extends StatelessWidget {
  const _MathCategoryGrid({required this.onSelected});

  final ValueChanged<MathOperation> onSelected;

  static const _items = [
    _MathCategory(
      title: 'Toplama',
      operation: MathOperation.addition,
      assetPath: 'assets/anaysafa/toplama.png',
    ),
    _MathCategory(
      title: 'Cikarma',
      operation: MathOperation.subtraction,
      assetPath: 'assets/anaysafa/çıkarma.png',
    ),
    _MathCategory(
      title: 'Carpma',
      operation: MathOperation.multiplication,
      assetPath: 'assets/anaysafa/çarma.png',
    ),
    _MathCategory(
      title: 'Bolme',
      operation: MathOperation.division,
      assetPath: 'assets/anaysafa/bölme.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = constraints.maxWidth >= 700 ? 18.0 : 8.0;

        return Row(
          children: [
            for (var i = 0; i < _items.length; i++) ...[
              Expanded(
                child: _MathCategoryCard(
                  title: _items[i].title,
                  assetPath: _items[i].assetPath,
                  onTap: () => onSelected(_items[i].operation),
                ),
              ),
              if (i != _items.length - 1) SizedBox(width: spacing),
            ],
          ],
        );
      },
    );
  }
}

class _MathCategoryCard extends StatefulWidget {
  const _MathCategoryCard({
    required this.title,
    required this.assetPath,
    required this.onTap,
  });

  final String title;
  final String assetPath;
  final VoidCallback onTap;

  @override
  State<_MathCategoryCard> createState() => _MathCategoryCardState();
}

class _MathCategoryCardState extends State<_MathCategoryCard> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 150;
        final cardHeight = compact ? 118.0 : 190.0;
        final radius = compact ? 20.0 : 30.0;

        return AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutBack,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(radius),
              onTap: widget.onTap,
              onTapDown: (_) => setState(() => _scale = 0.96),
              onTapCancel: () => setState(() => _scale = 1),
              onTapUp: (_) => setState(() => _scale = 1),
              child: SizedBox(
                height: cardHeight,
                child: Semantics(
                  button: true,
                  label: widget.title,
                  child: Image.asset(
                    widget.assetPath,
                    width: double.infinity,
                    height: cardHeight,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (context, error, stackTrace) {
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(radius),
                        ),
                        child: Center(
                          child: Text(
                            widget.title,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.cardTitle,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MathCategory {
  const _MathCategory({
    required this.title,
    required this.operation,
    required this.assetPath,
  });

  final String title;
  final MathOperation operation;
  final String assetPath;
}

class _ActivityIcon extends StatelessWidget {
  const _ActivityIcon({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    IconData icon = Icons.star_rounded;

    if (label.contains('Harf')) {
      icon = Icons.edit_rounded;
    } else if (label.contains('Sayi') ||
        label.contains('Toplama') ||
        label.contains('Cikarma') ||
        label.contains('Carpma') ||
        label.contains('Bolme')) {
      icon = Icons.tag_rounded;
    } else if (label.contains('Renk')) {
      icon = Icons.palette_rounded;
    } else if (label.contains('Muzik')) {
      icon = Icons.music_note_rounded;
    }

    return RoundedIconBadge(
      icon: icon,
      size: 62,
      iconSize: 28,
      backgroundColor: AppColors.sunshine.withValues(alpha: 0.30),
    );
  }
}
