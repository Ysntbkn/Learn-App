import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/language_service.dart';
import 'package:mini_kasif/shared/widgets/animated_background.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/top_bar.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioSettingsService>();
    final language = context.watch<LanguageService>();

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TopBar(
                  title: 'Ayarlar',
                  subtitle: 'Ses, dil ve ebeveyn alanı seçenekleri burada.',
                  showBack: true,
                  onBackTap: () {
                    context.read<AudioSettingsService>().playTap();
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: 20),
                CuteCard(
                  title: 'Ses Sistemi',
                  subtitle: 'Müzik ve efektleri kendine göre ayarla.',
                  gradientColors: const [Color(0xFFFFFFFF), Color(0xFFF5FBFF)],
                  showArrow: false,
                  leading: const Icon(
                    Icons.music_note_rounded,
                    size: 34,
                    color: AppColors.ink,
                  ),
                  footer: Column(
                    children: [
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        value: audio.musicEnabled,
                        title: Text(
                          'Müzik Aç / Kapat',
                          style: AppTextStyles.body(weight: FontWeight.w700),
                        ),
                        onChanged: audio.toggleMusic,
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        value: audio.effectsEnabled,
                        title: Text(
                          'Ses Efektleri Aç / Kapat',
                          style: AppTextStyles.body(weight: FontWeight.w700),
                        ),
                        onChanged: audio.toggleEffects,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Ses Seviyesi',
                          style: AppTextStyles.body(weight: FontWeight.w700),
                        ),
                      ),
                      Slider(value: audio.volume, onChanged: audio.setVolume),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                CuteCard(
                  title: 'Dil Seçimi',
                  subtitle: 'Uygulama varsayılan olarak Türkçe çalışır.',
                  gradientColors: const [Color(0xFFFFFFFF), Color(0xFFFFF8EF)],
                  showArrow: false,
                  leading: const Icon(
                    Icons.language_rounded,
                    size: 34,
                    color: AppColors.ink,
                  ),
                  footer: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SegmentedButton<AppLanguage>(
                        segments: AppLanguage.values
                            .map(
                              (item) => ButtonSegment<AppLanguage>(
                                value: item,
                                label: Text(item.label),
                              ),
                            )
                            .toList(),
                        selected: {language.currentLanguage},
                        onSelectionChanged: (selection) {
                          context.read<AudioSettingsService>().playTap();
                          context.read<LanguageService>().setLanguage(
                            selection.first,
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Dil menüsü hazır. Arayüz şu anda Türkçe odaklı örnek içerikle geliyor.',
                        style: AppTextStyles.body(size: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CuteCard(
                        title: 'Ebeveyn Alanı',
                        subtitle: 'Yakında detaylı kontrol paneli eklenecek.',
                        gradientColors: const [
                          Color(0xFFFFFFFF),
                          Color(0xFFF4F7FF),
                        ],
                        showArrow: false,
                        leading: const Icon(
                          Icons.family_restroom_rounded,
                          size: 34,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CuteCard(
                        title: 'Uygulama Hakkında',
                        subtitle:
                            'MiniKâşif, çocuklar için eğitici ve oyunlaştırılmış bir keşif alanıdır.',
                        gradientColors: const [
                          Color(0xFFFFFFFF),
                          Color(0xFFF7FFF4),
                        ],
                        showArrow: false,
                        leading: const Icon(
                          Icons.info_rounded,
                          size: 34,
                          color: AppColors.ink,
                        ),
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
