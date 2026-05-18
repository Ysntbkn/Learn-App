import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/celebration_burst.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  final Random _random = Random();

  late List<_MemoryCardModel> _cards;
  final List<int> _openedIndexes = [];
  bool _busy = false;
  bool _showCelebration = false;

  @override
  void initState() {
    super.initState();
    _setupGame();
  }

  void _setupGame() {
    final icons = [
      Icons.calculate_rounded,
      Icons.abc_rounded,
      Icons.auto_awesome_rounded,
      Icons.sports_esports_rounded,
      Icons.calculate_rounded,
      Icons.abc_rounded,
      Icons.auto_awesome_rounded,
      Icons.sports_esports_rounded,
    ]..shuffle(_random);

    _cards = List.generate(
      icons.length,
      (index) => _MemoryCardModel(icon: icons[index]),
    );
    _openedIndexes.clear();
    _busy = false;
    _showCelebration = false;
  }

  Future<void> _onCardTapped(int index) async {
    final audio = context.read<AudioSettingsService>();

    if (_busy || _cards[index].isMatched || _cards[index].isVisible) return;

    audio.playTap();
    setState(() {
      _cards[index].isVisible = true;
      _openedIndexes.add(index);
    });

    if (_openedIndexes.length < 2) return;

    _busy = true;
    await Future.delayed(const Duration(milliseconds: 650));

    final first = _openedIndexes[0];
    final second = _openedIndexes[1];

    if (_cards[first].icon == _cards[second].icon) {
      _cards[first].isMatched = true;
      _cards[second].isMatched = true;
      audio.playSuccess();
      _triggerCelebration();
    } else {
      _cards[first].isVisible = false;
      _cards[second].isVisible = false;
      audio.playError();
    }

    _openedIndexes.clear();
    _busy = false;
    setState(() {});
  }

  Future<void> _triggerCelebration() async {
    setState(() => _showCelebration = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) {
      setState(() => _showCelebration = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final matchedCount = _cards.where((card) => card.isMatched).length ~/ 2;
    final isComplete = matchedCount == 4;
    final screenSize = MediaQuery.sizeOf(context);
    final isLandscape = screenSize.width > screenSize.height;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Stack(
              children: [
                Column(
                  children: [
                    TopBar(
                      title: 'Kart Eşleştirme',
                      subtitle: null,
                      showBack: true,
                      centerTitle: true,
                      titleStyle: AppTextStyles.heroTitle.copyWith(
                        fontSize: isLandscape ? 28 : 24,
                        color: const Color(0xFFE471E0),
                      ),
                      onBackTap: () {
                        audio.playTap();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isLandscape ? 420 : 360,
                          ),
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _cards.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: isLandscape ? 4 : 2,
                                  mainAxisSpacing: 14,
                                  crossAxisSpacing: 14,
                                  childAspectRatio: isLandscape ? 0.95 : 0.82,
                                ),
                            itemBuilder: (context, index) {
                              final card = _cards[index];

                              return GestureDetector(
                                onTap: () => _onCardTapped(index),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeOutBack,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: card.isVisible || card.isMatched
                                          ? const [
                                              Color(0xFFF6F7FF),
                                              Color(0xFFBEDCFF),
                                            ]
                                          : const [
                                              Color(0xFFBFE6FF),
                                              Color(0xFF8FCAFF),
                                            ],
                                    ),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.88,
                                      ),
                                      width: 2,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: AppColors.shadow,
                                        blurRadius: 18,
                                        offset: Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 240,
                                      ),
                                      transitionBuilder: (child, animation) =>
                                          ScaleTransition(
                                            scale: animation,
                                            child: child,
                                          ),
                                      child: card.isVisible || card.isMatched
                                          ? Container(
                                              key: ValueKey(
                                                'open-$index-${card.icon.codePoint}',
                                              ),
                                              width: 54,
                                              height: 54,
                                              decoration: BoxDecoration(
                                                color: Colors.white.withValues(
                                                  alpha: 0.9,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                              ),
                                              child: Icon(
                                                card.icon,
                                                size: 28,
                                                color: AppColors.ink,
                                              ),
                                            )
                                          : const SizedBox(
                                              key: ValueKey('closed'),
                                            ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        isComplete
                            ? 'Harika! Tüm kartları eşleştirdin.'
                            : '$matchedCount / 4 eşleşme',
                        style: AppTextStyles.body(
                          size: 17,
                          weight: FontWeight.w700,
                          color: isComplete
                              ? const Color(0xFFAB4BD6)
                              : AppColors.ink,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                CelebrationBurst(active: _showCelebration || isComplete),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MemoryCardModel {
  _MemoryCardModel({required this.icon});

  final IconData icon;
  bool isVisible = false;
  bool isMatched = false;
}
