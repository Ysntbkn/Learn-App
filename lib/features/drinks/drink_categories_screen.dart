import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
import 'package:provider/provider.dart';

class DrinkCategoriesScreen extends StatelessWidget {
  const DrinkCategoriesScreen({super.key});

  static const List<_DrinkCategory> _categories = [
    _DrinkCategory(
      title: 'Sicak',
      emoji: '☕',
      drinks: [
        _Drink('Sut', '🥛'),
        _Drink('Kakao', '🍫'),
        _Drink('Bitki Cayi', '🍵'),
        _Drink('Corba', '🍲'),
      ],
    ),
    _DrinkCategory(
      title: 'Soguk',
      emoji: '🧃',
      drinks: [
        _Drink('Meyve Suyu', '🧃'),
        _Drink('Limonata', '🍋'),
        _Drink('Ayran', '🥛'),
        _Drink('Su', '💧'),
      ],
    ),
    _DrinkCategory(
      title: 'Kahvalti',
      emoji: '🥤',
      drinks: [
        _Drink('Sut', '🥛'),
        _Drink('Portakal Suyu', '🍊'),
        _Drink('Muzlu Sut', '🍌'),
        _Drink('Cilekli Sut', '🍓'),
      ],
    ),
    _DrinkCategory(
      title: 'Enerji',
      emoji: '⚡',
      drinks: [
        _Drink('Su', '💧'),
        _Drink('Smoothie', '🥤'),
        _Drink('Meyve Karisimi', '🍹'),
        _Drink('Yesil Icecek', '🥝'),
      ],
    ),
    _DrinkCategory(
      title: 'Meyveli',
      emoji: '🍹',
      drinks: [
        _Drink('Elma Suyu', '🍎'),
        _Drink('Nar Suyu', '❤️'),
        _Drink('Seftali Suyu', '🍑'),
        _Drink('Ananas Suyu', '🍍'),
      ],
    ),
    _DrinkCategory(
      title: 'Serin',
      emoji: '🧊',
      drinks: [
        _Drink('Buzlu Cay', '🧋'),
        _Drink('Soda', '🫧'),
        _Drink('Naneli Su', '🌿'),
        _Drink('Karpuz Icecegi', '🍉'),
      ],
    ),
    _DrinkCategory(
      title: 'Renkli',
      emoji: '🌈',
      drinks: [
        _Drink('Mango Icecegi', '🥭'),
        _Drink('Yaban Mersini', '🫐'),
        _Drink('Kiraz Icecegi', '🍒'),
        _Drink('Kivi Icecegi', '🥝'),
      ],
    ),
    _DrinkCategory(
      title: 'Tatli',
      emoji: '🍨',
      drinks: [
        _Drink('Milkshake', '🥤'),
        _Drink('Balli Sut', '🍯'),
        _Drink('Vanilya Icecegi', '🍦'),
        _Drink('Muzlu Karisim', '🍌'),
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
            color: const Color(0xFFE6F8FF).withValues(alpha: 0.84),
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
                          _DrinkHeader(
                            title: 'Icecekler',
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
                                      child: _DrinkCategoryCard(
                                        category: category,
                                        onTap: () {
                                          audio.playTap();
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  _DrinkCategoryDetailScreen(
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

class _DrinkCategoryDetailScreen extends StatefulWidget {
  const _DrinkCategoryDetailScreen({required this.category});

  final _DrinkCategory category;

  @override
  State<_DrinkCategoryDetailScreen> createState() =>
      _DrinkCategoryDetailScreenState();
}

class _DrinkCategoryDetailScreenState
    extends State<_DrinkCategoryDetailScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final drink = widget.category.drinks[_selectedIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFEAF8FF),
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
                      _DrinkHeader(
                        title: drink.name,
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
                                child: Text(
                                  drink.emoji,
                                  style: TextStyle(
                                    fontSize: isWide ? 220 : 160,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            _DrinkPickerBar(
                              drinks: widget.category.drinks,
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

class _DrinkHeader extends StatelessWidget {
  const _DrinkHeader({required this.title, required this.onBackTap});

  final String title;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(title: title, showBack: true, onBackTap: onBackTap);
  }
}

class _DrinkCategoryCard extends StatefulWidget {
  const _DrinkCategoryCard({required this.category, required this.onTap});

  final _DrinkCategory category;
  final VoidCallback onTap;

  @override
  State<_DrinkCategoryCard> createState() => _DrinkCategoryCardState();
}

class _DrinkCategoryCardState extends State<_DrinkCategoryCard> {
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
              border: Border.all(color: const Color(0xFFE1F1FA), width: 1.4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1E417A99),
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
                  Text(
                    widget.category.emoji,
                    style: const TextStyle(fontSize: 44, height: 1),
                  ),
                  const SizedBox(height: 8),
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

class _DrinkPickerBar extends StatelessWidget {
  const _DrinkPickerBar({
    required this.drinks,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_Drink> drinks;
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
            color: Color(0x17417A99),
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
                children: List.generate(drinks.length, (index) {
                  final drink = drinks[index];
                  final isSelected = index == selectedIndex;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: GestureDetector(
                      onTap: () => onSelected(index),
                      child: AnimatedScale(
                        scale: isSelected ? 1.08 : 1,
                        duration: const Duration(milliseconds: 150),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFEAF6FF)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            drink.emoji,
                            style: const TextStyle(fontSize: 50, height: 1),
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

class _DrinkCategory {
  const _DrinkCategory({
    required this.title,
    required this.emoji,
    required this.drinks,
  });

  final String title;
  final String emoji;
  final List<_Drink> drinks;
}

class _Drink {
  const _Drink(this.name, this.emoji);

  final String name;
  final String emoji;
}
