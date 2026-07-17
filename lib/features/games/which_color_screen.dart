import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:provider/provider.dart';

class WhichColorScreen extends StatefulWidget {
  const WhichColorScreen({super.key});

  @override
  State<WhichColorScreen> createState() => _WhichColorScreenState();
}

class _WhichColorScreenState extends State<WhichColorScreen> {
  static const _questions = [
    _ColorQuestion(label: 'KIRMIZI', color: Color(0xFFFF4D4D)),
    _ColorQuestion(label: 'MAV\u0130', color: Color(0xFF3F8CFF)),
    _ColorQuestion(label: 'SARI', color: Color(0xFFFFD84D)),
    _ColorQuestion(label: 'YE\u015e\u0130L', color: Color(0xFF5FC86B)),
    _ColorQuestion(label: 'MOR', color: Color(0xFF9B6DFF)),
    _ColorQuestion(label: 'TURUNCU', color: Color(0xFFFF9838)),
    _ColorQuestion(label: 'PEMBE', color: Color(0xFFFF79AD)),
    _ColorQuestion(label: 'KAHVERENG\u0130', color: Color(0xFF9B663D)),
    _ColorQuestion(label: 'S\u0130YAH', color: Color(0xFF20242A)),
    _ColorQuestion(label: 'BEYAZ', color: Color(0xFFFFFFFF)),
  ];

  final math.Random _random = math.Random();

  late List<int> _questionOrder;
  late List<_ColorQuestion> _currentOptions;
  int _questionPosition = 0;
  Color? _selectedColor;
  bool _showCelebration = false;
  bool _locked = false;

  _ColorQuestion get _question => _questions[_questionOrder[_questionPosition]];

  @override
  void initState() {
    super.initState();
    _questionOrder = List<int>.generate(_questions.length, (index) => index)
      ..shuffle(_random);
    _currentOptions = _buildOptionsFor(_question);
  }

  Future<void> _pick(_ColorQuestion option) async {
    if (_locked) return;

    final audio = context.read<AudioSettingsService>();
    setState(() => _selectedColor = option.color);

    if (option.color == _question.color) {
      audio.playSuccess();
      setState(() {
        _locked = true;
        _showCelebration = true;
      });

      await Future<void>.delayed(const Duration(milliseconds: 720));
      if (!mounted) return;

      setState(() {
        _advanceQuestion();
        _selectedColor = null;
        _showCelebration = false;
        _locked = false;
      });
      return;
    }

    audio.playError();
    await HapticFeedback.lightImpact();
  }

  void _advanceQuestion() {
    _questionPosition++;
    if (_questionPosition >= _questionOrder.length) {
      _questionOrder.shuffle(_random);
      _questionPosition = 0;
    }
    _currentOptions = _buildOptionsFor(_question);
  }

  List<_ColorQuestion> _buildOptionsFor(_ColorQuestion answer) {
    final options = <_ColorQuestion>[answer];
    final distractors = List<_ColorQuestion>.of(_questions)
      ..removeWhere((question) => question.color == answer.color)
      ..shuffle(_random);
    options.addAll(distractors.take(3));
    options.shuffle(_random);
    return options;
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Stack(
            children: [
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
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 76, 28, 30),
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: _ColorWord(label: _question.label),
                          ),
                        ),
                        _ColorChoices(
                          options: _currentOptions,
                          selectedColor: _selectedColor,
                          answerColor: _question.color,
                          onPick: _pick,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              CelebrationBurst(active: _showCelebration),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorQuestion {
  const _ColorQuestion({required this.label, required this.color});

  final String label;
  final Color color;
}

class _ColorWord extends StatelessWidget {
  const _ColorWord({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF101820),
          fontSize: 78,
          fontWeight: FontWeight.w900,
          height: 1,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class _ColorChoices extends StatelessWidget {
  const _ColorChoices({
    required this.options,
    required this.selectedColor,
    required this.answerColor,
    required this.onPick,
  });

  final List<_ColorQuestion> options;
  final Color? selectedColor;
  final Color answerColor;
  final ValueChanged<_ColorQuestion> onPick;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 640;
        final swatchSize = compact ? 72.0 : 104.0;
        final gap = compact ? 14.0 : 30.0;

        return SizedBox(
          height: swatchSize + 18,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < options.length; i++) ...[
                _ColorSwatchButton(
                  color: options[i].color,
                  size: swatchSize,
                  selected: selectedColor == options[i].color,
                  correct:
                      selectedColor == options[i].color &&
                      options[i].color == answerColor,
                  onTap: () => onPick(options[i]),
                ),
                if (i != options.length - 1) SizedBox(width: gap),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ColorSwatchButton extends StatelessWidget {
  const _ColorSwatchButton({
    required this.color,
    required this.size,
    required this.selected,
    required this.correct,
    required this.onTap,
  });

  final Color color;
  final double size;
  final bool selected;
  final bool correct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? (correct ? const Color(0xFF1EAD55) : const Color(0xFFE53935))
        : Colors.white;

    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: selected ? 5 : 4),
            boxShadow: [
              BoxShadow(
                color: color.withValues(
                  alpha: color == Colors.white ? 0.16 : 0.32,
                ),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
