import 'package:flutter/material.dart';

class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Ink(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFFFFF), Color(0xFFE4F2FF)],
            ),
            border: Border.all(color: const Color(0xFFB7D0FF), width: 1.8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26FFFFFF),
                blurRadius: 2,
                offset: Offset(0, -1),
              ),
              BoxShadow(
                color: Color(0x22416EB9),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: const [
              Positioned(
                left: 8,
                right: 8,
                top: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0x33FFFFFF),
                    borderRadius: BorderRadius.all(Radius.circular(999)),
                  ),
                  child: SizedBox(height: 16),
                ),
              ),
              Center(
                child: Icon(
                  Icons.settings_rounded,
                  color: Color(0xFF4A74C8),
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
