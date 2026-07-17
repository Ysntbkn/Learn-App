import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';

class TitlePill extends StatelessWidget {
  const TitlePill({
    super.key,
    required this.title,
    required this.colors,
    this.width = defaultWidth,
    this.fontSize = defaultFontSize,
  });

  static const double minWidth = 132;
  static const double defaultWidth = 168;
  static const double maxWidth = 176;
  static const double defaultFontSize = 24;

  static double resolveWidth(
    BuildContext context, {
    required String title,
    required double fontSize,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxAllowedWidth = math.min(screenWidth * 0.72, 420.0);
    final textPainter = TextPainter(
      text: TextSpan(
        text: title,
        style: AppTextStyles.pageTitle.copyWith(fontSize: fontSize),
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
    )..layout();

    return (textPainter.width + 52).clamp(minWidth, maxAllowedWidth);
  }

  final String title;
  final List<Color> colors;
  final double width;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFFFFEFC),
              Color(0xFFF7F6F1),
              Color(0xFFDCEAF7),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.96),
            width: 2.2,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Stack(
            children: [
              Positioned(
                left: 8,
                right: 8,
                top: 0,
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Center(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: AppTextStyles.pageTitle.copyWith(
                    color: const Color(0xFF243963),
                    fontSize: fontSize,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
