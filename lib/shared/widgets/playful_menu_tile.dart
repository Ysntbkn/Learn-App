import 'package:flutter/material.dart';
import 'package:mini_kasif/shared/widgets/menu_card.dart';

class PlayfulMenuTile extends StatelessWidget {
  const PlayfulMenuTile({
    super.key,
    required this.title,
    required this.colors,
    required this.onTap,
    this.icon,
    this.iconChild,
    this.width = 132,
    this.height = 156,
    this.iconBoxSize = 62,
    this.titleStyle,
    this.borderRadius = 24,
    this.iconScale = 1,
  });

  final String title;
  final List<Color> colors;
  final VoidCallback onTap;
  final IconData? icon;
  final Widget? iconChild;
  final double width;
  final double height;
  final double iconBoxSize;
  final TextStyle? titleStyle;
  final double borderRadius;
  final double iconScale;

  @override
  Widget build(BuildContext context) {
    return MenuCard(
      title: title,
      colors: colors,
      onTap: onTap,
      width: width,
      height: height,
      titleStyle: titleStyle,
      borderRadius: borderRadius,
      iconBadgeSize: iconBoxSize,
      icon: icon,
      iconChild: iconChild,
      floatAnimation: false,
    );
  }
}
