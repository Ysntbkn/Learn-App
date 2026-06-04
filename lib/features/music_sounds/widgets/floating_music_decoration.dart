import 'package:flutter/material.dart';

class FloatingMusicDecoration extends StatefulWidget {
  const FloatingMusicDecoration({
    super.key,
    required this.color,
    this.scale = 1,
  });

  final Color color;
  final double scale;

  @override
  State<FloatingMusicDecoration> createState() => _FloatingMusicDecorationState();
}

class _FloatingMusicDecorationState extends State<FloatingMusicDecoration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _pulse = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.18).chain(
          CurveTween(curve: Curves.easeOutBack),
        ),
        weight: 68,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.18, end: 1.0).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 32,
      ),
    ]).animate(_controller);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final lift = -6 * (1 - (t - 0.5).abs() * 2);
        final pulse = _pulse.value;
        return Transform.translate(
          offset: Offset(0, lift),
          child: Transform.scale(scale: pulse, child: child),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.music_note_rounded,
            size: 34 * widget.scale,
            color: widget.color,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          SizedBox(width: 4 * widget.scale),
          Icon(
            Icons.music_note_rounded,
            size: 24 * widget.scale,
            color: widget.color.withValues(alpha: 0.96),
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
