import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';

class StorybookSelectionLayout extends StatelessWidget {
  const StorybookSelectionLayout({
    super.key,
    required this.title,
    required this.titleOutlineColor,
    required this.onBackTap,
    required this.child,
    this.contentMaxWidth = 1120,
  });

  final String title;
  final Color titleOutlineColor;
  final VoidCallback onBackTap;
  final Widget child;
  final double contentMaxWidth;

  @override
  Widget build(BuildContext context) {
    return MiniKasifScaffold(
      scrollable: false,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Column(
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
                        ? 60.0
                        : width > 600
                        ? 52.0
                        : 40.0;

                    return _TitleCloud(
                      child: StorybookOutlinedTitle(
                        text: title,
                        size: titleSize,
                        outlineColor: titleOutlineColor,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: contentMaxWidth),
                child: child,
              ),
            ),
          ),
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

class _TitleCloud extends StatelessWidget {
  const _TitleCloud({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.20),
            Colors.white.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.28),
          width: 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: child,
      ),
    );
  }
}

class StorybookWrapGrid extends StatelessWidget {
  const StorybookWrapGrid({
    super.key,
    required this.children,
    this.minTileWidth = 150,
    this.maxColumns = 4,
    this.spacing = 18,
    this.runSpacing = 18,
    this.tileHeight = 220,
    this.maxTileWidth,
    this.padding = EdgeInsets.zero,
  });

  final List<Widget> children;
  final double minTileWidth;
  final int maxColumns;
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
        final availableHeight = constraints.maxHeight - padding.vertical;
        final baseTileWidth = maxTileWidth ?? minTileWidth;
        final aspectRatio = baseTileWidth / tileHeight;

        _StorybookGridFit? bestFit;

        final maxCandidateColumns = math.min(maxColumns, children.length);
        for (var columns = maxCandidateColumns; columns >= 1; columns--) {
          final rows = (children.length / columns).ceil();
          final tileWidthByWidth =
              (availableWidth - (spacing * (columns - 1))) / columns;
          final tileHeightByHeight =
              (availableHeight - (runSpacing * (rows - 1))) / rows;
          final tileWidth = math.min(
            maxTileWidth ?? double.infinity,
            math.min(tileWidthByWidth, tileHeightByHeight * aspectRatio),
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

        final fit =
            bestFit ??
            _StorybookGridFit(
              columns: 1,
              rows: children.length,
              tileWidth: availableWidth,
              tileHeight: tileHeight,
            );

        return Padding(
          padding: padding,
          child: Wrap(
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
    required this.illustration,
    required this.onTap,
    this.titleSize = 18,
  });

  final String title;
  final Widget illustration;
  final VoidCallback onTap;
  final double titleSize;

  @override
  State<StorybookCard> createState() => _StorybookCardState();
}

class _StorybookCardState extends State<StorybookCard> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shortest = math.min(constraints.maxWidth, constraints.maxHeight);
        final radius = math.min(34.0, shortest * 0.16);
        final inset = math.max(8.0, shortest * 0.06);
        final titleInset = math.max(10.0, shortest * 0.08);
        final titleBottom = math.max(10.0, shortest * 0.06);
        final titlePanelRadius = math.max(14.0, shortest * 0.08);
        final glossHeight = math.max(54.0, constraints.maxHeight * 0.36);
        final footerHeight = math.max(48.0, constraints.maxHeight * 0.28);

        return AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 140),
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
                    colors: [
                      Color(0xFFEAFBFF),
                      Color(0xFFD5EEF9),
                      Color(0xFFC7E4F4),
                    ],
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
                  children: [
                    Positioned(
                      left: inset,
                      right: inset,
                      top: inset,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(radius - 8),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.46),
                              Colors.white.withValues(alpha: 0.14),
                            ],
                          ),
                        ),
                        child: SizedBox(height: glossHeight),
                      ),
                    ),
                    Positioned(
                      left: titleInset,
                      right: titleInset,
                      bottom: titleBottom,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.42),
                          borderRadius: BorderRadius.circular(titlePanelRadius),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: math.max(8.0, shortest * 0.05),
                            vertical: math.max(8.0, shortest * 0.05),
                          ),
                          child: Text(
                            widget.title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardTitle.copyWith(
                              fontSize: math.max(
                                12.0,
                                math.min(widget.titleSize, shortest * 0.13),
                              ),
                              color: const Color(0xFF253456),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        inset,
                        inset,
                        inset,
                        footerHeight,
                      ),
                      child: Center(child: widget.illustration),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
