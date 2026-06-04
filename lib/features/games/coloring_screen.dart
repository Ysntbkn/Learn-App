import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class ColoringScreen extends StatefulWidget {
  const ColoringScreen({super.key});

  @override
  State<ColoringScreen> createState() => _ColoringScreenState();
}

class _ColoringScreenState extends State<ColoringScreen> {
  final List<_Stroke> _strokes = [];
  Color _selectedColor = const Color(0xFFFF6B6B);

  void _startStroke(Offset point) {
    setState(() {
      _strokes.add(_Stroke(color: _selectedColor, points: [point]));
    });
  }

  void _appendPoint(Offset point) {
    if (_strokes.isEmpty) {
      return;
    }
    setState(() {
      _strokes.last.points.add(point);
    });
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final palette = [
      const Color(0xFFFF6B6B),
      const Color(0xFFFFD166),
      const Color(0xFF4DCCBD),
      const Color(0xFF4F7CFF),
      const Color(0xFFA56CFF),
      const Color(0xFF3B3B3B),
    ];

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TopBar(
                  title: 'Boyama Oyunu',
                  subtitle:
                      'Buyuk renk dugmelerini sec ve cizimin ustunde gezdir.',
                  showBack: true,
                  onBackTap: () {
                    audio.playBack();
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Ipuclari: Gunesi sari, catiyi turuncu, bulutu mavi yapabilirsin.',
                    style: AppTextStyles.body(weight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 28,
                          offset: Offset(0, 16),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: GestureDetector(
                        onPanStart: (details) =>
                            _startStroke(details.localPosition),
                        onPanUpdate: (details) =>
                            _appendPoint(details.localPosition),
                        child: CustomPaint(
                          painter: _ColoringTemplatePainter(),
                          foregroundPainter: _DrawingPainter(_strokes),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: palette
                            .map(
                              (color) => GestureDetector(
                                onTap: () {
                                  audio.playTap();
                                  setState(() => _selectedColor = color);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _selectedColor == color
                                          ? Colors.white
                                          : Colors.transparent,
                                      width: 4,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: AppColors.shadow,
                                        blurRadius: 18,
                                        offset: Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      children: [
                        FilledButton.icon(
                          onPressed: () {
                            audio.playTap();
                            if (_strokes.isEmpty) {
                              return;
                            }
                            setState(() => _strokes.removeLast());
                          },
                          icon: const Icon(Icons.undo_rounded),
                          label: const Text('Geri Al'),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () {
                            audio.playTap();
                            setState(_strokes.clear);
                          },
                          icon: const Icon(Icons.cleaning_services_rounded),
                          label: const Text('Temizle'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stroke {
  _Stroke({required this.color, required this.points});

  final Color color;
  final List<Offset> points;
}

class _DrawingPainter extends CustomPainter {
  _DrawingPainter(this.strokes);

  final List<_Stroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 10
        ..style = PaintingStyle.stroke;

      if (stroke.points.length < 2) {
        canvas.drawPoints(ui.PointMode.points, stroke.points, paint);
        continue;
      }

      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}

class _ColoringTemplatePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = AppColors.ink.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final hill = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.56,
        size.width * 0.5,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.9,
        size.width,
        size.height * 0.66,
      );
    canvas.drawPath(hill, outline);

    canvas.drawCircle(
      Offset(size.width * 0.16, size.height * 0.2),
      34,
      outline,
    );

    final house = Path()
      ..moveTo(size.width * 0.38, size.height * 0.64)
      ..lineTo(size.width * 0.38, size.height * 0.4)
      ..lineTo(size.width * 0.62, size.height * 0.4)
      ..lineTo(size.width * 0.62, size.height * 0.64)
      ..close()
      ..moveTo(size.width * 0.34, size.height * 0.42)
      ..lineTo(size.width * 0.5, size.height * 0.28)
      ..lineTo(size.width * 0.66, size.height * 0.42);
    canvas.drawPath(house, outline);

    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.47,
        size.height * 0.5,
        size.width * 0.06,
        size.height * 0.14,
      ),
      outline,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.78, size.height * 0.34),
        width: 90,
        height: 54,
      ),
      outline,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.84, size.height * 0.32),
        width: 84,
        height: 48,
      ),
      outline,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
