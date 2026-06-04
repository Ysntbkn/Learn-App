import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument_kind.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/screens/instrument_play_screen.dart';
import 'package:mini_kasif/shared/widgets/category_grid.dart';
import 'package:mini_kasif/shared/widgets/menu_card.dart';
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

const List<MusicNote> _drumSetNotes = [
  MusicNote('Crash', 'Crash', 523.25, 'do_high'),
  MusicNote('High Tom', 'High', 293.66, 're'),
  MusicNote('Mid Tom', 'Mid', 329.63, 'mi'),
  MusicNote('Ride', 'Ride', 493.88, 'si'),
  MusicNote('Left Tom', 'Left', 349.23, 'fa'),
  MusicNote('Kick', 'Kick', 261.63, 'do'),
  MusicNote('Snare', 'Snare', 440.00, 'la'),
];

class MusicSoundsScreen extends StatelessWidget {
  const MusicSoundsScreen({super.key});

  static const List<Instrument> _instruments = [
    Instrument(
      title: 'Çıngırak',
      emoji: '🪇',
      colors: [Color(0xFFFFF0D6), Color(0xFFFFD087)],
      kind: InstrumentKind.chime,
      notes: _defaultNotes,
    ),
    Instrument(
      title: 'Tef',
      emoji: '🪘',
      colors: [Color(0xFFFFE4D9), Color(0xFFFFB69C)],
      kind: InstrumentKind.tambourine,
      notes: _defaultNotes,
    ),
    Instrument(
      title: 'Ksilofon',
      emoji: '🎼',
      colors: [Color(0xFFFFD8F0), Color(0xFFFFA9D6)],
      kind: InstrumentKind.xylophone,
      notes: _xylophoneNotes,
    ),
    Instrument(
      title: 'Mini Piyano',
      emoji: '🎹',
      colors: [Color(0xFFE8F3FF), Color(0xFFBFDDF7)],
      kind: InstrumentKind.piano,
      notes: _defaultNotes,
    ),
    Instrument(
      title: 'Davul',
      emoji: '🥁',
      colors: [Color(0xFFFFE2DB), Color(0xFFFFB59F)],
      kind: InstrumentKind.drum,
      notes: _drumSetNotes,
    ),
    Instrument(
      title: 'Zil',
      emoji: '◎',
      colors: [Color(0xFFFFF0B8), Color(0xFFFFD86A)],
      kind: InstrumentKind.cymbal,
      notes: _defaultNotes,
    ),
    Instrument(
      title: 'Üçgen',
      emoji: '△',
      colors: [Color(0xFFDFF8FF), Color(0xFFA7E1FF)],
      kind: InstrumentKind.triangle,
      notes: _defaultNotes,
    ),
    Instrument(
      title: 'Bongo',
      emoji: '◍',
      colors: [Color(0xFFFFE8D8), Color(0xFFFFB98B)],
      kind: InstrumentKind.bongo,
      notes: _defaultNotes,
    ),
  ];

  Widget _buildInstrumentIcon(Instrument instrument) {
    switch (instrument.kind) {
      case InstrumentKind.chime:
        return Image.asset(
          'assets/music/instruments/chingirak.png',
          fit: BoxFit.contain,
        );
      case InstrumentKind.tambourine:
        return Image.asset(
          'assets/music/instruments/tef.png',
          fit: BoxFit.contain,
        );
      case InstrumentKind.xylophone:
        return Image.asset(
          'assets/music/instruments/xylophone.png',
          fit: BoxFit.contain,
        );
      case InstrumentKind.piano:
        return Image.asset(
          'assets/music/instruments/piano.png',
          fit: BoxFit.contain,
        );
      case InstrumentKind.drum:
        return SvgPicture.asset(
          'assets/music/instruments/drumps2.svg',
          fit: BoxFit.contain,
        );
      case InstrumentKind.cymbal:
        return const Icon(
          Icons.album_rounded,
          size: 56,
          color: Color(0xFF8C5D00),
        );
      case InstrumentKind.triangle:
        return const Icon(
          Icons.change_history_rounded,
          size: 56,
          color: Color(0xFF3E7FA7),
        );
      case InstrumentKind.bongo:
        return const Icon(
          Icons.trip_origin_rounded,
          size: 56,
          color: Color(0xFFC6632B),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return MiniKasifScaffold(
      title: 'Müzik ve Sesler',
      showBack: true,
      onBackTap: () {
        audio.playBack();
        Navigator.of(context).pop();
      },
      child: CategoryGrid(
        minTileWidth: 168,
        maxCrossAxisCount: 5,
        spacing: 14,
        childAspectRatio: 1.08,
        children: _instruments.map((instrument) {
          return MenuCard(
            title: instrument.title,
            colors: instrument.colors,
            titleStyle: AppTextStyles.cardTitle.copyWith(
              fontSize: 16,
              color: const Color(0xFF223454),
            ),
            iconChild: Padding(
              padding: const EdgeInsets.all(10),
              child: Center(child: _buildInstrumentIcon(instrument)),
            ),
            onTap: () {
              audio.playTap();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => InstrumentPlayScreen(instrument: instrument),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}
