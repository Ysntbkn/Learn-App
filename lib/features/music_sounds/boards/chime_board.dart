import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/board_frame.dart';
import 'package:mini_kasif/features/music_sounds/widgets/floating_music_decoration.dart';

class ChimeBoard extends StatefulWidget {
  const ChimeBoard({
    super.key,
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final Instrument instrument;
  final MusicNote activeNote;
  final ValueChanged<MusicNote> onNoteTap;

  @override
  State<ChimeBoard> createState() => _ChimeBoardState();
}

class _ChimeBoardState extends State<ChimeBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _nextIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _playShake() {
    final note = widget.instrument.notes[_nextIndex];
    _nextIndex = (_nextIndex + 1) % widget.instrument.notes.length;
    widget.onNoteTap(note);
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return BoardFrame(
      aspectRatio: 2.0,
      skyTop: const Color(0xFF67C8FF),
      skyBottom: const Color(0xFFC0F3FF),
      fieldTop: const Color(0xFFFDF0A6),
      fieldBottom: const Color(0xFFFFB45E),
      pathColor: const Color(0xFFFFF5D2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shakerWidth = constraints.maxWidth * 0.44;
          final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
          final shakerCacheWidth = (shakerWidth * devicePixelRatio).ceil();

          return Stack(
            children: [
              Positioned(
                left: 28,
                top: 20,
                child: FloatingMusicDecoration(
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
              Positioned(
                right: 34,
                top: 26,
                child: FloatingMusicDecoration(
                  color: const Color(0xFFFFF0A6).withValues(alpha: 0.88),
                ),
              ),
              Align(
                alignment: const Alignment(0.18, -0.08),
                child: GestureDetector(
                  onTap: _playShake,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final t = _controller.value;
                      final swing = math.sin(t * math.pi * 4) * (1 - t) * 0.26;
                      final driftX = -math.sin(t * math.pi) * 18;
                      final driftY = math.sin(t * math.pi) * 10;
                      final trailOpacity = (1 - t).clamp(0.0, 1.0);

                      Widget trail({
                        required double dx,
                        required double dy,
                        required double rotation,
                        required double opacity,
                      }) {
                        return Opacity(
                          opacity: opacity * trailOpacity,
                          child: Transform.translate(
                            offset: Offset(dx, dy),
                            child: Transform.rotate(
                              angle: rotation,
                              alignment: const Alignment(0.78, 0.84),
                              child: Image.asset(
                                'assets/music/instruments/chingirak.png',
                                width: shakerWidth,
                                fit: BoxFit.contain,
                                cacheWidth: shakerCacheWidth,
                                filterQuality: FilterQuality.high,
                              ),
                            ),
                          ),
                        );
                      }

                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          if (t > 0.02)
                            trail(
                              dx: -shakerWidth * 0.20,
                              dy: shakerWidth * 0.12,
                              rotation: -0.30,
                              opacity: 0.18,
                            ),
                          if (t > 0.06)
                            trail(
                              dx: -shakerWidth * 0.10,
                              dy: shakerWidth * 0.05,
                              rotation: -0.14,
                              opacity: 0.28,
                            ),
                          Transform.translate(
                            offset: Offset(driftX, driftY),
                            child: Transform.rotate(
                              angle: swing,
                              alignment: const Alignment(0.78, 0.84),
                              child: child,
                            ),
                          ),
                        ],
                      );
                    },
                    child: Image.asset(
                      'assets/music/instruments/chingirak.png',
                      width: shakerWidth,
                      fit: BoxFit.contain,
                      cacheWidth: shakerCacheWidth,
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
