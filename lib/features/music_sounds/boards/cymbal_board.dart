import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
  bool _swingLeft = true;

  void _strike() {
    final note = widget.instrument.notes[_nextIndex];
    _nextIndex = (_nextIndex + 1) % widget.instrument.notes.length;
    setState(() {
      _strikeSeed++;
      _swingLeft = !_swingLeft;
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
          final bellWidth = constraints.maxWidth * 0.88;
          final bellHeight = constraints.maxHeight * 1.04;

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
              Positioned.fill(
                child: Align(
                  alignment: const Alignment(0, 0.16),
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey('bell-glow-$_strikeSeed'),
                    tween: Tween(begin: 1, end: 0),
                    duration: const Duration(milliseconds: 520),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      final glowSize =
                          bellWidth * (0.70 + ((1 - value) * 0.24));

                      return IgnorePointer(
                        child: Opacity(
                          opacity: value * 0.75,
                          child: Container(
                            width: glowSize,
                            height: glowSize * 0.34,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              gradient: RadialGradient(
                                colors: [
                                  const Color(0xFFFFE27A),
                                  const Color(0xFFFFE27A).withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: const Alignment(0, -0.04),
                  child: GestureDetector(
                    onTap: _strike,
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey('bell-swing-$_strikeSeed'),
                      tween: Tween(begin: 1, end: 0),
                      duration: const Duration(milliseconds: 560),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        final normalized = 1 - value;
                        final swing =
                            math.sin(normalized * math.pi * 3.4) *
                            0.16 *
                            value *
                            (_swingLeft ? -1 : 1);
                        final scale = 1 + (value * 0.07);

                        return Transform.rotate(
                          angle: swing,
                          alignment: Alignment.topCenter,
                          child: Transform.scale(scale: scale, child: child),
                        );
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          SvgPicture.asset(
                            'assets/music/instruments/zil.svg',
                            width: bellWidth,
                            height: bellHeight,
                            fit: BoxFit.contain,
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
