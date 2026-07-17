import 'package:flutter/material.dart';
import 'package:mini_kasif/features/music_sounds/models/instrument.dart';
import 'package:mini_kasif/features/music_sounds/models/music_note.dart';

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
  static const String _assetRoot = 'assets/music/instruments/drum2';

  static const List<_DrumPartSpec> _parts = [
    _DrumPartSpec(
      noteIndex: 1,
      assetPath: '$_assetRoot/red_tom.png',
      centerX: 0.43,
      centerY: 0.34,
      widthFactor: 0.12,
    ),
    _DrumPartSpec(
      noteIndex: 2,
      assetPath: '$_assetRoot/red_tom.png',
      centerX: 0.57,
      centerY: 0.34,
      widthFactor: 0.12,
    ),
    _DrumPartSpec(
      noteIndex: 4,
      assetPath: '$_assetRoot/purple_tom.png',
      centerX: 0.34,
      centerY: 0.62,
      widthFactor: 0.18,
    ),
    _DrumPartSpec(
      noteIndex: 6,
      assetPath: '$_assetRoot/purple_tom.png',
      centerX: 0.66,
      centerY: 0.62,
      widthFactor: 0.18,
    ),
    _DrumPartSpec(
      noteIndex: 5,
      assetPath: '$_assetRoot/blue_kick.png',
      centerX: 0.50,
      centerY: 0.70,
      widthFactor: 0.25,
    ),
    _DrumPartSpec(
      noteIndex: 0,
      assetPath: '$_assetRoot/gold_cymbal.png',
      centerX: 0.29,
      centerY: 0.31,
      widthFactor: 0.21,
    ),
    _DrumPartSpec(
      noteIndex: 3,
      assetPath: '$_assetRoot/gold_cymbal.png',
      centerX: 0.71,
      centerY: 0.31,
      widthFactor: 0.21,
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
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF4CB8D), Color(0xFFF7D5A0), Color(0xFFF1C482)],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.02),
                  radius: 0.78,
                  colors: [
                    Colors.white.withValues(alpha: 0.56),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                clipBehavior: Clip.none,
                children: _parts
                    .map((part) => _buildPart(part, constraints))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPart(_DrumPartSpec part, BoxConstraints constraints) {
    if (part.noteIndex >= widget.instrument.notes.length) {
      return const SizedBox.shrink();
    }

    final width = constraints.maxWidth * part.widthFactor;
    final height = width * (466 / 442);

    return Positioned(
      left: constraints.maxWidth * part.centerX - width / 2,
      top: constraints.maxHeight * part.centerY - height / 2,
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tapPart(part),
        child: TweenAnimationBuilder<double>(
          key: ValueKey(
            'drum-${part.noteIndex}-${_pulseSeeds[part.noteIndex]}',
          ),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            final scale = 0.92 + (0.08 * value);
            final offsetY = (1 - value) * 10;

            return Transform.translate(
              offset: Offset(0, offsetY),
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: Image.asset(
            part.assetPath,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}

class _DrumPartSpec {
  const _DrumPartSpec({
    required this.noteIndex,
    required this.assetPath,
    required this.centerX,
    required this.centerY,
    required this.widthFactor,
  });

  final int noteIndex;
  final String assetPath;
  final double centerX;
  final double centerY;
  final double widthFactor;
}
