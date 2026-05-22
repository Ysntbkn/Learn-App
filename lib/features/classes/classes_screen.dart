import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/classes/class_detail_screen.dart';
import 'package:mini_kasif/shared/widgets/category_grid.dart';
import 'package:mini_kasif/shared/widgets/menu_card.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/rounded_icon_badge.dart';
import 'package:provider/provider.dart';

class ClassesScreen extends StatelessWidget {
  const ClassesScreen({super.key});

  static final List<_ClassTopic> _classes = [
    _ClassTopic(
      title: 'Matematik',
      description: 'Sayılar, toplama ve karşılaştırma etkinlikleri.',
      icon: Icons.calculate_rounded,
      colors: AppColors.classMath,
      activities: ['Toplama', 'Çıkarma', 'Sayı Eşleştirme', 'Büyük/Küçük'],
      detailDescription: 'Sayıları oyunla keşfet.',
    ),
    _ClassTopic(
      title: 'Türkçe',
      description: 'Harfleri tanı, çiz ve kelimelere hazırlan.',
      icon: Icons.menu_book_rounded,
      colors: AppColors.classTurkish,
      activities: [
        'Harfleri Tanı',
        'Harf Çiz',
        'Eksik Harfi Bul',
        'Kelime Eşleştir',
      ],
      detailDescription: 'Harfleri sevdiren mini alıştırmalar.',
    ),
    _ClassTopic(
      title: 'İngilizce',
      description: 'İlk kelimeler, renkler ve günlük konuşmalar.',
      icon: Icons.translate_rounded,
      colors: AppColors.classEnglish,
      activities: ['Renkler', 'Hayvanlar', 'Meyveler', 'Selamlaşma'],
      detailDescription: 'İlk İngilizce kelimelerle tanış.',
    ),
    _ClassTopic(
      title: 'Fen Bilimleri',
      description: 'Doğa, hava durumu ve canlılar hakkında keşifler.',
      icon: Icons.science_rounded,
      colors: AppColors.classScience,
      activities: ['Bitkiler', 'Hava Durumu', 'Canlılar', 'Duyu Organları'],
      detailDescription: 'Doğayı ve bilimi merakla gözlemle.',
    ),
    _ClassTopic(
      title: 'Sanat',
      description: 'Renkler, çizgiler ve özgür üretim etkinlikleri.',
      icon: Icons.palette_rounded,
      colors: AppColors.classArt,
      activities: [
        'Renk Karışımları',
        'Kolaj',
        'Çizgi Çalışması',
        'Serbest Boyama',
      ],
      detailDescription: 'Hayal gücünü renklendir.',
    ),
    _ClassTopic(
      title: 'Müzik',
      description: 'Ritim tut, sesleri dinle ve enstrümanları tanı.',
      icon: Icons.music_note_rounded,
      colors: AppColors.classMusic,
      activities: [
        'Ritim Tut',
        'Enstrümanlar',
        'Sesleri Dinle',
        'Şarkıya Eşlik Et',
      ],
      detailDescription: 'Müzik ile hareket ve neşe bir arada.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return MiniKasifScaffold(
      title: 'Sınıflar',
      subtitle: 'Ders alanlarından birini seç ve etkinliklere göz at.',
      showBack: true,
      onBackTap: () {
        audio.playTap();
        Navigator.of(context).pop();
      },
      child: CategoryGrid(
        minTileWidth: 210,
        maxCrossAxisCount: 4,
        childAspectRatio: 1.04,
        children: _classes.map((item) {
          return MenuCard(
            title: item.title,
            subtitle: item.description,
            colors: item.colors,
            iconChild: RoundedIconBadge(icon: item.icon),
            onTap: () {
              audio.playTap();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ClassDetailScreen(
                    title: item.title,
                    icon: item.icon,
                    colors: item.colors,
                    description: item.detailDescription,
                    activities: item.activities,
                  ),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

class _ClassTopic {
  const _ClassTopic({
    required this.title,
    required this.description,
    required this.icon,
    required this.colors,
    required this.activities,
    required this.detailDescription,
  });

  final String title;
  final String description;
  final IconData icon;
  final List<Color> colors;
  final List<String> activities;
  final String detailDescription;
}
