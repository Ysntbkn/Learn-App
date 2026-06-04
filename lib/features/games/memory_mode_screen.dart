import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/games/memory_game_screen.dart';
import 'package:mini_kasif/shared/widgets/storybook_selection.dart';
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

    return StorybookSelectionLayout(
      title: 'Eslestir',
      titleOutlineColor: const Color(0xFFB05AE2),
      onBackTap: () {
        audio.playBack();
        Navigator.of(context).pop();
      },
      contentMaxWidth: 760,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          final boxHeight = (constraints.maxHeight * 0.72).clamp(170.0, 220.0);
          final boxWidth = compact
              ? (constraints.maxWidth * 0.28).clamp(132.0, 156.0)
              : (constraints.maxWidth * 0.24).clamp(148.0, 176.0);

          return Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: compact ? 12 : 18,
              runSpacing: 12,
              children: _modes.map((mode) {
                return SizedBox(
                  width: boxWidth,
                  height: boxHeight,
                  child: _MemoryModeTile(
                    mode: mode,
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
                  ),
                );
              }).toList(),
            ),
          );
        },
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
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE5F8FC), Color(0xFFC9E9F7)],
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.74),
                width: 2.2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x334B78A8),
                  blurRadius: 20,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 12,
                  right: 12,
                  top: 12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.30),
                          Colors.white.withValues(alpha: 0.08),
                        ],
                      ),
                    ),
                    child: const SizedBox(height: 92),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                  child: Column(
                    children: [
                      _ModePreview(columns: widget.mode.columns),
                      const Spacer(),
                      Text(
                        widget.mode.label,
                        style: AppTextStyles.cardTitle.copyWith(
                          fontSize: 20,
                          color: const Color(0xFF263760),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
    final squareSize = columns >= 6 ? 54.0 : 62.0;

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
              color: isRed ? const Color(0xFFF52020) : const Color(0xFFD8D8D8),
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
