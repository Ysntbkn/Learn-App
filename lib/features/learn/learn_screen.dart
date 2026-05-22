import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/animals/animal_categories_screen.dart';
import 'package:mini_kasif/features/learn/learn_detail_screen.dart';
import 'package:mini_kasif/features/music/music_sounds_screen.dart';
import 'package:mini_kasif/shared/widgets/category_grid.dart';
import 'package:mini_kasif/shared/widgets/menu_card.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/rounded_icon_badge.dart';
import 'package:provider/provider.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  static final List<_LearnTopic> _topics = [
    _LearnTopic(
      title: 'Müzik ve Sesler',
      description: 'Enstrümanları tanı, sesleri dinle ve notalara dokun.',
      icon: Icons.music_note_rounded,
      colors: AppColors.classMusic,
      examples: ['Davul', 'Piyano', 'Kuş sesi'],
      fact: 'Müzik kulağımızı güçlendirir ve ritim duygusu kazandırır.',
      opensMusicFlow: true,
    ),
    _LearnTopic(
      title: 'Alfabe',
      description: 'Harfleri tanı, sesleri keşfet ve kelimelere hazırlan.',
      icon: Icons.abc_rounded,
      colors: AppColors.classTurkish,
      examples: ['A, B, C', 'Sesli harfler', 'Harf oyunu'],
      fact: 'Harfler kelimelerin yapı taşlarıdır.',
    ),
    _LearnTopic(
      title: 'Sayılar',
      description: 'Sayıları gör, say ve günlük hayatta fark etmeye başla.',
      icon: Icons.pin_rounded,
      colors: AppColors.classMath,
      examples: ['1-10', 'Sayma', 'Rakam kartları'],
      fact: 'Sayılar her yerde karşımıza çıkar.',
    ),
    _LearnTopic(
      title: 'Hayvanlar',
      description: 'Evcil, vahşi ve deniz canlılarını kutularla keşfet.',
      icon: Icons.pets_rounded,
      colors: AppColors.classScience,
      examples: ['Aslan', 'Tavşan', 'Balık'],
      fact: 'Hayvanlar farklı ortamlarda yaşar.',
      opensAnimalFlow: true,
    ),
    _LearnTopic(
      title: 'Meyveler',
      description: 'Renkli meyveleri tanı ve isimlerini öğren.',
      icon: Icons.apple_rounded,
      colors: AppColors.homeLearn,
      examples: ['Elma', 'Muz', 'Çilek'],
      fact: 'Meyveler vitamin doludur.',
    ),
    _LearnTopic(
      title: 'Sebzeler',
      description: 'Sebzelerin renklerini ve isimlerini birlikte incele.',
      icon: Icons.eco_rounded,
      colors: AppColors.homeClasses,
      examples: ['Havuç', 'Domates', 'Bezelye'],
      fact: 'Sebzeler sağlıklı büyümeye yardımcı olur.',
    ),
    _LearnTopic(
      title: 'Renkler',
      description: 'Ana renkleri eşleştir ve çevrende fark etmeye başla.',
      icon: Icons.palette_rounded,
      colors: AppColors.gameColor,
      examples: ['Kırmızı', 'Mavi', 'Sarı'],
      fact: 'Renkler etrafımızı daha canlı yapar.',
    ),
    _LearnTopic(
      title: 'Şekiller',
      description: 'Daire, kare ve üçgen gibi temel şekilleri tanı.',
      icon: Icons.category_rounded,
      colors: AppColors.homeGames,
      examples: ['Daire', 'Kare', 'Üçgen'],
      fact: 'Şekillerle nesneleri tanırız.',
    ),
    _LearnTopic(
      title: 'Taşıtlar',
      description: 'Araba, uçak ve gemi gibi taşıtları öğren.',
      icon: Icons.directions_car_filled_rounded,
      colors: AppColors.classEnglish,
      examples: ['Araba', 'Uçak', 'Gemi'],
      fact: 'Taşıtlar bizi farklı yerlere götürür.',
    ),
    _LearnTopic(
      title: 'Duygular',
      description: 'Mutlu, üzgün ve heyecanlı gibi duyguları keşfet.',
      icon: Icons.favorite_rounded,
      colors: AppColors.classArt,
      examples: ['Mutlu', 'Üzgün', 'Heyecanlı'],
      fact: 'Duygularımızı tanımak çok değerlidir.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return MiniKasifScaffold(
      title: 'Öğren',
      subtitle: 'Bir konu seç ve büyük kartlarla keşfetmeye başla.',
      showBack: true,
      onBackTap: () {
        audio.playTap();
        Navigator.of(context).pop();
      },
      child: CategoryGrid(
        minTileWidth: 200,
        maxCrossAxisCount: 5,
        childAspectRatio: 1.02,
        children: _topics.map((topic) {
          return MenuCard(
            title: topic.title,
            subtitle: topic.description,
            colors: topic.colors,
            iconChild: RoundedIconBadge(icon: topic.icon),
            onTap: () {
              audio.playTap();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) {
                    if (topic.opensMusicFlow) return const MusicSoundsScreen();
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
    required this.description,
    required this.icon,
    required this.colors,
    required this.examples,
    required this.fact,
    this.opensMusicFlow = false,
    this.opensAnimalFlow = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final List<Color> colors;
  final List<String> examples;
  final String fact;
  final bool opensMusicFlow;
  final bool opensAnimalFlow;
}
