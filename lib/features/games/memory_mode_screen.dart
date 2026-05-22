import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/games/memory_game_screen.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:provider/provider.dart';

class MemoryModeScreen extends StatelessWidget {
  const MemoryModeScreen({super.key});

  static const List<_MemoryMode> _modes = [
    _MemoryMode(label: '2x4', rows: 2, columns: 4),
    _MemoryMode(label: '3x4', rows: 3, columns: 4),
    _MemoryMode(label: '3x6', rows: 3, columns: 6),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 900;
              final tileWidth = isWide ? 186.0 : 172.0;
              final tileHeight = isWide ? 242.0 : 220.0;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            BackButtonWidget(
                              onTap: () {
                                audio.playTap();
                                Navigator.of(context).pop();
                              },
                            ),
                            Expanded(
                              child: Text(
                                'E\u015fle\u015ftir',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.heroTitle.copyWith(
                                  fontSize: isWide ? 32 : 28,
                                  color: const Color(0xFFEAF6FF),
                                  shadows: const [
                                    Shadow(
                                      color: Color(0xFFBE61F7),
                                      blurRadius: 0,
                                      offset: Offset(2, 2),
                                    ),
                                    Shadow(
                                      color: Color(0x88BE61F7),
                                      blurRadius: 10,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 44),
                          ],
                        ),
                        SizedBox(height: isWide ? 84 : 48),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: isWide ? 42 : 18,
                          runSpacing: 18,
                          children: _modes.map((mode) {
                            return _MemoryModeTile(
                              mode: mode,
                              width: tileWidth,
                              height: tileHeight,
                              onTap: () {
                                audio.playTap();
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => MemoryGameScreen(
                                      rows: mode.rows,
                                      columns: mode.columns,
                                    ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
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
    );
  }
}

class _MemoryModeTile extends StatelessWidget {
  const _MemoryModeTile({
    required this.mode,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final _MemoryMode mode;
  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD8F0F6), Color(0xFFC7E7F1)],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.65),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF78B8CD).withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 34, 20, 22),
          child: Column(
            children: [
              _ModePreview(columns: mode.columns),
              const Spacer(),
              Text(
                mode.label,
                style: AppTextStyles.body(
                  size: 17,
                  weight: FontWeight.w700,
                  color: const Color(0xFF233A5B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModePreview extends StatelessWidget {
  const _ModePreview({required this.columns});

  final int columns;

  @override
  Widget build(BuildContext context) {
    final squareSize = columns >= 6 ? 54.0 : 64.0;

    return SizedBox(
      width: squareSize * 2 + 10,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: List.generate(4, (index) {
          final isRed = index == 1 || index == 2;

          return Container(
            width: squareSize,
            height: squareSize,
            decoration: BoxDecoration(
              color: isRed ? const Color(0xFFFA2020) : const Color(0xFFD3D3D3),
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
      ),
    );
  }
}

class _MemoryMode {
  const _MemoryMode({
    required this.label,
    required this.rows,
    required this.columns,
  });

  final String label;
  final int rows;
  final int columns;
}
