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
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.98),
            (backgroundColor ?? const Color(0xFFEAF5FF)).withValues(
              alpha: 0.86,
            ),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.36),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.28),
            blurRadius: 4,
            offset: const Offset(0, -1),
          ),
          const BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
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
