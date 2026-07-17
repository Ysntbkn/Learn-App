import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/section_header.dart';

class MiniKasifScaffold extends StatelessWidget {
  const MiniKasifScaffold({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.showBack = false,
    this.onBackTap,
    this.trailing,
    this.padding,
    this.scrollable = true,
    this.centerTitle = true,
    this.showTitle = true,
    this.maxWidth = AppSizes.contentMaxWidth,
    this.backgroundAssetPath = 'assets/anaysafa/arkaplan.webp',
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final bool showBack;
  final VoidCallback? onBackTap;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;
  final bool scrollable;
  final bool centerTitle;
  final bool showTitle;
  final double maxWidth;
  final String backgroundAssetPath;

  @override
  Widget build(BuildContext context) {
    final contentPadding = padding ?? const EdgeInsets.fromLTRB(24, 18, 24, 24);

    return Scaffold(
      body: AnimatedBackground(
        assetPath: backgroundAssetPath,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final content = Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: maxWidth,
                    minHeight: scrollable ? constraints.maxHeight - 8 : 0,
                  ),
                  child: Padding(
                    padding: contentPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null)
                          SectionHeader(
                            title: title!,
                            subtitle: subtitle,
                            showBack: showBack,
                            onBackTap: onBackTap,
                            trailing: trailing,
                            centerTitle: centerTitle,
                            showTitle: showTitle,
                          ),
                        if (title != null && showTitle)
                          const SizedBox(height: AppSizes.sectionGap),
                        if (scrollable) child else Expanded(child: child),
                      ],
                    ),
                  ),
                ),
              );

              if (!scrollable) {
                return content;
              }

              return SingleChildScrollView(
                padding: EdgeInsets.zero,
                child: content,
              );
            },
          ),
        ),
      ),
    );
  }
}
