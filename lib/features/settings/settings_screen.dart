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
            title: '',
            gradientColors: const [Color(0xFFFFFFFF), Color(0xFFF5FBFF)],
            showArrow: false,
            footer: Column(
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: audio.musicEnabled,
                  title: Text(
                    'Muzik',
                    style: AppTextStyles.body(weight: FontWeight.w700),
                  ),
                  onChanged: audio.toggleMusic,
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: audio.effectsEnabled,
                  title: Text(
                    'Efekt',
                    style: AppTextStyles.body(weight: FontWeight.w700),
                  ),
                  onChanged: audio.toggleEffects,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Ses',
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
                const SizedBox(height: 12),
                _LanguageSelector(language: language),
              ],
            ),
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

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({required this.language});

  final LanguageService language;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _LanguageButton(
            label: 'Turkce',
            selected: language.locale.languageCode == 'tr',
            onTap: () => language.setLocale(const Locale('tr')),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _LanguageButton(
            label: 'English',
            selected: language.locale.languageCode == 'en',
            onTap: () => language.setLocale(const Locale('en')),
          ),
        ),
      ],
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: selected
            ? const Color(0xFF2690F0)
            : const Color(0xFFEAF4FF),
        foregroundColor: selected ? Colors.white : const Color(0xFF2690F0),
      ),
      child: Text(label),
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
