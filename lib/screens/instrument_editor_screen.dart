import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InstrumentEditorScreen extends StatefulWidget {
  const InstrumentEditorScreen({super.key});

  @override
  State<InstrumentEditorScreen> createState() => _InstrumentEditorScreenState();
}

class _InstrumentEditorScreenState extends State<InstrumentEditorScreen> {
  static const double canvasWidth = 900;
  static const double canvasHeight = 430;

  int? selectedIndex;

  final List<Map<String, dynamic>> parts = [
    {"type": "rail", "x": 80.0, "y": 165.0, "width": 760.0, "height": 24.0, "color": "#F6C16D"},
    {"type": "rail", "x": 80.0, "y": 300.0, "width": 760.0, "height": 24.0, "color": "#F6C16D"},

    {"type": "post", "x": 105.0, "y": 145.0, "width": 28.0, "height": 200.0, "color": "#FFD18A"},

    {"type": "bar", "label": "Do", "x": 175.0, "y": 45.0, "width": 72.0, "height": 340.0, "color": "#D12A9B", "assetKey": "xylophone_do_1"},
    {"type": "bar", "label": "Re", "x": 285.0, "y": 70.0, "width": 68.0, "height": 290.0, "color": "#0868B5", "assetKey": "xylophone_re"},
    {"type": "bar", "label": "Mi", "x": 390.0, "y": 85.0, "width": 64.0, "height": 260.0, "color": "#1194CF", "assetKey": "xylophone_mi"},
    {"type": "bar", "label": "Fa", "x": 490.0, "y": 105.0, "width": 62.0, "height": 225.0, "color": "#78C900", "assetKey": "xylophone_fa"},
    {"type": "bar", "label": "Sol", "x": 585.0, "y": 125.0, "width": 60.0, "height": 195.0, "color": "#FFD23E", "assetKey": "xylophone_sol"},
    {"type": "bar", "label": "La", "x": 675.0, "y": 145.0, "width": 56.0, "height": 165.0, "color": "#FF7A00", "assetKey": "xylophone_la"},
    {"type": "bar", "label": "Ti", "x": 760.0, "y": 160.0, "width": 54.0, "height": 140.0, "color": "#F51313", "assetKey": "xylophone_ti"},
    {"type": "bar", "label": "Do", "x": 840.0, "y": 165.0, "width": 52.0, "height": 130.0, "color": "#B965D6", "assetKey": "xylophone_do_2"},
  ];

  Color _hex(String hex) {
    return Color(int.parse(hex.replaceFirst('#', '0xff')));
  }

  String _exportJson() {
    final outputParts = parts.map((p) {
      final x = p["x"] as double;
      final y = p["y"] as double;
      final w = p["width"] as double;
      final h = p["height"] as double;

      return {
        ...p,
        "x": double.parse((x / canvasWidth).toStringAsFixed(4)),
        "y": double.parse((y / canvasHeight).toStringAsFixed(4)),
        "width": double.parse((w / canvasWidth).toStringAsFixed(4)),
        "height": double.parse((h / canvasHeight).toStringAsFixed(4)),
        "radius": 0.04,
        if (p["type"] == "bar")
          "hitbox": {
            "x": double.parse((x / canvasWidth).toStringAsFixed(4)),
            "y": double.parse((y / canvasHeight).toStringAsFixed(4)),
            "width": double.parse((w / canvasWidth).toStringAsFixed(4)),
            "height": double.parse((h / canvasHeight).toStringAsFixed(4)),
          }
      };
    }).toList();

    return const JsonEncoder.withIndent("  ").convert({
      "instrument": "xylophone",
      "aspectRatio": 2.09,
      "parts": outputParts,
    });
  }

