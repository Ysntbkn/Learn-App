import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/games/memory_game_screen.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';
import 'package:provider/provider.dart';

class MemoryModeScreen extends StatelessWidget {
  const MemoryModeScreen({super.key});

  static const List<_MemoryMode> _modes = [
    _MemoryMode(label: '4x2', rows: 2, columns: 4),
    _MemoryMode(label: '4x3', rows: 3, columns: 4),
    _MemoryMode(label: '6x3', rows: 3, columns: 6),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      backgroundColor: const Color(0xFFFFE5B8),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 1100;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isCompact ? 18 : 36,
                    20,
                    isCompact ? 18 : 36,
                    26,
                  ),
                  child: Column(
                    children: [
                      SectionHeader(
                        title: 'Eslestir',
                        showBack: true,
                        onBackTap: () {
                          audio.playBack();
                          Navigator.of(context).pop();
                        },
                      ),
                      SizedBox(height: isCompact ? 20 : 28),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, bodyConstraints) {
                            final spacing = isCompact ? 18.0 : 28.0;
                            final cardGap = 18.0;
                            final preferredCardWidth = isCompact
                                ? 208.0
                                : 250.0;
                            final preferredCardHeight = isCompact
                                ? 276.0
                                : 304.0;
                            final maxCardWidth =
                                (bodyConstraints.maxWidth - (spacing * 2)) / 3;
                            final maxCardHeight =
                                bodyConstraints.maxHeight - cardGap;
                            final boundedMaxCardHeight = math.max(
                              180.0,
                              math.min(preferredCardHeight, maxCardHeight),
                            );

                            final cardWidth = preferredCardWidth.clamp(
                              150.0,
                              maxCardWidth,
                            );
                            final heightFromWidth = cardWidth * 1.16;
                            final cardHeight = heightFromWidth.clamp(
                              180.0,
                              boundedMaxCardHeight,
                            );

                            return SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: bodyConstraints.maxHeight,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      spacing: spacing,
                                      runSpacing: 18,
                                      children: _modes.map((mode) {
                                        return SizedBox(
                                          width: cardWidth,
                                          height: cardHeight,
                                          child: _MemoryModeTile(
                                            mode: mode,
                                            onTap: () {
                                              audio.playTap();
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      MemoryGameScreen(
                                                        rows: mode.rows,
                                                        columns: mode.columns,
                                                      ),
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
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

class _MemoryModeTile extends StatefulWidget {
  const _MemoryModeTile({required this.mode, required this.onTap});

  final _MemoryMode mode;
  final VoidCallback onTap;

  @override
  State<_MemoryModeTile> createState() => _MemoryModeTileState();
}

class _MemoryModeTileState extends State<_MemoryModeTile> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutBack,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(38),
              onTap: widget.onTap,
              onTapDown: (_) => setState(() => _scale = 0.98),
              onTapCancel: () => setState(() => _scale = 1),
              onTapUp: (_) => setState(() => _scale = 1),
              child: Ink(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(38),
                  border: Border.all(
                    color: const Color(0xFFF4F6FB),
                    width: 1.6,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x19305F93),
                      blurRadius: 22,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: _ModePreview(
                                rows: widget.mode.rows,
                                columns: widget.mode.columns,
                              ),
                            ),
                          ),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.mode.label,
                          style: AppTextStyles.heroTitle.copyWith(
                            fontSize: constraints.maxWidth > 240 ? 32 : 27,
                            color: const Color(0xFFFF9516),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ModePreview extends StatelessWidget {
  const _ModePreview({required this.rows, required this.columns});

  final int rows;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final itemSize = columns >= 6 ? 34.0 : 44.0;
    final spacing = columns >= 6 ? 4.0 : 6.0;
    final totalItems = rows * columns;

    return SizedBox(
      width: (columns * itemSize) + ((columns - 1) * spacing),
      child: Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: List.generate(totalItems, (index) {
          final row = index ~/ columns;
          final column = index % columns;
          final showMascot = (row + column).isEven;
          return showMascot
              ? Container(
                  width: itemSize,
                  height: itemSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F7FF),
                    borderRadius: BorderRadius.circular(itemSize * 0.24),
                    border: Border.all(
                      color: const Color(0xFFD2E0F7),
                      width: 1.2,
                    ),
                  ),
                  padding: EdgeInsets.all(itemSize * 0.08),
                  child: Image.asset(
                    'assets/anaysafa/maskot.png',
                    fit: BoxFit.contain,
                  ),
                )
              : Container(
                  width: itemSize,
                  height: itemSize,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFD28C), Color(0xFFFF9516)],
                    ),
                    borderRadius: BorderRadius.circular(itemSize * 0.24),
                    border: Border.all(
                      color: const Color(0xFFFFB85C),
                      width: 1.1,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x29D97400),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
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
