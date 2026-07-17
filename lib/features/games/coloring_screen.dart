import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:provider/provider.dart';
import 'package:xml/xml.dart';

class ColoringScreen extends StatefulWidget {
  const ColoringScreen({
    super.key,
    this.title = 'Fok',
    this.svgAsset = 'assets/oyunlar/fok.svg',
  });

  final String title;
  final String svgAsset;

  @override
  State<ColoringScreen> createState() => _ColoringScreenState();
}

class _ColoringScreenState extends State<ColoringScreen> {
  static const List<Color> _palette = [
    Color(0xFFFF4D5E),
    Color(0xFFFF9F1C),
    Color(0xFFFFD93D),
    Color(0xFF59C36A),
    Color(0xFF26C6DA),
    Color(0xFF4D8BFF),
    Color(0xFFA56CFF),
    Color(0xFFFF7AB6),
    Color(0xFF8D6E63),
    Color(0xFF222222),
    Colors.white,
  ];

  late final Future<_SvgDrawing> _drawingFuture;
  final Map<int, Color> _fills = {};
  final List<_FreehandStroke> _strokes = [];
  Color _selectedColor = _palette.first;
  _ColoringTool _selectedTool = _ColoringTool.fill;

  @override
  void initState() {
    super.initState();
    _drawingFuture = _SvgDrawing.load(widget.svgAsset);
  }

  void _selectColor(Color color, AudioSettingsService audio) {
    audio.playTap();
    setState(() => _selectedColor = color);
  }

  void _paintPath(int index, AudioSettingsService audio) {
    audio.playSuccess();
    setState(() => _fills[index] = _selectedColor);
  }

  void _selectTool(_ColoringTool tool, AudioSettingsService audio) {
    audio.playTap();
    setState(() => _selectedTool = tool);
  }

  void _startStroke(Offset point, AudioSettingsService audio) {
    audio.playTap();
    setState(() {
      _strokes.add(_FreehandStroke(color: _selectedColor, points: [point]));
    });
  }

  void _extendStroke(Offset point) {
    if (_strokes.isEmpty) {
      return;
    }
    setState(() => _strokes.last.points.add(point));
  }