  void _copyJson() {
    final json = _exportJson();
    Clipboard.setData(ClipboardData(text: json));

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("JSON kopyalandı"),
        content: SizedBox(
          width: 700,
          child: SingleChildScrollView(
            child: SelectableText(json),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Kapat"),
          ),
        ],
      ),
    );
  }

  void _resizeSelected(double dw, double dh) {
    if (selectedIndex == null) return;

    setState(() {
      final p = parts[selectedIndex!];
      p["width"] = ((p["width"] as double) + dw).clamp(10.0, 300.0);
      p["height"] = ((p["height"] as double) + dh).clamp(10.0, 430.0);
    });
  }

  void _moveSelected(double dx, double dy) {
    if (selectedIndex == null) return;

    setState(() {
      final p = parts[selectedIndex!];
      p["x"] = ((p["x"] as double) + dx).clamp(0.0, canvasWidth);
      p["y"] = ((p["y"] as double) + dy).clamp(0.0, canvasHeight);
    });
  }

  @override
  Widget build(BuildContext context) {
    final selected = selectedIndex == null ? null : parts[selectedIndex!];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("DokiKids Enstrüman Editörü"),
        actions: [
          IconButton(
            onPressed: _copyJson,
            icon: const Icon(Icons.copy),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4,
              boundaryMargin: const EdgeInsets.all(600),
              child: Center(
                child: SizedBox(
                  width: canvasWidth,
                  height: canvasHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (int i = 0; i < parts.length; i++)
                        _EditablePart(
                          part: parts[i],
                          color: _hex(parts[i]["color"]),
                          selected: selectedIndex == i,
                          onTap: () => setState(() => selectedIndex = i),
                          onMove: (dx, dy) {
                            setState(() {
                              parts[i]["x"] = ((parts[i]["x"] as double) + dx).clamp(0.0, canvasWidth);
                              parts[i]["y"] = ((parts[i]["y"] as double) + dy).clamp(0.0, canvasHeight);
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: Colors.white,
            child: selected == null
                ? const Text("Bir parçaya dokun.")
                : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "${selected["type"]} ${selected["label"] ?? ""}  "
                      "x:${(selected["x"] as double).round()} "
                      "y:${(selected["y"] as double).round()} "
                      "w:${(selected["width"] as double).round()} "
                      "h:${(selected["height"] as double).round()}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton(onPressed: () => _moveSelected(-5, 0), child: const Text("←")),
                    ElevatedButton(onPressed: () => _moveSelected(5, 0), child: const Text("→")),
                    ElevatedButton(onPressed: () => _moveSelected(0, -5), child: const Text("↑")),
                    ElevatedButton(onPressed: () => _moveSelected(0, 5), child: const Text("↓")),
                    ElevatedButton(onPressed: () => _resizeSelected(-5, 0), child: const Text("W-")),
                    ElevatedButton(onPressed: () => _resizeSelected(5, 0), child: const Text("W+")),
                    ElevatedButton(onPressed: () => _resizeSelected(0, -5), child: const Text("H-")),
                    ElevatedButton(onPressed: () => _resizeSelected(0, 5), child: const Text("H+")),
                    ElevatedButton(onPressed: _copyJson, child: const Text("JSON Kopyala")),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _EditablePart extends StatelessWidget {
  final Map<String, dynamic> part;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final void Function(double dx, double dy) onMove;

  const _EditablePart({
    required this.part,
    required this.color,
    required this.selected,
    required this.onTap,
    required this.onMove,
  });

  @override
  Widget build(BuildContext context) {
    final type = part["type"];
    final label = part["label"];

    return Positioned(
      left: part["x"],
      top: part["y"],
      width: part["width"],
      height: part["height"],
      child: GestureDetector(
        onTap: onTap,
        onPanUpdate: (d) => onMove(d.delta.dx, d.delta.dy),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? Colors.white : Colors.transparent,
              width: selected ? 4 : 0,
            ),
          ),
          child: type == "bar"
              ? Text(
            label ?? "",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          )
              : null,
        ),
      ),
    );
  }
}