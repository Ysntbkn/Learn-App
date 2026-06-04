import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/rounded_icon_badge.dart';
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

    return MiniKasifScaffold(
      title: title,
      subtitle: description,
      showBack: true,
      onBackTap: () {
        audio.playBack();
        Navigator.of(context).pop();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CuteCard(
            title: 'Bugunku mini ders hazir',
            subtitle: 'Sectigin etkinliklerle adim adim ilerleyebilirsin.',
            gradientColors: colors,
            leading: RoundedIconBadge(icon: icon, size: 74, iconSize: 34),
            showArrow: false,
            footer: FilledButton.icon(
              onPressed: () {
                audio.playTap();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mini ders basliyor...')),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Mini Dersi Baslat'),
            ),
          ),
          const SizedBox(height: AppSizes.sectionGap),
          Text('Etkinlikler', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 12),
          ...activities.map(
            (activity) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: CuteCard(
                title: activity,
                subtitle: _activityDescription(activity),
                gradientColors: const [Color(0xFFFFFFFF), Color(0xFFF5FBFF)],
                leading: _ActivityIcon(label: activity),
                showArrow: false,
                minHeight: 126,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _activityDescription(String activity) {
    switch (activity) {
      case 'Toplama':
        return 'Renkli nesneleri bir araya getirip toplamayi ogren.';
      case 'Cikarma':
        return 'Azalan sayilari kucuk hikayelerle kesfet.';
      case 'Sayi Eslestirme':
        return 'Sayilari dogru miktardaki nesnelerle bulustur.';
      case 'Buyuk Kucuk':
        return 'Hangisi daha buyuk, hangisi daha kucuk hemen gor.';
      case 'Harfleri Tani':
        return 'Sevimli kartlarla harfleri ayirt et.';
      case 'Harf Ciz':
        return 'Parmaginla harf yollarini takip et.';
      case 'Eksik Harfi Bul':
        return 'Kelimedeki eksik sesi tamamla.';
      case 'Kelime Eslestir':
        return 'Gorsel ile kelimeyi bir araya getir.';
      default:
        return 'Bu etkinlik cocuk dostu ornek akis ile hazirlandi.';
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
    } else if (label.contains('Sayi') ||
        label.contains('Toplama') ||
        label.contains('Cikarma')) {
      icon = Icons.tag_rounded;
    } else if (label.contains('Renk')) {
      icon = Icons.palette_rounded;
    } else if (label.contains('Muzik')) {
      icon = Icons.music_note_rounded;
    }

    return RoundedIconBadge(
      icon: icon,
      size: 62,
      iconSize: 28,
      backgroundColor: AppColors.sunshine.withValues(alpha: 0.30),
    );
  }
}
