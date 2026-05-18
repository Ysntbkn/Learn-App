import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/settings_button.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.showBack = false,
    this.onBackTap,
    this.onSettingsTap,
    this.centerTitle = false,
    this.titleStyle,
    this.subtitleStyle,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool showBack;
  final VoidCallback? onBackTap;
  final VoidCallback? onSettingsTap;
  final bool centerTitle;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;

  @override
  Widget build(BuildContext context) {
    final leftAction = showBack
        ? Padding(
            padding: const EdgeInsets.only(top: 4),
            child: BackButtonWidget(
              onTap: onBackTap ?? () => Navigator.of(context).pop(),
            ),
          )
        : leading;

    final rightAction = onSettingsTap == null
        ? null
        : SettingsButton(onTap: onSettingsTap!);

    final effectiveTitleStyle = (titleStyle ?? AppTextStyles.heroTitle)
        .copyWith(
          shadows: const [
            Shadow(color: Colors.white, blurRadius: 10, offset: Offset(0, 2)),
          ],
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 76,
          child: Align(
            alignment: Alignment.centerLeft,
            child: leftAction ?? const SizedBox.shrink(),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: centerTitle
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Text(
                title,
                textAlign: centerTitle ? TextAlign.center : TextAlign.left,
                style: effectiveTitleStyle,
              ),
              if (subtitle case final value?) ...[
                const SizedBox(height: 4),
                Text(
                  value,
                  textAlign: centerTitle ? TextAlign.center : TextAlign.left,
                  style: subtitleStyle ?? AppTextStyles.body(size: 16),
                ),
              ],
            ],
          ),
        ),
        SizedBox(
          width: 76,
          child: Align(
            alignment: Alignment.centerRight,
            child: rightAction ?? const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}
