import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/playful_lock_badge.dart';

class StorybookSelectionLayout extends StatelessWidget {
  const StorybookSelectionLayout({
    super.key,
    required this.title,
    required this.titleOutlineColor,
    required this.onBackTap,
    required this.child,
    this.contentMaxWidth = 1120,
    this.backgroundAssetPath = 'assets/anaysafa/arkaplan.webp',
  });

  final String title;
  final Color titleOutlineColor;
  final VoidCallback onBackTap;
  final Widget child;
  final double contentMaxWidth;
  final String backgroundAssetPath;

  @override
  Widget build(BuildContext context) {
    return MiniKasifScaffold(
      scrollable: true,
      backgroundAssetPath: backgroundAssetPath,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: BackButtonWidget(onTap: onBackTap),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 72),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final titleSize = width > 900
                        ? 46.0
                        : width > 600
                        ? 40.0
                        : 32.0;

                    return StorybookOutlinedTitle(
                      text: title,
                      size: titleSize,
                      outlineColor: titleOutlineColor,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentMaxWidth),
              child: child,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class StorybookOutlinedTitle extends StatelessWidget {
  const StorybookOutlinedTitle({
    super.key,
    required this.text,
    required this.size,
    required this.outlineColor,
  });

  final String text;
  final double size;
  final Color outlineColor;

  @override
  Widget build(BuildContext context) {
    final fillStyle = GoogleFonts.baloo2(
      fontSize: size,
      fontWeight: FontWeight.w800,
      color: Colors.white,
      height: 0.95,
      letterSpacing: 0.2,
    );
    final strokeStyle = GoogleFonts.baloo2(
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 0.95,
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(4, size * 0.09)
        ..color = outlineColor,
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        Text(text, style: strokeStyle),
        Text(
          text,
          textAlign: TextAlign.center,
          style: fillStyle.copyWith(
            shadows: [
              Shadow(
                color: outlineColor.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class StorybookWrapGrid extends StatelessWidget {
  const StorybookWrapGrid({
    super.key,
    required this.children,
    this.minTileWidth = 150,
    this.maxColumns = 4,
    this.fixedColumns,
    this.spacing = 18,
    this.runSpacing = 18,
    this.tileHeight = 220,
    this.maxTileWidth,
    this.padding = EdgeInsets.zero,
  });

  final List<Widget> children;
  final double minTileWidth;
  final int maxColumns;
  final int? fixedColumns;
  final double spacing;
  final double runSpacing;
  final double tileHeight;
  final double? maxTileWidth;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth - padding.horizontal;
        final availableHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight - padding.vertical
            : double.infinity;
        final hasBoundedHeight =
            availableHeight.isFinite && availableHeight > 0;
        final baseTileWidth = maxTileWidth ?? minTileWidth;
        final aspectRatio = baseTileWidth / tileHeight;

        _StorybookGridFit? bestFit;

        if (fixedColumns != null) {
          final columns = math.min(fixedColumns!, children.length);
          final rows = (children.length / columns).ceil();
          final tileWidthByWidth =
              (availableWidth - (spacing * (columns - 1))) / columns;
          final tileWidth = math.min(
            maxTileWidth ?? double.infinity,
            hasBoundedHeight
                ? math.min(
                    tileWidthByWidth,
                    ((availableHeight - (runSpacing * (rows - 1))) / rows) *
                        aspectRatio,
                  )
                : tileWidthByWidth,
          );
          final tileHeightFit = tileWidth / aspectRatio;

          bestFit = _StorybookGridFit(
            columns: columns,
            rows: rows,
            tileWidth: tileWidth,
            tileHeight: tileHeightFit,
          );
        }

        if (fixedColumns == null) {
          final maxCandidateColumns = math.min(maxColumns, children.length);
          for (var columns = maxCandidateColumns; columns >= 1; columns--) {
            final rows = (children.length / columns).ceil();
            final tileWidthByWidth =
                (availableWidth - (spacing * (columns - 1))) / columns;
            final tileWidth = math.min(
              maxTileWidth ?? double.infinity,
              hasBoundedHeight
                  ? math.min(
                      tileWidthByWidth,
                      ((availableHeight - (runSpacing * (rows - 1))) / rows) *
                          aspectRatio,
                    )
                  : tileWidthByWidth,
            );
            final tileHeightFit = tileWidth / aspectRatio;

            if (tileWidth <= 0 || tileHeightFit <= 0) continue;

            final fit = _StorybookGridFit(
              columns: columns,
              rows: rows,
              tileWidth: tileWidth,
              tileHeight: tileHeightFit,
            );

            bestFit ??= fit;

            if (tileWidth >= minTileWidth * 0.72) {
              bestFit = fit;
              break;
            }
          }
        }

        final fit =
            bestFit ??
            _StorybookGridFit(
              columns: 1,
              rows: children.length,
              tileWidth: availableWidth,
              tileHeight: tileHeight,
            );

        final gridWidth =
            (fit.tileWidth * fit.columns) + (spacing * (fit.columns - 1));

        final grid = Wrap(
          alignment: WrapAlignment.center,
          spacing: spacing,
          runSpacing: runSpacing,
          children: children
              .map(
                (child) => SizedBox(
                  width: fit.tileWidth,
                  height: fit.tileHeight,
                  child: child,
                ),
              )
              .toList(),
        );

        return Padding(
          padding: padding,
          child: fixedColumns == null
              ? grid
              : Center(
                  child: SizedBox(
                    width: math.min(gridWidth, availableWidth),
                    child: grid,
                  ),
                ),
        );
      },
    );
  }
}

class _StorybookGridFit {
  const _StorybookGridFit({
    required this.columns,
    required this.rows,
    required this.tileWidth,
    required this.tileHeight,
  });

  final int columns;
  final int rows;
  final double tileWidth;
  final double tileHeight;
}

class StorybookCard extends StatefulWidget {
  const StorybookCard({
    super.key,
    required this.title,
    required this.colors,
    required this.illustration,
    required this.onTap,
    this.titleSize = 18,
    this.isLocked = false,
    this.revealIndex = 0,
  });

  final String title;
  final List<Color> colors;
  final Widget illustration;
  final VoidCallback onTap;
  final double titleSize;
  final bool isLocked;
  final int revealIndex;

  @override
  State<StorybookCard> createState() => _StorybookCardState();
}

class _StorybookCardState extends State<StorybookCard> {
  double _scale = 1;
  bool _isVisible = false;
  Timer? _revealTimer;

  @override
  void initState() {
    super.initState();
    _scheduleReveal();
  }

  @override
  void didUpdateWidget(covariant StorybookCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.revealIndex != widget.revealIndex) {
      _scheduleReveal();
    }
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  void _scheduleReveal() {
    _revealTimer?.cancel();
    _isVisible = false;

    final delay = Duration(
      milliseconds: math.min(420, widget.revealIndex * 55),
    );

    _revealTimer = Timer(delay, () {
      if (!mounted) return;
      setState(() => _isVisible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shortest = math.min(constraints.maxWidth, constraints.maxHeight);
        final radius = math.min(34.0, shortest * 0.16);
        final inset = math.max(8.0, shortest * 0.055);
        final footerHeight = math.max(54.0, constraints.maxHeight * 0.33);
        final footerInset = math.max(6.0, shortest * 0.05);
        final illustrationBottomGap =
            footerHeight + math.max(2.0, shortest * 0.03);
        final footerStart = _vividColor(widget.colors.first, brighten: 0.05);
        final footerEnd = _vividColor(
          widget.colors.length > 1 ? widget.colors.last : widget.colors.first,
          darken: 0.12,
        );
        final glowColor = Color.lerp(footerStart, Colors.white, 0.28)!;

        return AnimatedSlide(
          offset: _isVisible ? Offset.zero : const Offset(0, 0.16),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: _isVisible ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: AnimatedScale(
              scale: _isVisible ? _scale : _scale * 0.9,
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(radius),
                  onTap: widget.onTap,
                  onTapDown: (_) => setState(() => _scale = 0.985),
                  onTapCancel: () => setState(() => _scale = 1),
                  onTapUp: (_) => setState(() => _scale = 1),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFEFF), Color(0xFFF7FBFF)],
                      ),
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.82),
                        width: 2.0,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x224E76AB),
                          blurRadius: 14,
                          offset: Offset(0, 8),
                        ),
                        BoxShadow(
                          color: Color(0x334E76AB),
                          blurRadius: 24,
                          offset: Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: inset,
                          right: inset,
                          top: inset + 6,
                          bottom: illustrationBottomGap - 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: glowColor.withValues(alpha: 0.24),
                                  blurRadius: 30,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Transform.translate(
                                offset: Offset(
                                  0,
                                  math.max(6.0, shortest * 0.055),
                                ),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: constraints.maxWidth * 0.96,
                                    maxHeight:
                                        constraints.maxHeight -
                                        illustrationBottomGap -
                                        (inset * 0.04),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.contain,
                                    child: widget.illustration,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: footerInset,
                          right: footerInset,
                          bottom: footerInset,
                          child: _StorybookFooterPill(
                            title: widget.title,
                            titleSize: math.max(
                              15.0,
                              math.min(widget.titleSize, shortest * 0.125),
                            ),
                            height: footerHeight,
                            colors: [footerStart, footerEnd],
                          ),
                        ),
                        if (widget.isLocked)
                          Positioned(
                            top: math.max(6.0, shortest * 0.03),
                            right: math.max(6.0, shortest * 0.03),
                            child: PlayfulLockBadge(
                              size: math.max(42.0, shortest * 0.29),
                            ),
                          ),
                      ],
                    ),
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

class _StorybookFooterPill extends StatelessWidget {
  const _StorybookFooterPill({
    required this.title,
    required this.titleSize,
    required this.height,
    required this.colors,
  });

  final String title;
  final double titleSize;
  final double height;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(height * 0.3),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.34),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.32),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          math.max(14.0, height * 0.34),
          math.max(4.0, height * 0.12),
          math.max(14.0, height * 0.34),
          math.max(4.0, height * 0.12),
        ),
        child: Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.cardTitle.copyWith(
              fontSize: titleSize,
              color: Colors.white,
              height: 1.06,
              shadows: const [
                Shadow(
                  color: Color(0x55324B71),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Color _vividColor(Color color, {double brighten = 0, double darken = 0}) {
  final hsl = HSLColor.fromColor(color);
  final saturated = hsl
      .withSaturation((hsl.saturation + 0.24).clamp(0.58, 0.96))
      .withLightness((hsl.lightness + brighten - darken).clamp(0.42, 0.62));

  return saturated.toColor();
}
