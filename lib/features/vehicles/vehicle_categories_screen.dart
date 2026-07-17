import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
import 'package:provider/provider.dart';

class VehicleCategoriesScreen extends StatelessWidget {
  const VehicleCategoriesScreen({super.key});

  static const List<_VehicleCategory> _categories = [
    _VehicleCategory(
      title: 'Kara',
      emoji: '🚗',
      vehicles: [
        _Vehicle('Araba', '🚗'),
        _Vehicle('Otobus', '🚌'),
        _Vehicle('Kamyon', '🚚'),
        _Vehicle('Motor', '🏍️'),
      ],
    ),
    _VehicleCategory(
      title: 'Hava',
      emoji: '✈️',
      vehicles: [
        _Vehicle('Ucak', '✈️'),
        _Vehicle('Helikopter', '🚁'),
        _Vehicle('Roket', '🚀'),
        _Vehicle('Balon', '🎈'),
      ],
    ),
    _VehicleCategory(
      title: 'Deniz',
      emoji: '🚢',
      vehicles: [
        _Vehicle('Gemi', '🚢'),
        _Vehicle('Tekne', '🚤'),
        _Vehicle('Yelkenli', '⛵'),
        _Vehicle('Denizalti', '🛥️'),
      ],
    ),
    _VehicleCategory(
      title: 'Rayli',
      emoji: '🚂',
      vehicles: [
        _Vehicle('Tren', '🚂'),
        _Vehicle('Metro', '🚇'),
        _Vehicle('Tramvay', '🚋'),
        _Vehicle('Hizli Tren', '🚄'),
      ],
    ),
    _VehicleCategory(
      title: 'Is',
      emoji: '🚜',
      vehicles: [
        _Vehicle('Traktor', '🚜'),
        _Vehicle('Buldozer', '🚜'),
        _Vehicle('Vinç', '🏗️'),
        _Vehicle('Forklift', '🚛'),
      ],
    ),
    _VehicleCategory(
      title: 'Acil',
      emoji: '🚑',
      vehicles: [
        _Vehicle('Ambulans', '🚑'),
        _Vehicle('Itfaiye', '🚒'),
        _Vehicle('Polis', '🚓'),
        _Vehicle('Cekici', '🛻'),
      ],
    ),
    _VehicleCategory(
      title: 'Gezi',
      emoji: '🚲',
      vehicles: [
        _Vehicle('Bisiklet', '🚲'),
        _Vehicle('Scooter', '🛴'),
        _Vehicle('Kaykay', '🛹'),
        _Vehicle('Karavan', '🚐'),
      ],
    ),
    _VehicleCategory(
      title: 'Uzay',
      emoji: '🛸',
      vehicles: [
        _Vehicle('Uzay Mekiği', '🛸'),
        _Vehicle('Roket', '🚀'),
        _Vehicle('Ay Araci', '🚘'),
        _Vehicle('Uydu', '🛰️'),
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
            color: const Color(0xFFE7F4FF).withValues(alpha: 0.84),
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
                          _VehicleHeader(
                            title: 'Tasitlar',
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
                                      child: _VehicleCategoryCard(
                                        category: category,
                                        onTap: () {
                                          audio.playTap();
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  _VehicleCategoryDetailScreen(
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

class _VehicleCategoryDetailScreen extends StatefulWidget {
  const _VehicleCategoryDetailScreen({required this.category});

  final _VehicleCategory category;

  @override
  State<_VehicleCategoryDetailScreen> createState() =>
      _VehicleCategoryDetailScreenState();
}

class _VehicleCategoryDetailScreenState
    extends State<_VehicleCategoryDetailScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final vehicle = widget.category.vehicles[_selectedIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFEAF5FF),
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
                      _VehicleHeader(
                        title: vehicle.name,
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
                                  vehicle.emoji,
                                  style: TextStyle(
                                    fontSize: isWide ? 220 : 160,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            _VehiclePickerBar(
                              vehicles: widget.category.vehicles,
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

class _VehicleHeader extends StatelessWidget {
  const _VehicleHeader({required this.title, required this.onBackTap});

  final String title;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(title: title, showBack: true, onBackTap: onBackTap);
  }
}

class _VehicleCategoryCard extends StatefulWidget {
  const _VehicleCategoryCard({required this.category, required this.onTap});

  final _VehicleCategory category;
  final VoidCallback onTap;

  @override
  State<_VehicleCategoryCard> createState() => _VehicleCategoryCardState();
}

class _VehicleCategoryCardState extends State<_VehicleCategoryCard> {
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

class _VehiclePickerBar extends StatelessWidget {
  const _VehiclePickerBar({
    required this.vehicles,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_Vehicle> vehicles;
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(vehicles.length, (index) {
                  final vehicle = vehicles[index];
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
                                ? const Color(0xFFEAF3FF)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            vehicle.emoji,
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

class _VehicleCategory {
  const _VehicleCategory({
    required this.title,
    required this.emoji,
    required this.vehicles,
  });

  final String title;
  final String emoji;
  final List<_Vehicle> vehicles;
}

class _Vehicle {
  const _Vehicle(this.name, this.emoji);

  final String name;
  final String emoji;
}
