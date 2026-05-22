import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/classes/classes_screen.dart';
import 'package:mini_kasif/features/games/games_screen.dart';
import 'package:mini_kasif/features/learn/learn_screen.dart';
import 'package:mini_kasif/features/settings/settings_screen.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/settings_button.dart';
import 'package:mini_kasif/shared/widgets/storybook_selection.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    final cards = [
      _HomeCategory(
        title: 'Öğren',
        subtitle: 'Sesler, kelimeler ve renkli keşifler',
        colors: const [Color(0xFFE7D8FE), Color(0xFFD0C5FB)],
        tilt: -0.028,
        illustration: const _LearnIllustration(),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const LearnScreen())),
      ),
      _HomeCategory(
        title: 'Sınıflar',
        subtitle: 'Ders alanları ve küçük aktiviteler',
        colors: const [Color(0xFFE6FBFF), Color(0xFFCDEDF5)],
        tilt: 0,
        illustration: const _ClassesIllustration(),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ClassesScreen())),
      ),
      _HomeCategory(
        title: 'Oyunlar',
        subtitle: 'Eşleştir, boya ve eğlenerek pekiştir',
        colors: const [Color(0xFFD7ECFF), Color(0xFFB9D8F9)],
        tilt: 0.028,
        illustration: const _GamesIllustration(),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const GamesScreen())),
      ),
    ];

    return MiniKasifScaffold(
      scrollable: false,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final compact = width < 480;
          final titleSize = width > 900
              ? 72.0
              : width > 700
              ? 60.0
              : compact
              ? 48.0
              : 54.0;
          final cardHeight = (height * 0.50).clamp(190.0, 268.0);
          final cardWidth = width > 900
              ? 228.0
              : width > 680
              ? 206.0
              : compact
              ? width - 52
              : 178.0;

          return Column(
            children: [
              Row(
                children: [
                  const Spacer(),
                  SettingsButton(
                    onTap: () {
                      audio.playTap();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 2),
              _HeroCloud(
                child: Column(
                  children: [
                    StorybookOutlinedTitle(
                      text: 'Merhaba!',
                      size: titleSize,
                      outlineColor: const Color(0xFF4C74C7),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Bugün ne öğrenmek istersin?',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.fredoka(
                        fontSize: compact ? 14 : 16,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF24345A),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: compact ? 10 : 14,
                      runSpacing: 14,
                      children: cards
                          .map(
                            (card) => SizedBox(
                              width: cardWidth,
                              height: cardHeight,
                              child: _HomeStoryCard(
                                title: card.title,
                                subtitle: card.subtitle,
                                colors: card.colors,
                                tilt: card.tilt,
                                illustration: card.illustration,
                                onTap: () {
                                  audio.playTap();
                                  card.onTap();
                                },
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroCloud extends StatelessWidget {
  const _HeroCloud({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 580),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.30),
            Colors.white.withValues(alpha: 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(42),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.28),
          width: 1.4,
        ),
      ),
      child: child,
    );
  }
}

class _HomeCategory {
  const _HomeCategory({
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.tilt,
    required this.illustration,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final List<Color> colors;
  final double tilt;
  final Widget illustration;
  final VoidCallback onTap;
}

class _HomeStoryCard extends StatefulWidget {
  const _HomeStoryCard({
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.tilt,
    required this.illustration,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final List<Color> colors;
  final double tilt;
  final Widget illustration;
  final VoidCallback onTap;

  @override
  State<_HomeStoryCard> createState() => _HomeStoryCardState();
}

class _HomeStoryCardState extends State<_HomeStoryCard> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: widget.tilt,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(38),
            onTap: widget.onTap,
            onTapDown: (_) => setState(() => _scale = 0.985),
            onTapCancel: () => setState(() => _scale = 1),
            onTapUp: (_) => setState(() => _scale = 1),
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: widget.colors,
                ),
                borderRadius: BorderRadius.circular(38),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.82),
                  width: 2.2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x224E76AB),
                    blurRadius: 16,
                    offset: Offset(0, 10),
                  ),
                  BoxShadow(
                    color: Color(0x334E76AB),
                    blurRadius: 28,
                    offset: Offset(0, 20),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 12,
                    right: 12,
                    top: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.44),
                            Colors.white.withValues(alpha: 0.12),
                          ],
                        ),
                      ),
                      child: const SizedBox(height: 96),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.44),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Column(
                          children: [
                            Text(
                              widget.title,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.cardTitle.copyWith(
                                fontSize: 24,
                                color: const Color(0xFF24345B),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.subtitle,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF506785),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    child: Center(child: widget.illustration),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LearnIllustration extends StatelessWidget {
  const _LearnIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 126,
      height: 118,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 12,
            child: Transform.rotate(
              angle: -0.10,
              child: const Icon(
                Icons.menu_book_rounded,
                size: 84,
                color: Color(0xFFE34B44),
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            child: Transform.rotate(
              angle: -0.10,
              child: Icon(
                Icons.menu_book_rounded,
                size: 74,
                color: Colors.white.withValues(alpha: 0.95),
              ),
            ),
          ),
          const Positioned(
            top: 10,
            right: 20,
            child: Icon(
              Icons.music_note_rounded,
              size: 30,
              color: Color(0xFFFFA33D),
            ),
          ),
          const Positioned(
            top: 20,
            right: 0,
            child: Icon(
              Icons.music_note_rounded,
              size: 34,
              color: Color(0xFF9B63E5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassesIllustration extends StatelessWidget {
  const _ClassesIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 126,
      height: 118,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 96,
              height: 68,
              decoration: BoxDecoration(
                color: const Color(0xFF2F845C),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFC67B23), width: 6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 10,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '2+2=4',
                  style: GoogleFonts.fredoka(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFF7FFF3),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            top: 6,
            right: 14,
            child: Icon(
              Icons.school_rounded,
              size: 52,
              color: Color(0xFF253F7A),
            ),
          ),
        ],
      ),
    );
  }
}

class _GamesIllustration extends StatelessWidget {
  const _GamesIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 126,
      height: 118,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            bottom: 18,
            child: Icon(
              Icons.sports_esports_rounded,
              size: 82,
              color: Color(0xFF2E4C90),
            ),
          ),
          const Positioned(
            bottom: 62,
            right: 18,
            child: _Orb(size: 22, color: Color(0xFFFFA533)),
          ),
          const Positioned(
            bottom: 20,
            right: 0,
            child: Icon(Icons.star_rounded, size: 32, color: Color(0xFFFFE55E)),
          ),
          const Positioned(
            top: 20,
            left: 16,
            child: _Orb(size: 10, color: Color(0xFFF0CB38)),
          ),
          const Positioned(
            bottom: 32,
            left: 8,
            child: _Orb(size: 14, color: Color(0xFFF0CB38)),
          ),
          const Positioned(
            top: 14,
            right: 72,
            child: _Orb(size: 8, color: Color(0xFF58A9FF)),
          ),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }
}
