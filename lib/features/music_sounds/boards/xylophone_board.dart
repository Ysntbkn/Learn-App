import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/board_frame.dart';

class XylophoneBoard extends StatelessWidget {
  const XylophoneBoard({
    super.key,
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final Instrument instrument;
  final MusicNote activeNote;
  final ValueChanged<MusicNote> onNoteTap;

  static const List<Color> _barColors = [
    Color(0xFFFF4B88),
    Color(0xFFFF9800),
    Color(0xFFFFD635),
    Color(0xFFB6F300),
    Color(0xFF52DC00),
    Color(0xFF3AD8FF),
    Color(0xFF43A9FF),
    Color(0xFFB96AFF),
  ];

  static const List<double> _barCenterX = [
    0.205,
    0.315,
    0.415,
    0.515,
    0.615,
    0.720,
    0.820,
    0.920,
  ];

  static const List<double> _barWidth = [
    0.094,
    0.086,
    0.082,
    0.079,
    0.078,
    0.074,
    0.072,
    0.072,
  ];

  static const List<double> _barTop = [
    0.105,
    0.125,
    0.140,
    0.155,
    0.170,
    0.188,
    0.205,
    0.222,
  ];

  static const List<double> _barHeight = [
    0.742,
    0.690,
    0.650,
    0.610,
    0.572,
    0.530,
    0.492,
    0.454,
  ];

  @override
  Widget build(BuildContext context) {
    return BoardFrame(
      aspectRatio: 2.093,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final topRailLeft = constraints.maxWidth * 0.12;
          final topRailTop = constraints.maxHeight * 0.29;
          final topRailWidth = constraints.maxWidth * 0.82;
          final topRailHeight = constraints.maxHeight * 0.045;
          final bottomRailLeft = constraints.maxWidth * 0.12;
          final bottomRailTop = constraints.maxHeight * 0.60;
          final bottomRailWidth = constraints.maxWidth * 0.82;
          final bottomRailHeight = constraints.maxHeight * 0.045;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: topRailLeft,
                top: topRailTop,
                width: topRailWidth,
                height: topRailHeight,
                child: const _WoodRail(angleDegrees: 5),
              ),
              Positioned(
                left: bottomRailLeft,
                top: bottomRailTop,
                width: bottomRailWidth,
                height: bottomRailHeight,
                child: const _WoodRail(angleDegrees: -4),
              ),
              Positioned(
                right: constraints.maxWidth * 0.05,
                top: constraints.maxHeight * 0.31,
                width: constraints.maxWidth * 0.026,
                height: constraints.maxHeight * 0.10,
                child: const _RailPeg(),
              ),
              Positioned(
                right: constraints.maxWidth * 0.05,
                top: constraints.maxHeight * 0.58,
                width: constraints.maxWidth * 0.026,
                height: constraints.maxHeight * 0.10,
                child: const _RailPeg(),
              ),
              ...List.generate(
                math.min(instrument.notes.length, _barColors.length),
                (index) {
                  final note = instrument.notes[index];
                  final isActive = note == activeNote;
                  final barWidth = constraints.maxWidth * _barWidth[index];
                  final barLeft =
                      constraints.maxWidth * _barCenterX[index] -
                      barWidth / 2;
                  final barHeight = constraints.maxHeight * _barHeight[index];
                  final barTop = constraints.maxHeight * _barTop[index];

                  return Positioned(
                    left: barLeft,
                    top: barTop,
                    width: barWidth,
                    height: barHeight,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onNoteTap(note),
                      child: _XylophoneBar(
                        color: _barColors[index],
                        label: note.label,
                        isActive: isActive,
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _XylophoneBar extends StatelessWidget {
  const _XylophoneBar({
    required this.color,
    required this.label,
    required this.isActive,
  });

  final Color color;
  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isActive ? 1.035 : 1,
      duration: const Duration(milliseconds: 160),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(color, Colors.white, 0.30)!,
              color,
              Color.lerp(color, Colors.black, 0.10)!,
            ],
            stops: const [0, 0.72, 1],
          ),
          border: Border.all(
            color: Color.lerp(color, Colors.black, 0.34)!,
            width: isActive ? 4.5 : 3,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: isActive ? 0.42 : 0.22),
              blurRadius: isActive ? 20 : 12,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 10,
              child: Center(
                child: FractionallySizedBox(
                  widthFactor: 0.72,
                  child: Container(
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.88),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.52),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: AppTextStyles.body(
                    size: 18,
                    weight: FontWeight.w800,
                    color: Color.lerp(color, Colors.black, 0.25)!,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WoodRail extends StatelessWidget {
  const _WoodRail({required this.angleDegrees});

  final double angleDegrees;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angleDegrees * math.pi / 180,
      alignment: Alignment.center,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFED95D), Color(0xFFF3B628)],
          ),
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22A15A00),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _RailPeg extends StatelessWidget {
  const _RailPeg();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFED95D), Color(0xFFF3B628)],
          ),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
