import 'package:flutter/material.dart';

class FloatingMusicDecoration extends StatelessWidget {
  const FloatingMusicDecoration({
    super.key,
    required this.color,
    this.scale = 1,
  });

  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
