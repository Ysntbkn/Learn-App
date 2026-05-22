import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = false,
    this.onBackTap,
    this.leading,
    this.trailing,
    this.centerTitle = true,
    this.titleStyle,
    this.subtitleStyle,
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final VoidCallback? onBackTap;
  final Widget? leading;
  final Widget? trailing;
  final bool centerTitle;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;

  @override
  Widget build(BuildContext context) {
    final leftWidget = showBack
        ? BackButtonWidget(
            onTap: onBackTap ?? () => Navigator.of(context).pop(),
          )
        : leading;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 58,
          child: Align(
            alignment: Alignment.topLeft,
            child: leftWidget ?? const SizedBox.shrink(),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: centerTitle
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.24),
                      Colors.white.withValues(alpha: 0.10),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 1.1,
                  ),
                ),
                child: Text(
                  title,
                  textAlign: centerTitle ? TextAlign.center : TextAlign.left,
                  style:
                      titleStyle ??
                      AppTextStyles.pageTitle.copyWith(
                        color: const Color(0xFF203356),
                        shadows: [
                          Shadow(
                            color: Colors.white.withValues(alpha: 0.24),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                ),
              ),
              if (subtitle case final value?) ...[
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Text(
                    value,
                    textAlign: centerTitle ? TextAlign.center : TextAlign.left,
                    style:
                        subtitleStyle ??
                        AppTextStyles.screenSubtitle.copyWith(
                          color: AppColors.ink.withValues(alpha: 0.72),
                        ),
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(
          width: 58,
          child: Align(
            alignment: Alignment.topRight,
            child: trailing ?? const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}
