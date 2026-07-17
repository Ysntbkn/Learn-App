import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:provider/provider.dart';

class LetterTracingScreen extends StatefulWidget {
  const LetterTracingScreen({super.key});

  @override
  State<LetterTracingScreen> createState() => _LetterTracingScreenState();
}

class _LetterTracingScreenState extends State<LetterTracingScreen> {
  static const _letters = [
    'A',
    'B',
    'C',
    '\u00c7',
    'D',
    'E',
    'F',
    'G',
    '\u011e',
    'H',
    'I',
    '\u0130',
    'K',
    'L',
    'M',
    'O',
    '\u00d6',
    'S',
    '\u015e',
    'U',
    '\u00dc',
    'Y',
    'Z',
  ];

  final List<List<Offset>> _strokes = [];
  int _letterIndex = 0;

  String get _letter => _letters[_letterIndex];

  void _startStroke(Offset point) {
    setState(() => _strokes.add([point]));
  }

  void _extendStroke(Offset point) {
    if (_strokes.isEmpty) {
      _startStroke(point);
      return;
    }
    setState(() => _strokes.last.add(point));
  }

  void _clear() {
    context.read<AudioSettingsService>().playTap();
    setState(_strokes.clear);
  }

  Future<void> _nextLetter() async {
    final audio = context.read<AudioSettingsService>();
    await audio.playSuccess();
    setState(() {
      _letterIndex = (_letterIndex + 1) % _letters.length;
      _strokes.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF4D9),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              left: 16,
              top: 14,
              child: BackButtonWidget(
                onTap: () {
                  audio.playBack();
                  Navigator.of(context).pop();
                },
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
                  child: Column(
                    children: [
                      _TracingHeader(letter: _letter),
                      const SizedBox(height: 18),
                      Expanded(
                        child: _TracingPad(
                          letter: _letter,
                          strokes: _strokes,
                          onPanStart: _startStroke,
                          onPanUpdate: _extendStroke,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _TraceActionButton(
                            icon: Icons.refresh_rounded,
                            label: 'Temizle',
                            colors: const [
                              Color(0xFFFFD36B),
                              Color(0xFFFF9A1F),
                            ],
                            onTap: _clear,
                          ),
                          const SizedBox(width: 16),
                          _TraceActionButton(
                            icon: Icons.arrow_forward_rounded,
                            label: 'Sonraki',
                            colors: const [
                              Color(0xFF7DDCFF),
                              Color(0xFF4B82FF),
                            ],
                            onTap: _nextLetter,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TracingHeader extends StatelessWidget {
  const _TracingHeader({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$letter Harfi',
          style: AppTextStyles.heroTitle.copyWith(
            color: const Color(0xFFE24A6A),
            fontSize: 42,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Parmaginla harfin uzerinden gec.',
          textAlign: TextAlign.center,
          style: AppTextStyles.screenSubtitle.copyWith(
            color: AppColors.ink.withValues(alpha: 0.72),
          ),
        ),
      ],
    );
  }
}

class _TracingPad extends StatelessWidget {
  const _TracingPad({
    required this.letter,
    required this.strokes,
    required this.onPanStart,
    required this.onPanUpdate,
  });

  final String letter;
  final List<List<Offset>> strokes;
  final ValueChanged<Offset> onPanStart;
  final ValueChanged<Offset> onPanUpdate;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        final fontSize = (side * 0.74).clamp(160.0, 360.0);

        return DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(36),
            border: Border.all(color: const Color(0xFFFFC5D1), width: 4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x223A5D8B),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (details) => onPanStart(details.localPosition),
              onPanUpdate: (details) => onPanUpdate(details.localPosition),
              child: CustomPaint(
                painter: _TracingPainter(
                  letter: letter,
                  fontSize: fontSize,
                  strokes: strokes,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TraceActionButton extends StatelessWidget {
  const _TraceActionButton({
    required this.icon,
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x223A5D8B),
                blurRadius: 14,
                offset: Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.cardTitle.copyWith(
                  color: Colors.white,
                  fontSize: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TracingPainter extends CustomPainter {
  const _TracingPainter({
    required this.letter,
    required this.fontSize,
    required this.strokes,
  });

  final String letter;
  final double fontSize;
  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final guidePainter = TextPainter(
      text: TextSpan(
        text: letter,
        style: AppTextStyles.heroTitle.copyWith(
          color: const Color(0xFFFFB7C8).withValues(alpha: 0.34),
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);

    final guideOffset = Offset(
      (size.width - guidePainter.width) / 2,
      (size.height - guidePainter.height) / 2,
    );
    guidePainter.paint(canvas, guideOffset);

    final centerLinePaint = Paint()
      ..color = const Color(0xFFFFD36B).withValues(alpha: 0.38)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    for (var y = size.height * 0.25; y <= size.height * 0.75; y += 54) {
      canvas.drawLine(
        Offset(size.width * 0.16, y),
        Offset(size.width * 0.84, y),
        centerLinePaint,
      );
    }

    final strokePaint = Paint()
      ..color = const Color(0xFF248FF0)
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final stroke in strokes) {
      if (stroke.length < 2) {
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(_TracingPainter oldDelegate) => true;
}
