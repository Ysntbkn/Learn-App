import 'package:flutter/material.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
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
    return SectionHeader(
      title: title,
      subtitle: subtitle,
      showBack: showBack,
      onBackTap: onBackTap,
      leading: leading,
      trailing: onSettingsTap == null
          ? null
          : SettingsButton(onTap: onSettingsTap!),
      centerTitle: centerTitle,
      titleStyle: titleStyle,
      subtitleStyle: subtitleStyle,
    );
  }
}
