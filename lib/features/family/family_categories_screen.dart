import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
import 'package:provider/provider.dart';

class FamilyCategoriesScreen extends StatelessWidget {
  const FamilyCategoriesScreen({super.key});

  static const List<_FamilyCategory> _categories = [
    _FamilyCategory(
      title: 'Evdekiler',
      emoji: '🏠',
      members: [
        _FamilyMember('Anne', '👩'),
        _FamilyMember('Baba', '👨'),
        _FamilyMember('Abla', '👧'),
        _FamilyMember('Abi', '👦'),
      ],
    ),
    _FamilyCategory(
      title: 'Kardesler',
      emoji: '🧒',
      members: [
        _FamilyMember('Bebek', '👶'),
        _FamilyMember('Kiz Kardes', '👧'),
        _FamilyMember('Erkek Kardes', '👦'),
        _FamilyMember('Ikizler', '👧👦'),
      ],
    ),
    _FamilyCategory(
      title: 'Buyuk Aile',
      emoji: '❤️',
      members: [
        _FamilyMember('Babaanne', '👵'),
        _FamilyMember('Dede', '👴'),
        _FamilyMember('Teyze', '👩'),
        _FamilyMember('Amca', '👨'),
      ],
    ),
    _FamilyCategory(
      title: 'Kutlama',
      emoji: '🎉',
      members: [
        _FamilyMember('Ailece', '👨‍👩‍👧‍👦'),
        _FamilyMember('Sarilma', '🤗'),
        _FamilyMember('Pasta', '🎂'),
        _FamilyMember('Mutluluk', '😊'),
      ],
    ),
    _FamilyCategory(
      title: 'Yardim',
      emoji: '🤝',
      members: [
        _FamilyMember('Birlikte', '🤝'),
        _FamilyMember('Temizlik', '🧹'),
        _FamilyMember('Yemek', '🍲'),
        _FamilyMember('Oyun', '🧩'),
      ],
    ),
    _FamilyCategory(
      title: 'Sevgi',
      emoji: '💖',
      members: [
        _FamilyMember('Kalp', '💖'),
        _FamilyMember('Gulumse', '😊'),
        _FamilyMember('Kucaklas', '🫂'),
        _FamilyMember('Mutlu Ev', '🏡'),
      ],
    ),
    _FamilyCategory(
      title: 'Disarida',
      emoji: '🌳',
      members: [
        _FamilyMember('Piknik', '🧺'),
        _FamilyMember('Park', '🛝'),
        _FamilyMember('Yuruyus', '🚶'),
        _FamilyMember('Bisiklet', '🚲'),
      ],
    ),
    _FamilyCategory(
      title: 'Anilar',
      emoji: '📸',
      members: [
        _FamilyMember('Fotograf', '📸'),
        _FamilyMember('Hediye', '🎁'),
        _FamilyMember('Tatil', '🏖️'),
        _FamilyMember('Sevincli Gun', '🌈'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: AnimatedBackground(
        assetPath: 'assets/anaysafa/arkaplan.webp',
        child: Stack(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFFFE6EF).withValues(alpha: 0.82),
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
                              _FamilyHeader(
                                title: 'Aile',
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
                                          child: _FamilyCategoryCard(
                                            category: category,
                                            onTap: () {
                                              audio.playTap();
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      _FamilyCategoryDetailScreen(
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
          ],
        ),
      ),
    );
  }
}

class _FamilyCategoryDetailScreen extends StatefulWidget {
  const _FamilyCategoryDetailScreen({required this.category});

  final _FamilyCategory category;

  @override
  State<_FamilyCategoryDetailScreen> createState() =>
      _FamilyCategoryDetailScreenState();
}

class _FamilyCategoryDetailScreenState
    extends State<_FamilyCategoryDetailScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final member = widget.category.members[_selectedIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFFFEFF5),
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
                      _FamilyHeader(
                        title: member.name,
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
                                  member.emoji,
                                  style: TextStyle(
                                    fontSize: isWide ? 220 : 160,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            _FamilyPickerBar(
                              members: widget.category.members,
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

class _FamilyHeader extends StatelessWidget {
  const _FamilyHeader({required this.title, required this.onBackTap});

  final String title;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(title: title, showBack: true, onBackTap: onBackTap);
  }
}

class _FamilyCategoryCard extends StatefulWidget {
  const _FamilyCategoryCard({required this.category, required this.onTap});

  final _FamilyCategory category;
  final VoidCallback onTap;

  @override
  State<_FamilyCategoryCard> createState() => _FamilyCategoryCardState();
}

class _FamilyCategoryCardState extends State<_FamilyCategoryCard> {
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
              border: Border.all(color: const Color(0xFFF6E0EA), width: 1.4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F9C5B78),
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

class _FamilyPickerBar extends StatelessWidget {
  const _FamilyPickerBar({
    required this.members,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_FamilyMember> members;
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
            color: Color(0x1C9C5B78),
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
                children: List.generate(members.length, (index) {
                  final member = members[index];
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
                                ? const Color(0xFFFFECF4)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            member.emoji,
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

class _FamilyCategory {
  const _FamilyCategory({
    required this.title,
    required this.emoji,
    required this.members,
  });

  final String title;
  final String emoji;
  final List<_FamilyMember> members;
}

class _FamilyMember {
  const _FamilyMember(this.name, this.emoji);

  final String name;
  final String emoji;
}
