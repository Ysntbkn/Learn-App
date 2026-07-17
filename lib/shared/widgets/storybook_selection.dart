import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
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
    this.scrollable = false,
    this.showTitle = true,
    this.padding = const EdgeInsets.fromLTRB(10, 4, 10, 14),
  });

  final String title;
  final Color titleOutlineColor;
  final VoidCallback onBackTap;
  final Widget child;
  final double contentMaxWidth;
  final String backgroundAssetPath;
  final bool scrollable;
  final bool showTitle;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return MiniKasifScaffold(
      scrollable: scrollable,
      title: showTitle ? title : null,
      showBack: true,
      onBackTap: onBackTap,
      showTitle: showTitle,
      backgroundAssetPath: backgroundAssetPath,
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: contentMaxWidth),
          child: child,
        ),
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
            tileWidthByWidth,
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
              tileWidthByWidth,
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
        final gridHeight =
            (fit.tileHeight * fit.rows) + (runSpacing * (fit.rows - 1));

        if (hasBoundedHeight) {
          return Padding(
            padding: padding,
            child: Center(
              child: SizedBox(
                width: math.min(gridWidth, availableWidth),
                height: math.min(gridHeight, availableHeight),
                child: GridView.count(
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  crossAxisCount: fit.columns,
                  mainAxisSpacing: runSpacing,
                  crossAxisSpacing: spacing,
                  childAspectRatio: fit.tileWidth / fit.tileHeight,
                  children: children,
                ),
              ),
            ),
          );
        }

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
        final titleSize = math.max(
          16.0,
          math.min(widget.titleSize, shortest * 0.12),
        );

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
                  borderRadius: BorderRadius.circular(28),
                  onTap: widget.onTap,
                  onTapDown: (_) => setState(() => _scale = 0.96),
                  onTapCancel: () => setState(() => _scale = 1),
                  onTapUp: (_) => setState(() => _scale = 1),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: const Color(0xFFF0F4FA),
                        width: 1.6,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x223A5D8B),
                          blurRadius: 18,
                          offset: Offset(0, 9),
                        ),
                      ],
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 18, 12, 14),
                          child: Column(
                            children: [
                              Expanded(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: constraints.maxWidth * 0.82,
                                      maxHeight: constraints.maxHeight * 0.66,
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.contain,
                                      child: widget.illustration,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.title,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.cardTitle.copyWith(
                                  color: const Color(0xFFFF9516),
                                  fontSize: titleSize,
                                ),
                              ),
                            ],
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
