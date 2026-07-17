import 'package:flutter/material.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
import 'package:provider/provider.dart';

class SensesCategoriesScreen extends StatefulWidget {
  const SensesCategoriesScreen({super.key});

  @override
  State<SensesCategoriesScreen> createState() => _SensesCategoriesScreenState();
}

class _SensesCategoriesScreenState extends State<SensesCategoriesScreen> {
  static const List<_SenseItem> _senses = [
    _SenseItem('Goz', '\u{1F440}'),
    _SenseItem('Kulak', '\u{1F442}'),
    _SenseItem('Burun', '\u{1F443}'),
    _SenseItem('Dil', '\u{1F445}'),
    _SenseItem('El', '\u270B'),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final sense = _senses[_selectedIndex];
    final isWide = MediaQuery.sizeOf(context).width >= 1100;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F7),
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
                  _SensesHeader(
                    title: sense.name,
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
                              sense.emoji,
                              style: TextStyle(
                                fontSize: isWide ? 220 : 160,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _SensesPickerBar(
                          senses: _senses,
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

class _SensesHeader extends StatelessWidget {
  const _SensesHeader({required this.title, required this.onBackTap});

  final String title;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return SectionHeader(title: title, showBack: true, onBackTap: onBackTap);
  }
}

class _SensesPickerBar extends StatelessWidget {
  const _SensesPickerBar({
    required this.senses,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_SenseItem> senses;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return _PickerShell(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(senses.length, (index) {
          final sense = senses[index];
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
                        ? const Color(0xFFFFEAF3)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    sense.emoji,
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

class _SenseItem {
  const _SenseItem(this.name, this.emoji);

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
