import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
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
                  subtitle: 'Sevimli örneklerle mini keşif zamanı.',
                  showBack: true,
                  onBackTap: () {
                    audio.playTap();
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: 20),
                CuteCard(
                  title: '$title dünyasına hoş geldin!',
                  subtitle: fact,
                  gradientColors: colors,
                  leading: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Icon(icon, size: 36, color: AppColors.ink),
                  ),
                  showArrow: false,
                  footer: FilledButton.icon(
                    onPressed: () => audio.playTap(),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: const Text('Örnekleri Dinle'),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Örnek Kartlar', style: AppTextStyles.pageTitle),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: examples
                      .map(
                        (item) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Text(
                            item,
                            style: AppTextStyles.body(
                              size: 15,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: CuteCard(
                        title: 'Tekrar Et',
                        subtitle: 'Örneği yüksek sesle söyle.',
                        gradientColors: const [
                          Color(0xFFFFFFFF),
                          Color(0xFFF4FAFF),
                        ],
                        leading: const Icon(
                          Icons.record_voice_over_rounded,
                          size: 32,
                          color: AppColors.ink,
                        ),
                        showArrow: false,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CuteCard(
                        title: 'Mini İpucu',
                        subtitle: 'Kartlara sırayla dokun ve isimlerini söyle.',
                        gradientColors: const [
                          Color(0xFFFFFFFF),
                          Color(0xFFFFF6EA),
                        ],
                        leading: const Icon(
                          Icons.lightbulb_rounded,
                          size: 32,
                          color: AppColors.ink,
                        ),
                        showArrow: false,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
