import 'dart:math' as math;

import 'package:flutter/material.dart';

class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.children,
    this.minTileWidth = 200,
    this.minCrossAxisCount = 2,
    this.maxCrossAxisCount = 5,
    this.spacing = 18,
    this.childAspectRatio = 1.0,
  });

  final List<Widget> children;
  final double minTileWidth;
  final int minCrossAxisCount;
  final int maxCrossAxisCount;
  final double spacing;
  final double childAspectRatio;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final idealCount = math.max(
          minCrossAxisCount,
          (constraints.maxWidth / minTileWidth).floor(),
        );
        final count = math.min(
          children.length,
          math.min(maxCrossAxisCount, idealCount),
        );
        final rows = (children.length / count).ceil();
        final tileWidth =
            (constraints.maxWidth - (spacing * (count - 1))) / count;
        final preferredTileHeight = tileWidth / childAspectRatio;
        final availableTileHeight = constraints.maxHeight.isFinite
            ? (constraints.maxHeight - (spacing * (rows - 1))) / rows
            : preferredTileHeight;
        final tileHeight = math.min(preferredTileHeight, availableTileHeight);
        final adjustedAspectRatio = tileWidth / tileHeight;

        return GridView.count(
          crossAxisCount: count,
          shrinkWrap: false,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          childAspectRatio: adjustedAspectRatio,
          children: children,
        );
      },
    );
  }
}
