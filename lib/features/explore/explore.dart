import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/premium_service.dart';
import 'package:mini_kasif/features/animals/animal_categories_screen.dart';
import 'package:mini_kasif/features/colors/color_categories_screen.dart';
import 'package:mini_kasif/features/drinks/drink_categories_screen.dart';
import 'package:mini_kasif/features/family/family_categories_screen.dart';
import 'package:mini_kasif/features/fruits/fruit_categories_screen.dart';
import 'package:mini_kasif/features/learn/alphabet_screen.dart';
import 'package:mini_kasif/features/learn/learn_detail_screen.dart';
import 'package:mini_kasif/features/learn/numbers_screen.dart';
import 'package:mini_kasif/features/music_sounds/screens/music_sounds_screen.dart';
import 'package:mini_kasif/features/senses/senses_categories_screen.dart';
import 'package:mini_kasif/features/shapes/shape_categories_screen.dart';
import 'package:mini_kasif/features/vegetables/vegetable_categories_screen.dart';
import 'package:mini_kasif/features/vehicles/vehicle_categories_screen.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/playful_lock_badge.dart';
import 'package:mini_kasif/shared/widgets/premium_access_sheet.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:mini_kasif/shared/widgets/storybook_selection.dart';
import 'package:provider/provider.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _assetFolder = 'assets/\u00d6\u011fren';

  static final List<_LearnTopic> _topics = [
    _LearnTopic(
      title: 'Alfabe',
      colors: AppColors.classTurkish,
      icon: Icons.abc_rounded,
      assetPath: '$_assetFolder/alfabe.png',
      examples: ['A, B, C', 'Sesli Harfler', 'Harf Oyunu'],
      fact: 'Harfler kelimelerin yapi taslaridir.',
      opensAlphabetFlow: true,
    ),
    _LearnTopic(
      title: 'Sayilar',
      colors: AppColors.classMath,
      icon: Icons.pin_rounded,
      assetPath: '$_assetFolder/say\u0131lar.png',
      examples: ['1-10', 'Sayma', 'Rakam Kartlari'],
      fact: 'Sayilar her yerde karsimiza cikar.',
      opensNumberFlow: true,
    ),
    _LearnTopic(
      title: 'Hayvanlar',
      colors: AppColors.classScience,
      icon: Icons.pets_rounded,
      assetPath: '$_assetFolder/hayvanlar.png',
      examples: ['Aslan', 'Tavsan', 'Balik'],
      fact: 'Hayvanlar farkli ortamlarda yasar.',
      opensAnimalFlow: true,
    ),
    _LearnTopic(
      title: 'Meyveler',
      colors: AppColors.homeLearn,
      icon: Icons.apple_rounded,
      assetPath: '$_assetFolder/meyveler.png',
      examples: ['Elma', 'Muz', 'Cilek'],
      fact: 'Meyveler vitamin doludur.',
      opensFruitFlow: true,
    ),
    _LearnTopic(
      title: 'Icecekler',
      colors: AppColors.classEnglish,
      icon: Icons.local_drink_rounded,
      assetPath: '$_assetFolder/i\u00e7ecekler.png',
      examples: ['Su', 'Sut', 'Meyve Suyu'],
      fact: 'Icecekler vucudumuzun dinc kalmasina yardimci olur.',
      opensDrinkFlow: true,
    ),
    _LearnTopic(
      title: 'Sebzeler',
      colors: AppColors.homeClasses,
      icon: Icons.eco_rounded,
      assetPath: '$_assetFolder/sebzeler.png',
      examples: ['Havuc', 'Domates', 'Bezelye'],
      fact: 'Sebzeler saglikli buyumeye yardimci olur.',
      opensVegetableFlow: true,
      isPremiumLocked: true,
    ),
    _LearnTopic(
      title: 'Renkler',
      colors: AppColors.gameColor,
      icon: Icons.palette_rounded,
      assetPath: '$_assetFolder/renkler.png',
      examples: ['Kirmizi', 'Mavi', 'Sari'],
      fact: 'Renkler etrafimizi daha canli yapar.',
      opensColorsFlow: true,
    ),
    _LearnTopic(
      title: 'Sekiller',
      colors: AppColors.homeGames,
      icon: Icons.category_rounded,
      assetPath: '$_assetFolder/\u015fekiller.png',
      examples: ['Daire', 'Kare', 'Ucgen'],
      fact: 'Sekillerle nesneleri taniriz.',
      opensShapeFlow: true,
      isPremiumLocked: true,
    ),
    _LearnTopic(
      title: 'Tasitlar',
      colors: AppColors.classEnglish,
      icon: Icons.directions_car_filled_rounded,
      assetPath: '$_assetFolder/ta\u015f\u0131tlar.png',
      examples: ['Araba', 'Ucak', 'Gemi'],
      fact: 'Tasitlar bizi farkli yerlere goturur.',
      opensVehicleFlow: true,
      isPremiumLocked: true,
    ),
    _LearnTopic(
      title: 'Duyular',
      colors: AppColors.classArt,
      icon: Icons.favorite_rounded,
      assetPath: '$_assetFolder/duyular.png',
      examples: ['Gorme', 'Isitme', 'Dokunma'],
      fact: 'Duyularimiz cevreyi tanimamizda bize yardimci olur.',
      opensSensesFlow: true,
      isPremiumLocked: true,
    ),
    _LearnTopic(
      title: 'Aile',
      colors: AppColors.classMusic,
      icon: Icons.family_restroom_rounded,
      assetPath: '$_assetFolder/aile.png',
      examples: ['Anne', 'Baba', 'Kardes'],
      fact: 'Ailemiz birlikte ogrenip buyudugumuz ilk yerdir.',
      opensFamilyFlow: true,
      isPremiumLocked: true,
    ),
    _LearnTopic(
      title: 'Muzik ve Sesler',
      colors: AppColors.classMusic,
      icon: Icons.music_note_rounded,
      assetPath: '$_assetFolder/muzik ve sesler.png',
      examples: ['Davul', 'Piyano', 'Kus Sesi'],
      fact: 'Muzik kulagimizi guclendirir ve ritim duygusu kazandirir.',
      opensMusicFlow: true,
    ),
    _LearnTopic(
      title: 'Uzay',
      colors: AppColors.classScience,
      icon: Icons.rocket_launch_rounded,
      assetPath: '$_assetFolder/uzay.png',
      examples: ['Gezegenler', 'Yildizlar', 'Ay'],
      fact: 'Uzay cok buyuk ve kesfedilmeyi bekleyen bir yerdir.',
      isPremiumLocked: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();
    final premium = context.watch<PremiumService>();

    return Scaffold(
      body: AnimatedBackground(
        assetPath: 'assets/anaysafa/arkaplan.webp',
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, viewport) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1500),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
                    child: SizedBox(
                      height: viewport.maxHeight - 4,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 8, 24, 0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 70,
                              child: Align(
                                alignment: Alignment.topLeft,
                                child: BackButtonWidget(
                                  onTap: () {
                                    audio.playBack();
                                    Navigator.of(context).pop();
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: StorybookWrapGrid(
                                minTileWidth: 170,
                                maxColumns: 5,
                                fixedColumns: 5,
                                spacing: 16,
                                runSpacing: 22,
                                tileHeight: 300,
                                maxTileWidth: 260,
                                padding: EdgeInsets.zero,
                                children: _topics.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final topic = entry.value;
                                  final isLocked =
                                      topic.isPremiumLocked &&
                                      !premium.isPremium;

                                  return _LearnTopicCard(
                                    title: topic.title,
                                    revealIndex: index,
                                    isLocked: isLocked,
                                    illustration: _TopicAssetIllustration(
                                      assetPath: topic.assetPath,
                                      icon: topic.icon,
                                    ),
                                    onTap: () async {
                                      audio.playTap();

                                      if (isLocked) {
                                        final purchased =
                                            await showPremiumAccessSheet(
                                              context,
                                              title: '${topic.title} Premium',
                                              message:
                                                  'Bu konu paketi premium ile acilir. Ucretsiz iceriklerle baslayabilir veya tum konu kartlarini acabilirsin.',
                                            );
                                        if (!mounted) {
                                          return;
                                        }
                                        if (purchased == true) {
                                          setState(() {});
                                        }
                                        return;
                                      }

                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) {
                                            if (topic.opensMusicFlow) {
                                              return const MusicSoundsScreen();
                                            }
                                            if (topic.opensAnimalFlow) {
                                              return const AnimalCategoriesScreen();
                                            }
                                            if (topic.opensFruitFlow) {
                                              return const FruitCategoriesScreen();
                                            }
                                            if (topic.opensDrinkFlow) {
                                              return const DrinkCategoriesScreen();
                                            }
                                            if (topic.opensNumberFlow) {
                                              return const NumbersScreen();
                                            }
                                            if (topic.opensFamilyFlow) {
                                              return const FamilyCategoriesScreen();
                                            }
                                            if (topic.opensVehicleFlow) {
                                              return const VehicleCategoriesScreen();
                                            }
                                            if (topic.opensShapeFlow) {
                                              return const ShapeCategoriesScreen();
                                            }
                                            if (topic.opensVegetableFlow) {
                                              return const VegetableCategoriesScreen();
                                            }
                                            if (topic.opensSensesFlow) {
                                              return const SensesCategoriesScreen();
                                            }
                                            if (topic.opensColorsFlow) {
                                              return const ColorCategoriesScreen();
                                            }
                                            if (topic.opensAlphabetFlow) {
                                              return const AlphabetScreen();
                                            }
                                            return LearnDetailScreen(
                                              title: topic.title,
                                              icon: topic.icon,
                                              colors: topic.colors,
                                              examples: topic.examples,
                                              fact: topic.fact,
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LearnTopic {
  const _LearnTopic({
    required this.title,
    required this.colors,
    required this.icon,
    required this.examples,
    required this.fact,
    this.assetPath,
    this.opensMusicFlow = false,
    this.opensAnimalFlow = false,
    this.opensFruitFlow = false,
    this.opensDrinkFlow = false,
    this.opensNumberFlow = false,
    this.opensFamilyFlow = false,
    this.opensVehicleFlow = false,
    this.opensShapeFlow = false,
    this.opensVegetableFlow = false,
    this.opensSensesFlow = false,
    this.opensColorsFlow = false,
    this.opensAlphabetFlow = false,
    this.isPremiumLocked = false,
  });

  final String title;
  final List<Color> colors;
  final IconData icon;
  final String? assetPath;
  final List<String> examples;
  final String fact;
  final bool opensMusicFlow;
  final bool opensAnimalFlow;
  final bool opensFruitFlow;
  final bool opensDrinkFlow;
  final bool opensNumberFlow;
  final bool opensFamilyFlow;
  final bool opensVehicleFlow;
  final bool opensShapeFlow;
  final bool opensVegetableFlow;
  final bool opensSensesFlow;
  final bool opensColorsFlow;
  final bool opensAlphabetFlow;
  final bool isPremiumLocked;
}

class _LearnTopicCard extends StatefulWidget {
  const _LearnTopicCard({
    required this.title,
    required this.illustration,
    required this.onTap,
    required this.revealIndex,
    this.isLocked = false,
  });

  final String title;
  final Widget illustration;
  final VoidCallback onTap;
  final int revealIndex;
  final bool isLocked;

  @override
  State<_LearnTopicCard> createState() => _LearnTopicCardState();
}

class _LearnTopicCardState extends State<_LearnTopicCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 380 + (widget.revealIndex * 35)),
      curve: Curves.easeOutBack,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 22),
            child: Transform.scale(scale: 0.92 + (value * 0.08), child: child),
          ),
        );
      },
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1,
          duration: const Duration(milliseconds: 120),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFF0F4FA),
                      width: 1.6,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x223A5D8B),
                        blurRadius: 18,
                        offset: Offset(0, 9),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(12, 18, 12, 14),
                  child: Column(
                    children: [
                      Expanded(child: Center(child: widget.illustration)),
                      const SizedBox(height: 8),
                      Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(
                          color: const Color(0xFF2690F0),
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.isLocked)
                Positioned(
                  top: -10,
                  left: 0,
                  right: 0,
                  child: Center(child: PlayfulLockBadge(size: 32)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicAssetIllustration extends StatelessWidget {
  const _TopicAssetIllustration({required this.assetPath, required this.icon});

  final String? assetPath;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    if (assetPath case final path?) {
      return SizedBox(
        width: 160,
        height: 160,
        child: Image.asset(
          path,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, _, _) => _TopicIconFallback(icon: icon),
        ),
      );
    }

    return _TopicIconFallback(icon: icon);
  }
}

class _TopicIconFallback extends StatelessWidget {
  const _TopicIconFallback({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF0F9FF), Color(0xFFDDF3FF)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Icon(icon, size: 86, color: const Color(0xFF2690F0)),
    );
  }
}
