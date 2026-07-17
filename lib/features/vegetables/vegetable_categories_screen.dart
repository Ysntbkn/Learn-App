import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
import 'package:provider/provider.dart';

class VegetableCategoriesScreen extends StatelessWidget {
  const VegetableCategoriesScreen({super.key});

  static const List<_VegetableCategory> _categories = [
    _VegetableCategory(
      title: 'Bahce',
      emoji: '🥕',
      vegetables: [
        _Vegetable('Havuc', '🥕'),
        _Vegetable('Domates', '🍅'),
        _Vegetable('Salatalik', '🥒'),
        _Vegetable('Marul', '🥬'),
      ],
    ),
    _VegetableCategory(
      title: 'Yesil',
      emoji: '🥦',
      vegetables: [
        _Vegetable('Brokoli', '🥦'),
        _Vegetable('Ispanak', '🥬'),
        _Vegetable('Bezelye', '🟢'),
        _Vegetable('Fasulye', '🫛'),
      ],
    ),
    _VegetableCategory(
      title: 'Kok',
      emoji: '🧅',
      vegetables: [
        _Vegetable('Sogan', '🧅'),
        _Vegetable('Patates', '🥔'),
        _Vegetable('Pancar', '🟣'),
        _Vegetable('Sarmisak', '🧄'),
      ],
    ),
    _VegetableCategory(
      title: 'Renkli',
      emoji: '🌶️',
      vegetables: [
        _Vegetable('Biber', '🌶️'),
        _Vegetable('Misir', '🌽'),
        _Vegetable('Patlican', '🍆'),
        _Vegetable('Kabak', '🎃'),
      ],
    ),
    _VegetableCategory(
      title: 'Corbalik',
      emoji: '🍲',
      vegetables: [
        _Vegetable('Kereviz', '🤍'),
        _Vegetable('Pirasa', '🟩'),
        _Vegetable('Lahana', '🥬'),
        _Vegetable('Karnabahar', '🌼'),
      ],
    ),
    _VegetableCategory(
      title: 'Salata',
      emoji: '🥗',
      vegetables: [
        _Vegetable('Roka', '🌿'),
        _Vegetable('Nane', '🌿'),
        _Vegetable('Maydanoz', '🌿'),
        _Vegetable('Dereotu', '🌿'),
      ],
    ),
    _VegetableCategory(
      title: 'Mini',
      emoji: '🫛',
      vegetables: [
        _Vegetable('Mantar', '🍄'),
        _Vegetable('Turp', '🔴'),
        _Vegetable('Bamya', '🟢'),
        _Vegetable('Misir', '🌽'),
      ],
    ),
    _VegetableCategory(
      title: 'Taze',
      emoji: '🌱',
      vegetables: [
        _Vegetable('Filiz', '🌱'),
        _Vegetable('Avokado', '🥑'),
        _Vegetable('Zeytin', '🫒'),
        _Vegetable('Limon', '🍋'),
      ],
    ),
  ];
  static final List<_Vegetable> _vegetables = [
    for (final category in _categories) ...category.vegetables,
  ];

  @override
  Widget build(BuildContext context) {
    return _VegetableDetailScreen(vegetables: _vegetables, initialIndex: 0);

    /*
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: AnimatedBackground(
        assetPath: 'assets/anaysafa/arkaplan.webp',
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFE9F7D8).withValues(alpha: 0.86),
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
                          _VegetableHeader(
                            title: 'Sebzeler',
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
                                  children: _vegetables.asMap().entries.map((
                                    entry,
                                  ) {
                                    final index = entry.key;
                                    final vegetable = entry.value;

                                    return _VegetableCard(
                                      vegetable: vegetable,
                                      onTap: () {
                                        audio.playTap();
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                _VegetableDetailScreen(
                                                  vegetables: _vegetables,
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
      ),
    );
    */
  }
}

class _VegetableDetailScreen extends StatefulWidget {
  const _VegetableDetailScreen({
    required this.vegetables,
    required this.initialIndex,
  });

  final List<_Vegetable> vegetables;
  final int initialIndex;

  @override
  State<_VegetableDetailScreen> createState() => _VegetableDetailScreenState();
}

class _VegetableDetailScreenState extends State<_VegetableDetailScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final vegetable = widget.vegetables[_selectedIndex];
    final isWide = MediaQuery.sizeOf(context).width >= 1100;

    return Scaffold(
      backgroundColor: const Color(0xFFF2FBDD),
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
                  _VegetableHeader(
                    title: vegetable.name,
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
                              vegetable.emoji,
                              style: TextStyle(
                                fontSize: isWide ? 220 : 160,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _VegetablePickerBar(
                          vegetables: widget.vegetables,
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

class _VegetableHeader extends StatelessWidget {
  const _VegetableHeader({required this.title, required this.onBackTap});

  final String title;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(title: title, showBack: true, onBackTap: onBackTap);
  }
}

class _VegetableCard extends StatefulWidget {
  const _VegetableCard({required this.vegetable, required this.onTap});

  final _Vegetable vegetable;
  final VoidCallback onTap;

  @override
  State<_VegetableCard> createState() => _VegetableCardState();
}

class _VegetableCardState extends State<_VegetableCard> {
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
              border: Border.all(color: const Color(0xFFE5F1D2), width: 1.4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1E6A9446),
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
                    widget.vegetable.emoji,
                    style: const TextStyle(fontSize: 44, height: 1),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.vegetable.name,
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

class _VegetablePickerBar extends StatelessWidget {
  const _VegetablePickerBar({
    required this.vegetables,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_Vegetable> vegetables;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return _PickerShell(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(vegetables.length, (index) {
          final vegetable = vegetables[index];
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
                        ? const Color(0xFFF0F9E0)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    vegetable.emoji,
                    style: const TextStyle(fontSize: 50, height: 1),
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

class _VegetableCategory {
  const _VegetableCategory({
    required this.title,
    required this.emoji,
    required this.vegetables,
  });

  final String title;
  final String emoji;
  final List<_Vegetable> vegetables;
}

class _Vegetable {
  const _Vegetable(this.name, this.emoji);

  final String name;
  final String emoji;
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
