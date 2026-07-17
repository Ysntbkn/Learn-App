import 'package:flutter/material.dart';

import 'instrument_kind.dart';
import 'music_note.dart';

class Instrument {
  const Instrument({
    required this.title,
    required this.emoji,
    required this.colors,
    required this.kind,
    required this.notes,
  });

  final String title;
  final String emoji;
  final List<Color> colors;
  final InstrumentKind kind;
  final List<MusicNote> notes;
}
