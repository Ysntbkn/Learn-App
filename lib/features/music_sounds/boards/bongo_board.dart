import 'package:flutter/material.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/board_frame.dart';
import 'package:mini_kasif/features/music_sounds/widgets/floating_music_decoration.dart';

class BongoBoard extends StatefulWidget {
  const BongoBoard({
    super.key,
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final Instrument instrument;
  final MusicNote activeNote;
  final ValueChanged<MusicNote> onNoteTap;

  @override
  State<BongoBoard> createState() => _BongoBoardState();
}

class _BongoBoardState extends State<BongoBoard> {
  int _nextIndex = 0;
  bool _lastLeft = true;
  int _strikeSeed = 0;

  void _strike({required bool left}) {
    final note = widget.instrument.notes[_nextIndex];
    _nextIndex = (_nextIndex + 1) % widget.instrument.notes.length;
    setState(() {
      _lastLeft = left;
      _strikeSeed++;
    });
    widget.onNoteTap(note);
  }

  @override
  Widget build(BuildContext context) {
    return BoardFrame(
      aspectRatio: 1.98,
      skyTop: const Color(0xFFFFD8A0),
      skyBottom: const Color(0xFFFFF1D0),
      fieldTop: const Color(0xFFA8F194),
      fieldBottom: const Color(0xFF58AC39),
      pathColor: const Color(0xFFFFE8B8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final leftWidth = constraints.maxWidth * 0.22;
          final rightWidth = constraints.maxWidth * 0.18;

          return Stack(
            children: [
              Positioned(
                right: 26,
                top: 22,
                child: FloatingMusicDecoration(
                  color: const Color(0xFFFFEFA6).withValues(alpha: 0.86),
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.62),
                child: Container(
                  width: constraints.maxWidth * 0.26,
                  height: constraints.maxHeight * 0.08,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8A6442),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(-0.16, 0.06),
                child: GestureDetector(
                  onTap: () => _strike(left: true),
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey('bongo-left-$_strikeSeed'),
                    tween: Tween(begin: _lastLeft ? 1.1 : 1, end: 1),
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    builder: (context, scale, child) {
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: _BongoDrum(
                      width: leftWidth,
                      height: constraints.maxHeight * 0.42,
                      shellColor: const Color(0xFFE66A47),
                      headColor: const Color(0xFFFFEAC0),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0.18, 0.12),
                child: GestureDetector(
                  onTap: () => _strike(left: false),
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey('bongo-right-$_strikeSeed'),
                    tween: Tween(begin: _lastLeft ? 1 : 1.1, end: 1),
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    builder: (context, scale, child) {
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: _BongoDrum(
                      width: rightWidth,
                      height: constraints.maxHeight * 0.36,
                      shellColor: const Color(0xFFFFA33E),
                      headColor: const Color(0xFFFFF0CE),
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

class _BongoDrum extends StatelessWidget {
  const _BongoDrum({
    required this.width,
    required this.height,
    required this.shellColor,
    required this.headColor,
  });

  final double width;
  final double height;
  final Color shellColor;
  final Color headColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: height * 0.12,
            child: Container(
              width: width * 0.82,
              height: height * 0.8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    shellColor,
                    Color.lerp(shellColor, const Color(0xFF7A301D), 0.28) ??
                        shellColor,
                  ],
                ),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(width * 0.22),
                  bottom: Radius.circular(width * 0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: shellColor.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: width,
            height: height * 0.26,
            decoration: BoxDecoration(
              color: headColor,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.82),
                width: 3,
              ),
            ),
          ),
          Positioned(
            top: height * 0.12,
            child: Container(
              width: width * 0.16,
              height: height * 0.58,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
