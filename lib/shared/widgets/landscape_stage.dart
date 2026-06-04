import 'package:flutter/material.dart';
import 'package:mini_kasif/core/system_ui/app_display_mode.dart';

class LandscapeStage extends StatelessWidget {
  const LandscapeStage({
    super.key,
    required this.child,
    this.aspectRatio = 16 / 9,
  });

  final Widget child;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        portraitFullscreenMode,
        displayModeTransitioning,
        displayModeTargetIsPortrait,
      ]),
      builder: (context, _) {
        final isPortraitFullscreen = portraitFullscreenMode.value;
        final isTransitioning = displayModeTransitioning.value;
        final stageChild = isTransitioning
            ? const _DisplayTransitionBackdrop(
                key: ValueKey('display-backdrop'),
              )
            : isPortraitFullscreen
            ? KeyedSubtree(key: const ValueKey('portrait-child'), child: child)
            : LayoutBuilder(
                key: const ValueKey('landscape-layout'),
                builder: (context, constraints) {
                  final viewport = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  if (viewport.width <= 0 || viewport.height <= 0) {
                    return child;
                  }

                  final viewportAspect = viewport.width / viewport.height;
                  if (viewportAspect >= 1.2) {
                    return child;
                  }

                  var stageWidth = viewport.width;
                  var stageHeight = stageWidth / aspectRatio;

                  if (stageHeight > viewport.height) {
                    stageHeight = viewport.height;
                    stageWidth = stageHeight * aspectRatio;
                  }

                  final stageSize = Size(stageWidth, stageHeight);

                  return _DisplayTransitionBackdrop(
                    child: Center(
                      child: Container(
                        width: stageWidth,
                        height: stageHeight,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x2A30537C),
                              blurRadius: 28,
                              offset: Offset(0, 18),
                            ),
                          ],
                        ),
                        child: MediaQuery(
                          data: MediaQuery.of(
                            context,
                          ).copyWith(size: stageSize),
                          child: child,
                        ),
                      ),
                    ),
                  );
                },
              );

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInOutCubic,
          transitionBuilder: (child, animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: stageChild,
        );
      },
    );
  }
}

class _DisplayTransitionBackdrop extends StatelessWidget {
  const _DisplayTransitionBackdrop({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD9EEFF), Color(0xFFC7E5FF)],
        ),
      ),
      child: SizedBox.expand(child: child),
    );
  }
}
