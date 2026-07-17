import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument_kind.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/screens/instrument_play_screen.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:provider/provider.dart';

const List<MusicNote> _defaultNotes = [
  MusicNote('Do', 'C', 261.63, 'do'),
  MusicNote('Re', 'D', 293.66, 're'),
  MusicNote('Mi', 'E', 329.63, 'mi'),
  MusicNote('Fa', 'F', 349.23, 'fa'),
  MusicNote('Sol', 'G', 392.00, 'sol'),
  MusicNote('La', 'A', 440.00, 'la'),
  MusicNote('Si', 'B', 493.88, 'si'),
];

const List<MusicNote> _xylophoneNotes = [
  MusicNote('Do', 'C', 261.63, 'do'),
  MusicNote('Re', 'D', 293.66, 're'),
  MusicNote('Mi', 'E', 329.63, 'mi'),
  MusicNote('Fa', 'F', 349.23, 'fa'),
  MusicNote('Sol', 'G', 392.00, 'sol'),
  MusicNote('La', 'A', 440.00, 'la'),
  MusicNote('Ti', 'B', 493.88, 'si'),
  MusicNote('Do', 'C5', 523.25, 'do_high'),
];

const List<MusicNote> _guitarNotes = [
  MusicNote('Mi', 'E4', 329.63, 'mi'),
  MusicNote('Si', 'B3', 493.88, 'si'),
  MusicNote('Sol', 'G3', 392.00, 'sol'),
  MusicNote('Re', 'D3', 293.66, 're'),
  MusicNote('La', 'A2', 440.00, 'la'),
  MusicNote('Mi', 'E2', 329.63, 'mi'),
];

const List<MusicNote> _drumSetNotes = [
  MusicNote('Crash', 'Crash', 523.25, 'do_high'),
  MusicNote('High Tom', 'High', 293.66, 're'),
  MusicNote('Mid Tom', 'Mid', 329.63, 'mi'),
  MusicNote('Ride', 'Ride', 493.88, 'si'),
  MusicNote('Left Tom', 'Left', 349.23, 'fa'),
  MusicNote('Kick', 'Kick', 261.63, 'do'),
  MusicNote('Snare', 'Snare', 440.00, 'la'),
];

class MusicSoundsScreen extends StatefulWidget {
  const MusicSoundsScreen({super.key});

  @override
  State<MusicSoundsScreen> createState() => _MusicSoundsScreenState();
}

class _MusicSoundsScreenState extends State<MusicSoundsScreen> {
  static const List<Instrument> _instruments = [
    Instrument(
      title: 'Cingirak',
      emoji: '',
      colors: [Color(0xFFFFF0D6), Color(0xFFFFD087)],
      kind: InstrumentKind.chime,
      notes: _defaultNotes,
    ),
    Instrument(
      title: 'Tef',
      emoji: '',
      colors: [Color(0xFFFFE4D9), Color(0xFFFFB69C)],
      kind: InstrumentKind.tambourine,
      notes: _defaultNotes,
    ),
    Instrument(
      title: 'Ksilofon',
      emoji: '',
      colors: [Color(0xFFFFD8F0), Color(0xFFFFA9D6)],
      kind: InstrumentKind.xylophone,
      notes: _xylophoneNotes,
    ),
    Instrument(
      title: 'Mini Piyano',
      emoji: '',
      colors: [Color(0xFFE8F3FF), Color(0xFFBFDDF7)],
      kind: InstrumentKind.piano,
      notes: _defaultNotes,
    ),
    Instrument(
      title: 'Davul',
      emoji: '',
      colors: [Color(0xFFFFE2DB), Color(0xFFFFB59F)],
      kind: InstrumentKind.drum,
      notes: _drumSetNotes,
    ),
    Instrument(
      title: 'Zil',
      emoji: '',
      colors: [Color(0xFFFFF0B8), Color(0xFFFFD86A)],
      kind: InstrumentKind.cymbal,
      notes: _defaultNotes,
    ),
    Instrument(
      title: 'Ucgen',
      emoji: '',
      colors: [Color(0xFFDFF8FF), Color(0xFFA7E1FF)],
      kind: InstrumentKind.triangle,
      notes: _defaultNotes,
    ),
    Instrument(
      title: 'Gitar',
      emoji: '',
      colors: [Color(0xFFFFE8D8), Color(0xFFFFB98B)],
      kind: InstrumentKind.guitar,
      notes: _guitarNotes,
    ),
  ];

