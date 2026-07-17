import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/board_frame.dart';
import 'package:mini_kasif/features/music_sounds/widgets/floating_music_decoration.dart';

class TriangleBoard extends StatefulWidget {
  const TriangleBoard({
    super.key,
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final Instrument instrument;
  final MusicNote activeNote;
  final ValueChanged<MusicNote> onNoteTap;

  @override
  State<TriangleBoard> createState() => _TriangleBoardState();
}

class _TriangleBoardState extends State<TriangleBoard> {
  int _nextIndex = 0;
  int _strikeSeed = 0;

  void _strike() {
    final note = widget.instrument.notes[_nextIndex];
    _nextIndex = (_nextIndex + 1) % widget.instrument.notes.length;
    setState(() => _strikeSeed++);
    widget.onNoteTap(note);
  }

  @override
  Widget build(BuildContext context) {
    return BoardFrame(
      aspectRatio: 1.95,
      skyTop: const Color(0xFFA4EAFF),
      skyBottom: const Color(0xFFE6FBFF),
      fieldTop: const Color(0xFFD3FF9A),
      fieldBottom: const Color(0xFF78C84B),
      pathColor: const Color(0xFFFFEDC2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final triangleSize = math.min(
            constraints.maxWidth * 0.42,
            constraints.maxHeight * 0.62,
          );

          return Stack(
            children: [
              Positioned(
                left: 28,
                top: 20,
                child: FloatingMusicDecoration(
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
              Align(
                alignment: const Alignment(-0.06, 0.02),
                child: GestureDetector(
                  onTap: _strike,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey('triangle-$_strikeSeed'),
                    tween: Tween(begin: 1.08, end: 1),
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    builder: (context, scale, child) {
                      return Transform.rotate(
                        angle: (scale - 1) * 0.2,
                        child: Transform.scale(scale: scale, child: child),
                      );
                    },
                    child: SizedBox(
                      width: triangleSize,
                      height: triangleSize,
                      child: CustomPaint(painter: _TriangleInstrumentPainter()),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0.34, 0.06),
                child: GestureDetector(
                  onTap: _strike,
                  child: Transform.rotate(
                    angle: 0.42,
                    child: Container(
                      width: 14,
                      height: triangleSize * 0.42,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFEFF7FF), Color(0xFFBBCAD9)],
                        ),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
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

class _TriangleInstrumentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final framePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF9FDFF), Color(0xFFBACCDC)],
      ).createShader(Offset.zero & size);

    final ropePaint = Paint()
      ..color = const Color(0xFFFFD79A)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.5, 0),
      Offset(size.width * 0.5, size.height * 0.14),
      ropePaint,
    );

    final path = Path()
      ..moveTo(size.width * 0.5, size.height * 0.16)
      ..lineTo(size.width * 0.18, size.height * 0.76)
      ..lineTo(size.width * 0.82, size.height * 0.76)
      ..lineTo(size.width * 0.5, size.height * 0.16);
    canvas.drawPath(path, framePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
