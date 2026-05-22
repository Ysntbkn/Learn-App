import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';

class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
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
      builder: (context, _) {
        final cloudDrift = math.sin(_controller.value * math.pi * 2) * 12;
        final hillDrift = math.sin(_controller.value * math.pi * 2) * 6;

        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.skyTop,
                AppColors.skyMiddle,
                AppColors.skyBottom,
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 36 + cloudDrift,
                left: 72,
                child: const _Cloud(width: 190, height: 72),
              ),
              Positioned(
                top: 76 - cloudDrift * 0.6,
                right: 68,
                child: const _Cloud(width: 220, height: 82),
              ),
              Positioned(
                top: 132 - cloudDrift * 0.4,
                left: 340,
                child: const _Cloud(width: 128, height: 50),
              ),
              Positioned(
                top: 56,
                left: 90,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.30),
                      width: 5,
                    ),
                  ),
                  child: const SizedBox(width: 180, height: 180),
                ),
              ),
              Positioned(
                top: 154 + cloudDrift * 0.25,
                right: 220,
                child: _Bubble(
                  size: 18,
                  color: Colors.white.withValues(alpha: 0.20),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 240,
                child: Transform.translate(
                  offset: Offset(hillDrift, 0),
                  child: CustomPaint(painter: _HillPainter()),
                ),
              ),
              Positioned.fill(child: widget.child),
            ],
          ),
        );
      },
    );
  }
}

class _Cloud extends StatelessWidget {
  const _Cloud({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.cloud,
        borderRadius: BorderRadius.circular(height),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.24),
            blurRadius: 26,
            spreadRadius: 3,
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _HillPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backHill = Paint()..color = AppColors.groundBack;
    final midHill = Paint()..color = const Color(0xFFC9F0A4);
    final frontHill = Paint()..color = AppColors.groundFront;
    final pathPaint = Paint()..color = const Color(0xFFFFF2CF);

    final backPath = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.18,
        size.height * 0.18,
        size.width * 0.42,
        size.height * 0.54,
      )
      ..quadraticBezierTo(
        size.width * 0.74,
        size.height * 0.78,
        size.width,
        size.height * 0.38,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final midPath = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.52,
        size.width * 0.5,
        size.height * 0.76,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height,
        size.width,
        size.height * 0.64,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final frontPath = Path()
      ..moveTo(0, size.height * 0.88)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.64,
        size.width * 0.48,
        size.height * 0.86,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height,
        size.width,
        size.height * 0.78,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final path = Path()
      ..moveTo(size.width * 0.44, size.height)
      ..quadraticBezierTo(
        size.width * 0.46,
        size.height * 0.84,
        size.width * 0.51,
        size.height * 0.73,
      )
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.64,
        size.width * 0.57,
        size.height * 0.44,
      )
      ..quadraticBezierTo(
        size.width * 0.53,
        size.height * 0.64,
        size.width * 0.49,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.84,
        size.width * 0.47,
        size.height,
      )
      ..close();

    canvas.drawPath(backPath, backHill);
    canvas.drawPath(midPath, midHill);
    canvas.drawPath(frontPath, frontHill);
    canvas.drawPath(path, pathPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
