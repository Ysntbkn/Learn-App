import 'package:flutter/material.dart';

class PremiumCalloutButton extends StatelessWidget {
  const PremiumCalloutButton({
    super.key,
    required this.onTap,
    required this.isPremium,
  });

  final VoidCallback onTap;
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isPremium
                  ? const [Color(0xFFD9F3D3), Color(0xFFB7E5A5)]
                  : const [Color(0xFFFFF1A8), Color(0xFFFFCF61)],
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.86),
              width: 1.8,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x224E76AB),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.75),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPremium
                      ? Icons.check_circle_rounded
                      : Icons.workspace_premium_rounded,
                  color: const Color(0xFF9B6A12),
                  size: 19,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isPremium ? 'Premium' : 'Premium Ol',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF4E3912),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
