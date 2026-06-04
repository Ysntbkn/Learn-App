import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/classes/class_detail_screen.dart';
import 'package:mini_kasif/shared/widgets/storybook_selection.dart';
import 'package:provider/provider.dart';

class ClassesScreen extends StatelessWidget {
  const ClassesScreen({super.key});

  static final List<_ClassTopic> _classes = [
    _ClassTopic(
      title: 'Matematik',
      colors: AppColors.classMath,
      description: 'Sayilar ve temel islemler',
      detailDescription: 'Sayilari oyunlarla kesfet ve problem coz.',
      activities: [
        'Toplama',
        'Cikarma',
        'Sayi Eslestirme',
        'Buyuk Kucuk',
      ],
      illustration: const _BoardIllustration(),
    ),
    _ClassTopic(
      title: 'Turkce',
      colors: AppColors.classTurkish,
      description: 'Harfler, sesler ve kelimeler',
      detailDescription: 'Harfleri seven cocuklar icin mini Turkce etkinlikleri.',
      activities: [
        'Harfleri Tani',
        'Harf Ciz',
        'Eksik Harfi Bul',
        'Kelime Eslestir',
      ],
      illustration: const _BookIllustration(
        cover: Color(0xFFF24E4E),
        accent: Color(0xFFFFC746),
        topText: 'Turkce',
        centerText: 'A',
      ),
    ),
    _ClassTopic(
      title: 'Ingilizce',
      colors: AppColors.classEnglish,
      description: 'Ilk Ingilizce kelimeler',
      detailDescription: 'Renkler, hayvanlar ve basit selamlasmalarla tanis.',
      activities: ['Renkler', 'Hayvanlar', 'Meyveler', 'Selamlasma'],
      illustration: const _BookIllustration(
        cover: Color(0xFF4B82FF),
        accent: Color(0xFFFF6B6B),
        topText: 'English',
        centerText: 'B',
      ),
    ),
    _ClassTopic(
      title: 'Fen Bilimleri',
      colors: AppColors.classScience,
      description: 'Doga ve bilim kesifleri',
      detailDescription: 'Cevreni gozlemle, sorular sor ve yeni seyler ogren.',
      activities: ['Bitkiler', 'Hava Durumu', 'Canlilar', 'Duyu Organlari'],
      illustration: const _ScienceIllustration(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return StorybookSelectionLayout(
      title: 'Kesfet',
      titleOutlineColor: const Color(0xFF1FB480),
      contentMaxWidth: 940,
      backgroundAssetPath: 'assets/ke\u015ffet/kesdet arkaplan.webp',
      onBackTap: () {
        audio.playBack();
        Navigator.of(context).pop();
      },
      child: StorybookWrapGrid(
        minTileWidth: 210,
        maxColumns: 4,
        fixedColumns: 4,
        spacing: 20,
        runSpacing: 24,
        tileHeight: 276,
        maxTileWidth: 202,
        padding: const EdgeInsets.fromLTRB(34, 0, 34, 18),
        children: _classes.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return StorybookCard(
            title: item.title,
            colors: item.colors,
            titleSize: 22,
            revealIndex: index,
            illustration: item.illustration,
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
    required this.colors,
    required this.description,
    required this.detailDescription,
    required this.activities,
    required this.illustration,
  });

  final String title;
  final List<Color> colors;
  final String description;
  final String detailDescription;
  final List<String> activities;
  final Widget illustration;

  IconData get icon {
    switch (title) {
      case 'Matematik':
        return Icons.calculate_rounded;
      case 'Turkce':
        return Icons.menu_book_rounded;
      case 'Ingilizce':
        return Icons.translate_rounded;
      case 'Fen Bilimleri':
        return Icons.science_rounded;
      default:
        return Icons.school_rounded;
    }
  }
}

class _BoardIllustration extends StatelessWidget {
  const _BoardIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 146,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 88,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFF2F845C),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFC57A23), width: 6),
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
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFF5FFF2),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 2,
            right: 10,
            child: Transform.rotate(
              angle: 0.08,
              child: const Icon(
                Icons.school_rounded,
                size: 48,
                color: Color(0xFF233E7C),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 24,
            child: Transform.rotate(
              angle: 0.12,
              child: Container(
                width: 7,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFF8A5528),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 24,
            child: Transform.rotate(
              angle: -0.12,
              child: Container(
                width: 7,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFF8A5528),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookIllustration extends StatelessWidget {
  const _BookIllustration({
    required this.cover,
    required this.accent,
    required this.topText,
    required this.centerText,
  });

  final Color cover;
  final Color accent;
  final String topText;
  final String centerText;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.12,
      child: SizedBox(
        width: 146,
        height: 148,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              bottom: 10,
              child: Container(
                width: 78,
                height: 14,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EEF7),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Container(
              width: 82,
              height: 102,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [cover.withValues(alpha: 0.88), cover],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 14,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 12,
                    child: _BookSpine(color: accent),
                  ),
                  Positioned(
                    left: 0,
                    bottom: 14,
                    child: _BookSpine(color: accent),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            topText,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.fredoka(
                              fontSize: topText.length > 7 ? 11 : 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            centerText,
                            style: GoogleFonts.fredoka(
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookSpine extends StatelessWidget {
  const _BookSpine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.20,
      child: Container(
        width: 14,
        height: 7,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _ScienceIllustration extends StatelessWidget {
  const _ScienceIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      height: 148,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.08,
            child: const Icon(
              Icons.biotech_rounded,
              size: 92,
              color: Color(0xFF74B7E9),
            ),
          ),
          const Positioned(
            bottom: 18,
            child: Icon(Icons.eco_rounded, size: 24, color: Color(0xFF73C24A)),
          ),
          Positioned(
            top: 12,
            right: 22,
            child: Transform.rotate(
              angle: 0.2,
              child: Container(
                width: 16,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFF2D2D39),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
