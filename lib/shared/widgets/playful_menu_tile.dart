import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';

class PlayfulMenuTile extends StatefulWidget {
  const PlayfulMenuTile({
    super.key,
    required this.title,
    required this.colors,
    required this.onTap,
    this.icon,
    this.iconChild,
    this.width = 132,
    this.height = 156,
    this.iconBoxSize = 62,
    this.titleStyle,
    this.borderRadius = 24,
  });

  final String title;
  final List<Color> colors;
  final VoidCallback onTap;
  final IconData? icon;
  final Widget? iconChild;
  final double width;
  final double height;
  final double iconBoxSize;
  final TextStyle? titleStyle;
  final double borderRadius;

  @override
  State<PlayfulMenuTile> createState() => _PlayfulMenuTileState();
}

class _PlayfulMenuTileState extends State<PlayfulMenuTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _scale = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle =
        widget.titleStyle ??
        AppTextStyles.body(size: 13, weight: FontWeight.w700);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final floatY = math.sin(_controller.value * math.pi * 2) * 4;

        return Transform.translate(
          offset: Offset(0, floatY),
          child: AnimatedScale(
            scale: _scale,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutBack,
            child: GestureDetector(
              onTap: widget.onTap,
              onTapDown: (_) => setState(() => _scale = 0.96),
              onTapCancel: () => setState(() => _scale = 1),
              onTapUp: (_) => setState(() => _scale = 1),
              child: Container(
                width: widget.width,
                height: widget.height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.94),
                      const Color(0xFFE5F6FF),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.95),
                    width: 1.6,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 8,
                      right: 8,
                      top: 10,
                      bottom: 10,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: widget.colors,
                          ),
                          borderRadius: BorderRadius.circular(
                            widget.borderRadius - 8,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: widget.iconBoxSize,
                              height: widget.iconBoxSize,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.82),
                                borderRadius: BorderRadius.circular(
                                  widget.iconBoxSize * 0.3,
                                ),
                              ),
                              child: Center(
                                child:
                                    widget.iconChild ??
                                    Icon(
                                      widget.icon ?? Icons.star_rounded,
                                      size: widget.iconBoxSize * 0.5,
                                      color: AppColors.ink,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              widget.title,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: labelStyle,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
