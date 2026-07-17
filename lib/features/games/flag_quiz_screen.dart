import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:provider/provider.dart';

class FlagQuizScreen extends StatefulWidget {
  const FlagQuizScreen({super.key});

  @override
  State<FlagQuizScreen> createState() => _FlagQuizScreenState();
}

class _FlagQuizScreenState extends State<FlagQuizScreen> {
  static const _questions = [
    _FlagQuestion(flag: '🇹🇷', country: 'Türkiye'),
    _FlagQuestion(flag: '🇩🇪', country: 'Almanya'),
    _FlagQuestion(flag: '🇫🇷', country: 'Fransa'),
    _FlagQuestion(flag: '🇮🇹', country: 'İtalya'),
    _FlagQuestion(flag: '🇯🇵', country: 'Japonya'),
    _FlagQuestion(flag: '🇧🇷', country: 'Brezilya'),
    _FlagQuestion(flag: '🇨🇦', country: 'Kanada'),
    _FlagQuestion(flag: '🇺🇸', country: 'Amerika'),
    _FlagQuestion(flag: '🇪🇸', country: 'İspanya'),
    _FlagQuestion(flag: '🇬🇧', country: 'İngiltere'),
    _FlagQuestion(flag: '🇨🇳', country: 'Çin'),
    _FlagQuestion(flag: '🇮🇳', country: 'Hindistan'),
  ];

  final math.Random _random = math.Random();

  late List<int> _questionOrder;
  late List<_FlagQuestion> _currentOptions;
  int _questionPosition = 0;
  String? _selectedCountry;
  bool _showCelebration = false;
  bool _locked = false;

  _FlagQuestion get _question => _questions[_questionOrder[_questionPosition]];

  @override
  void initState() {
    super.initState();
    _questionOrder = List<int>.generate(_questions.length, (index) => index)
      ..shuffle(_random);
    _currentOptions = _buildOptionsFor(_question);
  }

  Future<void> _pick(_FlagQuestion option) async {
    if (_locked) return;

    final audio = context.read<AudioSettingsService>();
    setState(() => _selectedCountry = option.country);

    if (option.country == _question.country) {
      audio.playSuccess();
      setState(() {
        _locked = true;
        _showCelebration = true;
      });

      await Future<void>.delayed(const Duration(milliseconds: 760));
      if (!mounted) return;

      setState(() {
        _advanceQuestion();
        _selectedCountry = null;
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

  List<_FlagQuestion> _buildOptionsFor(_FlagQuestion answer) {
    final options = <_FlagQuestion>[answer];
    final distractors = List<_FlagQuestion>.of(_questions)
      ..removeWhere((question) => question.country == answer.country)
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
        assetPath: 'assets/anaysafa/arkaplan.webp',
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
                    padding: const EdgeInsets.fromLTRB(28, 42, 28, 30),
                    child: _FlagQuizBoard(
                      question: _question,
                      options: _currentOptions,
                      selectedCountry: _selectedCountry,
                      onPick: _pick,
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

class _FlagQuestion {
  const _FlagQuestion({required this.flag, required this.country});

  final String flag;
  final String country;
}

class _FlagQuizBoard extends StatelessWidget {
  const _FlagQuizBoard({
    required this.question,
    required this.options,
    required this.selectedCountry,
    required this.onPick,
  });

  final _FlagQuestion question;
  final List<_FlagQuestion> options;
  final String? selectedCountry;
  final ValueChanged<_FlagQuestion> onPick;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 640;
        final flagBoxSize = compact ? 180.0 : 230.0;
        final flagFontSize = compact ? 112.0 : 148.0;

        return Column(
          children: [
            SizedBox(height: compact ? 0 : 6),
            Align(
              alignment: Alignment.topCenter,
              child: _FlagCard(
                flag: question.flag,
                size: flagBoxSize,
                fontSize: flagFontSize,
              ),
            ),
            SizedBox(height: compact ? 16 : 24),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: _FlagChoices(
                  answerCountry: question.country,
                  options: options,
                  selectedCountry: selectedCountry,
                  onPick: onPick,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FlagCard extends StatelessWidget {
  const _FlagCard({
    required this.flag,
    required this.size,
    required this.fontSize,
  });

  final String flag;
  final double size;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 0.72,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFF0F4FA), width: 1.8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x223A5D8B),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: Text(
          flag,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: fontSize, height: 1),
        ),
      ),
    );
  }
}

class _FlagChoices extends StatelessWidget {
  const _FlagChoices({
    required this.answerCountry,
    required this.options,
    required this.selectedCountry,
    required this.onPick,
  });

  final String answerCountry;
  final List<_FlagQuestion> options;
  final String? selectedCountry;
  final ValueChanged<_FlagQuestion> onPick;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 640;
        final columns = compact ? 1 : 2;
        final gap = compact ? 12.0 : 18.0;
        final tileWidth =
            ((constraints.maxWidth - (gap * (columns - 1))) / columns).clamp(
              180.0,
              compact ? 280.0 : 300.0,
            );

        return Wrap(
          alignment: WrapAlignment.center,
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final option in options)
              SizedBox(
                width: tileWidth,
                height: compact ? 50 : 58,
                child: _CountryChoiceButton(
                  label: option.country,
                  selected: selectedCountry == option.country,
                  correct:
                      selectedCountry == option.country &&
                      option.country == answerCountry,
                  onTap: () => onPick(option),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CountryChoiceButton extends StatelessWidget {
  const _CountryChoiceButton({
    required this.label,
    required this.selected,
    required this.correct,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool correct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = selected
        ? (correct ? const Color(0xFFE6F8EB) : const Color(0xFFFFE3E3))
        : Colors.white;
    final borderColor = selected
        ? (correct ? const Color(0xFF1EAD55) : const Color(0xFFE53935))
        : const Color(0xFFF0F4FA);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: borderColor, width: selected ? 3 : 1.6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x183A5D8B),
                blurRadius: 14,
                offset: Offset(0, 7),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF101820),
                fontSize: 24,
                fontWeight: FontWeight.w900,
                height: 1,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
