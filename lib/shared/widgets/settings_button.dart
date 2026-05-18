import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';

class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const SizedBox(
          width: 54,
          height: 54,
          child: Icon(Icons.settings_rounded, color: AppColors.ink, size: 28),
        ),
      ),
    );
  }
}
