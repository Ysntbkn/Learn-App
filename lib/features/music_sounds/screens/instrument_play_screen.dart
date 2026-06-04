import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/music_sounds/boards/bongo_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/chime_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/cymbal_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/drum_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/piano_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/tambourine_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/triangle_board.dart';
import 'package:mini_kasif/features/music_sounds/boards/xylophone_board.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument_kind.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/floating_music_decoration.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:provider/provider.dart';

class InstrumentPlayScreen extends StatefulWidget {
  const InstrumentPlayScreen({super.key, required this.instrument});

  final Instrument instrument;

  @override
  State<InstrumentPlayScreen> createState() => _InstrumentPlayScreenState();
}

class _InstrumentPlayScreenState extends State<InstrumentPlayScreen> {
  MusicNote? _activeNote;

  Future<void> _handleNoteTap(MusicNote note) async {
    setState(() => _activeNote = note);
    await context.read<AudioSettingsService>().playNote(
      note.frequency,
      assetKey: note.assetKey,
    );
  }

  Widget _buildBoard(MusicNote activeNote) {
    switch (widget.instrument.kind) {
      case InstrumentKind.chime:
        return ChimeBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.tambourine:
        return TambourineBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.xylophone:
        return XylophoneBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.piano:
        return PianoBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.drum:
        return DrumBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.cymbal:
        return CymbalBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.triangle:
        return TriangleBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
      case InstrumentKind.bongo:
        return BongoBoard(
          instrument: widget.instrument,
          activeNote: activeNote,
          onNoteTap: _handleNoteTap,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final activeNote = _activeNote ?? widget.instrument.notes.first;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F1E8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.screenPadding,
            12,
            AppSizes.screenPadding,
            AppSizes.screenPadding,
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                child: BackButtonWidget(
                  onTap: () {
                    audio.playBack();
                    Navigator.of(context).pop();
                  },
                ),
              ),
              Positioned(
                left: 84,
                top: 18,
                child: FloatingMusicDecoration(
                  color: const Color(0xFFE9893B),
                  scale: 1.1,
                ),
              ),
              Positioned(
                right: 34,
                top: 26,
                child: FloatingMusicDecoration(
                  color: const Color(0xFF42A5D9),
                  scale: 1.15,
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 44),
                    child: _buildBoard(activeNote),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
