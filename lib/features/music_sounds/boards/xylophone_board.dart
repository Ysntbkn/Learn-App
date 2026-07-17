import 'package:flutter/material.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';
import 'package:mini_kasif/features/music_sounds/widgets/board_frame.dart';

class XylophoneBoard extends StatefulWidget {
  const XylophoneBoard({
    super.key,
    required this.instrument,
    required this.activeNote,
    required this.onNoteTap,
  });

  final Instrument instrument;
  final MusicNote activeNote;
  final ValueChanged<MusicNote> onNoteTap;

  @override
  State<XylophoneBoard> createState() => _XylophoneBoardState();
}

class _XylophoneBoardState extends State<XylophoneBoard> {
  static const String _assetRoot = 'assets/music/instruments/xylophone';
  static const double _canvasWidth = 6959;
  static const double _canvasHeight = 3945;
  static const double _contentScale = 1.22;

  static const List<_XylophonePartSpec> _parts = [
    _XylophonePartSpec(
      noteIndex: 0,
      assetPath: '$_assetRoot/b\u00fcy\u00fck do2.png',
      leftFactor: 0.10983,
      topFactor: 0.00000,
      widthFactor: 0.07875,
      heightFactor: 1.00000,
    ),
    _XylophonePartSpec(
      noteIndex: 1,
      assetPath: '$_assetRoot/re2.png',
      leftFactor: 0.21857,
      topFactor: 0.00000,
      widthFactor: 0.07846,
      heightFactor: 1.00000,
    ),
    _XylophonePartSpec(
      noteIndex: 2,
      assetPath: '$_assetRoot/mi2.png',
      leftFactor: 0.32859,
      topFactor: 0.00000,
      widthFactor: 0.07602,
      heightFactor: 1.00000,
    ),
    _XylophonePartSpec(
      noteIndex: 3,
      assetPath: '$_assetRoot/fa2.png',
      leftFactor: 0.43719,
      topFactor: 0.00000,
      widthFactor: 0.07602,
      heightFactor: 1.00000,
    ),
    _XylophonePartSpec(
      noteIndex: 4,
      assetPath: '$_assetRoot/sol2.png',
      leftFactor: 0.54563,
      topFactor: 0.00000,
      widthFactor: 0.07674,
      heightFactor: 1.00000,
    ),
    _XylophonePartSpec(
      noteIndex: 5,
      assetPath: '$_assetRoot/la2.png',
      leftFactor: 0.65459,
      topFactor: 0.00000,
      widthFactor: 0.07602,
      heightFactor: 1.00000,
    ),
    _XylophonePartSpec(
      noteIndex: 6,
      assetPath: '$_assetRoot/ti2.png',
      leftFactor: 0.76344,
      topFactor: 0.00000,
      widthFactor: 0.07573,
      heightFactor: 1.00000,
    ),
    _XylophonePartSpec(
      noteIndex: 7,
      assetPath: '$_assetRoot/k\u00fc\u00e7\u00fck do2.png',
      leftFactor: 0.87172,
      topFactor: 0.00000,
      widthFactor: 0.07616,
      heightFactor: 1.00000,
    ),
  ];

  late final List<int> _pulseSeeds = List<int>.filled(_parts.length, 0);

  void _handlePartTap(_XylophonePartSpec part) {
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
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1480),
        child: BoardFrame(
          aspectRatio: _canvasWidth / _canvasHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final boardCacheWidth =
                  (constraints.maxWidth * devicePixelRatio * _contentScale)
                      .ceil();
              final boardCacheHeight =
                  (constraints.maxHeight * devicePixelRatio * _contentScale)
                      .ceil();
              final contentLift = constraints.maxHeight * 0.16;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Transform.translate(
                      offset: Offset(0, -contentLift),
                      child: Transform.scale(
                        scale: _contentScale,
                        alignment: Alignment.topCenter,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: Image.asset(
                                '$_assetRoot/tahta2.png',
                                fit: BoxFit.contain,
                                cacheWidth: boardCacheWidth,
                                cacheHeight: boardCacheHeight,
                                filterQuality: FilterQuality.high,
                              ),
                            ),
                            ..._parts.map(
                              (part) => _buildNoteImage(
                                part,
                                constraints,
                                devicePixelRatio,
                              ),
                            ),
                            ..._parts.map(
                              (part) => _buildHitBox(part, constraints),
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
        ),
      ),
    );
  }

  Widget _buildNoteImage(
    _XylophonePartSpec part,
    BoxConstraints constraints,
    double devicePixelRatio,
  ) {
    if (part.noteIndex >= widget.instrument.notes.length) {
      return const SizedBox.shrink();
    }

    final note = widget.instrument.notes[part.noteIndex];
    final isActive = note == widget.activeNote;
    final width = constraints.maxWidth * part.widthFactor;
    final height = constraints.maxHeight * part.heightFactor;

    return Positioned(
      left: constraints.maxWidth * part.leftFactor,
      top: constraints.maxHeight * part.topFactor,
      width: width,
      height: height,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          key: ValueKey(
            'xylophone-${part.noteIndex}-${_pulseSeeds[part.noteIndex]}',
          ),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            final pulseScale = 0.92 + (0.08 * value);
            final activeScale = isActive ? 1.015 : 1.0;
            final scale = pulseScale * activeScale;
            final lift = (1 - value) * 10;

            return Transform.translate(
              offset: Offset(0, lift),
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: AnimatedOpacity(
            opacity: isActive ? 1 : 0.985,
            duration: const Duration(milliseconds: 120),
            child: Image.asset(
              part.assetPath,
              fit: BoxFit.fill,
              cacheWidth: (width * devicePixelRatio).ceil(),
              cacheHeight: (height * devicePixelRatio).ceil(),
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHitBox(_XylophonePartSpec part, BoxConstraints constraints) {
    if (part.noteIndex >= widget.instrument.notes.length) {
      return const SizedBox.shrink();
    }

    final horizontalPadding = constraints.maxWidth * 0.010;
    final verticalPadding = constraints.maxHeight * 0.012;

    return Positioned(
      left: (constraints.maxWidth * part.leftFactor) - horizontalPadding,
      top: (constraints.maxHeight * part.topFactor) - verticalPadding,
      width:
          (constraints.maxWidth * part.widthFactor) + (horizontalPadding * 2),
      height:
          (constraints.maxHeight * part.heightFactor) + (verticalPadding * 2),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => _handlePartTap(part),
      ),
    );
  }
}

class _XylophonePartSpec {
  const _XylophonePartSpec({
    required this.noteIndex,
    required this.assetPath,
    required this.leftFactor,
    required this.topFactor,
    required this.widthFactor,
    required this.heightFactor,
  });

  final int noteIndex;
  final String assetPath;
  final double leftFactor;
  final double topFactor;
  final double widthFactor;
  final double heightFactor;
}
