import 'package:flutter/material.dart';

class BackButtonWidget extends StatelessWidget {
  const BackButtonWidget({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const radius = 20.0;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: Ink(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFD85A), Color(0xFFFF8A1F)],
            ),
            border: Border.all(color: const Color(0xFFE06B00), width: 1.6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x30D85A00),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: const [
              Positioned(
                left: 7,
                right: 7,
                top: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0x45FFFFFF),
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                  ),
                  child: SizedBox(height: 15),
                ),
              ),
              Center(
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 34,
                  shadows: [
                    Shadow(
                      color: Color(0x7FA94E00),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