  void _clear(AudioSettingsService audio) {
    audio.playTap();
    setState(() {
      _fills.clear();
      _strokes.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FutureBuilder<_SvgDrawing>(
          future: _drawingFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            return Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 178, 10),
                    child: _SvgColoringCanvas(
                      drawing: snapshot.data!,
                      fills: _fills,
                      strokes: _strokes,
                      selectedTool: _selectedTool,
                      onPathTap: (index) => _paintPath(index, audio),
                      onStrokeStart: (point) => _startStroke(point, audio),
                      onStrokeUpdate: _extendStroke,
                    ),
                  ),
                ),
                Positioned(
                  left: AppSizes.screenPadding,
                  top: AppSizes.screenPadding,
                  child: BackButtonWidget(
                    onTap: () {
                      audio.playBack();
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  bottom: 16,
                  child: _PaletteRail(
                    colors: _palette,
                    selectedColor: _selectedColor,
                    selectedTool: _selectedTool,
                    onSelected: (color) => _selectColor(color, audio),
                    onToolSelected: (tool) => _selectTool(tool, audio),
                    onClear: () => _clear(audio),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SvgColoringCanvas extends StatelessWidget {
  const _SvgColoringCanvas({
    required this.drawing,
    required this.fills,
    required this.strokes,
    required this.selectedTool,
    required this.onPathTap,
    required this.onStrokeStart,
    required this.onStrokeUpdate,
  });

  final _SvgDrawing drawing;
  final Map<int, Color> fills;
  final List<_FreehandStroke> strokes;
  final _ColoringTool selectedTool;
  final ValueChanged<int> onPathTap;
  final ValueChanged<Offset> onStrokeStart;
  final ValueChanged<Offset> onStrokeUpdate;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final targetSize = Size(constraints.maxWidth, constraints.maxHeight);
        final transform = _CanvasTransform.fit(
          source: drawing.viewBox.size,
          target: targetSize,
          scaleBoost: 1.12,
          horizontalBias: 0.04,
          verticalBias: 0.08,
        );

        Offset toDrawingPoint(Offset localPosition) {
          return transform.toSvgPoint(localPosition) + drawing.viewBox.topLeft;
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            if (selectedTool != _ColoringTool.fill) {
              return;
            }
            final point = toDrawingPoint(details.localPosition);
            for (
              var index = drawing.paintablePaths.length - 1;
              index >= 0;
              index--
            ) {
              if (drawing.paintablePaths[index].path.contains(point)) {
                onPathTap(index);
                return;
              }
            }
          },
          onPanStart: (details) {
            if (selectedTool == _ColoringTool.pencil) {
              final point = toDrawingPoint(details.localPosition);
              if (drawing.coloringBounds.contains(point)) {
                onStrokeStart(point);
              }
            }
          },
          onPanUpdate: (details) {
            if (selectedTool == _ColoringTool.pencil) {
              final point = toDrawingPoint(details.localPosition);
              if (drawing.coloringBounds.contains(point)) {
                onStrokeUpdate(point);
              }
            }
          },
          child: CustomPaint(
            painter: _SvgColoringPainter(
              drawing: drawing,
              fills: fills,
              strokes: strokes,
              transform: transform,
            ),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

class _PaletteRail extends StatelessWidget {
  const _PaletteRail({
    required this.colors,
    required this.selectedColor,
    required this.selectedTool,
    required this.onSelected,
    required this.onToolSelected,
    required this.onClear,
  });

  final List<Color> colors;
  final Color selectedColor;
  final _ColoringTool selectedTool;
  final ValueChanged<Color> onSelected;
  final ValueChanged<_ColoringTool> onToolSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  _ToolButton(
                    icon: Icons.format_color_fill_rounded,
                    selected: selectedTool == _ColoringTool.fill,
                    onTap: () => onToolSelected(_ColoringTool.fill),
                  ),
                  const SizedBox(height: 10),
                  _ToolButton(
                    icon: Icons.edit_rounded,
                    selected: selectedTool == _ColoringTool.pencil,
                    onTap: () => onToolSelected(_ColoringTool.pencil),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 104,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: colors
                      .map(
                        (color) => _ColorButton(
                          color: color,
                          selected: selectedColor == color,
                          onTap: () => onSelected(color),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
          const Spacer(),
          Align(
            alignment: Alignment.centerRight,
            child: _ClearButton(onTap: onClear),
          ),
        ],
      ),
    );
  }
}

class _ColorButton extends StatelessWidget {
  const _ColorButton({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isWhite = color == Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: selected ? 46 : 40,
        height: selected ? 46 : 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected || isWhite ? Colors.black : Colors.white,
            width: selected ? 4 : 2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFF222222) : Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 2),
          ),
          child: Icon(
            icon,
            color: selected ? Colors.white : Colors.black,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 2),
          ),
          child: const Icon(Icons.cleaning_services_rounded, size: 24),
        ),
      ),
    );
  }
}

class _SvgColoringPainter extends CustomPainter {
  const _SvgColoringPainter({
    required this.drawing,
    required this.fills,
    required this.strokes,
    required this.transform,
  });

  final _SvgDrawing drawing;
  final Map<int, Color> fills;
  final List<_FreehandStroke> strokes;
  final _CanvasTransform transform;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    canvas.save();
    canvas.translate(transform.offset.dx, transform.offset.dy);
    canvas.scale(transform.scale);
    canvas.translate(-drawing.viewBox.left, -drawing.viewBox.top);

    for (var index = 0; index < drawing.paintablePaths.length; index++) {
      final svgPath = drawing.paintablePaths[index];
      canvas.drawPath(
        svgPath.path,
        Paint()
          ..color = fills[index] ?? Colors.white
          ..style = PaintingStyle.fill,
      );
    }

    canvas.save();
    canvas.clipPath(drawing.coloringPath);
    for (final stroke in strokes) {
      stroke.paint(canvas, strokeWidth: 12 / transform.scale);
    }
    canvas.restore();

    for (final svgPath in drawing.lineArtPaths) {
      svgPath.paintLineArt(canvas);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SvgColoringPainter oldDelegate) {
    return true;
  }
}

enum _ColoringTool { fill, pencil }

class _FreehandStroke {
  _FreehandStroke({required this.color, required this.points});

