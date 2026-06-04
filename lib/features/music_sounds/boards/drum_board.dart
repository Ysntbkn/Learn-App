import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/board_frame.dart';
import 'package:mini_kasif/features/music_sounds/widgets/floating_music_decoration.dart';

class DrumBoard extends StatefulWidget {
  const DrumBoard({
    super.key,
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final Instrument instrument;
  final MusicNote activeNote;
  final ValueChanged<MusicNote> onNoteTap;

  @override
  State<DrumBoard> createState() => _DrumBoardState();
}

class _DrumBoardState extends State<DrumBoard> {
  static const List<_DrumPartSpec> _parts = [
    _DrumPartSpec(
      noteIndex: 0,
      assetPath: 'assets/music/instruments/drum/crash.svg',
      centerX: 0.24,
      centerY: 0.24,
      sizeFactor: 0.18,
      aspectRatio: 756.16 / 756.15,
    ),
    _DrumPartSpec(
      noteIndex: 1,
      assetPath: 'assets/music/instruments/drum/high_tom.svg',
      centerX: 0.42,
      centerY: 0.34,
      sizeFactor: 0.14,
      aspectRatio: 1,
    ),
    _DrumPartSpec(
      noteIndex: 2,
      assetPath: 'assets/music/instruments/drum/mid_tom.svg',
      centerX: 0.57,
      centerY: 0.34,
      sizeFactor: 0.14,
      aspectRatio: 534.0 / 537.2,
    ),
    _DrumPartSpec(
      noteIndex: 3,
      assetPath: 'assets/music/instruments/drum/ride.svg',
      centerX: 0.76,
      centerY: 0.24,
      sizeFactor: 0.18,
      aspectRatio: 756.3 / 756.1,
    ),
    _DrumPartSpec(
      noteIndex: 4,
      assetPath: 'assets/music/instruments/drum/left_tom.svg',
      centerX: 0.31,
      centerY: 0.57,
      sizeFactor: 0.17,
      aspectRatio: 743.4 / 743.3,
    ),
    _DrumPartSpec(
      noteIndex: 5,
      assetPath: 'assets/music/instruments/drum/kick.svg',
      centerX: 0.50,
      centerY: 0.65,
      sizeFactor: 0.25,
      aspectRatio: 1251.3 / 1251.4,
    ),
    _DrumPartSpec(
      noteIndex: 6,
      assetPath: 'assets/music/instruments/drum/snare.svg',
      centerX: 0.69,
      centerY: 0.57,
      sizeFactor: 0.17,
      aspectRatio: 1,
    ),
  ];

  late final List<int> _pulseSeeds = List<int>.filled(_parts.length, 0);

  void _tapPart(_DrumPartSpec part) {
    if (part.noteIndex >= widget.instrument.notes.length) {
      return;
    }

    setState(() {
      _pulseSeeds[part.noteIndex]++;
    });
    widget.onNoteTap(widget.instrument.notes[part.noteIndex]);
  }

  @override
  Widget build(BuildContext context) {
    return BoardFrame(
      aspectRatio: 2.04,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 28,
                top: 22,
                child: FloatingMusicDecoration(
                  color: const Color(0xFFE7E0D6),
                  scale: 0.95,
                ),
              ),
              Positioned(
                right: 30,
                top: 26,
                child: FloatingMusicDecoration(
                  color: const Color(0xFFE6B93E),
                  scale: 1,
                ),
              ),
              ..._parts.map((part) {
                if (part.noteIndex >= widget.instrument.notes.length) {
                  return const SizedBox.shrink();
                }

                final width = constraints.maxWidth * part.sizeFactor;
                final height = width / part.aspectRatio;

                return Positioned(
                  left: constraints.maxWidth * part.centerX - width / 2,
                  top: constraints.maxHeight * part.centerY - height / 2,
                  width: width,
                  height: height,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => _tapPart(part),
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(
                          'drum-${part.noteIndex}-${_pulseSeeds[part.noteIndex]}',
                        ),
                      tween: Tween(begin: 1.12, end: 1),
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      builder: (context, scale, child) {
                        return Transform.scale(scale: scale, child: child);
                      },
                        child: SizedBox(
                          width: width,
                          height: height,
                          child: SvgPicture.asset(
                            part.assetPath,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class DrumStand extends StatelessWidget {
  const DrumStand({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _DrumStandPainter(), size: Size.infinite),
    );
  }
}

class _DrumPartSpec {
  const _DrumPartSpec({
    required this.noteIndex,
    required this.assetPath,
    required this.centerX,
    required this.centerY,
    required this.sizeFactor,
    required this.aspectRatio,
  });

  final int noteIndex;
  final String assetPath;
  final double centerX;
  final double centerY;
  final double sizeFactor;
  final double aspectRatio;
}

class _DrumStandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF8E7B68)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final midX = size.width / 2;
    canvas.drawLine(Offset(midX, 0), Offset(midX, size.height * 0.68), paint);
    canvas.drawLine(
      Offset(midX, size.height * 0.68),
      Offset(size.width * 0.18, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(midX, size.height * 0.68),
      Offset(size.width * 0.82, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
