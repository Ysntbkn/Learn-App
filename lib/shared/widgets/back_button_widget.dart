import 'package:flutter/material.dart';

class BackButtonWidget extends StatelessWidget {
  const BackButtonWidget({super.key, required this.onTap});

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
              colors: [Color(0xFFFFF2AE), Color(0xFFF4B13A)],
            ),
            border: Border.all(color: const Color(0xFFD7962A), width: 1.3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1FFFFFFF),
                blurRadius: 2,
                offset: Offset(0, -1),
              ),
              BoxShadow(
                color: Color(0x335C4A1B),
                blurRadius: 18,
                offset: Offset(0, 8),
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
                    color: Color(0x30FFFFFF),
                    borderRadius: BorderRadius.all(Radius.circular(999)),
                  ),
                  child: SizedBox(height: 16),
                ),
              ),
              Center(
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 30,
                  shadows: [
                    Shadow(
                      color: Color(0x55A8660F),
                      blurRadius: 4,
                      offset: Offset(0, 1),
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