  final Color color;
  final List<Offset> points;

  void paint(Canvas canvas, {required double strokeWidth}) {
    if (points.isEmpty) {
      return;
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    if (points.length == 1) {
      canvas.drawCircle(
        points.first,
        strokeWidth / 2,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
      return;
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var index = 1; index < points.length; index++) {
      path.lineTo(points[index].dx, points[index].dy);
    }
    canvas.drawPath(path, paint);
  }
}

class _SvgDrawing {
  const _SvgDrawing({
    required this.viewBox,
    required this.paintablePaths,
    required this.lineArtPaths,
    required this.coloringPath,
  });

  static Future<_SvgDrawing> load(String assetPath) async {
    final source = await rootBundle.loadString(assetPath);
    final document = XmlDocument.parse(source);
    final svg = document.rootElement;
    final viewBox = _parseViewBox(svg);
    final groups = svg.findAllElements('g').toList(growable: false);
    final paintableHosts = groups
        .where((element) => _isPaintableLayer(element.getAttribute('id')))
        .toList(growable: false);
    final lineArtHosts = groups
        .where((element) => _isLineArtLayer(element.getAttribute('id')))
        .toList(growable: false);
    final paintablePaths = (paintableHosts.isEmpty ? [svg] : paintableHosts)
        .expand(_parseSvgPaths)
        .where((path) => path.isVisibleFill)
        .toList(growable: false);
    final coloringPath = _buildColoringPath(paintablePaths);
    final explicitLineArtPaths = lineArtHosts
        .expand(_parseSvgPaths)
        .where((path) => path.isVisibleLineArt)
        .toList(growable: false);
    final fallbackLineArtPaths = groups
        .where((element) => !_isPaintableLayer(element.getAttribute('id')))
        .expand(_parseSvgPaths)
        .where((path) => path.isVisibleLineArt)
        .toList(growable: false);

    return _SvgDrawing(
      viewBox: viewBox,
      paintablePaths: paintablePaths,
      lineArtPaths: explicitLineArtPaths.isEmpty
          ? fallbackLineArtPaths
          : explicitLineArtPaths,
      coloringPath: coloringPath,
    );
  }

  final Rect viewBox;
  final List<_SvgPath> paintablePaths;
  final List<_SvgPath> lineArtPaths;
  final Path coloringPath;

  Rect get coloringBounds => coloringPath.getBounds();
}

class _SvgPath {
  const _SvgPath({
    required this.path,
    required this.fillColor,
    required this.strokeColor,
    required this.strokeWidth,
  });

  factory _SvgPath.fromPath(XmlElement element) {
    final path = parseSvgPathData(element.getAttribute('d')!);
    return _SvgPath(
      path: _applyTransform(path, element.getAttribute('transform')),
      fillColor: _parsePaintColor(element.getAttribute('fill')),
      strokeColor: _parsePaintColor(element.getAttribute('stroke')),
      strokeWidth: _parseSvgLength(element.getAttribute('stroke-width')) ?? 1,
    );
  }

  factory _SvgPath.fromEllipse(XmlElement element) {
    final cx = _parseSvgLength(element.getAttribute('cx')) ?? 0;
    final cy = _parseSvgLength(element.getAttribute('cy')) ?? 0;
    final rx = _parseSvgLength(element.getAttribute('rx')) ?? 0;
    final ry = _parseSvgLength(element.getAttribute('ry')) ?? 0;
    final path = Path()
      ..addOval(
        Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2),
      );

    return _SvgPath(
      path: _applyTransform(path, element.getAttribute('transform')),
      fillColor: _parsePaintColor(element.getAttribute('fill')),
      strokeColor: _parsePaintColor(element.getAttribute('stroke')),
      strokeWidth: _parseSvgLength(element.getAttribute('stroke-width')) ?? 1,
    );
  }

  final Path path;
  final Color? fillColor;
  final Color? strokeColor;
  final double strokeWidth;

  bool get isVisibleFill => fillColor != null;

  bool get isVisibleLineArt => fillColor != null || strokeColor != null;

  void paintLineArt(Canvas canvas) {
    if (fillColor != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = fillColor!
          ..style = PaintingStyle.fill,
      );
    }

    if (strokeColor != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = strokeColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
  }
}

Iterable<_SvgPath> _parseSvgPaths(XmlElement host) {
  final paths = host
      .findAllElements('path')
      .where((element) {
        final d = element.getAttribute('d');
        return d != null && d.trim().isNotEmpty;
      })
      .map(_SvgPath.fromPath);
  final ellipses = host.findAllElements('ellipse').map(_SvgPath.fromEllipse);
  return [...paths, ...ellipses];
}

Path _buildColoringPath(List<_SvgPath> paths) {
  final coloringPath = Path();
  for (final svgPath in paths) {
    coloringPath.addPath(svgPath.path, Offset.zero);
  }
  return coloringPath;
}

bool _isPaintableLayer(String? id) {
  final normalized = _normalizeLayerId(id);
  return normalized.contains('boyanacak') || normalized == 'layer_2';
}

bool _isLineArtLayer(String? id) {
  final normalized = _normalizeLayerId(id);
  return normalized.contains('outline') ||
      normalized.contains('stroke') ||
      normalized == 'layer_1';
}

String _normalizeLayerId(String? id) {
  return (id ?? '').trim().toLowerCase().replaceAll('-', '_');
}

class _CanvasTransform {
  const _CanvasTransform({required this.scale, required this.offset});

