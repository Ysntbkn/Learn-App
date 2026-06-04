import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class ShapeMatchScreen extends StatefulWidget {
  const ShapeMatchScreen({super.key});

  @override
  State<ShapeMatchScreen> createState() => _ShapeMatchScreenState();
}

class _ShapeMatchScreenState extends State<ShapeMatchScreen> {
  final List<_ShapeRound> _rounds = const [
    _ShapeRound(
      prompt: 'Kareyi bul',
      answer: 'Kare',
      shape: _ShapeType.square,
      options: [
        _ShapeOption('Daire', _ShapeType.circle, Color(0xFFFF90B5)),
        _ShapeOption('Kare', _ShapeType.square, Color(0xFF69C4FF)),
        _ShapeOption('Ucgen', _ShapeType.triangle, Color(0xFFF6C14A)),
      ],
    ),
    _ShapeRound(
      prompt: 'Ucgeni bul',
      answer: 'Ucgen',
      shape: _ShapeType.triangle,
      options: [
        _ShapeOption('Ucgen', _ShapeType.triangle, Color(0xFFF6C14A)),
        _ShapeOption('Kare', _ShapeType.square, Color(0xFF69C4FF)),
        _ShapeOption('Yildiz', _ShapeType.star, Color(0xFFAF79FF)),
      ],
    ),
    _ShapeRound(
      prompt: 'Yildizi bul',
      answer: 'Yildiz',
      shape: _ShapeType.star,
      options: [
        _ShapeOption('Yildiz', _ShapeType.star, Color(0xFFAF79FF)),
        _ShapeOption('Daire', _ShapeType.circle, Color(0xFFFF90B5)),
        _ShapeOption('Kare', _ShapeType.square, Color(0xFF69C4FF)),
      ],
    ),
  ];

  int _index = 0;
  bool _showCelebration = false;
  bool _isComplete = false;

  Future<void> _pick(String value) async {
    if (_isComplete) {
      return;
    }

    final audio = context.read<AudioSettingsService>();
    final round = _rounds[_index];

    if (value == round.answer) {
      audio.playSuccess();
      setState(() => _showCelebration = true);
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) {
        return;
      }

      setState(() {
        _showCelebration = false;
        if (_index == _rounds.length - 1) {
          _isComplete = true;
        } else {
          _index++;
        }
      });
    } else {
      audio.playError();
      await HapticFeedback.lightImpact();
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _showCelebration = false;
      _isComplete = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final round = _rounds[_index];

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TopBar(
                      title: 'Sekli Bul',
                      subtitle:
                          'Ustte istenen sekli bul ve dogru kutuya dokun.',
                      showBack: true,
                      onBackTap: () {
                        audio.playBack();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 12),
                    _ProgressPill(
                      label: 'Tur ${_index + 1} / ${_rounds.length}',
                    ),
                    const SizedBox(height: 18),
                    CuteCard(
                      title: round.prompt,
                      subtitle: 'Ortadaki sekle bak ve aynisini sec.',
                      showArrow: false,
                      gradientColors: const [
                        Color(0xFFFFFFFF),
                        Color(0xFFF8FBFF),
                      ],
                      footer: SizedBox(
                        height: 120,
                        child: Center(
                          child: _ShapePreview(
                            type: round.shape,
                            color: const Color(0xFF5E94FF),
                            size: 88,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: Row(
                        children: round.options
                            .map(
                              (option) => Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: CuteCard(
                                    title: option.label,
                                    subtitle: 'Bu sekli dene',
                                    showArrow: false,
                                    gradientColors: const [
                                      Color(0xFFFFFFFF),
                                      Color(0xFFF9FCFF),
                                    ],
                                    footer: SizedBox(
                                      height: 96,
                                      child: Center(
                                        child: _ShapePreview(
                                          type: option.type,
                                          color: option.color,
                                          size: 66,
                                        ),
                                      ),
                                    ),
                                    onTap: () => _pick(option.label),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
                CelebrationBurst(active: _showCelebration),
                if (_isComplete)
                  _GameCompleteOverlay(
                    title: 'Bravo!',
                    message: 'Tum sekilleri dogru eslestirdin.',
                    onReplay: () {
                      audio.playTap();
                      _restart();
                    },
                    onExit: () {
                      audio.playBack();
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShapeRound {
  const _ShapeRound({
    required this.prompt,
    required this.answer,
    required this.shape,
    required this.options,
  });

  final String prompt;
  final String answer;
  final _ShapeType shape;
  final List<_ShapeOption> options;
}

class _ShapeOption {
  const _ShapeOption(this.label, this.type, this.color);

  final String label;
  final _ShapeType type;
  final Color color;
}

enum _ShapeType { circle, square, triangle, star }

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
    switch (type) {
      case _ShapeType.circle:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        );
      case _ShapeType.square:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
          ),
        );
      case _ShapeType.triangle:
        return CustomPaint(
          size: Size.square(size),
          painter: _TrianglePainter(color),
        );
      case _ShapeType.star:
        return Icon(Icons.star_rounded, size: size, color: color);
    }
  }
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppTextStyles.body(weight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _GameCompleteOverlay extends StatelessWidget {
  const _GameCompleteOverlay({
    required this.title,
    required this.message,
    required this.onReplay,
    required this.onExit,
  });

  final String title;
  final String message;
  final VoidCallback onReplay;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.18),
        child: Center(
          child: Container(
            width: 360,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppTextStyles.pageTitle),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: onReplay,
                  child: const Text('Yeniden Oyna'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: onExit,
                  child: const Text('Oyunlara Don'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
