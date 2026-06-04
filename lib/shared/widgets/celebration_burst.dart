import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';

class CelebrationBurst extends StatefulWidget {
  const CelebrationBurst({super.key, required this.active});

  final bool active;

  @override
  State<CelebrationBurst> createState() => _CelebrationBurstState();
}

class _CelebrationBurstState extends State<CelebrationBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didUpdateWidget(covariant CelebrationBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.value == 0) {
            return const SizedBox.shrink();
          }

          return Opacity(
            opacity: (1 - _controller.value).clamp(0, 1),
            child: Stack(
              children: List.generate(8, (index) {
                final angle = (math.pi * 2 / 8) * index;
                final distance =
                    Curves.easeOut.transform(_controller.value) * 110;

                return Positioned.fill(
                  child: Align(
                    alignment: Alignment.center,
                    child: Transform.translate(
                      offset: Offset(
                        math.cos(angle) * distance,
                        math.sin(angle) * distance,
                      ),
                      child: Transform.rotate(
                        angle: angle,
                        child: Icon(
                          index.isEven
                              ? Icons.star_rounded
                              : Icons.auto_awesome_rounded,
                          size: 26,
                          color: index.isEven
                              ? AppColors.sunshine
                              : AppColors.coral,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }
}
