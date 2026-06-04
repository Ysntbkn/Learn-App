import 'package:flutter/material.dart';

class BoardFrame extends StatelessWidget {
  const BoardFrame({
    super.key,
    required this.child,
    required this.aspectRatio,
    this.skyTop = const Color(0xFF2BB8F2),
    this.skyBottom = const Color(0xFF8AE0FF),
    this.fieldTop = const Color(0xFFD7FF86),
    this.fieldBottom = const Color(0xFF80C935),
    this.pathColor = const Color(0xFFFFE0A8),
  });

  final Widget child;
  final double aspectRatio;
  final Color skyTop;
  final Color skyBottom;
  final Color fieldTop;
  final Color fieldBottom;
  final Color pathColor;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(aspectRatio: aspectRatio, child: child);
  }
}
