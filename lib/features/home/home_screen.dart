import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/navigation/app_route_observer.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/premium_service.dart';
import 'package:mini_kasif/features/explore/explore.dart';
import 'package:mini_kasif/features/games/games_screen.dart';
import 'package:mini_kasif/features/learn/learn.dart';
import 'package:mini_kasif/features/settings/settings_screen.dart';
import 'package:mini_kasif/shared/widgets/premium_access_sheet.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin, RouteAware {
  late final AnimationController _entryController;
  ModalRoute<dynamic>? _route;
  bool _didScheduleInitialAnimation = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final route = ModalRoute.of(context);
    if (route != null && route != _route) {
      if (_route != null) {
        appRouteObserver.unsubscribe(this);
      }
      _route = route;
      appRouteObserver.subscribe(this, route);
    }

    if (!_didScheduleInitialAnimation) {
      _didScheduleInitialAnimation = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startEntryAnimation();
      });
    }
  }

  @override
  void didPush() => _startEntryAnimation();

  @override
  void didPopNext() => _startEntryAnimation();

  void _startEntryAnimation() {
    if (!mounted) {
      return;
    }

    _entryController
      ..stop()
      ..value = 0
      ..forward();
  }

  @override
  void dispose() {
    if (_route != null) {
      appRouteObserver.unsubscribe(this);
    }
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final premium = context.watch<PremiumService>();

    final mainActions = [
      _HomeAction(
        label: '\u00d6\u011fren',
        boxAsset: 'assets/anaysafa/mavi kutu.png',
        iconAsset: 'assets/anaysafa/ogren.png',
        iconScale: 1,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const LearnScreen())),
      ),
      _HomeAction(
        label: 'Ke\u015ffet',
        boxAsset: 'assets/anaysafa/ye\u015fil kutu.png',
        iconAsset: 'assets/anaysafa/kesfet.png',
        iconScale: 1,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ExploreScreen())),
      ),
      _HomeAction(
        label: 'Oyna',
        boxAsset: 'assets/anaysafa/turuncu kutu.png',
        iconAsset: 'assets/anaysafa/oyunlar.png',
        iconScale: 1,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const GamesScreen())),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF7FD6FF),
      body: LayoutBuilder(
        builder: (context, constraints) {
          double clampDouble(num value, num min, num max) =>
              value.clamp(min, max).toDouble();

          const portraitReferenceWidth = 390.0;
          const portraitReferenceHeight = 844.0;
          const portraitCardsTopSpace = 381.0;
          const portraitCardsBottomSpace = 294.0;
          const portraitCardBaseWidth = 160.0;
          const portraitCardBaseHeight = 248.0;
          const portraitCardScale = 0.6831;
          const portraitBottomTextPt = 36.04;
          const portraitPromoBottomSpace = 103.0;

          final screenW = constraints.maxWidth;
          final screenH = constraints.maxHeight;
          final isPortrait = screenH > screenW;
          final padding = MediaQuery.paddingOf(context);
          final sideInset = math.max(18.0, screenW * 0.022);
          final topInset = math.max(12.0, padding.top + 8);
          const topControlsOffset = 12.0;
          final portraitCardsTop =
              screenH * (portraitCardsTopSpace / portraitReferenceHeight);
          final portraitCardsBottom =
              screenH * (portraitCardsBottomSpace / portraitReferenceHeight);
          final portraitCardHeight =
              screenH - portraitCardsTop - portraitCardsBottom;
          final portraitCardWidth =
              portraitCardHeight *
              (portraitCardBaseWidth / portraitCardBaseHeight);

          final logoWidth = isPortrait
              ? clampDouble(screenW * 0.45, 190, 280)
              : clampDouble(screenW * 0.30, 320, 620);
          final mainCardWidth = isPortrait
              ? clampDouble(
                  math.min(
                    portraitCardWidth,
                    (portraitCardBaseWidth * portraitCardScale) *
                        (screenW / portraitReferenceWidth),
                  ),
                  98,
                  114,
                )
              : clampDouble(screenW * 0.14, 156, 188);
          final mainCardHeight = isPortrait
              ? clampDouble(
                  math.min(
                    portraitCardHeight,
                    (portraitCardBaseHeight * portraitCardScale) *
                        (screenH / portraitReferenceHeight),
                  ),
                  156,
                  174,
                )
              : clampDouble(screenH * 0.34, 180, 236);
          final mainCardsTop = isPortrait
              ? clampDouble(portraitCardsTop - 66, 132, 360)
              : clampDouble((screenH * 0.28) - 38, 118, 202);
          final mainCardsGap = isPortrait
              ? clampDouble(screenW * 0.03, 10, 18)
              : clampDouble(screenW * 0.018, 16, 28);
          final mainGridWidth = math.min(
            screenW - (sideInset * 2),
            (mainCardWidth * mainActions.length) +
                (mainCardsGap * (mainActions.length - 1)),
          );
          final pandaWidth = isPortrait
              ? clampDouble(screenW * 0.31, 108, 156)
              : clampDouble(screenW * 0.21, 200, 330);
          final premiumWidth = isPortrait
              ? clampDouble(screenW * 0.19, 76, 104)
              : clampDouble(screenW * 0.115, 120, 152);
          final pandaBottom = isPortrait ? 8.0 : -2.0;
          final promoBottom = isPortrait
              ? screenH * (portraitPromoBottomSpace / portraitReferenceHeight)
              : math.max(22.0, padding.bottom + 16);

          return SizedBox.expand(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/anaysafa/arkaplan.webp',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.10),
                          Colors.transparent,
                          const Color(0xFF76D858).withValues(alpha: 0.08),
                        ],
                        stops: const [0, 0.42, 1],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: sideInset,
                  top: topInset + topControlsOffset,
                  child: _AnimatedEntrance(
                    controller: _entryController,
                    intervalStart: 0.02,
                    intervalEnd: 0.22,
                    beginOffset: const Offset(-28, -12),
                    child: const _ProfileBadge(name: 'Kucuk Kasif'),
                  ),
                ),
                Positioned(
                  top: topInset - 2,
                  left: 0,
                  right: 0,
                  child: _AnimatedEntrance(
                    controller: _entryController,
                    intervalStart: 0.04,
                    intervalEnd: 0.24,
                    beginOffset: const Offset(0, -24),
                    child: Center(child: _LogoBanner(width: logoWidth)),
                  ),
                ),
                Positioned(
                  top: topInset + topControlsOffset,
                  right: sideInset,
                  child: _AnimatedEntrance(
                    controller: _entryController,
                    intervalStart: 0.06,
                    intervalEnd: 0.24,
                    beginOffset: const Offset(26, -10),
                    child: _SettingsBubble(
                      onTap: () {
                        audio.playTap();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  top: mainCardsTop,
                  left: 0,
                  right: 0,
                  child: _AnimatedEntrance(
                    controller: _entryController,
                    intervalStart: 0.14,
                    intervalEnd: 0.40,
                    beginOffset: const Offset(0, 42),
                    child: Center(
                      child: SizedBox(
                        width: mainGridWidth,
                        height: mainCardHeight,
                        child: GridView.count(
                          padding: EdgeInsets.zero,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: mainActions.length,
                          mainAxisSpacing: mainCardsGap,
                          crossAxisSpacing: mainCardsGap,
                          childAspectRatio: mainCardWidth / mainCardHeight,
                          children: [
                            for (final action in mainActions)
                              _MainHomeCard(
                                action: action,
                                onTap: () {
                                  audio.playTap();
                                  action.onTap();
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: sideInset + 6,
                  top: mainCardsTop + (mainCardHeight * 0.12),
                  child: _AnimatedEntrance(
                    controller: _entryController,
                    intervalStart: 0.22,
                    intervalEnd: 0.48,
                    beginOffset: const Offset(34, 22),
                    child: _PremiumBalloon(
                      width: premiumWidth,
                      isPremium: premium.isPremium,
                      onTap: () => _openPremium(context, audio, premium),
                    ),
                  ),
                ),
                Positioned(
                  left: sideInset,
                  bottom: pandaBottom,
                  child: _AnimatedEntrance(
                    controller: _entryController,
                    intervalStart: 0.20,
                    intervalEnd: 0.44,
                    beginOffset: const Offset(-60, 30),
                    child: Image.asset(
                      'assets/anaysafa/maskot.png',
                      width: pandaWidth,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: promoBottom,
                  child: _AnimatedEntrance(
                    controller: _entryController,
                    intervalStart: 0.24,
                    intervalEnd: 0.52,
                    beginOffset: const Offset(0, 20),
                    child: Center(
                      child: _TeacherApprovedPill(
                        text:
                            'Ogretmen onayli, cocuklarinizin gelisimi icin ideal',
                        compact: isPortrait,
                        fontSize: isPortrait
                            ? portraitBottomTextPt *
                                  (screenW / portraitReferenceWidth)
                            : 16,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: sideInset,
                  bottom: math.max(10.0, padding.bottom + 6),
                  child: Text(
                    'Yadem Studio v1',
                    style: AppTextStyles.body(
                      size: 11,
                      weight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openPremium(
    BuildContext context,
    AudioSettingsService audio,
    PremiumService premium,
  ) {
    audio.playTap();
    showPremiumAccessSheet(
      context,
      title: premium.isPremium ? 'Premium Aktif' : 'Premium Ol',
      message: premium.isPremium
          ? 'Premium bu cihazda aktif. Tum premium iceriklere erisebilirsin.'
          : 'Premium ile ek konu paketleri ve ozel oyun paketleri acilir.',
    );
  }
}

class _AnimatedEntrance extends StatelessWidget {
  const _AnimatedEntrance({
    required this.controller,
    required this.intervalStart,
    required this.intervalEnd,
    required this.beginOffset,
    required this.child,
  });

  final Animation<double> controller;
  final double intervalStart;
  final double intervalEnd;
  final Offset beginOffset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final move = CurvedAnimation(
      parent: controller,
      curve: Interval(intervalStart, intervalEnd, curve: Curves.easeOutCubic),
    );
    final scale = CurvedAnimation(
      parent: controller,
      curve: Interval(intervalStart, intervalEnd, curve: Curves.easeOutBack),
    );

    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, animatedChild) {
        final offset = Offset.lerp(beginOffset, Offset.zero, move.value)!;
        final animatedScale = lerpDouble(0.9, 1, scale.value)!;

        return Opacity(
          opacity: move.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: offset,
            child: Transform.scale(scale: animatedScale, child: animatedChild),
          ),
        );
      },
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  const _ProfileBadge({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(left: 36, top: 10),
            padding: const EdgeInsets.fromLTRB(42, 12, 22, 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFD98D37), Color(0xFFB6691C)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE0A359), width: 1.8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x331F2A3D),
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Text(
              name,
              style: AppTextStyles.body(
                size: 18,
                weight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.4),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22100000),
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(3),
              child: ClipOval(
                child: Image.asset(
                  'assets/anaysafa/avatar.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoBanner extends StatelessWidget {
  const _LogoBanner({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Color(0x4012348A),
              blurRadius: 26,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Image.asset(
          'assets/anaysafa/logo.png',
          key: const ValueKey('home_logo'),
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _SettingsBubble extends StatefulWidget {
  const _SettingsBubble({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_SettingsBubble> createState() => _SettingsBubbleState();
}

class _SettingsBubbleState extends State<_SettingsBubble> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 120),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Color(0x2B1F2A3D),
                blurRadius: 18,
                offset: Offset(0, 9),
              ),
            ],
          ),
          child: Image.asset(
            'assets/anaysafa/ayarlar.png',
            width: 66,
            height: 66,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

class _PremiumBalloon extends StatefulWidget {
  const _PremiumBalloon({
    required this.width,
    required this.isPremium,
    required this.onTap,
  });

  final double width;
  final bool isPremium;
  final VoidCallback onTap;

  @override
  State<_PremiumBalloon> createState() => _PremiumBalloonState();
}

class _PremiumBalloonState extends State<_PremiumBalloon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        final dy = lerpDouble(-4, 8, _floatController.value)!;

        return Transform.translate(
          offset: Offset(0, dy),
          child: GestureDetector(
            key: const ValueKey('premium_balloon'),
            onTap: widget.onTap,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) => setState(() => _pressed = false),
            child: AnimatedScale(
              scale: _pressed ? 0.95 : 1,
              duration: const Duration(milliseconds: 120),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: widget.width * 0.72,
                        height: widget.width * 0.72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0x66FFE78A),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x44FFF4AA),
                              blurRadius: 30,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Image.asset(
                    'assets/anaysafa/premium.png',
                    width: widget.width,
                    fit: BoxFit.contain,
                  ),
                  if (widget.isPremium)
                    Positioned(
                      right: -2,
                      top: 18,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7EE05C),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Text(
                          'A\u00e7\u0131k',
                          style: AppTextStyles.body(
                            size: 11,
                            weight: FontWeight.w900,
                            color: const Color(0xFF275218),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MainHomeCard extends StatefulWidget {
  const _MainHomeCard({required this.action, required this.onTap});

  final _HomeAction action;
  final VoidCallback onTap;

  @override
  State<_MainHomeCard> createState() => _MainHomeCardState();
}

class _MainHomeCardState extends State<_MainHomeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth;
            final cardHeight = constraints.maxHeight;

            return Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(widget.action.boxAsset, fit: BoxFit.fill),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  top: 18,
                  bottom: 18,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 8,
                        right: 8,
                        top: 0,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            height: 12,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: cardHeight * 0.12,
                        bottom: cardHeight * 0.24,
                        child: Center(
                          child: Transform.scale(
                            scale: widget.action.iconScale,
                            child: Image.asset(
                              widget.action.iconAsset,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 6,
                        child: Text(
                          widget.action.label,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.pageTitle.copyWith(
                            fontSize: cardWidth < 120 ? 18 : 28,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            shadows: const [
                              Shadow(
                                color: Color(0xA64E84CF),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HomeAction {
  const _HomeAction({
    required this.label,
    required this.boxAsset,
    required this.iconAsset,
    required this.iconScale,
    required this.onTap,
  });

  final String label;
  final String boxAsset;
  final String iconAsset;
  final double iconScale;
  final VoidCallback onTap;
}

class _TeacherApprovedPill extends StatelessWidget {
  const _TeacherApprovedPill({
    required this.text,
    this.compact = false,
    this.fontSize = 16,
  });

  final String text;
  final bool compact;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: compact ? 280 : 500),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 16 : 28,
        vertical: compact ? 9 : 12,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE88B27), Color(0xFFD86F12)],
        ),
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33214471),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextStyles.body(
          size: fontSize,
          weight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
