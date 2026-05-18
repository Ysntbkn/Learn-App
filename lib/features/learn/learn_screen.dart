import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/learn/learn_detail_screen.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/playful_menu_tile.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  static final List<_LearnTopic> _topics = [
    _LearnTopic(
      'Müzik ve Sesler',
      Icons.music_note_rounded,
      AppColors.classMusic,
      ['Davul', 'Piyano', 'Kuş sesi'],
      'Müzik kulağımızı güçlendirir.',
    ),
    _LearnTopic(
      'Alfabe',
      Icons.abc_rounded,
      AppColors.classTurkish,
      ['A, B, C', 'Sesli harfler', 'Harf oyunu'],
      'Harfler kelimelerin yapı taşlarıdır.',
    ),
    _LearnTopic(
      'Sayılar',
      Icons.numbers_rounded,
      AppColors.classMath,
      ['1-10', 'Sayma', 'Rakam kartları'],
      'Sayılar her yerde karşımıza çıkar.',
    ),
    _LearnTopic(
      'Hayvanlar',
      Icons.pets_rounded,
      AppColors.classScience,
      ['Aslan', 'Tavşan', 'Balık'],
      'Hayvanlar farklı ortamlarda yaşar.',
    ),
    _LearnTopic(
      'Meyveler',
      Icons.apple_rounded,
      AppColors.homeLearn,
      ['Elma', 'Muz', 'Çilek'],
      'Meyveler vitamin doludur.',
    ),
    _LearnTopic(
      'Sebzeler',
      Icons.eco_rounded,
      AppColors.homeClasses,
      ['Havuç', 'Domates', 'Bezelye'],
      'Sebzeler sağlıklı büyümeye yardım eder.',
    ),
    _LearnTopic(
      'Renkler',
      Icons.palette_rounded,
      AppColors.gameColor,
      ['Kırmızı', 'Mavi', 'Sarı'],
      'Renkler etrafımızı daha canlı yapar.',
    ),
    _LearnTopic(
      'Şekiller',
      Icons.category_rounded,
      AppColors.homeGames,
      ['Daire', 'Kare', 'Üçgen'],
      'Şekillerle nesneleri tanırız.',
    ),
    _LearnTopic(
      'Taşıtlar',
      Icons.directions_bus_rounded,
      AppColors.classEnglish,
      ['Araba', 'Uçak', 'Gemi'],
      'Taşıtlar bizi farklı yerlere götürür.',
    ),
    _LearnTopic(
      'Duygular',
      Icons.mood_rounded,
      AppColors.classArt,
      ['Mutlu', 'Üzgün', 'Heyecanlı'],
      'Duygularımızı tanımak çok değerlidir.',
    ),
    _LearnTopic(
      'Günlük Eşyalar',
      Icons.backpack_rounded,
      AppColors.classMusic,
      ['Kalem', 'Saat', 'Diş fırçası'],
      'Her gün kullandığımız eşyalar hayatı kolaylaştırır.',
    ),
    _LearnTopic(
      'Vücudumuz',
      Icons.accessibility_new_rounded,
      AppColors.classScience,
      ['Göz', 'Kulak', 'Eller'],
      'Vücudumuzla keşfeder ve hareket ederiz.',
    ),
    _LearnTopic(
      'Meslekler',
      Icons.engineering_rounded,
      AppColors.classTurkish,
      ['Doktor', 'Aşçı', 'Öğretmen'],
      'Meslekler insanlara yardımcı olur.',
    ),
    _LearnTopic(
      'Uzay',
      Icons.rocket_launch_rounded,
      AppColors.homeGames,
      ['Gezegenler', 'Yıldızlar', 'Roket'],
      'Uzay kocaman ve gizemlidir.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape =
                    constraints.maxWidth > constraints.maxHeight;
                final crossAxisCount = isLandscape ? 7 : 4;

                return Column(
                  children: [
                    TopBar(
                      title: 'Öğren',
                      subtitle: null,
                      showBack: true,
                      centerTitle: true,
                      titleStyle: AppTextStyles.heroTitle.copyWith(
                        fontSize: isLandscape ? 30 : 26,
                        color: const Color(0xFFE85FD8),
                      ),
                      onBackTap: () {
                        audio.playTap();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: GridView.builder(
                        itemCount: _topics.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: isLandscape ? 0.82 : 0.9,
                        ),
                        itemBuilder: (context, index) {
                          final topic = _topics[index];

                          return PlayfulMenuTile(
                            title: topic.title,
                            colors: topic.colors,
                            width: double.infinity,
                            height: double.infinity,
                            iconBoxSize: isLandscape ? 42 : 52,
                            titleStyle: AppTextStyles.body(
                              size: isLandscape ? 10.5 : 12,
                              weight: FontWeight.w700,
                            ),
                            icon: topic.icon,
                            onTap: () {
                              audio.playTap();
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => LearnDetailScreen(
                                    title: topic.title,
                                    icon: topic.icon,
                                    colors: topic.colors,
                                    examples: topic.examples,
                                    fact: topic.fact,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _LearnTopic {
  const _LearnTopic(
    this.title,
    this.icon,
    this.colors,
    this.examples,
    this.fact,
  );

  final String title;
  final IconData icon;
  final List<Color> colors;
  final List<String> examples;
  final String fact;
}
