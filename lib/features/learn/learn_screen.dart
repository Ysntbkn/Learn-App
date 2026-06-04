import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/premium_service.dart';
import 'package:mini_kasif/features/animals/animal_categories_screen.dart';
import 'package:mini_kasif/features/learn/learn_detail_screen.dart';
import 'package:mini_kasif/features/music_sounds/screens/music_sounds_screen.dart';
import 'package:mini_kasif/shared/widgets/premium_access_sheet.dart';
import 'package:mini_kasif/shared/widgets/storybook_selection.dart';
import 'package:provider/provider.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  static const _assetFolder = 'assets/\u00f6gren';

  static final List<_LearnTopic> _topics = [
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
      title: 'Alfabe',
      colors: AppColors.classTurkish,
      icon: Icons.abc_rounded,
      assetPath: '$_assetFolder/alfabe.png',
      examples: ['A, B, C', 'Sesli Harfler', 'Harf Oyunu'],
      fact: 'Harfler kelimelerin yapi taslaridir.',
    ),
    _LearnTopic(
      title: 'Sayilar',
      colors: AppColors.classMath,
      icon: Icons.pin_rounded,
      assetPath: '$_assetFolder/say\u0131lar.png',
      examples: ['1-10', 'Sayma', 'Rakam Kartlari'],
      fact: 'Sayilar her yerde karsimiza cikar.',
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
    ),
    _LearnTopic(
      title: 'Renkler',
      colors: AppColors.gameColor,
      icon: Icons.palette_rounded,
      assetPath: '$_assetFolder/renkler.png',
      examples: ['Kirmizi', 'Mavi', 'Sari'],
      fact: 'Renkler etrafimizi daha canli yapar.',
    ),
    _LearnTopic(
      title: 'Sebzeler',
      colors: AppColors.homeClasses,
      icon: Icons.eco_rounded,
      assetPath: '$_assetFolder/sebzeler.png',
      examples: ['Havuc', 'Domates', 'Bezelye'],
      fact: 'Sebzeler saglikli buyumeye yardimci olur.',
      isPremiumLocked: true,
    ),
    _LearnTopic(
      title: 'Sekiller',
      colors: AppColors.homeGames,
      icon: Icons.category_rounded,
      assetPath: '$_assetFolder/\u015fekiller.png',
      examples: ['Daire', 'Kare', 'Ucgen'],
      fact: 'Sekillerle nesneleri taniriz.',
      isPremiumLocked: true,
    ),
    _LearnTopic(
      title: 'Tasitlar',
      colors: AppColors.classEnglish,
      icon: Icons.directions_car_filled_rounded,
      assetPath: '$_assetFolder/ta\u015f\u0131tlar.png',
      examples: ['Araba', 'Ucak', 'Gemi'],
      fact: 'Tasitlar bizi farkli yerlere goturur.',
      isPremiumLocked: true,
    ),
    _LearnTopic(
      title: 'Duyular',
      colors: AppColors.classArt,
      icon: Icons.favorite_rounded,
      assetPath: '$_assetFolder/duyular.png',
      examples: ['Gorme', 'Isitme', 'Dokunma'],
      fact: 'Duyularimiz cevreyi tanimamizda bize yardimci olur.',
      isPremiumLocked: true,
    ),
    _LearnTopic(
      title: 'Aile',
      colors: AppColors.classMusic,
      icon: Icons.family_restroom_rounded,
      assetPath: '$_assetFolder/aile.png',
      examples: ['Anne', 'Baba', 'Kardes'],
      fact: 'Ailemiz birlikte ogrenip buyudugumuz ilk yerdir.',
      isPremiumLocked: true,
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

    return StorybookSelectionLayout(
      title: 'Ogren',
      titleOutlineColor: const Color(0xFFB05AE2),
      backgroundAssetPath: 'assets/\u00f6gren/\u00f6\u011fren arkplan.webp',
      onBackTap: () {
        audio.playBack();
        Navigator.of(context).pop();
      },
      contentMaxWidth: 940,
      child: StorybookWrapGrid(
        minTileWidth: 200,
        maxColumns: 4,
        fixedColumns: 4,
        spacing: 20,
        runSpacing: 24,
        tileHeight: 226,
        maxTileWidth: 202,
        padding: const EdgeInsets.fromLTRB(34, 0, 34, 18),
        children: _topics.asMap().entries.map((entry) {
          final index = entry.key;
          final topic = entry.value;
          final isLocked = topic.isPremiumLocked && !premium.isPremium;

          return StorybookCard(
            title: topic.title,
            colors: topic.colors,
            titleSize: 18,
            revealIndex: index,
            illustration: _TopicAssetIllustration(assetPath: topic.assetPath),
            isLocked: isLocked,
            onTap: () async {
              audio.playTap();

              if (isLocked) {
                final purchased = await showPremiumAccessSheet(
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
    );
  }
}

class _LearnTopic {
  const _LearnTopic({
    required this.title,
    required this.colors,
    required this.icon,
    required this.assetPath,
    required this.examples,
    required this.fact,
    this.opensMusicFlow = false,
    this.opensAnimalFlow = false,
    this.isPremiumLocked = false,
  });

  final String title;
  final List<Color> colors;
  final IconData icon;
  final String assetPath;
  final List<String> examples;
  final String fact;
  final bool opensMusicFlow;
  final bool opensAnimalFlow;
  final bool isPremiumLocked;
}

class _TopicAssetIllustration extends StatelessWidget {
  const _TopicAssetIllustration({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 126,
      height: 126,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
