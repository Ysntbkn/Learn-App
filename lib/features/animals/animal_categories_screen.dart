import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/category_grid.dart';
import 'package:mini_kasif/shared/widgets/menu_card.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/rounded_icon_badge.dart';
import 'package:provider/provider.dart';

class AnimalCategoriesScreen extends StatelessWidget {
  const AnimalCategoriesScreen({super.key});

  static const List<_AnimalCategory> _categories = [
    _AnimalCategory(
      title: 'Evcil Hayvanlar',
      description: 'Evde bizimle yaşayan sevimli dostları tanı.',
      helperText: 'Kedi, köpek ve tavşanın isimlerini sırayla söyle.',
      colors: [Color(0xFFFFE3C7), Color(0xFFFFB889)],
      icon: Icons.pets_rounded,
      animals: [
        _Animal('Kedi', '🐱', 'Miyav der ve yumuşacıktır.'),
        _Animal('Köpek', '🐶', 'Hav hav der ve oyun oynamayı sever.'),
        _Animal('Tavşan', '🐰', 'Zıplayarak gezer ve havuç sever.'),
        _Animal('Kaplumbağa', '🐢', 'Yavaş yavaş yürür.'),
      ],
    ),
    _AnimalCategory(
      title: 'Vahşi Hayvanlar',
      description: 'Ormanda ve doğada yaşayan güçlü hayvanları keşfet.',
      helperText: 'Aslan, kaplan ve ayı kartlarına dikkatlice bak.',
      colors: [Color(0xFFFFD8A5), Color(0xFFFFA25D)],
      icon: Icons.forest_rounded,
      animals: [
        _Animal('Aslan', '🦁', 'Kükremesiyle tanınır.'),
        _Animal('Kaplan', '🐯', 'Çizgili tüyleri vardır.'),
        _Animal('Ayı', '🐻', 'Büyük ve kuvvetlidir.'),
        _Animal('Kurt', '🐺', 'Sürü hâlinde gezebilir.'),
      ],
    ),
    _AnimalCategory(
      title: 'Deniz Canlıları',
      description: 'Su altında yaşayan renkli canlılarla tanış.',
      helperText: 'Balık, yunus ve ahtapotu tek tek incele.',
      colors: [Color(0xFFD6F3FF), Color(0xFF8ECFFF)],
      icon: Icons.water_rounded,
      animals: [
        _Animal('Balık', '🐠', 'Yüzgeçleriyle yavaşça yüzer.'),
        _Animal('Yunus', '🐬', 'Çok zeki ve oyuncudur.'),
        _Animal('Ahtapot', '🐙', 'Sekiz kolu vardır.'),
        _Animal('Balina', '🐋', 'Denizin büyük canlılarındandır.'),
      ],
    ),
    _AnimalCategory(
      title: 'Çiftlik Hayvanları',
      description: 'Çiftlikte yaşayan hayvanların seslerini öğren.',
      helperText: 'İnek, tavuk ve koyunun seslerini taklit etmeyi dene.',
      colors: [Color(0xFFE2FFD3), Color(0xFFA9E27A)],
      icon: Icons.agriculture_rounded,
      animals: [
        _Animal('İnek', '🐮', 'Möö diye ses çıkarır.'),
        _Animal('Tavuk', '🐔', 'Kümesin etrafında dolaşır.'),
        _Animal('Koyun', '🐑', 'Yumuşak yünü vardır.'),
        _Animal('At', '🐴', 'Çiftlikte hızla koşabilir.'),
      ],
    ),
    _AnimalCategory(
      title: 'Safari',
      description: 'Uzun boylu ve desenli safari hayvanlarını keşfet.',
      helperText: 'Zürafa ve zebranın desenlerine dikkatlice bak.',
      colors: [Color(0xFFFFE7B8), Color(0xFFFFC66F)],
      icon: Icons.travel_explore_rounded,
      animals: [
        _Animal('Zürafa', '🦒', 'Çok uzun boynu vardır.'),
        _Animal('Zebra', '🦓', 'Siyah beyaz çizgilidir.'),
        _Animal('Fil', '🐘', 'Uzun hortumu ile tanınır.'),
        _Animal('Gergedan', '🦏', 'Kalın derili güçlü bir hayvandır.'),
      ],
    ),
    _AnimalCategory(
      title: 'Kuşlar',
      description: 'Kanatlı dostların renklerini ve özelliklerini incele.',
      helperText: 'Papağan, serçe ve baykuş kartlarını sırayla aç.',
      colors: [Color(0xFFE6DEFF), Color(0xFFB7A7FF)],
      icon: Icons.flutter_dash_rounded,
      animals: [
        _Animal('Papağan', '🦜', 'Renkli tüyleri vardır.'),
        _Animal('Serçe', '🐦', 'Minik ve hızlıdır.'),
        _Animal('Baykuş', '🦉', 'Gece aktif olabilir.'),
        _Animal('Penguen', '🐧', 'Yüzmeyi çok sever.'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return MiniKasifScaffold(
      title: 'Hayvanlar',
      subtitle: 'Bir kategori seç ve hayvan kartlarını keşfet.',
      showBack: true,
      onBackTap: () {
        audio.playTap();
        Navigator.of(context).pop();
      },
      child: CategoryGrid(
        minTileWidth: 220,
        maxCrossAxisCount: 4,
        childAspectRatio: 1.02,
        children: _categories.map((category) {
          return MenuCard(
            title: category.title,
            subtitle: category.description,
            colors: category.colors,
            iconChild: RoundedIconBadge(icon: category.icon),
            onTap: () {
              audio.playTap();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      _AnimalCategoryDetailScreen(category: category),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

class _AnimalCategoryDetailScreen extends StatelessWidget {
  const _AnimalCategoryDetailScreen({required this.category});

  final _AnimalCategory category;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return MiniKasifScaffold(
      title: category.title,
      subtitle: category.helperText,
      showBack: true,
      onBackTap: () {
        audio.playTap();
        Navigator.of(context).pop();
      },
      child: CategoryGrid(
        minTileWidth: 210,
        maxCrossAxisCount: 4,
        childAspectRatio: 0.95,
        children: category.animals.map((animal) {
          return _AnimalVisualCard(animal: animal);
        }).toList(),
      ),
    );
  }
}

class _AnimalVisualCard extends StatelessWidget {
  const _AnimalVisualCard({required this.animal});

  final _Animal animal;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.cardStroke, width: 1.6),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RoundedIconBadge(
              size: 92,
              child: Text(animal.emoji, style: const TextStyle(fontSize: 40)),
            ),
            const SizedBox(height: 14),
            Text(
              animal.name,
              textAlign: TextAlign.center,
              style: AppTextStyles.cardTitle,
            ),
            const SizedBox(height: 8),
            Text(
              animal.description,
              textAlign: TextAlign.center,
              style: AppTextStyles.cardSubtitle,
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimalCategory {
  const _AnimalCategory({
    required this.title,
    required this.description,
    required this.helperText,
    required this.colors,
    required this.icon,
    required this.animals,
  });

  final String title;
  final String description;
  final String helperText;
  final List<Color> colors;
  final IconData icon;
  final List<_Animal> animals;
}

class _Animal {
  const _Animal(this.name, this.emoji, this.description);

  final String name;
  final String emoji;
  final String description;
}
