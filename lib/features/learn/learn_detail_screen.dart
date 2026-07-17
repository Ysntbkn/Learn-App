import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/rounded_icon_badge.dart';
import 'package:provider/provider.dart';

class LearnDetailScreen extends StatelessWidget {
  const LearnDetailScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.colors,
    required this.examples,
    required this.fact,
  });

  final String title;
  final IconData icon;
  final List<Color> colors;
  final List<String> examples;
  final String fact;

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioSettingsService>();

    return MiniKasifScaffold(
      title: title,
      subtitle: 'Sevimli orneklerle mini kesif zamani.',
      showBack: true,
      onBackTap: () {
        audio.playBack();
        Navigator.of(context).pop();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CuteCard(
            title: '$title dunyasina hos geldin!',
            subtitle: fact,
            gradientColors: colors,
            leading: RoundedIconBadge(icon: icon, size: 76, iconSize: 34),
            showArrow: false,
            footer: FilledButton.icon(
              onPressed: () => audio.playTap(),
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Ornekleri Dinle'),
            ),
          ),
          const SizedBox(height: AppSizes.sectionGap),
          Text('Ornek Kartlar', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: examples
                .map(
                  (item) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppColors.cardStroke,
                        width: 1.4,
                      ),
                    ),
                    child: Text(
                      item,
                      style: AppTextStyles.body(
                        size: 16,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSizes.sectionGap),
          Row(
            children: [
              Expanded(
                child: CuteCard(
                  title: 'Tekrar Et',
                  subtitle: 'Ornegi yuksek sesle soyle.',
                  gradientColors: const [Color(0xFFFFFFFF), Color(0xFFF4FAFF)],
                  leading: const RoundedIconBadge(
                    icon: Icons.record_voice_over_rounded,
                    size: 64,
                    iconSize: 30,
                  ),
                  showArrow: false,
                  minHeight: 148,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CuteCard(
                  title: 'Mini Ipucu',
                  subtitle: 'Kartlara sirayla dokun ve isimlerini tekrar et.',
                  gradientColors: const [Color(0xFFFFFFFF), Color(0xFFFFF6EA)],
                  leading: const RoundedIconBadge(
                    icon: Icons.lightbulb_rounded,
                    size: 64,
                    iconSize: 30,
                  ),
                  showArrow: false,
                  minHeight: 148,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
