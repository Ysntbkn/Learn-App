import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/category_grid.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/menu_card.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/rounded_icon_badge.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

const List<_MusicNote> _defaultNotes = [
  _MusicNote('Do', 'C'),
  _MusicNote('Re', 'D'),
  _MusicNote('Mi', 'E'),
  _MusicNote('Fa', 'F'),
  _MusicNote('Sol', 'G'),
  _MusicNote('La', 'A'),
  _MusicNote('Si', 'B'),
];

class MusicSoundsScreen extends StatelessWidget {
  const MusicSoundsScreen({super.key});

  static const List<_Instrument> _instruments = [
    _Instrument(
      title: 'Çıngırak',
      emoji: '\ud83e\ude87',
      badge: 'Ritmi hisset',
      description: 'Minik zil sesleriyle ritmi takip et.',
      helperText: 'Notalara dokunup ritmi yavaş ve hızlı dene.',
      colors: [Color(0xFFFFF0D6), Color(0xFFFFD087)],
      layout: _InstrumentLayout.pads,
      notes: _defaultNotes,
    ),
    _Instrument(
      title: 'Tef',
      emoji: '\ud83e\udd41',
      badge: 'Yuvarlak ritim',
      description: 'Tefe dokun ve ritmi tekrar et.',
      helperText: 'Aynı notaya iki kez basıp ritmi dinle.',
      colors: [Color(0xFFFFE4D9), Color(0xFFFFB69C)],
      layout: _InstrumentLayout.pads,
      notes: _defaultNotes,
    ),
    _Instrument(
      title: 'Ksilofon',
      emoji: '\ud83e\ude87',
      badge: 'Renkli sesler',
      description: 'Renkli çubukların her biri başka bir nota.',
      helperText: 'Uzun çubuktan kısaya doğru notaları takip et.',
      colors: [Color(0xFFFFD8F0), Color(0xFFFFA9D6)],
      layout: _InstrumentLayout.bars,
      notes: _defaultNotes,
    ),
    _Instrument(
      title: 'Mini Piyano',
      emoji: '\ud83c\udfb9',
      badge: '7 nota',
      description: 'Siyah beyaz tuşlarla notaları tek tek dene.',
      helperText: 'Her tuşa dokun, sırayla Do Re Mi çal.',
      colors: [Color(0xFFE8F3FF), Color(0xFFBFDDF7)],
      layout: _InstrumentLayout.piano,
      notes: _defaultNotes,
    ),
    _Instrument(
      title: 'Davul',
      emoji: '\ud83e\udd41',
      badge: 'Güm güm ritim',
      description: 'Davul kutusuyla ritim ve vuruşları keşfet.',
      helperText: 'Bir sağa bir sola dokunup ritim tut.',
      colors: [Color(0xFFFFE2DB), Color(0xFFFFB59F)],
      layout: _InstrumentLayout.pads,
      notes: _defaultNotes,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return MiniKasifScaffold(
      title: 'Müzik ve Sesler',
      subtitle: 'Bir enstrüman seç, ritmi dinle ve notalara dokun.',
      showBack: true,
      onBackTap: () {
        audio.playTap();
        Navigator.of(context).pop();
      },
      child: CategoryGrid(
        minTileWidth: 200,
        maxCrossAxisCount: 5,
        childAspectRatio: 1.0,
        children: _instruments.map((instrument) {
          return MenuCard(
            title: instrument.title,
            subtitle: instrument.description,
            badge: instrument.badge,
            colors: instrument.colors,
            iconChild: RoundedIconBadge(
              child: Text(
                instrument.emoji,
                style: const TextStyle(fontSize: 38),
              ),
            ),
            onTap: () {
              audio.playTap();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => _InstrumentPlayScreen(instrument: instrument),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

class _InstrumentPlayScreen extends StatefulWidget {
  const _InstrumentPlayScreen({required this.instrument});

  final _Instrument instrument;

  @override
  State<_InstrumentPlayScreen> createState() => _InstrumentPlayScreenState();
}

class _InstrumentPlayScreenState extends State<_InstrumentPlayScreen> {
  _MusicNote? _activeNote;

  Future<void> _handleNoteTap(_MusicNote note) async {
    setState(() => _activeNote = note);
    await context.read<AudioSettingsService>().playTap();
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final activeNote = _activeNote ?? widget.instrument.notes.first;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.screenPadding,
              12,
              AppSizes.screenPadding,
              AppSizes.screenPadding,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TopBar(
                      title: widget.instrument.title,
                      subtitle: widget.instrument.description,
                      showBack: true,
                      onBackTap: () {
                        audio.playTap();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 18),
                    CuteCard(
                      title: 'S\u0131radaki nota: ${activeNote.label}',
                      subtitle:
                          '${widget.instrument.title} ile ${activeNote.label} notasını deniyorsun.',
                      gradientColors: widget.instrument.colors,
                      showArrow: false,
                      leading: Container(
                        width: 74,
                        height: 74,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Center(
                          child: Text(
                            widget.instrument.emoji,
                            style: const TextStyle(fontSize: 34),
                          ),
                        ),
                      ),
                      footer: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: widget.instrument.notes.map((note) {
                          final isActive = note == activeNote;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.58),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${note.label} (${note.letter})',
                              style: AppTextStyles.body(
                                size: 13,
                                weight: FontWeight.w700,
                                color: const Color(0xFF23405E),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Notalara Dokun', style: AppTextStyles.pageTitle),
                    const SizedBox(height: 12),
                    _InstrumentBoard(
                      instrument: widget.instrument,
                      activeNote: activeNote,
                      onNoteTap: _handleNoteTap,
                    ),
                    const SizedBox(height: 18),
                    CuteCard(
                      title: 'Mini İpucu',
                      subtitle: widget.instrument.helperText,
                      gradientColors: const [
                        Color(0xFFFFFFFF),
                        Color(0xFFF4FAFF),
                      ],
                      minHeight: 120,
                      showArrow: false,
                      leading: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: AppColors.sunshine.withValues(alpha: 0.30),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.lightbulb_rounded,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InstrumentBoard extends StatelessWidget {
  const _InstrumentBoard({
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final _Instrument instrument;
  final _MusicNote activeNote;
  final ValueChanged<_MusicNote> onNoteTap;

  @override
  Widget build(BuildContext context) {
    switch (instrument.layout) {
      case _InstrumentLayout.piano:
        return _PianoBoard(
          instrument: instrument,
          activeNote: activeNote,
          onNoteTap: onNoteTap,
        );
      case _InstrumentLayout.bars:
        return _BarBoard(
          instrument: instrument,
          activeNote: activeNote,
          onNoteTap: onNoteTap,
        );
      case _InstrumentLayout.pads:
        return _PadBoard(
          instrument: instrument,
          activeNote: activeNote,
          onNoteTap: onNoteTap,
        );
    }
  }
}

class _PianoBoard extends StatelessWidget {
  const _PianoBoard({
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final _Instrument instrument;
  final _MusicNote activeNote;
  final ValueChanged<_MusicNote> onNoteTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: instrument.colors,
        ),
        borderRadius: BorderRadius.circular(34),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          height: 250,
          decoration: BoxDecoration(
            color: const Color(0xFF1F2D3E),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            children: instrument.notes.map((note) {
              final isActive = note == activeNote;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 10,
                  ),
                  child: GestureDetector(
                    onTap: () => onNoteTap(note),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFFFFF2B7)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFFD8DDEA),
                          width: 1.4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 8,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 22,
                            height: 74,
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF111822,
                              ).withValues(alpha: isActive ? 0.42 : 0.88),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            note.label,
                            style: AppTextStyles.body(
                              size: 15,
                              weight: FontWeight.w700,
                              color: const Color(0xFF253A67),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            note.letter,
                            style: AppTextStyles.body(
                              size: 12,
                              weight: FontWeight.w700,
                              color: const Color(0xFF6A7892),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _BarBoard extends StatelessWidget {
  const _BarBoard({
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final _Instrument instrument;
  final _MusicNote activeNote;
  final ValueChanged<_MusicNote> onNoteTap;

  static const List<Color> _barColors = [
    Color(0xFFFF8E8E),
    Color(0xFFFFB36C),
    Color(0xFFFFE06C),
    Color(0xFF95E184),
    Color(0xFF79D7FF),
    Color(0xFF88A8FF),
    Color(0xFFD294FF),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: instrument.colors,
        ),
        borderRadius: BorderRadius.circular(34),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: List.generate(instrument.notes.length, (index) {
            final note = instrument.notes[index];
            final isActive = note == activeNote;
            final widthFactor = (1 - (index * 0.06))
                .clamp(0.58, 1.0)
                .toDouble();

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: widthFactor,
                  child: GestureDetector(
                    onTap: () => onNoteTap(note),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 40,
                      decoration: BoxDecoration(
                        color: _barColors[index],
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isActive ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _barColors[index].withValues(alpha: 0.34),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '${note.label}  ${note.letter}',
                          style: AppTextStyles.body(
                            size: 15,
                            weight: FontWeight.w700,
                            color: const Color(0xFF24354D),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _PadBoard extends StatelessWidget {
  const _PadBoard({
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final _Instrument instrument;
  final _MusicNote activeNote;
  final ValueChanged<_MusicNote> onNoteTap;

  static const List<Color> _padColors = [
    Color(0xFFFF9F91),
    Color(0xFFFFC067),
    Color(0xFFFFE06D),
    Color(0xFF8FE18C),
    Color(0xFF7ED4FF),
    Color(0xFF87A7FF),
    Color(0xFFD49CFF),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: instrument.colors,
        ),
        borderRadius: BorderRadius.circular(34),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Wrap(
          spacing: 14,
          runSpacing: 14,
          alignment: WrapAlignment.center,
          children: List.generate(instrument.notes.length, (index) {
            final note = instrument.notes[index];
            final isActive = note == activeNote;

            return GestureDetector(
              onTap: () => onNoteTap(note),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _padColors[index],
                  border: Border.all(
                    color: isActive ? Colors.white : Colors.transparent,
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _padColors[index].withValues(alpha: 0.34),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      note.label,
                      style: AppTextStyles.body(
                        size: 18,
                        weight: FontWeight.w700,
                        color: const Color(0xFF24354D),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      note.letter,
                      style: AppTextStyles.body(
                        size: 13,
                        weight: FontWeight.w700,
                        color: const Color(0xFF44526A),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _Instrument {
  const _Instrument({
    required this.title,
    required this.emoji,
    required this.badge,
    required this.description,
    required this.helperText,
    required this.colors,
    required this.layout,
    required this.notes,
  });

  final String title;
  final String emoji;
  final String badge;
  final String description;
  final String helperText;
  final List<Color> colors;
  final _InstrumentLayout layout;
  final List<_MusicNote> notes;
}

class _MusicNote {
  const _MusicNote(this.label, this.letter);

  final String label;
  final String letter;
}

enum _InstrumentLayout { piano, bars, pads }
