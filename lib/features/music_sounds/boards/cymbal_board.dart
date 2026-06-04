import 'package:flutter/material.dart';
import 'package:mini_kasif/features/music_sounds/boards/drum_board.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/board_frame.dart';
import 'package:mini_kasif/features/music_sounds/widgets/floating_music_decoration.dart';

class CymbalBoard extends StatefulWidget {
  const CymbalBoard({
    super.key,
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final Instrument instrument;
  final MusicNote activeNote;
  final ValueChanged<MusicNote> onNoteTap;

  @override
  State<CymbalBoard> createState() => _CymbalBoardState();
}

class _CymbalBoardState extends State<CymbalBoard> {
  int _nextIndex = 0;
  int _strikeSeed = 0;
  bool _lastStrikeLeft = true;

  void _strike({required bool left}) {
    final note = widget.instrument.notes[_nextIndex];
    _nextIndex = (_nextIndex + 1) % widget.instrument.notes.length;
    setState(() {
      _strikeSeed++;
      _lastStrikeLeft = left;
    });
    widget.onNoteTap(note);
  }

  @override
  Widget build(BuildContext context) {
    return BoardFrame(
      aspectRatio: 2.02,
      skyTop: const Color(0xFF85D7FF),
      skyBottom: const Color(0xFFDDF7FF),
      fieldTop: const Color(0xFFFFF2B0),
      fieldBottom: const Color(0xFFFFCF73),
      pathColor: const Color(0xFFFFE9BA),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cymbalWidth = constraints.maxWidth * 0.26;
          final cymbalHeight = constraints.maxHeight * 0.12;

          return Stack(
            children: [
              Positioned(
                left: 28,
                top: 24,
                child: FloatingMusicDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
              Positioned(
                right: 30,
                top: 20,
                child: FloatingMusicDecoration(
                  color: const Color(0xFFFFF3AE).withValues(alpha: 0.84),
                ),
              ),
              Positioned(
                left: constraints.maxWidth * 0.22,
                top: constraints.maxHeight * 0.28,
                child: SizedBox(
                  width: constraints.maxWidth * 0.14,
                  height: constraints.maxHeight * 0.42,
                  child: const DrumStand(),
                ),
              ),
              Positioned(
                right: constraints.maxWidth * 0.22,
                top: constraints.maxHeight * 0.28,
                child: SizedBox(
                  width: constraints.maxWidth * 0.14,
                  height: constraints.maxHeight * 0.42,
                  child: const DrumStand(),
                ),
              ),
              Align(
                alignment: const Alignment(-0.42, -0.1),
                child: GestureDetector(
                  onTap: () => _strike(left: true),
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey('cymbal-left-$_strikeSeed'),
                    tween: Tween(begin: _lastStrikeLeft ? 1.12 : 1, end: 1),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    builder: (context, scale, child) {
                      return Transform.rotate(
                        angle:
                            -0.12 + (_lastStrikeLeft ? (scale - 1) * 0.24 : 0),
                        child: Transform.scale(scale: scale, child: child),
                      );
                    },
                    child: _ToyCymbal(
                      width: cymbalWidth,
                      height: cymbalHeight,
                      colors: const [Color(0xFFFFE58F), Color(0xFFFFB833)],
                    ),
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0.42, -0.1),
                child: GestureDetector(
                  onTap: () => _strike(left: false),
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey('cymbal-right-$_strikeSeed'),
                    tween: Tween(begin: _lastStrikeLeft ? 1 : 1.12, end: 1),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    builder: (context, scale, child) {
                      return Transform.rotate(
                        angle:
                            0.12 + (!_lastStrikeLeft ? (scale - 1) * -0.24 : 0),
                        child: Transform.scale(scale: scale, child: child),
                      );
                    },
                    child: _ToyCymbal(
                      width: cymbalWidth,
                      height: cymbalHeight,
                      colors: const [Color(0xFFFFF0A8), Color(0xFFFFBF47)],
                    ),
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.5),
                child: GestureDetector(
                  onTap: () => _strike(left: _lastStrikeLeft),
                  child: Container(
                    width: constraints.maxWidth * 0.26,
                    height: constraints.maxHeight * 0.08,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8C6D4F),
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 6),
                        ),
                      ],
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

class _ToyCymbal extends StatelessWidget {
  const _ToyCymbal({
    required this.width,
    required this.height,
    required this.colors,
  });

  final double width;
  final double height;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.28),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: height * 0.34,
            height: height * 0.34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ),
      ),
    );
  }
}
