import 'dart:math' as math;

import 'package:flutter/material.dart';

class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.children,
    this.minTileWidth = 190,
    this.childAspectRatio = 1.15,
  });

  final List<Widget> children;
  final double minTileWidth;
  final double childAspectRatio;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final idealCount = math.max(
          2,
          (constraints.maxWidth / minTileWidth).floor(),
        );
        final count = math.min(children.length, idealCount);

        return GridView.count(
          crossAxisCount: count,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: childAspectRatio,
          children: children,
        );
      },
    );
  }
}
