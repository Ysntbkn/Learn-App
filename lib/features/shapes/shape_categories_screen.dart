import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
import 'package:provider/provider.dart';

class ShapeCategoriesScreen extends StatelessWidget {
  const ShapeCategoriesScreen({super.key});

  static const List<_ShapeCategory> _categories = [
    _ShapeCategory(
      title: 'Temel',
      previewType: _ShapeType.circle,
      shapes: [
        _ShapeItem('Daire', _ShapeType.circle, Color(0xFF5EC8FF)),
        _ShapeItem('Kare', _ShapeType.square, Color(0xFFFFC857)),
        _ShapeItem('Ucgen', _ShapeType.triangle, Color(0xFFFF7B7B)),
        _ShapeItem('Dikdortgen', _ShapeType.rectangle, Color(0xFF7AD66D)),
      ],
    ),
    _ShapeCategory(
      title: 'Yuvarlak',
      previewType: _ShapeType.oval,
      shapes: [
        _ShapeItem('Oval', _ShapeType.oval, Color(0xFF72B8FF)),
        _ShapeItem('Damla', _ShapeType.drop, Color(0xFF5ED0C2)),
        _ShapeItem('Bulut', _ShapeType.cloud, Color(0xFFA8D8FF)),
        _ShapeItem('Kalp', _ShapeType.heart, Color(0xFFFF8DA1)),
      ],
    ),
    _ShapeCategory(
      title: 'Kose',
      previewType: _ShapeType.diamond,
      shapes: [
        _ShapeItem('Elmas', _ShapeType.diamond, Color(0xFFB48CFF)),
        _ShapeItem('Besgen', _ShapeType.pentagon, Color(0xFFFFB86B)),
        _ShapeItem('Altigen', _ShapeType.hexagon, Color(0xFF67C587)),
        _ShapeItem('Ok', _ShapeType.arrow, Color(0xFF7D99FF)),
      ],
    ),
    _ShapeCategory(
      title: 'Parlak',
      previewType: _ShapeType.star,
      shapes: [
        _ShapeItem('Yildiz', _ShapeType.star, Color(0xFFFFD85E)),
        _ShapeItem('Gunes', _ShapeType.sun, Color(0xFFFFB347)),
        _ShapeItem('Ay', _ShapeType.moon, Color(0xFF96B7FF)),
        _ShapeItem('Cicek', _ShapeType.flower, Color(0xFFFF9BCF)),
      ],
    ),
    _ShapeCategory(
      title: 'Cizgili',
      previewType: _ShapeType.line,
      shapes: [
        _ShapeItem('Cizgi', _ShapeType.line, Color(0xFF5EC8FF)),
        _ShapeItem('Capraz', _ShapeType.cross, Color(0xFFFF8A80)),
        _ShapeItem('Artı', _ShapeType.plus, Color(0xFF8AD674)),
        _ShapeItem('Yay', _ShapeType.arc, Color(0xFFB18CFF)),
      ],
    ),
    _ShapeCategory(
      title: 'Oyunlu',
      previewType: _ShapeType.pill,
      shapes: [
        _ShapeItem('Kapsul', _ShapeType.pill, Color(0xFF73C7FF)),
        _ShapeItem('Konusma', _ShapeType.bubble, Color(0xFFFFB16F)),
        _ShapeItem('Rozet', _ShapeType.badge, Color(0xFFFF8DC7)),
        _ShapeItem('Kurdele', _ShapeType.ribbon, Color(0xFF76C4A2)),
      ],
    ),
    _ShapeCategory(
      title: 'Simetri',
      previewType: _ShapeType.octagon,
      shapes: [
        _ShapeItem('Sekizgen', _ShapeType.octagon, Color(0xFFA1B7FF)),
        _ShapeItem('Baklava', _ShapeType.kite, Color(0xFFFFCA6B)),
        _ShapeItem('Yaprak', _ShapeType.leaf, Color(0xFF7FD46E)),
        _ShapeItem('Kalkan', _ShapeType.shield, Color(0xFF6FD6D0)),
      ],
    ),
    _ShapeCategory(
      title: 'Mini',
      previewType: _ShapeType.ring,
      shapes: [
        _ShapeItem('Halka', _ShapeType.ring, Color(0xFF5EC8FF)),
        _ShapeItem('Nokta', _ShapeType.dot, Color(0xFFFF7C7C)),
        _ShapeItem('Yumru', _ShapeType.blob, Color(0xFFB38CFF)),
        _ShapeItem('Dugme', _ShapeType.button, Color(0xFFFFD66D)),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: AnimatedBackground(
        assetPath: 'assets/anaysafa/arkaplan.webp',
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFE9F6FF).withValues(alpha: 0.84),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 1100;
                final spacing = isWide ? 20.0 : 12.0;
                final availableWidth =
                    constraints.maxWidth - ((isWide ? 28 : 16) * 2);
                final cardWidth = math.min(
                  isWide ? 132.0 : 120.0,
                  (availableWidth - (spacing * 3)) / 4,
                );
                final cardHeight = cardWidth;
                final gridWidth = (cardWidth * 4) + (spacing * 3);

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1500),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        isWide ? 28 : 16,
                        20,
                        isWide ? 28 : 16,
                        22,
                      ),
                      child: Column(
                        children: [
                          _ShapesHeader(
                            title: 'Sekiller',
                            onBackTap: () {
                              audio.playBack();
                              Navigator.of(context).pop();
                            },
                          ),
                          SizedBox(height: isWide ? 34 : 24),
                          Expanded(
                            child: Center(
                              child: SizedBox(
                                width: gridWidth,
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: spacing,
                                  runSpacing: spacing,
                                  children: _categories.map((category) {
                                    return SizedBox(
                                      width: cardWidth,
                                      height: cardHeight,
                                      child: _ShapeCategoryCard(
                                        category: category,
                                        onTap: () {
                                          audio.playTap();
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  _ShapeCategoryDetailScreen(
                                                    category: category,
                                                  ),
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ShapeCategoryDetailScreen extends StatefulWidget {
  const _ShapeCategoryDetailScreen({required this.category});

  final _ShapeCategory category;

  @override
  State<_ShapeCategoryDetailScreen> createState() =>
      _ShapeCategoryDetailScreenState();
}

class _ShapeCategoryDetailScreenState
    extends State<_ShapeCategoryDetailScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final shape = widget.category.shapes[_selectedIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFEFF8FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 1100;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isWide ? 28 : 16,
                    20,
                    isWide ? 28 : 16,
                    0,
                  ),
                  child: Column(
                    children: [
                      _ShapesHeader(
                        title: shape.name,
                        onBackTap: () {
                          audio.playBack();
                          Navigator.of(context).pop();
                        },
                      ),
                      const SizedBox(height: 28),
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: const Alignment(0, -0.08),
                                child: _ShapePreview(
                                  type: shape.type,
                                  color: shape.color,
                                  size: isWide ? 220 : 170,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            _ShapePickerBar(
                              shapes: widget.category.shapes,
                              selectedIndex: _selectedIndex,
                              onSelected: (index) {
                                audio.playTap();
                                setState(() {
                                  _selectedIndex = index;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ShapesHeader extends StatelessWidget {
  const _ShapesHeader({required this.title, required this.onBackTap});

  final String title;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(title: title, showBack: true, onBackTap: onBackTap);
  }
}

class _ShapeCategoryCard extends StatefulWidget {
  const _ShapeCategoryCard({required this.category, required this.onTap});

  final _ShapeCategory category;
  final VoidCallback onTap;

  @override
  State<_ShapeCategoryCard> createState() => _ShapeCategoryCardState();
}

class _ShapeCategoryCardState extends State<_ShapeCategoryCard> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutBack,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _scale = 0.98),
          onTapCancel: () => setState(() => _scale = 1),
          onTapUp: (_) => setState(() => _scale = 1),
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFE1EDF9), width: 1.4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1E4A7397),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ShapePreview(
                    type: widget.category.previewType,
                    color: const Color(0xFF54A9FF),
                    size: 44,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.category.title,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.sectionTitle.copyWith(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShapePickerBar extends StatelessWidget {
  const _ShapePickerBar({
    required this.shapes,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_ShapeItem> shapes;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x174A7397),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(shapes.length, (index) {
                  final shape = shapes[index];
                  final isSelected = index == selectedIndex;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: GestureDetector(
                      onTap: () => onSelected(index),
                      child: AnimatedScale(
                        scale: isSelected ? 1.08 : 1,
                        duration: const Duration(milliseconds: 150),
                        child: Container(
                          width: 68,
                          height: 68,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFEAF3FF)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Center(
                            child: _ShapePreview(
                              type: shape.type,
                              color: shape.color,
                              size: 44,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ShapePreview extends StatelessWidget {
  const _ShapePreview({
    required this.type,
    required this.color,
    required this.size,
  });

  final _ShapeType type;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (type == _ShapeType.circle) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
    }

    if (type == _ShapeType.square) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * 0.14),
        ),
      );
    }

    if (type == _ShapeType.rectangle) {
      return Container(
        width: size * 1.18,
        height: size * 0.74,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * 0.16),
        ),
      );
    }

    if (type == _ShapeType.oval) {
      return Container(
        width: size * 1.2,
        height: size * 0.76,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size),
        ),
      );
    }

    if (type == _ShapeType.diamond) {
      return Transform.rotate(
        angle: math.pi / 4,
        child: Container(
          width: size * 0.78,
          height: size * 0.78,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(size * 0.12),
          ),
        ),
      );
    }

    return SizedBox(
      width: size * 1.25,
      height: size * 1.25,
      child: CustomPaint(
        painter: _ShapePainter(type: type, color: color),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  const _ShapePainter({required this.type, required this.color});

  final _ShapeType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color;
    final center = Offset(size.width / 2, size.height / 2);

    switch (type) {
      case _ShapeType.circle:
      case _ShapeType.square:
      case _ShapeType.rectangle:
      case _ShapeType.oval:
      case _ShapeType.diamond:
        break;
      case _ShapeType.triangle:
        final path = Path()
          ..moveTo(center.dx, size.height * 0.1)
          ..lineTo(size.width * 0.12, size.height * 0.88)
          ..lineTo(size.width * 0.88, size.height * 0.88)
          ..close();
        canvas.drawPath(path, fill);
      case _ShapeType.star:
        canvas.drawPath(_buildStarPath(size), fill);
      case _ShapeType.heart:
        canvas.drawPath(_buildHeartPath(size), fill);
      case _ShapeType.pentagon:
        canvas.drawPath(_buildPolygon(size, 5), fill);
      case _ShapeType.hexagon:
        canvas.drawPath(_buildPolygon(size, 6), fill);
      case _ShapeType.arrow:
        final path = Path()
          ..moveTo(size.width * 0.12, center.dy)
          ..lineTo(size.width * 0.56, center.dy)
          ..lineTo(size.width * 0.56, size.height * 0.22)
          ..lineTo(size.width * 0.9, center.dy)
          ..lineTo(size.width * 0.56, size.height * 0.78)
          ..lineTo(size.width * 0.56, size.height * 0.58)
          ..lineTo(size.width * 0.12, size.height * 0.58)
          ..close();
        canvas.drawPath(path, fill);
      case _ShapeType.sun:
        for (var i = 0; i < 8; i++) {
          final angle = (math.pi * 2 / 8) * i;
          final start = Offset(
            center.dx + math.cos(angle) * size.width * 0.24,
            center.dy + math.sin(angle) * size.width * 0.24,
          );
          final end = Offset(
            center.dx + math.cos(angle) * size.width * 0.42,
            center.dy + math.sin(angle) * size.width * 0.42,
          );
          canvas.drawLine(
            start,
            end,
            Paint()
              ..color = color
              ..strokeWidth = size.width * 0.08
              ..strokeCap = StrokeCap.round,
          );
        }
        canvas.drawCircle(center, size.width * 0.22, fill);
      case _ShapeType.moon:
        canvas.drawCircle(center, size.width * 0.3, fill);
        canvas.drawCircle(
          Offset(center.dx + size.width * 0.14, center.dy - size.width * 0.06),
          size.width * 0.26,
          Paint()..color = Colors.white,
        );
      case _ShapeType.flower:
        for (var i = 0; i < 6; i++) {
          final angle = (math.pi * 2 / 6) * i;
          final petalCenter = Offset(
            center.dx + math.cos(angle) * size.width * 0.2,
            center.dy + math.sin(angle) * size.width * 0.2,
          );
          canvas.drawOval(
            Rect.fromCenter(
              center: petalCenter,
              width: size.width * 0.22,
              height: size.width * 0.34,
            ),
            fill,
          );
        }
        canvas.drawCircle(
          center,
          size.width * 0.14,
          Paint()..color = const Color(0xFFFFD85E),
        );
      case _ShapeType.line:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: center,
              width: size.width * 0.76,
              height: size.width * 0.14,
            ),
            Radius.circular(size.width),
          ),
          fill,
        );
      case _ShapeType.cross:
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(math.pi / 4);
        _drawPlus(canvas, size, fill);
        canvas.restore();
      case _ShapeType.plus:
        _drawPlus(canvas, size, fill);
      case _ShapeType.arc:
        final arcPaint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.14
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: size.width * 0.28),
          math.pi * 0.1,
          math.pi * 0.8,
          false,
          arcPaint,
        );
      case _ShapeType.pill:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: center,
              width: size.width * 0.88,
              height: size.width * 0.46,
            ),
            Radius.circular(size.width),
          ),
          fill,
        );
      case _ShapeType.bubble:
        final path = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                size.width * 0.12,
                size.height * 0.14,
                size.width * 0.72,
                size.height * 0.54,
              ),
              Radius.circular(size.width * 0.16),
            ),
          )
          ..moveTo(size.width * 0.44, size.height * 0.68)
          ..lineTo(size.width * 0.56, size.height * 0.68)
          ..lineTo(size.width * 0.48, size.height * 0.86)
          ..close();
        canvas.drawPath(path, fill);
      case _ShapeType.badge:
        canvas.drawPath(
          _buildStarPath(size, innerScale: 0.58, points: 8),
          fill,
        );
      case _ShapeType.ribbon:
        final path = Path()
          ..moveTo(size.width * 0.2, size.height * 0.16)
          ..lineTo(size.width * 0.8, size.height * 0.16)
          ..lineTo(size.width * 0.68, size.height * 0.48)
          ..lineTo(size.width * 0.8, size.height * 0.84)
          ..lineTo(size.width * 0.5, size.height * 0.68)
          ..lineTo(size.width * 0.2, size.height * 0.84)
          ..lineTo(size.width * 0.32, size.height * 0.48)
          ..close();
        canvas.drawPath(path, fill);
      case _ShapeType.octagon:
        canvas.drawPath(_buildPolygon(size, 8), fill);
      case _ShapeType.kite:
        final path = Path()
          ..moveTo(center.dx, size.height * 0.08)
          ..lineTo(size.width * 0.82, center.dy)
          ..lineTo(center.dx, size.height * 0.92)
          ..lineTo(size.width * 0.18, center.dy)
          ..close();
        canvas.drawPath(path, fill);
      case _ShapeType.leaf:
        final path = Path()
          ..moveTo(center.dx, size.height * 0.12)
          ..quadraticBezierTo(
            size.width * 0.88,
            size.height * 0.28,
            center.dx,
            size.height * 0.9,
          )
          ..quadraticBezierTo(
            size.width * 0.12,
            size.height * 0.28,
            center.dx,
            size.height * 0.12,
          )
          ..close();
        canvas.drawPath(path, fill);
      case _ShapeType.shield:
        final path = Path()
          ..moveTo(size.width * 0.22, size.height * 0.18)
          ..lineTo(size.width * 0.78, size.height * 0.18)
          ..lineTo(size.width * 0.74, size.height * 0.58)
          ..quadraticBezierTo(
            center.dx,
            size.height * 0.92,
            size.width * 0.26,
            size.height * 0.58,
          )
          ..close();
        canvas.drawPath(path, fill);
      case _ShapeType.ring:
        final ringPaint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.18;
        canvas.drawCircle(center, size.width * 0.26, ringPaint);
      case _ShapeType.dot:
        canvas.drawCircle(center, size.width * 0.16, fill);
      case _ShapeType.blob:
        final path = Path()
          ..moveTo(size.width * 0.24, size.height * 0.48)
          ..quadraticBezierTo(
            size.width * 0.18,
            size.height * 0.18,
            size.width * 0.46,
            size.height * 0.18,
          )
          ..quadraticBezierTo(
            size.width * 0.72,
            size.height * 0.08,
            size.width * 0.82,
            size.height * 0.34,
          )
          ..quadraticBezierTo(
            size.width * 0.92,
            size.height * 0.62,
            size.width * 0.68,
            size.height * 0.78,
          )
          ..quadraticBezierTo(
            size.width * 0.48,
            size.height * 0.94,
            size.width * 0.24,
            size.height * 0.72,
          )
          ..quadraticBezierTo(
            size.width * 0.1,
            size.height * 0.6,
            size.width * 0.24,
            size.height * 0.48,
          )
          ..close();
        canvas.drawPath(path, fill);
      case _ShapeType.button:
        canvas.drawCircle(center, size.width * 0.28, fill);
        final holePaint = Paint()..color = Colors.white.withValues(alpha: 0.72);
        final dx = size.width * 0.1;
        final dy = size.width * 0.1;
        for (final offset in <Offset>[
          Offset(-dx, -dy),
          Offset(dx, -dy),
          Offset(-dx, dy),
          Offset(dx, dy),
        ]) {
          canvas.drawCircle(center + offset, size.width * 0.04, holePaint);
        }
      case _ShapeType.drop:
        final path = Path()
          ..moveTo(center.dx, size.height * 0.08)
          ..quadraticBezierTo(
            size.width * 0.88,
            size.height * 0.38,
            center.dx,
            size.height * 0.9,
          )
          ..quadraticBezierTo(
            size.width * 0.12,
            size.height * 0.38,
            center.dx,
            size.height * 0.08,
          )
          ..close();
        canvas.drawPath(path, fill);
      case _ShapeType.cloud:
        final path = Path()
          ..addOval(
            Rect.fromCenter(
              center: Offset(size.width * 0.36, size.height * 0.54),
              width: size.width * 0.34,
              height: size.height * 0.28,
            ),
          )
          ..addOval(
            Rect.fromCenter(
              center: Offset(size.width * 0.56, size.height * 0.4),
              width: size.width * 0.36,
              height: size.height * 0.32,
            ),
          )
          ..addOval(
            Rect.fromCenter(
              center: Offset(size.width * 0.74, size.height * 0.54),
              width: size.width * 0.32,
              height: size.height * 0.24,
            ),
          );
        canvas.drawPath(path, fill);
    }
  }

  void _drawPlus(Canvas canvas, Size size, Paint fill) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(size.width / 2, size.height / 2),
            width: size.width * 0.22,
            height: size.height * 0.72,
          ),
          Radius.circular(size.width),
        ),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(size.width / 2, size.height / 2),
            width: size.width * 0.72,
            height: size.height * 0.22,
          ),
          Radius.circular(size.width),
        ),
      );
    canvas.drawPath(path, fill);
  }

  Path _buildPolygon(Size size, int sides) {
    final path = Path();
    final radius = size.width * 0.34;
    final center = Offset(size.width / 2, size.height / 2);

    for (var i = 0; i < sides; i++) {
      final angle = (math.pi * 2 * i / sides) - math.pi / 2;
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    return path;
  }

  Path _buildStarPath(Size size, {double innerScale = 0.5, int points = 5}) {
    final path = Path();
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.36;
    final innerRadius = outerRadius * innerScale;

    for (var i = 0; i < points * 2; i++) {
      final isOuter = i.isEven;
      final radius = isOuter ? outerRadius : innerRadius;
      final angle = (-math.pi / 2) + (math.pi * i / points);
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    return path;
  }

  Path _buildHeartPath(Size size) {
    final path = Path();
    path.moveTo(size.width * 0.5, size.height * 0.88);
    path.cubicTo(
      size.width * 0.12,
      size.height * 0.62,
      size.width * 0.14,
      size.height * 0.26,
      size.width * 0.36,
      size.height * 0.24,
    );
    path.cubicTo(
      size.width * 0.48,
      size.height * 0.24,
      size.width * 0.5,
      size.height * 0.34,
      size.width * 0.5,
      size.height * 0.34,
    );
    path.cubicTo(
      size.width * 0.5,
      size.height * 0.34,
      size.width * 0.52,
      size.height * 0.24,
      size.width * 0.64,
      size.height * 0.24,
    );
    path.cubicTo(
      size.width * 0.86,
      size.height * 0.26,
      size.width * 0.88,
      size.height * 0.62,
      size.width * 0.5,
      size.height * 0.88,
    );
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _ShapePainter oldDelegate) {
    return oldDelegate.type != type || oldDelegate.color != color;
  }
}

class _ShapeCategory {
  const _ShapeCategory({
    required this.title,
    required this.previewType,
    required this.shapes,
  });

  final String title;
  final _ShapeType previewType;
  final List<_ShapeItem> shapes;
}

class _ShapeItem {
  const _ShapeItem(this.name, this.type, this.color);

  final String name;
  final _ShapeType type;
  final Color color;
}

enum _ShapeType {
  circle,
  square,
  triangle,
  rectangle,
  oval,
  diamond,
  star,
  heart,
  pentagon,
  hexagon,
  arrow,
  sun,
  moon,
  flower,
  line,
  cross,
  plus,
  arc,
  pill,
  bubble,
  badge,
  ribbon,
  octagon,
  kite,
  leaf,
  shield,
  ring,
  dot,
  blob,
  button,
  drop,
  cloud,
}
