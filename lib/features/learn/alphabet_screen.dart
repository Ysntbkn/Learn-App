import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
import 'package:provider/provider.dart';

class AlphabetScreen extends StatefulWidget {
  const AlphabetScreen({super.key});

  @override
  State<AlphabetScreen> createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends State<AlphabetScreen>
    with SingleTickerProviderStateMixin {
  static const List<_AlphabetEntry> _alphabet = [
    _AlphabetEntry(uppercase: 'A', display: 'Aa', spokenLabel: 'A'),
    _AlphabetEntry(uppercase: 'B', display: 'Bb', spokenLabel: 'Be'),
    _AlphabetEntry(uppercase: 'C', display: 'Cc', spokenLabel: 'Ce'),
    _AlphabetEntry(uppercase: 'Ç', display: 'Çç', spokenLabel: 'Çe'),
    _AlphabetEntry(uppercase: 'D', display: 'Dd', spokenLabel: 'De'),
    _AlphabetEntry(uppercase: 'E', display: 'Ee', spokenLabel: 'E'),
    _AlphabetEntry(uppercase: 'F', display: 'Ff', spokenLabel: 'Fe'),
    _AlphabetEntry(uppercase: 'G', display: 'Gg', spokenLabel: 'Ge'),
    _AlphabetEntry(
      uppercase: 'Ğ',
      display: 'Ğğ',
      spokenLabel: 'Yumuşak ge',
    ),
    _AlphabetEntry(uppercase: 'H', display: 'Hh', spokenLabel: 'He'),
    _AlphabetEntry(uppercase: 'I', display: 'Iı', spokenLabel: 'I'),
    _AlphabetEntry(uppercase: 'İ', display: 'İi', spokenLabel: 'İ'),
    _AlphabetEntry(uppercase: 'J', display: 'Jj', spokenLabel: 'Je'),
    _AlphabetEntry(uppercase: 'K', display: 'Kk', spokenLabel: 'Ke'),
    _AlphabetEntry(uppercase: 'L', display: 'Ll', spokenLabel: 'Le'),
    _AlphabetEntry(uppercase: 'M', display: 'Mm', spokenLabel: 'Me'),
    _AlphabetEntry(uppercase: 'N', display: 'Nn', spokenLabel: 'Ne'),
    _AlphabetEntry(uppercase: 'O', display: 'Oo', spokenLabel: 'O'),
    _AlphabetEntry(uppercase: 'Ö', display: 'Öö', spokenLabel: 'Ö'),
    _AlphabetEntry(uppercase: 'P', display: 'Pp', spokenLabel: 'Pe'),
    _AlphabetEntry(uppercase: 'R', display: 'Rr', spokenLabel: 'Re'),
    _AlphabetEntry(uppercase: 'S', display: 'Ss', spokenLabel: 'Se'),
    _AlphabetEntry(uppercase: 'Ş', display: 'Şş', spokenLabel: 'Şe'),
    _AlphabetEntry(uppercase: 'T', display: 'Tt', spokenLabel: 'Te'),
    _AlphabetEntry(uppercase: 'U', display: 'Uu', spokenLabel: 'U'),
    _AlphabetEntry(uppercase: 'Ü', display: 'Üü', spokenLabel: 'Ü'),
    _AlphabetEntry(uppercase: 'V', display: 'Vv', spokenLabel: 'Ve'),
    _AlphabetEntry(uppercase: 'Y', display: 'Yy', spokenLabel: 'Ye'),
    _AlphabetEntry(uppercase: 'Z', display: 'Zz', spokenLabel: 'Ze'),
  ];

  final math.Random _random = math.Random();
  late final AnimationController _shakeController;

  late _AlphabetRound _round;
  int? _selectedIndex;
  int? _shakingIndex;
  bool? _lastAnswerCorrect;
  bool _answerLocked = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _round = _buildRound();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _playPrompt(context.read<AudioSettingsService>());
    });
  }

  _AlphabetRound _buildRound() {
    final target = _alphabet[_random.nextInt(_alphabet.length)];
    final distractors = _alphabet.where((entry) => entry != target).toList()
      ..shuffle(_random);

    final options = <_AlphabetEntry>[
      target,
      ...distractors.take(3),
    ]..shuffle(_random);

    return _AlphabetRound(target: target, options: options);
  }

  Future<void> _playPrompt(AudioSettingsService audio) async {
    final targetIndex = _alphabet.indexOf(_round.target);
    final octaveOffset = (targetIndex % 8) / 12;
    final frequency = 392 * math.pow(2, octaveOffset).toDouble();
    await audio.playNote(
      frequency,
      duration: const Duration(milliseconds: 520),
    );
  }

  Future<void> _handleAnswer(AudioSettingsService audio, int index) async {
    if (_answerLocked) {
      return;
    }

    final selected = _round.options[index];
    final isCorrect = selected == _round.target;

    setState(() {
      _selectedIndex = index;
      _lastAnswerCorrect = isCorrect;
      _shakingIndex = null;
      _answerLocked = true;
    });

    if (isCorrect) {
      await audio.playSuccess();
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) {
        return;
      }
      setState(() {
        _round = _buildRound();
        _selectedIndex = null;
        _shakingIndex = null;
        _lastAnswerCorrect = null;
        _answerLocked = false;
      });
      await _playPrompt(audio);
      return;
    }

    setState(() {
      _shakingIndex = index;
    });
    await _shakeController.forward(from: 0);
    await audio.playError();
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) {
      return;
    }
    setState(() {
      _selectedIndex = null;
      _shakingIndex = null;
      _lastAnswerCorrect = null;
      _answerLocked = false;
    });
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      backgroundColor: const Color(0xFFD9F2FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 1100;
            final cardWidth = isWide ? 200.0 : 150.0;
            final cardHeight = isWide ? 200.0 : 158.0;
            final spacing = isWide ? 34.0 : 16.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isWide ? 70 : 20,
                    24,
                    isWide ? 70 : 20,
                    28,
                  ),
                  child: Column(
                    children: [
                      _AlphabetHeader(
                        targetLetter: _round.target.uppercase,
                        onBackTap: () {
                          audio.playBack();
                          Navigator.of(context).pop();
                        },
                      ),
                      SizedBox(height: isWide ? 54 : 28),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, bodyConstraints) {
                            final compactHeight = bodyConstraints.maxHeight < 520;
                            final resolvedCardWidth = compactHeight
                                ? cardWidth - (isWide ? 18 : 10)
                                : cardWidth;
                            final resolvedCardHeight = compactHeight
                                ? cardHeight - (isWide ? 18 : 12)
                                : cardHeight;
                            final resolvedSpacing = compactHeight
                                ? math.max(12.0, spacing - 6)
                                : spacing;

                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: resolvedSpacing,
                                  runSpacing: compactHeight ? 16 : 22,
                                  children: _round.options.asMap().entries.map((
                                    entry,
                                  ) {
                                    final index = entry.key;
                                    final option = entry.value;
                                    final isSelected = _selectedIndex == index;

                                    return AnimatedBuilder(
                                      animation: _shakeController,
                                      builder: (context, child) {
                                        final isShaking = _shakingIndex == index;
                                        final shakeOffset = isShaking
                                            ? math.sin(
                                                    _shakeController.value *
                                                        math.pi *
                                                        8,
                                                  ) *
                                                  10
                                            : 0.0;

                                        return Transform.translate(
                                          offset: Offset(shakeOffset, 0),
                                          child: child,
                                        );
                                      },
                                      child: _AlphabetOptionCard(
                                        label: option.display,
                                        width: resolvedCardWidth,
                                        height: resolvedCardHeight,
                                        selectionState: isSelected
                                            ? (_lastAnswerCorrect == true
                                                  ? _OptionSelectionState.correct
                                                  : _OptionSelectionState.wrong)
                                            : _OptionSelectionState.idle,
                                        onTap: () => _handleAnswer(audio, index),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                SizedBox(height: compactHeight ? 18 : 24),
                                _ReplayButton(
                                  onTap: () async {
                                    await audio.playTap();
                                    await _playPrompt(audio);
                                  },
                                ),
                              ],
                            );
                          },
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

class _AlphabetHeader extends StatelessWidget {
  const _AlphabetHeader({
    required this.targetLetter,
    required this.onBackTap,
  });

  final String targetLetter;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(
      title: targetLetter,
      showBack: true,
      onBackTap: onBackTap,
      titleStyle: AppTextStyles.pageTitle.copyWith(fontSize: 26),
    );
  }
}

class _AlphabetOptionCard extends StatelessWidget {
  const _AlphabetOptionCard({
    required this.label,
    required this.width,
    required this.height,
    required this.selectionState,
    required this.onTap,
  });

  final String label;
  final double width;
  final double height;
  final _OptionSelectionState selectionState;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isCorrect = selectionState == _OptionSelectionState.correct;
    final isWrong = selectionState == _OptionSelectionState.wrong;
    final highlightColor = isCorrect
        ? const Color(0xFF6DD38D)
        : isWrong
        ? const Color(0xFFFF8B8B)
        : null;
    final highlightInset = highlightColor == null ? 0.0 : 6.0;

    return AnimatedScale(
      scale: 1,
      duration: const Duration(milliseconds: 160),
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: highlightColor ?? Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              const BoxShadow(
                color: Color(0x1E3173B2),
                blurRadius: 18,
                offset: Offset(0, 9),
              ),
              if (isCorrect)
                const BoxShadow(
                  color: Color(0x336DD38D),
                  blurRadius: 18,
                  spreadRadius: 3,
                ),
              if (isWrong)
                const BoxShadow(
                  color: Color(0x33FF8B8B),
                  blurRadius: 18,
                  spreadRadius: 3,
                ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(highlightInset),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(26),
                onTap: onTap,
                child: Ink(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: highlightColor ?? const Color(0xFFF2F5FA),
                      width: highlightColor == null ? 1.5 : 0,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: AppTextStyles.heroTitle.copyWith(
                        fontSize: width >= 200 ? 64 : 50,
                        color: const Color(0xFF178EF5),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReplayButton extends StatelessWidget {
  const _ReplayButton({required this.onTap});

  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          onTap();
        },
        child: Ink(
          width: 76,
          height: 76,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFB72A), Color(0xFFF07E00)],
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x2EBE6200),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: 13,
                right: 13,
                top: 10,
                child: Container(
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const Center(
                child: Icon(
                  Icons.volume_up_rounded,
                  size: 38,
                  color: Color(0xFF5D2A00),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlphabetRound {
  const _AlphabetRound({
    required this.target,
    required this.options,
  });

  final _AlphabetEntry target;
  final List<_AlphabetEntry> options;
}

class _AlphabetEntry {
  const _AlphabetEntry({
    required this.uppercase,
    required this.display,
    required this.spokenLabel,
  });

  final String uppercase;
  final String display;
  final String spokenLabel;
}

enum _OptionSelectionState {
  idle,
  correct,
  wrong,
}
