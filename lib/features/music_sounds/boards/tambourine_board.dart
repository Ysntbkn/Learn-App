import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/board_frame.dart';
import 'package:mini_kasif/features/music_sounds/widgets/floating_music_decoration.dart';

class TambourineBoard extends StatefulWidget {
  const TambourineBoard({
    super.key,
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final Instrument instrument;
  final MusicNote activeNote;
  final ValueChanged<MusicNote> onNoteTap;

  @override
  State<TambourineBoard> createState() => _TambourineBoardState();
}

class _TambourineBoardState extends State<TambourineBoard> {
  int _nextNoteIndex = 0;
  int _strikeSeed = 0;

  void _handleStrike() {
    final notes = widget.instrument.notes;
    if (notes.isEmpty) {
      return;
    }

    final note = notes[_nextNoteIndex % notes.length];
    _nextNoteIndex = (_nextNoteIndex + 1) % notes.length;
    setState(() => _strikeSeed++);
    widget.onNoteTap(note);
  }

  @override
  Widget build(BuildContext context) {
    return BoardFrame(
      aspectRatio: 1.9,
      skyTop: const Color(0xFFFFC581),
      skyBottom: const Color(0xFFFFF2CA),
      fieldTop: const Color(0xFFA8F17A),
      fieldBottom: const Color(0xFF4FAE34),
      pathColor: const Color(0xFFFFE3B0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tambourineWidth = constraints.maxWidth * 0.42;
          final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
          final tambourineCacheWidth = (tambourineWidth * devicePixelRatio)
              .ceil();

          return Stack(
            children: [
              Positioned(
                left: 28,
                top: 22,
                child: FloatingMusicDecoration(
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
              Positioned(
                right: 34,
                top: 24,
                child: FloatingMusicDecoration(
                  color: const Color(0xFFFFF2A8).withValues(alpha: 0.88),
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.06),
                child: GestureDetector(
                  onTap: _handleStrike,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(_strikeSeed),
                    tween: Tween(begin: 1.07, end: 1),
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    builder: (context, scale, child) {
                      final tilt =
                          math.sin(_strikeSeed * 1.2) * 0.04 * (scale - 1) * 14;
                      return Transform.rotate(
                        angle: tilt,
                        child: Transform.scale(scale: scale, child: child),
                      );
                    },
                    child: Image.asset(
                      'assets/music/instruments/tef.png',
                      width: tambourineWidth,
                      fit: BoxFit.contain,
                      cacheWidth: tambourineCacheWidth,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
