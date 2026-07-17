import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
import 'package:provider/provider.dart';

class AnimalCategoriesScreen extends StatelessWidget {
  const AnimalCategoriesScreen({super.key});

  static const List<_AnimalCategory> _categories = [
    _AnimalCategory(
      title: 'Evcil',
      emoji: '🐱',
      animals: [
        _Animal('Kedi', '🐱'),
        _Animal('Kopek', '🐶'),
        _Animal('Tavsan', '🐰'),
        _Animal('Balik', '🐠'),
      ],
    ),
    _AnimalCategory(
      title: 'Vahsi',
      emoji: '🦁',
      animals: [
        _Animal('Aslan', '🦁'),
        _Animal('Kaplan', '🐯'),
        _Animal('Ayi', '🐻'),
        _Animal('Kurt', '🐺'),
      ],
    ),
    _AnimalCategory(
      title: 'Deniz',
      emoji: '🐋',
      animals: [
        _Animal('Balina', '🐋'),
        _Animal('Yunus', '🐬'),
        _Animal('Balik', '🐠'),
        _Animal('Ahtapot', '🐙'),
      ],
    ),
    _AnimalCategory(
      title: 'Bocekler',
      emoji: '🦋',
      animals: [
        _Animal('Kelebek', '🦋'),
        _Animal('Ari', '🐝'),
        _Animal('Ugurbcegi', '🐞'),
        _Animal('Karinca', '🐜'),
      ],
    ),
    _AnimalCategory(
      title: 'Ciftlik',
      emoji: '🐔',
      animals: [
        _Animal('Tavuk', '🐔'),
        _Animal('Inek', '🐮'),
        _Animal('Koyun', '🐑'),
        _Animal('At', '🐴'),
      ],
    ),
    _AnimalCategory(
      title: 'Safari',
      emoji: '🐘',
      animals: [
        _Animal('Fil', '🐘'),
        _Animal('Zurafa', '🦒'),
        _Animal('Zebra', '🦓'),
        _Animal('Gergedan', '🦏'),
      ],
    ),
    _AnimalCategory(
      title: 'Kuslar',
      emoji: '🦅',
      animals: [
        _Animal('Kartal', '🦅'),
        _Animal('Papağan', '🦜'),
        _Animal('Serce', '🐦'),
        _Animal('Penguen', '🐧'),
      ],
    ),
    _AnimalCategory(
      title: 'Surungenler',
      emoji: '🐍',
      animals: [
        _Animal('Yilan', '🐍'),
        _Animal('Kaplumbaga', '🐢'),
        _Animal('Kertenkele', '🦎'),
        _Animal('Timsah', '🐊'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/\u00d6\u011fren/hayvanlar/hayvanlar arkplan.webp',
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFA8DBF8).withValues(alpha: 0.72),
            ),
          ),
          SafeArea(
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
                          _AnimalHeader(
                            title: 'Hayvanlar',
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
                                      child: _AnimalCategoryCard(
                                        category: category,
                                        onTap: () {
                                          audio.playTap();
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  _AnimalCategoryDetailScreen(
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
        ],
      ),
    );
  }
}

class _AnimalCategoryDetailScreen extends StatefulWidget {
  const _AnimalCategoryDetailScreen({required this.category});

  final _AnimalCategory category;

  @override
  State<_AnimalCategoryDetailScreen> createState() =>
      _AnimalCategoryDetailScreenState();
}

class _AnimalCategoryDetailScreenState
    extends State<_AnimalCategoryDetailScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final animal = widget.category.animals[_selectedIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFC8EAFB),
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
                      _AnimalHeader(
                        title: animal.name,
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
                                  animal.emoji,
                                  style: TextStyle(
                                    fontSize: isWide ? 220 : 160,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            _AnimalPickerBar(
                              animals: widget.category.animals,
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

class _AnimalHeader extends StatelessWidget {
  const _AnimalHeader({required this.title, required this.onBackTap});

  final String title;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(title: title, showBack: true, onBackTap: onBackTap);
  }
}

class _AnimalCategoryCard extends StatefulWidget {
  const _AnimalCategoryCard({required this.category, required this.onTap});

  final _AnimalCategory category;
  final VoidCallback onTap;

  @override
  State<_AnimalCategoryCard> createState() => _AnimalCategoryCardState();
}

class _AnimalCategoryCardState extends State<_AnimalCategoryCard> {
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
              border: Border.all(color: const Color(0xFFF1F4F8), width: 1.4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1E38699A),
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

class _AnimalPickerBar extends StatelessWidget {
  const _AnimalPickerBar({
    required this.animals,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_Animal> animals;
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
            color: Color(0x1738699A),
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
                children: List.generate(animals.length, (index) {
                  final animal = animals[index];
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
                                ? const Color(0xFFE9F6FF)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            animal.emoji,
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

class _AnimalCategory {
  const _AnimalCategory({
    required this.title,
    required this.emoji,
    required this.animals,
  });

  final String title;
  final String emoji;
  final List<_Animal> animals;
}

class _Animal {
  const _Animal(this.name, this.emoji);

  final String name;
  final String emoji;
}
