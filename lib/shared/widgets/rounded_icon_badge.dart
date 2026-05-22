import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';

class RoundedIconBadge extends StatelessWidget {
  const RoundedIconBadge({
    super.key,
    this.icon,
    this.child,
    this.size = AppSizes.iconBadgeSize,
    this.backgroundColor,
    this.foregroundColor = AppColors.ink,
    this.iconSize = 36,
  }) : assert(icon != null || child != null);

  final IconData? icon;
  final Widget? child;
  final double size;
  final Color? backgroundColor;
  final Color foregroundColor;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.96),
            (backgroundColor ?? const Color(0xFFEAF5FF)).withValues(
              alpha: 0.92,
            ),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(color: AppColors.cardStroke, width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: child ?? Icon(icon, size: iconSize, color: foregroundColor),
        ),
      ),
    );
  }
}