  static const List<String> _rasterAssets = [
    'assets/music/instruments/chingirak.png',
    'assets/music/instruments/tef.png',
    'assets/music/instruments/xylophone.png',
    'assets/music/instruments/piano.png',
    'assets/music/instruments/gitar/gitar tahtası.png',
  ];

  static const List<String> _svgAssets = [
    'assets/music/instruments/drumps2.svg',
    'assets/music/instruments/zil.svg',
  ];

  bool _didPrecache = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didPrecache) {
      return;
    }
    _didPrecache = true;

    for (final assetPath in _rasterAssets) {
      precacheImage(AssetImage(assetPath), context).catchError((_) {});
    }

    for (final assetPath in _svgAssets) {
      vg
          .loadPicture(SvgAssetLoader(assetPath), context)
          .then((pictureInfo) {
            pictureInfo.picture.dispose();
          })
          .catchError((_) {});
    }
  }

  Widget _buildRasterIcon(
    String assetPath, {
    required double width,
    required double height,
    Offset offset = Offset.zero,
  }) {
    Widget child = Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: BoxFit.contain,
      cacheWidth: math.max(240, (width * 2.5).round()),
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    );

    if (offset != Offset.zero) {
      child = Transform.translate(offset: offset, child: child);
    }

    return RepaintBoundary(child: child);
  }

  Widget _buildSvgIcon(
    String assetPath, {
    required double width,
    required double height,
    Offset offset = Offset.zero,
  }) {
    Widget child = SvgPicture.asset(
      assetPath,
      width: width,
      height: height,
      fit: BoxFit.contain,
    );

    if (offset != Offset.zero) {
      child = Transform.translate(offset: offset, child: child);
    }

    return RepaintBoundary(child: child);
  }

  Widget _buildInstrumentIcon(Instrument instrument) {
    switch (instrument.kind) {
      case InstrumentKind.chime:
        return _buildRasterIcon(
          'assets/music/instruments/chingirak.png',
          width: 90,
          height: 90,
        );
      case InstrumentKind.tambourine:
        return _buildRasterIcon(
          'assets/music/instruments/tef.png',
          width: 92,
          height: 92,
        );
      case InstrumentKind.xylophone:
        return _buildRasterIcon(
          'assets/music/instruments/xylophone.png',
          width: 128,
          height: 88,
          offset: const Offset(-8, 0),
        );
      case InstrumentKind.piano:
        return _buildRasterIcon(
          'assets/music/instruments/piano.png',
          width: 90,
          height: 90,
        );
      case InstrumentKind.drum:
        return _buildSvgIcon(
          'assets/music/instruments/drumps2.svg',
          width: 122,
          height: 104,
        );
      case InstrumentKind.cymbal:
        return _buildSvgIcon(
          'assets/music/instruments/zil.svg',
          width: 140,
          height: 106,
        );
      case InstrumentKind.triangle:
        return const Icon(
          Icons.change_history_rounded,
          size: 60,
          color: Color(0xFF3E7FA7),
        );
      case InstrumentKind.guitar:
        return _buildRasterIcon(
          'assets/music/instruments/gitar/gitar tahtası.png',
          width: 146,
          height: 76,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return MiniKasifScaffold(
      title: 'Muzik ve Sesler',
      showBack: true,
      scrollable: false,
      maxWidth: 1220,
      padding: const EdgeInsets.fromLTRB(28, 18, 28, 24),
      onBackTap: () {
        audio.playBack();
        Navigator.of(context).pop();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          const columns = 4;
          final rows = (_instruments.length / columns).ceil();
          const horizontalGap = 24.0;
          const verticalGap = 18.0;
          final tileWidth =
              (constraints.maxWidth - (horizontalGap * (columns - 1))) /
              columns;
          final tileHeight =
              (constraints.maxHeight - (verticalGap * (rows - 1))) / rows;
          final aspectRatio = tileWidth / tileHeight;

          return GridView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _instruments.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: verticalGap,
              crossAxisSpacing: horizontalGap,
              childAspectRatio: aspectRatio,
            ),
            itemBuilder: (context, index) {
              final instrument = _instruments[index];
              return _InstrumentShowcaseCard(
                instrument: instrument,
                icon: _buildInstrumentIcon(instrument),
                onTap: () {
                  audio.playTap();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          InstrumentPlayScreen(instrument: instrument),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _InstrumentShowcaseCard extends StatefulWidget {
  const _InstrumentShowcaseCard({
    required this.instrument,
    required this.icon,
    required this.onTap,
  });

  final Instrument instrument;
  final Widget icon;
  final VoidCallback onTap;

  @override
  State<_InstrumentShowcaseCard> createState() =>
      _InstrumentShowcaseCardState();
}

class _InstrumentShowcaseCardState extends State<_InstrumentShowcaseCard> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    final colors = widget.instrument.colors;
    final footerStart = _vividColor(colors.first, brighten: 0.05);
    final footerEnd = _vividColor(colors.last, darken: 0.10);

    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _scale = 0.985),
          onTapCancel: () => setState(() => _scale = 1),
          onTapUp: (_) => setState(() => _scale = 1),
          child: Ink(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFEFF), Color(0xFFF7FBFF)],
              ),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.88),
                width: 1.8,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x224E76AB),
                  blurRadius: 12,
                  offset: Offset(0, 8),
                ),
                BoxShadow(
                  color: Color(0x2A4E76AB),
                  blurRadius: 18,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: footerStart.withValues(alpha: 0.16),
                              blurRadius: 22,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: SizedBox(
                          width: 150,
                          height: 102,
                          child: Center(
                            child: Transform.scale(
                              scale: _iconScale(widget.instrument.kind),
                              child: Transform.translate(
                                offset: _iconOffset(widget.instrument.kind),
                                child: widget.icon,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [footerStart, footerEnd],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.34),
                        width: 1.1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: footerEnd.withValues(alpha: 0.22),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Text(
                      widget.instrument.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 16,
                        color: Colors.white,
                        height: 1.04,
                        shadows: const [
                          Shadow(
                            color: Color(0x55324B71),
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _iconScale(InstrumentKind kind) {
    return switch (kind) {
      InstrumentKind.chime => 1.02,
      InstrumentKind.tambourine => 1.00,
      InstrumentKind.xylophone => 0.98,
      InstrumentKind.piano => 1.00,
      InstrumentKind.drum => 1.00,
      InstrumentKind.cymbal => 1.02,
      InstrumentKind.triangle => 1.08,
      InstrumentKind.guitar => 0.96,
    };
  }

  Offset _iconOffset(InstrumentKind kind) {
    return switch (kind) {
      InstrumentKind.chime => const Offset(0, 4),
      InstrumentKind.tambourine => const Offset(0, 3),
      InstrumentKind.xylophone => const Offset(-5, 2),
      InstrumentKind.piano => const Offset(0, 2),
      InstrumentKind.drum => const Offset(0, 5),
      InstrumentKind.cymbal => const Offset(0, 4),
      InstrumentKind.triangle => const Offset(0, 4),
      InstrumentKind.guitar => const Offset(0, 3),
    };
  }
}

Color _vividColor(Color color, {double brighten = 0, double darken = 0}) {
  final hsl = HSLColor.fromColor(color);
  final saturated = hsl
      .withSaturation((hsl.saturation + 0.24).clamp(0.58, 0.96))
      .withLightness((hsl.lightness + brighten - darken).clamp(0.42, 0.62));

  return saturated.toColor();
}
