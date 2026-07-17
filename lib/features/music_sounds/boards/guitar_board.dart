import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/board_frame.dart';

class GuitarBoard extends StatefulWidget {
  const GuitarBoard({
    super.key,
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final Instrument instrument;
  final MusicNote activeNote;
  final ValueChanged<MusicNote> onNoteTap;

  @override
  State<GuitarBoard> createState() => _GuitarBoardState();
}

class _GuitarBoardState extends State<GuitarBoard> {
  static const String _assetRoot = 'assets/music/instruments/gitar';
  static const double _canvasWidth = 5231;
  static const double _canvasHeight = 1792;
  static const double _cropTop = 140;
  static const double _cropBottom = 100;
  static const double _visibleHeight = _canvasHeight - _cropTop - _cropBottom;
  static const double _visualScale = 1.18;
  static const double _maxBoardWidth = 1900;

  static const List<_GuitarStringSpec> _strings = [
    _GuitarStringSpec(
      noteIndex: 0,
      assetPath: '$_assetRoot/tel 1.png',
      centerYFactor: 0.142,
      color: Color(0xFFE7E8EA),
      strokeWidth: 1.6,
    ),
    _GuitarStringSpec(
      noteIndex: 1,
      assetPath: '$_assetRoot/tel 2.png',
      centerYFactor: 0.253,
      color: Color(0xFFD8DADC),
      strokeWidth: 1.8,
    ),
    _GuitarStringSpec(
      noteIndex: 2,
      assetPath: '$_assetRoot/tel 3.png',
      centerYFactor: 0.391,
      color: Color(0xFFDFC37A),
      strokeWidth: 2.2,
    ),
    _GuitarStringSpec(
      noteIndex: 3,
      assetPath: '$_assetRoot/tel 4.png',
      centerYFactor: 0.532,
      color: Color(0xFFD5B15F),
      strokeWidth: 2.7,
    ),
    _GuitarStringSpec(
      noteIndex: 4,
      assetPath: '$_assetRoot/tel 5.png',
      centerYFactor: 0.662,
      color: Color(0xFFC89D4E),
      strokeWidth: 3.1,
    ),
    _GuitarStringSpec(
      noteIndex: 5,
      assetPath: '$_assetRoot/tel 6.png',
      centerYFactor: 0.778,
      color: Color(0xFFBE8D3C),
      strokeWidth: 3.6,
    ),
  ];

  late final List<int> _pluckSeeds = List<int>.filled(_strings.length, 0);

  void _pluckString(_GuitarStringSpec string) {
    if (string.noteIndex >= widget.instrument.notes.length) {
      return;
    }

    setState(() {
      _pluckSeeds[string.noteIndex]++;
    });

    widget.onNoteTap(widget.instrument.notes[string.noteIndex]);
  }

  @override
  Widget build(BuildContext context) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxBoardWidth),
        child: Transform.scale(
          alignment: Alignment.topCenter,
          scale: _visualScale,
          child: BoardFrame(
            aspectRatio: _canvasWidth / _visibleHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final boardWidth = constraints.maxWidth;
                final scale = boardWidth / _canvasWidth;
                final boardHeight = constraints.maxHeight;
                final fullImageHeight = _canvasHeight * scale;
                final stringCacheWidth =
                    (boardWidth * devicePixelRatio * _visualScale).ceil();
                final boardCacheWidth =
                    (boardWidth * devicePixelRatio * _visualScale).ceil();
                final boardCacheHeight =
                    (boardHeight * devicePixelRatio * _visualScale).ceil();

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: ClipRect(
                        child: Transform.translate(
                          offset: Offset(0, -_cropTop * scale),
                          child: SizedBox(
                            width: boardWidth,
                            height: fullImageHeight,
                            child: Image.asset(
                              '$_assetRoot/gitar tahtas\u0131.png',
                              fit: BoxFit.fill,
                              cacheWidth: boardCacheWidth,
                              cacheHeight: boardCacheHeight,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ),
                      ),
                    ),
                    ..._strings.map(
                      (string) => _buildStringLayer(
                        string,
                        constraints,
                        scale,
                        stringCacheWidth,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStringLayer(
    _GuitarStringSpec string,
    BoxConstraints constraints,
    double scale,
    int stringCacheWidth,
  ) {
    if (string.noteIndex >= widget.instrument.notes.length) {
      return const SizedBox.shrink();
    }

    final rawHeight = _stringAssetHeight(string.assetPath);
    final stringHeight = rawHeight * scale;
    final centerY = constraints.maxHeight * string.centerYFactor;
    final top = centerY - (stringHeight / 2);
    final note = widget.instrument.notes[string.noteIndex];
    final isActive = note == widget.activeNote;

    return Positioned(
      left: 0,
      right: 0,
      top: top - (constraints.maxHeight * 0.03),
      height: stringHeight + (constraints.maxHeight * 0.06),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => _pluckString(string),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: (constraints.maxHeight * 0.03),
              height: stringHeight,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: isActive ? 1 : 0.985,
                  duration: const Duration(milliseconds: 120),
                  child: Image.asset(
                    string.assetPath,
                    fit: BoxFit.fill,
                    cacheWidth: stringCacheWidth,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(
                    'guitar-${string.noteIndex}-${_pluckSeeds[string.noteIndex]}',
                  ),
                  tween: Tween(begin: 1, end: 0),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    final amplitude = (12 + (string.noteIndex * 1.4)) * value;
                    return Opacity(
                      opacity: value,
                      child: CustomPaint(
                        painter: _StringVibrationPainter(
                          color: string.color,
                          amplitude: amplitude,
                          strokeWidth: string.strokeWidth,
                          progress: 1 - value,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _stringAssetHeight(String assetPath) {
    return switch (assetPath) {
      '$_assetRoot/tel 1.png' => 23,
      '$_assetRoot/tel 2.png' => 25,
      '$_assetRoot/tel 3.png' => 30,
      '$_assetRoot/tel 4.png' => 38,
      '$_assetRoot/tel 5.png' => 40,
      _ => 47,
    };
  }
}

class _GuitarStringSpec {
  const _GuitarStringSpec({
    required this.noteIndex,
    required this.assetPath,
    required this.centerYFactor,
    required this.color,
    required this.strokeWidth,
  });

  final int noteIndex;
  final String assetPath;
  final double centerYFactor;
  final Color color;
  final double strokeWidth;
}

class _StringVibrationPainter extends CustomPainter {
  const _StringVibrationPainter({
    required this.color,
    required this.amplitude,
    required this.strokeWidth,
    required this.progress,
  });

  final Color color;
  final double amplitude;
  final double strokeWidth;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final path = Path()..moveTo(0, centerY);
    final phase = progress * math.pi * 7;

    for (double x = 0; x <= size.width; x += 10) {
      final normalized = x / size.width;
      final envelope = math.sin(normalized * math.pi);
      final y =
          centerY +
          (math.sin((normalized * math.pi * 10) + phase) *
              amplitude *
              envelope);
      path.lineTo(x, y);
    }

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth + 1.4
      ..color = color.withValues(alpha: 0.22);
    final stringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        colors: [
          color.withValues(alpha: 0.86),
          Colors.white.withValues(alpha: 0.94),
          color.withValues(alpha: 0.86),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, stringPaint);
  }

  @override
  bool shouldRepaint(covariant _StringVibrationPainter oldDelegate) {
    return oldDelegate.amplitude != amplitude ||
        oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.color != color;
  }
}
