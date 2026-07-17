import 'package:flutter/material.dart';

class PlayfulLockBadge extends StatelessWidget {
  const PlayfulLockBadge({super.key, this.size = 50});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFD255), Color(0xFFFFA312)],
        ),
        border: Border.all(color: Colors.white, width: size * 0.08),
        boxShadow: [
          BoxShadow(
            color: const Color(0x44BF6A00),
            blurRadius: size * 0.2,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.lock_rounded,
          size: size * 0.56,
          color: Colors.white,
          shadows: const [
            Shadow(
              color: Color(0x55A8660F),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }
}
