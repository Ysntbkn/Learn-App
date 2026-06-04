import 'package:flutter/material.dart';
import 'package:mini_kasif/core/constants/app_sizes.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/language_service.dart';
import 'package:mini_kasif/core/services/premium_service.dart';
import 'package:mini_kasif/shared/widgets/cute_card.dart';
import 'package:mini_kasif/shared/widgets/mini_kasif_scaffold.dart';
import 'package:mini_kasif/shared/widgets/premium_access_sheet.dart';
import 'package:mini_kasif/shared/widgets/rounded_icon_badge.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _openPremiumSheet(
    BuildContext context,
    PremiumService premium,
  ) async {
    context.read<AudioSettingsService>().playTap();
    await showPremiumAccessSheet(
      context,
      title: premium.isPremium ? 'Premium Aktif' : 'Premium Ol',
      message: premium.isPremium
          ? 'Premium bu cihazda aktif. Tum premium iceriklere erisebilirsin.'
          : 'Premium ile ogrenme yolculugundaki tum ek icerikler acilir.',
    );
  }

  Future<void> _cancelSubscription(
    BuildContext context,
    PremiumService premium,
  ) async {
    context.read<AudioSettingsService>().playTap();
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Uyeligi iptal et'),
        content: const Text('Premium uyeligini iptal etmek istiyor musun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgec'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Iptal Et'),
          ),
        ],
      ),
    );

    if (shouldCancel != true) {
      return;
    }

    await premium.cancelSubscription();
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Premium uyelik iptal edildi.')),
    );
  }

  String _premiumStatusLabel(PremiumService premium) {
    if (premium.isPremium) {
      return 'Aktif';
    }
    if (premium.hasPremiumHistory) {
      return 'Iptal edildi';
    }
    return 'Aktif degil';
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioSettingsService>();
    final language = context.watch<LanguageService>();
    final premium = context.watch<PremiumService>();

    return MiniKasifScaffold(
      title: 'Ayarlar',
      subtitle: 'Ses, premium ve uygulama tercihlerini buradan duzenle.',
      showBack: true,
      maxWidth: 920,
      onBackTap: () {
        context.read<AudioSettingsService>().playBack();
        Navigator.of(context).pop();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CuteCard(
            title: 'Ses Ayarlari',
            subtitle: 'Muzik ve ses efektlerini cocuguna uygun sekilde ayarla.',
            gradientColors: const [Color(0xFFFFFFFF), Color(0xFFF5FBFF)],
            showArrow: false,
            leading: const RoundedIconBadge(
              icon: Icons.volume_up_rounded,
              size: 74,
              iconSize: 34,
            ),
            footer: Column(
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: audio.musicEnabled,
                  title: Text(
                    'Muzigi Ac / Kapat',
                    style: AppTextStyles.body(weight: FontWeight.w700),
                  ),
                  onChanged: audio.toggleMusic,
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: audio.effectsEnabled,
                  title: Text(
                    'Ses Efektlerini Ac / Kapat',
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
          const SizedBox(height: AppSizes.gridSpacing),
          CuteCard(
            title: 'Premium Uyelik',
            subtitle: premium.isPremium
                ? 'Uyeligini ve premium detaylarini buradan yonetebilirsin.'
                : 'Tum ek icerikleri acmak icin premiumu buradan baslatabilirsin.',
            gradientColors: const [Color(0xFFFFFFFF), Color(0xFFFFF6E7)],
            showArrow: false,
            leading: const RoundedIconBadge(
              icon: Icons.workspace_premium_rounded,
              size: 74,
              iconSize: 34,
            ),
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SettingsInfoRow(
                  label: 'Durum',
                  value: _premiumStatusLabel(premium),
                ),
                const SizedBox(height: 10),
                _SettingsInfoRow(
                  label: 'Paket',
                  value: premium.currentPlanLabel,
                ),
                const SizedBox(height: 10),
                _SettingsInfoRow(
                  label: 'Baslangic tarihi',
                  value: premium.purchaseDateLabel,
                ),
                const SizedBox(height: 16),
                if (premium.isPremium)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _openPremiumSheet(context, premium),
                          icon: const Icon(Icons.visibility_rounded),
                          label: const Text('Detaylari Gor'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () =>
                              _cancelSubscription(context, premium),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE45B5B),
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.cancel_rounded),
                          label: const Text('Aboneligi Iptal Et'),
                        ),
                      ),
                    ],
                  )
                else
                  FilledButton.icon(
                    onPressed: () => _openPremiumSheet(context, premium),
                    icon: const Icon(Icons.workspace_premium_rounded),
                    label: const Text('Premium Ol'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.gridSpacing),
          CuteCard(
            title: 'Dil',
            subtitle:
                'Mini Kasif cocuklar icin tek dilli ve sade bir deneyim sunar.',
            gradientColors: const [Color(0xFFFFFFFF), Color(0xFFFFF8EF)],
            showArrow: false,
            leading: const RoundedIconBadge(
              icon: Icons.language_rounded,
              size: 74,
              iconSize: 34,
            ),
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SettingsInfoRow(
                  label: 'Arayuz Dili',
                  value: language.currentLanguageLabel,
                ),
                const SizedBox(height: 10),
                Text(
                  'Tum sayfalar Turkce ve cocuk dostu bir dille hazirlanmistir.',
                  style: AppTextStyles.body(size: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.gridSpacing),
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 720;

              if (stacked) {
                return const Column(
                  children: [
                    _SettingsInfoCard(
                      title: 'Ebeveyn Alani',
                      subtitle:
                          'Yakinda ekran suresi ve ilerleme takibi burada olacak.',
                      gradientColors: [Color(0xFFFFFFFF), Color(0xFFF4F7FF)],
                      icon: Icons.family_restroom_rounded,
                    ),
                    SizedBox(height: 16),
                    _SettingsInfoCard(
                      title: 'Uygulama Hakkinda',
                      subtitle:
                          'Mini Kasif, cocuklar icin egitici ve oyunlastirilmis bir kesif uygulamasidir.',
                      gradientColors: [Color(0xFFFFFFFF), Color(0xFFF7FFF4)],
                      icon: Icons.info_rounded,
                    ),
                  ],
                );
              }

              return const Row(
                children: [
                  Expanded(
                    child: _SettingsInfoCard(
                      title: 'Ebeveyn Alani',
                      subtitle:
                          'Yakinda ekran suresi ve ilerleme takibi burada olacak.',
                      gradientColors: [Color(0xFFFFFFFF), Color(0xFFF4F7FF)],
                      icon: Icons.family_restroom_rounded,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _SettingsInfoCard(
                      title: 'Uygulama Hakkinda',
                      subtitle:
                          'Mini Kasif, cocuklar icin egitici ve oyunlastirilmis bir kesif uygulamasidir.',
                      gradientColors: [Color(0xFFFFFFFF), Color(0xFFF7FFF4)],
                      icon: Icons.info_rounded,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          Center(
            child: Text(
              'Mini Kasif v1.0',
              style: AppTextStyles.body(
                size: 13,
                color: const Color(0xFF6F7E96),
                weight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsInfoRow extends StatelessWidget {
  const _SettingsInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body(weight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyles.body(),
          ),
        ),
      ],
    );
  }
}

class _SettingsInfoCard extends StatelessWidget {
  const _SettingsInfoCard({
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return CuteCard(
      title: title,
      subtitle: subtitle,
      gradientColors: gradientColors,
      showArrow: false,
      leading: RoundedIconBadge(icon: icon, size: 70, iconSize: 30),
    );
  }
}
