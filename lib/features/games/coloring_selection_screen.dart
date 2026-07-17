import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/games/coloring_screen.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/storybook_selection.dart';
import 'package:provider/provider.dart';

class ColoringSelectionScreen extends StatelessWidget {
  const ColoringSelectionScreen({super.key});

  static const List<_ColoringPageItem> _items = [
    _ColoringPageItem(title: 'Fok', assetPath: 'assets/oyunlar/fok.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: AnimatedBackground(
        assetPath: 'assets/anaysafa/arkaplan.webp',
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1500),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 8, 24, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 70,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: BackButtonWidget(
                            onTap: () {
                              audio.playBack();
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: StorybookWrapGrid(
                            minTileWidth: 160,
                            maxColumns: 5,
                            spacing: 18,
                            runSpacing: 22,
                            tileHeight: 176,
                            maxTileWidth: 176,
                            padding: EdgeInsets.zero,
                            children: _items.asMap().entries.map((entry) {
                              final index = entry.key;
                              final item = entry.value;

                              return _ColoringPageCard(
                                item: item,
                                revealIndex: index,
                                onTap: () {
                                  audio.playTap();
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ColoringScreen(
                                        title: item.title,
                                        svgAsset: item.assetPath,
                                      ),
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColoringPageItem {
  const _ColoringPageItem({required this.title, required this.assetPath});

  final String title;
  final String assetPath;
}

class _ColoringPageCard extends StatefulWidget {
  const _ColoringPageCard({
    required this.item,
    required this.revealIndex,
    required this.onTap,
  });

  final _ColoringPageItem item;
  final int revealIndex;
  final VoidCallback onTap;

  @override
  State<_ColoringPageCard> createState() => _ColoringPageCardState();
}

class _ColoringPageCardState extends State<_ColoringPageCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 320 + (widget.revealIndex * 35)),
      curve: Curves.easeOutBack,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 18),
            child: Transform.scale(scale: 0.94 + (value * 0.06), child: child),
          ),
        );
      },
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1,
          duration: const Duration(milliseconds: 120),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFF0F4FA), width: 1.6),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x223A5D8B),
                  blurRadius: 18,
                  offset: Offset(0, 9),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Column(
              children: [
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.cloud,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Center(
                        child: SizedBox(
                          width: 104,
                          height: 104,
                          child: SvgPicture.asset(
                            widget.item.assetPath,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: const Color(0xFFFF9516),
                    fontSize: 18,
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
