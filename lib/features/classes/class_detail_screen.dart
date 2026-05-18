import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class ClassDetailScreen extends StatelessWidget {
  const ClassDetailScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.colors,
    required this.description,
    required this.activities,
  });

  final String title;
  final IconData icon;
  final List<Color> colors;
  final String description;
  final List<String> activities;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TopBar(
                  title: title,
                  subtitle: description,
                  showBack: true,
                  onBackTap: () {
                    audio.playTap();
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: 20),
                CuteCard(
                  title: 'Bugünkü mini ders hazır',
                  subtitle:
                      'Seçtiğin etkinliklerle adım adım ilerleyebilirsin.',
                  gradientColors: colors,
                  leading: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(icon, color: AppColors.ink, size: 34),
                  ),
                  showArrow: false,
                  footer: FilledButton.icon(
                    onPressed: () {
                      audio.playTap();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Mini ders başlıyor...')),
                      );
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Mini Dersi Başlat'),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Etkinlikler', style: AppTextStyles.pageTitle),
                const SizedBox(height: 12),
                ...activities.map(
                  (activity) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: CuteCard(
                      title: activity,
                      subtitle: _activityDescription(activity),
                      gradientColors: const [
                        Color(0xFFFFFFFF),
                        Color(0xFFF5FBFF),
                      ],
                      leading: _ActivityIcon(label: activity),
                      showArrow: false,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _activityDescription(String activity) {
    switch (activity) {
      case 'Toplama':
        return 'Renkli objeleri bir araya getirip toplamayı öğren.';
      case 'Çıkarma':
        return 'Azalan sayıları küçük hikâyelerle keşfet.';
      case 'Sayı Eşleştirme':
        return 'Sayıları doğru miktardaki nesnelerle buluştur.';
      case 'Büyük/Küçük Karşılaştırma':
        return 'Hangisi daha büyük, hangisi daha küçük hemen gör.';
      case 'Harfleri Tanı':
        return 'Sevimli kartlarla harfleri ayırt et.';
      case 'Harf Çiz':
        return 'Parmağınla harf yollarını takip et.';
      case 'Eksik Harfi Bul':
        return 'Kelimedeki eksik sesi tamamla.';
      case 'Kelime Eşleştir':
        return 'Görsel ve kelimeyi bir araya getir.';
      default:
        return 'Bu etkinlik çocuk dostu örnek akış ile hazırlandı.';
    }
  }
}

class _ActivityIcon extends StatelessWidget {
  const _ActivityIcon({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    IconData icon = Icons.star_rounded;

    if (label.contains('Harf')) {
      icon = Icons.edit_rounded;
    } else if (label.contains('Sayı') ||
        label.contains('Toplama') ||
        label.contains('Çıkarma')) {
      icon = Icons.tag_rounded;
    } else if (label.contains('Renk')) {
      icon = Icons.palette_rounded;
    } else if (label.contains('Müzik')) {
      icon = Icons.music_note_rounded;
    }

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.sunshine.withValues(alpha: 0.24),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, color: AppColors.ink),
    );
  }
}
