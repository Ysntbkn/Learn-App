import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/navigation/app_route_observer.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/premium_service.dart';
import 'package:mini_kasif/features/classes/classes_screen.dart';
import 'package:mini_kasif/features/games/games_screen.dart';
import 'package:mini_kasif/features/learn/learn_screen.dart';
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
        label: 'Ke\u015ffet',
        boxAsset: 'assets/anaysafa/mavi kutu.png',
        iconAsset: 'assets/anaysafa/kesfet.png',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ClassesScreen())),
      ),
      _HomeAction(
        label: '\u00d6\u011fren',
        boxAsset: 'assets/anaysafa/turuncu kutu.png',
        iconAsset: 'assets/anaysafa/ogren.png',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const LearnScreen())),
      ),
      _HomeAction(
        label: 'Oyna',
        boxAsset: 'assets/anaysafa/ye\u015fil kutu.png',
        iconAsset: 'assets/anaysafa/oyunlar.png',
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

          final screenW = constraints.maxWidth;
          final screenH = constraints.maxHeight;
          final padding = MediaQuery.paddingOf(context);
          final sideInset = math.max(18.0, screenW * 0.022);
          final topInset = math.max(12.0, padding.top + 8);

          final logoWidth = clampDouble(screenW * 0.31, 300, 610);
          final mainCardWidth = clampDouble(screenW * 0.16, 150, 205);
          final mainCardHeight = clampDouble(screenH * 0.44, 180, 290);
          final mainCardsTop = clampDouble(screenH * 0.19, 112, 186);
          final mainCardsGap = clampDouble(screenW * 0.018, 16, 28);
          final pandaWidth = clampDouble(screenW * 0.23, 190, 340);
          final premiumWidth = clampDouble(screenW * 0.11, 116, 145);
          final pandaBottom = -12.0;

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
                  top: topInset,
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
                  top: topInset,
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < mainActions.length; i++) ...[
                            _MainHomeCard(
                              action: mainActions[i],
                              width: mainCardWidth,
                              height: mainCardHeight,
                              onTap: () {
                                audio.playTap();
                                mainActions[i].onTap();
                              },
                            ),
                            if (i != mainActions.length - 1)
                              SizedBox(width: mainCardsGap),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: sideInset + 6,
                  top: mainCardsTop + (mainCardHeight * 0.17),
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
                  right: sideInset,
                  bottom: math.max(8.0, padding.bottom + 4),
                  child: Text(
                    'Mini Kasif v1.0',
                    style: AppTextStyles.body(
                      size: 10,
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
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFB45E), Color(0xFFE8782F)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFD49B), width: 1.6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x331F2A3D),
            blurRadius: 14,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 70,
            right: 14,
            top: 9,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const SizedBox(height: 8),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 5, 16, 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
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
                  padding: const EdgeInsets.all(2),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/anaysafa/avatar.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 1),
                  child: Text(
                    name,
                    style: AppTextStyles.body(
                      size: 20,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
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
  const _MainHomeCard({
    required this.action,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final _HomeAction action;
  final double width;
  final double height;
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
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(widget.action.boxAsset, fit: BoxFit.fill),
              ),
              Positioned(
                left: 18,
                right: 18,
                top: 18,
                bottom: 22,
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: 8,
                            right: 8,
                            top: 6,
                            bottom: 8,
                          ),
                          child: Image.asset(
                            widget.action.iconAsset,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      widget.action.label,
                      style: AppTextStyles.pageTitle.copyWith(
                        fontSize: 31,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        shadows: const [
                          Shadow(
                            color: Color(0xA64E84CF),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
    required this.onTap,
  });

  final String label;
  final String boxAsset;
  final String iconAsset;
  final VoidCallback onTap;
}
