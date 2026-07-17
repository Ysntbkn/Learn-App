import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/shared/widgets/rounded_icon_badge.dart';

class MenuCard extends StatefulWidget {
  const MenuCard({
    super.key,
    required this.title,
    required this.colors,
    required this.onTap,
    this.subtitle,
    this.badge,
    this.icon,
    this.iconChild,
    this.width,
    this.height,
    this.iconBadgeSize = AppSizes.iconBadgeSize,
    this.borderRadius = AppSizes.menuCardRadius,
    this.titleStyle,
    this.subtitleStyle,
    this.floatAnimation = false,
    this.showTitle = true,
  }) : assert(icon != null || iconChild != null);

  final String title;
  final String? subtitle;
  final String? badge;
  final List<Color> colors;
  final VoidCallback onTap;
  final IconData? icon;
  final Widget? iconChild;
  final double? width;
  final double? height;
  final double iconBadgeSize;
  final double borderRadius;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final bool floatAnimation;
  final bool showTitle;

  @override
  State<MenuCard> createState() => _MenuCardState();
}

class _MenuCardState extends State<MenuCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _scale = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    if (widget.floatAnimation) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant MenuCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.floatAnimation == widget.floatAnimation) return;

    if (widget.floatAnimation) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle =
        widget.titleStyle ??
        AppTextStyles.cardTitle.copyWith(
          fontSize: 18,
          color: const Color(0xFF223454),
        );
    final subtitleStyle =
        widget.subtitleStyle ??
        AppTextStyles.cardSubtitle.copyWith(
          color: AppColors.softInk.withValues(alpha: 0.90),
        );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final floatY = widget.floatAnimation
            ? (_controller.value - 0.5) * 6
            : 0.0;

        return Transform.translate(
          offset: Offset(0, floatY),
          child: AnimatedScale(
            scale: _scale,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutBack,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                onTap: widget.onTap,
                onTapDown: (_) => setState(() => _scale = 0.98),
                onTapCancel: () => setState(() => _scale = 1),
                onTapUp: (_) => setState(() => _scale = 1),
                child: Ink(
                  width: widget.width,
                  height: widget.height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: widget.colors,
                    ),
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.84),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.18),
                        blurRadius: 4,
                        offset: const Offset(0, -1),
                      ),
                      BoxShadow(
                        color: widget.colors.last.withValues(alpha: 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: widget.colors.last.withValues(alpha: 0.24),
                        blurRadius: 28,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 18,
                        right: 18,
                        top: 16,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              widget.borderRadius - 10,
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.46),
                                Colors.white.withValues(alpha: 0.14),
                              ],
                            ),
                          ),
                          child: SizedBox(
                            height: widget.height != null
                                ? widget.height! * 0.30
                                : 72,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.badge case final value?)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.48),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(value, style: AppTextStyles.badge),
                              ),
                            if (widget.badge != null)
                              const SizedBox(height: 12),
                            Expanded(
                              child: Center(
                                child:
                                    widget.iconChild ??
                                    RoundedIconBadge(
                                      size: widget.iconBadgeSize,
                                      icon: widget.icon,
                                    ),
                              ),
                            ),
                            if (widget.showTitle) ...[
                              const SizedBox(height: 14),
                              Text(
                                widget.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: titleStyle,
                              ),
                            ],
                            if (widget.subtitle case final value?) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.36),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  value,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: subtitleStyle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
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
