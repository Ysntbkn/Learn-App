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

        return GridView.count(
          crossAxisCount: count,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          childAspectRatio: childAspectRatio,
          children: children,
        );
      },
    );
  }
}
