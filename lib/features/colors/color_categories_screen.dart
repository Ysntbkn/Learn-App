import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
import 'package:provider/provider.dart';

class ColorCategoriesScreen extends StatelessWidget {
  const ColorCategoriesScreen({super.key});

  static const List<_ColorCategory> _categories = [
    _ColorCategory(
      title: 'Sicak',
      swatch: Color(0xFFFF8A65),
      colors: [
        _ColorItem('Kirmizi', Color(0xFFFF5C5C)),
        _ColorItem('Turuncu', Color(0xFFFFA63D)),
        _ColorItem('Sari', Color(0xFFFFD84D)),
        _ColorItem('Pembe', Color(0xFFFF8FB1)),
      ],
    ),
    _ColorCategory(
      title: 'Soguk',
      swatch: Color(0xFF5EC8FF),
      colors: [
        _ColorItem('Mavi', Color(0xFF4D9CFF)),
        _ColorItem('Turkuaz', Color(0xFF4FD9D0)),
        _ColorItem('Yesil', Color(0xFF6DD36F)),
        _ColorItem('Mor', Color(0xFF9A7CFF)),
      ],
    ),
    _ColorCategory(
      title: 'Pastel',
      swatch: Color(0xFFA8D8FF),
      colors: [
        _ColorItem('Acik Pembe', Color(0xFFFFD3E3)),
        _ColorItem('Acik Mavi', Color(0xFFD4EEFF)),
        _ColorItem('Acik Sari', Color(0xFFFFF1B8)),
        _ColorItem('Acik Yesil', Color(0xFFE0F5C5)),
      ],
    ),
    _ColorCategory(
      title: 'Dogal',
      swatch: Color(0xFFB58B62),
      colors: [
        _ColorItem('Kahverengi', Color(0xFFB37A42)),
        _ColorItem('Krem', Color(0xFFF7E7C3)),
        _ColorItem('Zeytin', Color(0xFF8FA95A)),
        _ColorItem('Toprak', Color(0xFFC48B64)),
      ],
    ),
    _ColorCategory(
      title: 'Canli',
      swatch: Color(0xFFFF5C5C),
      colors: [
        _ColorItem('Fusya', Color(0xFFFF54C8)),
        _ColorItem('Lime', Color(0xFF9BFF4F)),
        _ColorItem('Parlak Mavi', Color(0xFF2F9BFF)),
        _ColorItem('Neon Turuncu', Color(0xFFFF7F32)),
      ],
    ),
    _ColorCategory(
      title: 'Gece',
      swatch: Color(0xFF556080),
      colors: [
        _ColorItem('Lacivert', Color(0xFF334C99)),
        _ColorItem('Koyu Mor', Color(0xFF5A3E8E)),
        _ColorItem('Gri', Color(0xFF9AA4B1)),
        _ColorItem('Siyah', Color(0xFF2F2F35)),
      ],
    ),
    _ColorCategory(
      title: 'Sevimli',
      swatch: Color(0xFFFFB3C7),
      colors: [
        _ColorItem('Bebek Mavisi', Color(0xFFB7E3FF)),
        _ColorItem('Lila', Color(0xFFD7C2FF)),
        _ColorItem('Seftali', Color(0xFFFFC99B)),
        _ColorItem('Nane', Color(0xFFC7F0D2)),
      ],
    ),
    _ColorCategory(
      title: 'Gokkusagi',
      swatch: Color(0xFFFFD84D),
      colors: [
        _ColorItem('Kirmizi', Color(0xFFFF5C5C)),
        _ColorItem('Sari', Color(0xFFFFD84D)),
        _ColorItem('Yesil', Color(0xFF6DD36F)),
        _ColorItem('Mavi', Color(0xFF4D9CFF)),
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
            color: const Color(0xFFE9F6FF).withValues(alpha: 0.86),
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
                          _ColorsHeader(
                            title: 'Renkler',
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
                                      height: cardWidth,
                                      child: _ColorCategoryCard(
                                        category: category,
                                        onTap: () {
                                          audio.playTap();
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  _ColorCategoryDetailScreen(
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

class _ColorCategoryDetailScreen extends StatefulWidget {
  const _ColorCategoryDetailScreen({required this.category});

  final _ColorCategory category;

  @override
  State<_ColorCategoryDetailScreen> createState() =>
      _ColorCategoryDetailScreenState();
}

class _ColorCategoryDetailScreenState
    extends State<_ColorCategoryDetailScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final colorItem = widget.category.colors[_selectedIndex];
    final isWide = MediaQuery.sizeOf(context).width >= 1100;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F8FF),
      body: SafeArea(
        child: Center(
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
                  _ColorsHeader(
                    title: colorItem.name,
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
                            child: Container(
                              width: isWide ? 230 : 180,
                              height: isWide ? 230 : 180,
                              decoration: BoxDecoration(
                                color: colorItem.color,
                                borderRadius: BorderRadius.circular(44),
                                boxShadow: [
                                  BoxShadow(
                                    color: colorItem.color.withValues(
                                      alpha: 0.34,
                                    ),
                                    blurRadius: 28,
                                    offset: const Offset(0, 14),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _ColorPickerBar(
                          colors: widget.category.colors,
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
        ),
      ),
    );
  }
}

class _ColorsHeader extends StatelessWidget {
  const _ColorsHeader({required this.title, required this.onBackTap});

  final String title;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(title: title, showBack: true, onBackTap: onBackTap);
  }
}

class _ColorCategoryCard extends StatefulWidget {
  const _ColorCategoryCard({required this.category, required this.onTap});

  final _ColorCategory category;
  final VoidCallback onTap;

  @override
  State<_ColorCategoryCard> createState() => _ColorCategoryCardState();
}

class _ColorCategoryCardState extends State<_ColorCategoryCard> {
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
              border: Border.all(color: const Color(0xFFE1EDF9), width: 1.4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1E4A7397),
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
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: widget.category.swatch,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 10),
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

class _ColorPickerBar extends StatelessWidget {
  const _ColorPickerBar({
    required this.colors,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_ColorItem> colors;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return _PickerShell(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(colors.length, (index) {
          final colorItem = colors[index];
          final isSelected = index == selectedIndex;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: GestureDetector(
              onTap: () => onSelected(index),
              child: AnimatedScale(
                scale: isSelected ? 1.08 : 1,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  width: 68,
                  height: 68,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFEAF3FF)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorItem.color,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ColorCategory {
  const _ColorCategory({
    required this.title,
    required this.swatch,
    required this.colors,
  });

  final String title;
  final Color swatch;
  final List<_ColorItem> colors;
}

class _ColorItem {
  const _ColorItem(this.name, this.color);

  final String name;
  final Color color;
}

class _PickerShell extends StatelessWidget {
  const _PickerShell({required this.child});

  final Widget child;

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
            color: Color(0x174A7397),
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
              child: child,
            ),
          );
        },
      ),
    );
  }
}
