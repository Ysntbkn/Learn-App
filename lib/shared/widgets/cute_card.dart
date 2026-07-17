import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';

class CuteCard extends StatefulWidget {
  const CuteCard({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.gradientColors,
    this.onTap,
    this.badge,
    this.padding = const EdgeInsets.all(AppSizes.cardPadding),
    this.minHeight = 160,
    this.showArrow = true,
    this.alignment = CrossAxisAlignment.start,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final List<Color>? gradientColors;
  final VoidCallback? onTap;
  final String? badge;
  final EdgeInsetsGeometry padding;
  final double minHeight;
  final bool showArrow;
  final CrossAxisAlignment alignment;
  final Widget? footer;

  @override
  State<CuteCard> createState() => _CuteCardState();
}

class _CuteCardState extends State<CuteCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _pressScale = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient =
        widget.gradientColors ?? const [Color(0xFFFFFFFF), Color(0xFFF5FBFF)];
    final hasSubtitle = widget.subtitle?.isNotEmpty ?? false;
    final hasHeader =
        widget.leading != null ||
        widget.trailing != null ||
        widget.badge != null ||
        widget.showArrow ||
        widget.title.isNotEmpty ||
        hasSubtitle;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final floatY = math.sin(_controller.value * math.pi * 2) * 2.5;

        return Transform.translate(
          offset: Offset(0, floatY),
          child: AnimatedScale(
            scale: _pressScale,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutBack,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _pressScale = 0.96),
              onTapCancel: () => setState(() => _pressScale = 1),
              onTapUp: (_) => setState(() => _pressScale = 1),
              onTap: widget.onTap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradient,
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                  border: Border.all(color: AppColors.cardStroke, width: 1.8),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: AppSizes.shadowBlur,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: widget.minHeight),
                  child: Padding(
                    padding: widget.padding,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: widget.alignment,
                      children: [
                        if (hasHeader)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (widget.leading != null) widget.leading!,
                              if (widget.leading != null)
                                const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (widget.badge != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.55,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          widget.badge!,
                                          style: AppTextStyles.badge,
                                        ),
                                      ),
                                    if (widget.badge != null)
                                      const SizedBox(height: 10),
                                    if (widget.title.isNotEmpty)
                                      Text(
                                        widget.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.cardTitle,
                                      ),
                                    if (hasSubtitle && widget.title.isNotEmpty)
                                      const SizedBox(height: 8),
                                    if (hasSubtitle)
                                      Text(
                                        widget.subtitle!,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.cardSubtitle,
                                      ),
                                  ],
                                ),
                              ),
                              if (widget.trailing != null) widget.trailing!,
                              if (widget.showArrow)
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.82),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: AppColors.ink,
                                  ),
                                ),
                            ],
                          ),
                        if (widget.footer != null) ...[
                          if (hasHeader) const SizedBox(height: 12),
                          widget.footer!,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
