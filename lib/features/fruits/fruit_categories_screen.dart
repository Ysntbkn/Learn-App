import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
import 'package:provider/provider.dart';

class FruitCategoriesScreen extends StatelessWidget {
  const FruitCategoriesScreen({super.key});

  static const List<_FruitCategory> _categories = [
    _FruitCategory(
      title: 'Bahce',
      emoji: '🍎',
      fruits: [
        _Fruit('Elma', '🍎'),
        _Fruit('Armut', '🍐'),
        _Fruit('Erik', '🟣'),
        _Fruit('Ayva', '🍏'),
      ],
    ),
    _FruitCategory(
      title: 'Tropik',
      emoji: '🍌',
      fruits: [
        _Fruit('Muz', '🍌'),
        _Fruit('Ananas', '🍍'),
        _Fruit('Mango', '🥭'),
        _Fruit('Hindistan Cevizi', '🥥'),
      ],
    ),
    _FruitCategory(
      title: 'Narenciye',
      emoji: '🍊',
      fruits: [
        _Fruit('Portakal', '🍊'),
        _Fruit('Limon', '🍋'),
        _Fruit('Mandalina', '🟠'),
        _Fruit('Greyfurt', '🟡'),
      ],
    ),
    _FruitCategory(
      title: 'Orman',
      emoji: '🍓',
      fruits: [
        _Fruit('Cilek', '🍓'),
        _Fruit('Böğürtlen', '🫐'),
        _Fruit('Ahududu', '❤️'),
        _Fruit('Yaban Mersini', '🫐'),
      ],
    ),
    _FruitCategory(
      title: 'Yaz',
      emoji: '🍉',
      fruits: [
        _Fruit('Karpuz', '🍉'),
        _Fruit('Kavun', '🍈'),
        _Fruit('Seftali', '🍑'),
        _Fruit('Kayisi', '🟠'),
      ],
    ),
    _FruitCategory(
      title: 'Mini',
      emoji: '🍇',
      fruits: [
        _Fruit('Uzum', '🍇'),
        _Fruit('Kiraz', '🍒'),
        _Fruit('Visne', '🍒'),
        _Fruit('Incir', '🟣'),
      ],
    ),
    _FruitCategory(
      title: 'Sulu',
      emoji: '🥝',
      fruits: [
        _Fruit('Kivi', '🥝'),
        _Fruit('Nar', '❤️'),
        _Fruit('Passion', '🟡'),
        _Fruit('Papaya', '🧡'),
      ],
    ),
    _FruitCategory(
      title: 'Renkli',
      emoji: '🍍',
      fruits: [
        _Fruit('Ejder Meyvesi', '🌺'),
        _Fruit('Trabzon Hurmasi', '🟠'),
        _Fruit('Guava', '🩷'),
        _Fruit('Lychee', '🤍'),
      ],
    ),
  ];
  static final List<_Fruit> _fruits = [
    for (final category in _categories) ...category.fruits,
  ];

  @override
  Widget build(BuildContext context) {
    return _FruitDetailScreen(fruits: _fruits, initialIndex: 0);

    /*
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: AnimatedBackground(
        assetPath: 'assets/anaysafa/arkaplan.webp',
        child: Stack(
          children: [
            Positioned(
              top: 24,
              left: 24,
              child: Text(
                '🍎',
                style: TextStyle(
                  fontSize: 86,
                  color: Colors.white.withValues(alpha: 0.26),
                ),
              ),
            ),
            Positioned(
              top: 110,
              right: 30,
              child: Text(
                '🍓',
                style: TextStyle(
                  fontSize: 92,
                  color: Colors.white.withValues(alpha: 0.22),
                ),
              ),
            ),
            Positioned(
              bottom: 42,
              left: 30,
              child: Text(
                '🍊',
                style: TextStyle(
                  fontSize: 88,
                  color: Colors.white.withValues(alpha: 0.20),
                ),
              ),
            ),
            Positioned(
              bottom: 38,
              right: 26,
              child: Text(
                '🍉',
                style: TextStyle(
                  fontSize: 96,
                  color: Colors.white.withValues(alpha: 0.20),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFFFEFCF).withValues(alpha: 0.82),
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
                              _FruitHeader(
                                title: 'Meyveler',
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
                                    child: GridView.count(
                                      padding: EdgeInsets.zero,
                                      physics: const BouncingScrollPhysics(),
                                      crossAxisCount: 4,
                                      mainAxisSpacing: spacing,
                                      crossAxisSpacing: spacing,
                                      childAspectRatio: 1,
                                      children: _fruits.asMap().entries.map((
                                        entry,
                                      ) {
                                        final index = entry.key;
                                        final fruit = entry.value;

                                        return _FruitCard(
                                          fruit: fruit,
                                          onTap: () {
                                            audio.playTap();
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    _FruitDetailScreen(
                                                      fruits: _fruits,
                                                      initialIndex: index,
                                                    ),
                                              ),
                                            );
                                          },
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
    */
  }
}

class _FruitDetailScreen extends StatefulWidget {
  const _FruitDetailScreen({required this.fruits, required this.initialIndex});

  final List<_Fruit> fruits;
  final int initialIndex;

  @override
  State<_FruitDetailScreen> createState() => _FruitDetailScreenState();
}

class _FruitDetailScreenState extends State<_FruitDetailScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final fruit = widget.fruits[_selectedIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF1D8),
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
                      _FruitHeader(
                        title: fruit.name,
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
                                  fruit.emoji,
                                  style: TextStyle(
                                    fontSize: isWide ? 220 : 160,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            _FruitPickerBar(
                              fruits: widget.fruits,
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

class _FruitHeader extends StatelessWidget {
  const _FruitHeader({required this.title, required this.onBackTap});

  final String title;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(title: title, showBack: true, onBackTap: onBackTap);
  }
}

class _FruitCard extends StatefulWidget {
  const _FruitCard({required this.fruit, required this.onTap});

  final _Fruit fruit;
  final VoidCallback onTap;

  @override
  State<_FruitCard> createState() => _FruitCardState();
}

class _FruitCardState extends State<_FruitCard> {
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
              border: Border.all(color: const Color(0xFFF4E6D7), width: 1.4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F996F43),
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
                    widget.fruit.emoji,
                    style: const TextStyle(fontSize: 44, height: 1),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.fruit.name,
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

class _FruitPickerBar extends StatelessWidget {
  const _FruitPickerBar({
    required this.fruits,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_Fruit> fruits;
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
            color: Color(0x1C9A7146),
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
                children: List.generate(fruits.length, (index) {
                  final fruit = fruits[index];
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
                                ? const Color(0xFFFFF2DE)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            fruit.emoji,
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

class _FruitCategory {
  const _FruitCategory({
    required this.title,
    required this.emoji,
    required this.fruits,
  });

  final String title;
  final String emoji;
  final List<_Fruit> fruits;
}

class _Fruit {
  const _Fruit(this.name, this.emoji);

  final String name;
  final String emoji;
}
