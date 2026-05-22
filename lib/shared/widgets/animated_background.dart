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
      duration: const Duration(seconds: 14),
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
        final cloudDrift = math.sin(_controller.value * math.pi * 2) * 10;
        final hillDrift = math.sin(_controller.value * math.pi * 2) * 5;
        final glowPulse =
            0.88 + (math.sin(_controller.value * math.pi * 2) * 0.06);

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
                top: -120,
                left: -40,
                child: Opacity(
                  opacity: glowPulse,
                  child: const _SkyGlow(
                    width: 320,
                    height: 260,
                    colors: [Color(0x99FFFFFF), Color(0x00FFFFFF)],
                  ),
                ),
              ),
              Positioned(
                top: -70,
                right: -20,
                child: Opacity(
                  opacity: 0.55,
                  child: const _SkyGlow(
                    width: 260,
                    height: 220,
                    colors: [Color(0x66E8E9FF), Color(0x00FFFFFF)],
                  ),
                ),
              ),
              Positioned(
                top: 26 + cloudDrift,
                left: 42,
                child: const _CloudCluster(width: 250, height: 106),
              ),
              Positioned(
                top: 54 - cloudDrift * 0.55,
                right: 56,
                child: const _CloudCluster(width: 280, height: 112),
              ),
              Positioned(
                top: 124 - cloudDrift * 0.35,
                left: 300,
                child: const _CloudCluster(
                  width: 160,
                  height: 68,
                  compact: true,
                ),
              ),
              Positioned(
                top: 48,
                left: 120,
                child: Opacity(
                  opacity: 0.38,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.42),
                        width: 5,
                      ),
                    ),
                    child: const SizedBox(width: 170, height: 170),
                  ),
                ),
              ),
              Positioned(
                top: 36,
                left: 88,
                child: Opacity(
                  opacity: 0.22,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.26),
                        width: 3,
                      ),
                    ),
                    child: const SizedBox(width: 228, height: 228),
                  ),
                ),
              ),
              Positioned(
                top: 160 + cloudDrift * 0.25,
                right: 210,
                child: _Bubble(
                  size: 18,
                  color: Colors.white.withValues(alpha: 0.18),
                ),
              ),
              Positioned(
                bottom: 126,
                left: 0,
                right: 0,
                height: 152,
                child: Transform.translate(
                  offset: Offset(-hillDrift * 0.6, 0),
                  child: CustomPaint(painter: _MountainPainter()),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 270,
                child: Transform.translate(
                  offset: Offset(hillDrift, 0),
                  child: CustomPaint(painter: _HillPainter()),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.04),
                          Colors.transparent,
                          const Color(0x26E8F99A),
                        ],
                        stops: const [0, 0.48, 1],
                      ),
                    ),
                  ),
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

class _SkyGlow extends StatelessWidget {
  const _SkyGlow({
    required this.width,
    required this.height,
    required this.colors,
  });

  final double width;
  final double height;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(gradient: RadialGradient(colors: colors)),
    );
  }
}

class _CloudCluster extends StatelessWidget {
  const _CloudCluster({
    required this.width,
    required this.height,
    this.compact = false,
  });

  final double width;
  final double height;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: _Cloud(width: width * 0.40, height: height * 0.54),
          ),
          Positioned(
            left: width * 0.18,
            top: compact ? height * 0.14 : 0,
            child: _Cloud(width: width * 0.34, height: height * 0.58),
          ),
          Positioned(
            right: width * 0.08,
            top: compact ? height * 0.18 : height * 0.10,
            child: _Cloud(width: width * 0.42, height: height * 0.54),
          ),
          Positioned(
            left: width * 0.40,
            bottom: compact ? 4 : 6,
            child: _Cloud(width: width * 0.30, height: height * 0.42),
          ),
        ],
      ),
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
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.96),
            Colors.white.withValues(alpha: 0.76),
          ],
        ),
        borderRadius: BorderRadius.circular(height),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.22),
            blurRadius: 28,
            spreadRadius: 1,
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

class _MountainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x55A4E1FF), Color(0x00A4E1FF)],
      ).createShader(Offset.zero & size);

    final left = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
        size.width * 0.12,
        size.height * 0.25,
        size.width * 0.24,
        size.height * 0.88,
      )
      ..close();

    final center = Path()
      ..moveTo(size.width * 0.18, size.height)
      ..quadraticBezierTo(
        size.width * 0.34,
        size.height * 0.08,
        size.width * 0.50,
        size.height * 0.94,
      )
      ..close();

    final right = Path()
      ..moveTo(size.width * 0.48, size.height)
      ..quadraticBezierTo(
        size.width * 0.68,
        size.height * 0.18,
        size.width * 0.88,
        size.height * 0.9,
      )
      ..close();

    canvas.drawPath(left, paint);
    canvas.drawPath(center, paint);
    canvas.drawPath(right, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HillPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backHill = Paint()..color = AppColors.groundBack;
    final midHill = Paint()..color = const Color(0xFFCFF29D);
    final frontHill = Paint()..color = AppColors.groundFront;
    final pathPaint = Paint()..color = const Color(0xFFFFF2CF);

    final backPath = Path()
      ..moveTo(0, size.height * 0.60)
      ..quadraticBezierTo(
        size.width * 0.18,
        size.height * 0.18,
        size.width * 0.42,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.74,
        size.height * 0.80,
        size.width,
        size.height * 0.34,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final midPath = Path()
      ..moveTo(0, size.height * 0.76)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.48,
        size.width * 0.50,
        size.height * 0.76,
      )
      ..quadraticBezierTo(
        size.width * 0.76,
        size.height,
        size.width,
        size.height * 0.58,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final frontPath = Path()
      ..moveTo(0, size.height * 0.88)
      ..quadraticBezierTo(
        size.width * 0.20,
        size.height * 0.60,
        size.width * 0.47,
        size.height * 0.85,
      )
      ..quadraticBezierTo(
        size.width * 0.79,
        size.height,
        size.width,
        size.height * 0.74,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final path = Path()
      ..moveTo(size.width * 0.46, size.height)
      ..quadraticBezierTo(
        size.width * 0.47,
        size.height * 0.84,
        size.width * 0.52,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.56,
        size.height * 0.62,
        size.width * 0.59,
        size.height * 0.42,
      )
      ..quadraticBezierTo(
        size.width * 0.54,
        size.height * 0.60,
        size.width * 0.50,
        size.height * 0.70,
      )
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.82,
        size.width * 0.48,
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
