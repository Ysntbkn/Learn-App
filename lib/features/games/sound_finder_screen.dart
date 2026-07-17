import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:provider/provider.dart';

class SoundFinderScreen extends StatefulWidget {
  const SoundFinderScreen({super.key});

  @override
  State<SoundFinderScreen> createState() => _SoundFinderScreenState();
}

class _SoundFinderScreenState extends State<SoundFinderScreen> {
  static const _questions = [
    _SoundQuestion(label: 'Kedi', emoji: '🐱', tone: 620, soundAsset: null),
    _SoundQuestion(label: 'Kopek', emoji: '🐶', tone: 360, soundAsset: null),
    _SoundQuestion(label: 'Inek', emoji: '🐮', tone: 220, soundAsset: null),
    _SoundQuestion(label: 'Kus', emoji: '🐦', tone: 840, soundAsset: null),
    _SoundQuestion(label: 'Aslan', emoji: '🦁', tone: 180, soundAsset: null),
    _SoundQuestion(label: 'Araba', emoji: '🚗', tone: 300, soundAsset: null),
    _SoundQuestion(label: 'Tren', emoji: '🚂', tone: 260, soundAsset: null),
    _SoundQuestion(label: 'Davul', emoji: '🥁', tone: 150, soundAsset: null),
  ];

  final math.Random _random = math.Random();

  late List<int> _questionOrder;
  late List<_SoundQuestion> _currentOptions;
  int _questionPosition = 0;
  String? _selectedEmoji;
  bool _showCelebration = false;
  bool _locked = false;
  bool _soundPressed = false;

  _SoundQuestion get _question => _questions[_questionOrder[_questionPosition]];

  Duration get _questionSoundDuration => const Duration(milliseconds: 560);

  @override
  void initState() {
    super.initState();
    _questionOrder = List<int>.generate(_questions.length, (index) => index)
      ..shuffle(_random);
    _currentOptions = _buildOptionsFor(_question);
  }

  Future<void> _playQuestionSound() async {
    final audio = context.read<AudioSettingsService>();

    setState(() => _soundPressed = true);
    try {
      if (_question.soundAsset case final soundAsset?) {
        await audio.playAsset(soundAsset);
      } else {
        await audio.playNote(_question.tone, duration: _questionSoundDuration);
      }
      await Future<void>.delayed(_questionSoundDuration);
    } finally {
      if (mounted) setState(() => _soundPressed = false);
    }
  }

  Future<void> _pick(_SoundQuestion option) async {
    if (_locked) return;

    final audio = context.read<AudioSettingsService>();
    setState(() => _selectedEmoji = option.emoji);

    if (option.emoji == _question.emoji) {
      audio.playSuccess();
      setState(() {
        _locked = true;
        _showCelebration = true;
      });

      await Future<void>.delayed(const Duration(milliseconds: 760));
      if (!mounted) return;

      setState(() {
        _advanceQuestion();
        _selectedEmoji = null;
        _showCelebration = false;
        _locked = false;
      });
      unawaited(_playQuestionSound());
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

  List<_SoundQuestion> _buildOptionsFor(_SoundQuestion answer) {
    final options = <_SoundQuestion>[answer];
    final distractors = List<_SoundQuestion>.of(_questions)
      ..removeWhere((question) => question.emoji == answer.emoji)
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
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 12, 28, 30),
                    child: Column(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Transform.translate(
                              offset: const Offset(0, 9),
                              child: _SoundButton(
                                pressed: _soundPressed,
                                onTap: _playQuestionSound,
                              ),
                            ),
                          ),
                        ),
                        _EmojiChoices(
                          options: _currentOptions,
                          selectedEmoji: _selectedEmoji,
                          answerEmoji: _question.emoji,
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

class _SoundQuestion {
  const _SoundQuestion({
    required this.label,
    required this.emoji,
    required this.tone,
    this.soundAsset,
  });

  final String label;
  final String emoji;
  final double tone;
  final String? soundAsset;
}

class _SoundButton extends StatelessWidget {
  const _SoundButton({required this.pressed, required this.onTap});

  final bool pressed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const buttonSize = 132.0;
    const iconSize = 72.0;

    return Semantics(
      button: true,
      label: 'Sesi dinle',
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: buttonSize + 34,
          height: buttonSize + 34,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _SoundWave(active: pressed, delay: Duration.zero),
              _SoundWave(
                active: pressed,
                delay: const Duration(milliseconds: 160),
              ),
              AnimatedScale(
                scale: pressed ? 0.94 : 1,
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOutBack,
                child: Container(
                  width: buttonSize,
                  height: buttonSize,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFF0F4FA),
                      width: 2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x223A5D8B),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.volume_up_rounded,
                    color: Color(0xFFFF9516),
                    size: iconSize,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoundWave extends StatelessWidget {
  const _SoundWave({required this.active, required this.delay});

  final bool active;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('$active-${delay.inMilliseconds}'),
      tween: Tween<double>(begin: 0, end: active ? 1 : 0),
      duration: active
          ? Duration(milliseconds: 620 + delay.inMilliseconds)
          : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final delayedValue = ((value * 620 - delay.inMilliseconds) / 620).clamp(
          0.0,
          1.0,
        );

        return Transform.scale(
          scale: 0.78 + (0.34 * delayedValue),
          child: Opacity(
            opacity: active ? (1 - delayedValue) * 0.36 : 0,
            child: Container(
              width: 156,
              height: 156,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFFFB347),
                  width: 5 - (delayedValue * 2),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmojiChoices extends StatelessWidget {
  const _EmojiChoices({
    required this.options,
    required this.selectedEmoji,
    required this.answerEmoji,
    required this.onPick,
  });

  final List<_SoundQuestion> options;
  final String? selectedEmoji;
  final String answerEmoji;
  final ValueChanged<_SoundQuestion> onPick;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 680;
        final columns = compact ? 2 : 4;
        final buttonSize = compact ? 104.0 : 132.0;
        final spacing = compact ? 9.0 : 17.0;

        return Wrap(
          alignment: WrapAlignment.center,
          spacing: spacing,
          runSpacing: spacing,
          children:
              [
                for (final option in options)
                  _EmojiOptionButton(
                    option: option,
                    size: buttonSize,
                    selected: selectedEmoji == option.emoji,
                    correct:
                        selectedEmoji == option.emoji &&
                        option.emoji == answerEmoji,
                    onTap: () => onPick(option),
                  ),
              ].map((child) {
                return SizedBox(
                  width:
                      (constraints.maxWidth - (spacing * (columns - 1))) /
                      columns,
                  child: Center(child: child),
                );
              }).toList(),
        );
      },
    );
  }
}

class _EmojiOptionButton extends StatelessWidget {
  const _EmojiOptionButton({
    required this.option,
    required this.size,
    required this.selected,
    required this.correct,
    required this.onTap,
  });

  final _SoundQuestion option;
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
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: borderColor, width: selected ? 5 : 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x223A5D8B),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(option.emoji, style: const TextStyle(fontSize: 52)),
              const SizedBox(height: 4),
              Text(
                option.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardTitle.copyWith(
                  color: const Color(0xFFFF9516),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
