import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/classes/class_detail_screen.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/playful_menu_tile.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class ClassesScreen extends StatelessWidget {
  const ClassesScreen({super.key});

  static final List<_ClassTopic> _classes = [
    _ClassTopic(
      'Matematik',
      Icons.calculate_rounded,
      AppColors.classMath,
      ['Toplama', 'Çıkarma', 'Sayı Eşleştirme', 'Büyük/Küçük Karşılaştırma'],
      'Sayıları oyunla keşfet.',
    ),
    _ClassTopic(
      'Türkçe',
      Icons.menu_book_rounded,
      AppColors.classTurkish,
      ['Harfleri Tanı', 'Harf Çiz', 'Eksik Harfi Bul', 'Kelime Eşleştir'],
      'Harfleri sevdiren mini alıştırmalar.',
    ),
    _ClassTopic(
      'İngilizce',
      Icons.language_rounded,
      AppColors.classEnglish,
      ['Renkler', 'Hayvanlar', 'Meyveler', 'Selamlaşma'],
      'İlk İngilizce kelimelerle tanış.',
    ),
    _ClassTopic(
      'Fen Bilimleri',
      Icons.science_rounded,
      AppColors.classScience,
      ['Bitkiler', 'Hava Durumu', 'Canlılar', 'Duyu Organları'],
      'Doğayı ve bilimi merakla gözlemle.',
    ),
    _ClassTopic('Sanat', Icons.brush_rounded, AppColors.classArt, [
      'Renk Karışımları',
      'Kolaj',
      'Çizgi Çalışması',
      'Serbest Boyama',
    ], 'Hayal gücünü renklendir.'),
    _ClassTopic(
      'Müzik',
      Icons.piano_rounded,
      AppColors.classMusic,
      ['Ritim Tut', 'Enstrümanlar', 'Sesleri Dinle', 'Şarkıya Eşlik Et'],
      'Müzik ile hareket ve neşe bir arada.',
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

                return Column(
                  children: [
                    TopBar(
                      title: 'Sınıflar',
                      subtitle: null,
                      showBack: true,
                      centerTitle: true,
                      titleStyle: AppTextStyles.heroTitle.copyWith(
                        fontSize: isLandscape ? 30 : 26,
                        color: const Color(0xFF54C86A),
                      ),
                      onBackTap: () {
                        audio.playTap();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: isLandscape
                          ? ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              itemCount: _classes.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 16),
                              itemBuilder: (context, index) {
                                final item = _classes[index];

                                return PlayfulMenuTile(
                                  title: item.title,
                                  colors: item.colors,
                                  width: 118,
                                  height: 164,
                                  iconBoxSize: 52,
                                  icon: item.icon,
                                  titleStyle: AppTextStyles.body(
                                    size: 11.5,
                                    weight: FontWeight.w700,
                                  ),
                                  onTap: () {
                                    audio.playTap();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ClassDetailScreen(
                                          title: item.title,
                                          icon: item.icon,
                                          colors: item.colors,
                                          description: item.description,
                                          activities: item.activities,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            )
                          : GridView.builder(
                              itemCount: _classes.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                    childAspectRatio: 0.85,
                                  ),
                              itemBuilder: (context, index) {
                                final item = _classes[index];

                                return PlayfulMenuTile(
                                  title: item.title,
                                  colors: item.colors,
                                  width: double.infinity,
                                  height: double.infinity,
                                  icon: item.icon,
                                  onTap: () {
                                    audio.playTap();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ClassDetailScreen(
                                          title: item.title,
                                          icon: item.icon,
                                          colors: item.colors,
                                          description: item.description,
                                          activities: item.activities,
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

class _ClassTopic {
  const _ClassTopic(
    this.title,
    this.icon,
    this.colors,
    this.activities,
    this.description,
  );

  final String title;
  final IconData icon;
  final List<Color> colors;
  final List<String> activities;
  final String description;
}
