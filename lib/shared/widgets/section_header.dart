import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/title_pill.dart';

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
    this.showTitle = true,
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
  final bool showTitle;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;

  @override
  Widget build(BuildContext context) {
    final leftWidget = showBack
        ? BackButtonWidget(
            onTap: onBackTap ?? () => Navigator.of(context).pop(),
          )
        : leading;
    final resolvedTitleStyle = titleStyle ?? AppTextStyles.pageTitle;
    final resolvedFontSize =
        resolvedTitleStyle.fontSize ?? TitlePill.defaultFontSize;
    final pillWidth = TitlePill.resolveWidth(
      context,
      title: title,
      fontSize: resolvedFontSize,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 56,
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
              Align(
                alignment: centerTitle
                    ? Alignment.center
                    : Alignment.centerLeft,
                child: showTitle
                    ? TitlePill(
                        title: title,
                        width: pillWidth,
                        fontSize: resolvedFontSize,
                        colors: const [Color(0xFF52C3FF), Color(0xFF248FF0)],
                      )
                    : const SizedBox.shrink(),
              ),
              if (showTitle)
                if (subtitle case final value?) ...[
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.34),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Text(
                        value,
                        textAlign: centerTitle
                            ? TextAlign.center
                            : TextAlign.left,
                        style:
                            subtitleStyle ??
                            AppTextStyles.screenSubtitle.copyWith(
                              color: AppColors.ink.withValues(alpha: 0.72),
                            ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(
          width: 56,
          child: Align(
            alignment: Alignment.topRight,
            child: trailing ?? const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}