  factory _CanvasTransform.fit({
    required Size source,
    required Size target,
    double scaleBoost = 1,
    double horizontalBias = 0,
    double verticalBias = 0,
  }) {
    final scale =
        (target.width / source.width).clamp(0, target.height / source.height) *
        scaleBoost;
    final fitted = Size(source.width * scale, source.height * scale);

    return _CanvasTransform(
      scale: scale.toDouble(),
      offset: Offset(
        (target.width - fitted.width) / 2 + target.width * horizontalBias,
        (target.height - fitted.height) / 2 + target.height * verticalBias,
      ),
    );
  }

  final double scale;
  final Offset offset;

  Offset toSvgPoint(Offset localPoint) {
    return (localPoint - offset) / scale;
  }
}

Rect _parseViewBox(XmlElement svg) {
  final viewBox = svg.getAttribute('viewBox');
  if (viewBox != null) {
    final values = viewBox
        .split(RegExp(r'[\s,]+'))
        .where((value) => value.isNotEmpty)
        .map(double.parse)
        .toList(growable: false);
    if (values.length == 4) {
      return Rect.fromLTWH(values[0], values[1], values[2], values[3]);
    }
  }

  final width = _parseSvgLength(svg.getAttribute('width')) ?? 1000;
  final height = _parseSvgLength(svg.getAttribute('height')) ?? 1000;
  return Rect.fromLTWH(0, 0, width, height);
}

double? _parseSvgLength(String? value) {
  if (value == null) {
    return null;
  }
  final match = RegExp(r'[-+]?\d*\.?\d+').firstMatch(value);
  return match == null ? null : double.parse(match.group(0)!);
}

Color? _parsePaintColor(String? value) {
  final normalized = value?.trim().toLowerCase();
  if (normalized == 'none') {
    return null;
  }
  if (normalized == '#fff' ||
      normalized == '#ffffff' ||
      normalized == 'white') {
    return Colors.white;
  }
  return Colors.black;
}

Path _applyTransform(Path path, String? transform) {
  if (transform == null || transform.trim().isEmpty) {
    return path;
  }

  final matrix = Matrix4.identity();
  final commands = RegExp(
    r'(translate|rotate)\(([^)]+)\)',
  ).allMatches(transform);
  for (final command in commands) {
    final name = command.group(1)!;
    final values = command
        .group(2)!
        .split(RegExp(r'[\s,]+'))
        .where((value) => value.isNotEmpty)
        .map(double.parse)
        .toList(growable: false);

    if (name == 'translate' && values.isNotEmpty) {
      matrix.translateByDouble(
        values[0],
        values.length > 1 ? values[1] : 0,
        0,
        1,
      );
    } else if (name == 'rotate' && values.isNotEmpty) {
      matrix.rotateZ(values[0] * math.pi / 180);
    }
  }

  return path.transform(matrix.storage);
}
