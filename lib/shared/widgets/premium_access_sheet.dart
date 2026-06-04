import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/premium_service.dart';
import 'package:mini_kasif/shared/widgets/back_button_widget.dart';
import 'package:provider/provider.dart';

Future<bool?> showPremiumAccessSheet(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  return Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      builder: (_) => _PremiumSheetContent(
        hostContext: context,
        title: title,
        message: message,
      ),
    ),
  );
}

class _PremiumSheetContent extends StatefulWidget {
  const _PremiumSheetContent({
    required this.hostContext,
    required this.title,
    required this.message,
  });

  final BuildContext hostContext;
  final String title;
  final String message;

  @override
  State<_PremiumSheetContent> createState() => _PremiumSheetContentState();
}

class _PremiumSheetContentState extends State<_PremiumSheetContent>
    with SingleTickerProviderStateMixin {
  PremiumPlan _selectedPlan = PremiumPlan.yearly;
  bool _isWorking = false;
  bool _isUnlocked = false;
  String? _statusMessage;
  bool _statusIsError = false;
  String _birthYearInput = '';
  late final AnimationController _gateShakeController;

  @override
  void initState() {
    super.initState();
    _gateShakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _gateShakeController.dispose();
    super.dispose();
  }

  void _setStatus(String message, {required bool isError}) {
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
      _statusIsError = isError;
      _isWorking = false;
    });
  }

  Future<void> _handleGateDigitTap(String digit) async {
    if (_birthYearInput.length >= 4 || _gateShakeController.isAnimating) {
      return;
    }

    await context.read<AudioSettingsService>().playTap();
    if (!mounted) return;

    setState(() {
      _birthYearInput += digit;
    });

    if (_birthYearInput.length == 4) {
      await _validateGate();
    }
  }

  Future<void> _handleGateBackspace() async {
    if (_birthYearInput.isEmpty || _gateShakeController.isAnimating) return;

    await context.read<AudioSettingsService>().playBack();
    if (!mounted) return;

    setState(() {
      _birthYearInput = _birthYearInput.substring(
        0,
        _birthYearInput.length - 1,
      );
    });
  }

  Future<void> _playGateErrorFeedback() async {
    await context.read<AudioSettingsService>().playError();
    await HapticFeedback.vibrate();
    if (!mounted) return;
    await _gateShakeController.forward(from: 0);
    if (!mounted) return;
    setState(() {
      _birthYearInput = '';
    });
  }

  Future<void> _validateGate() async {
    final enteredYear = int.tryParse(_birthYearInput);
    final currentYear = DateTime.now().year;
    final isAdultYear =
        enteredYear != null &&
        enteredYear >= 1900 &&
        enteredYear <= currentYear - 18;

    final audio = context.read<AudioSettingsService>();
    if (isAdultYear) {
      await audio.playSuccess();
      if (!mounted) return;
      setState(() {
        _isUnlocked = true;
      });
      return;
    }

    await _playGateErrorFeedback();
  }

  Future<void> _handleRestoreAction(PremiumService premiumService) async {
    setState(() => _isWorking = true);

    final audio = context.read<AudioSettingsService>();
    final hostMessenger = ScaffoldMessenger.of(widget.hostContext);
    final result = await premiumService.restorePurchases();

    switch (result) {
      case PremiumRestoreResult.restored:
        await audio.playSuccess();
        if (!mounted) return;
        Navigator.of(context).pop(true);
        hostMessenger.showSnackBar(
          const SnackBar(content: Text('Satin alimlar geri yuklendi.')),
        );
      case PremiumRestoreResult.relocked:
        await audio.playBack();
        if (!mounted) return;
        Navigator.of(context).pop(true);
        hostMessenger.showSnackBar(
          const SnackBar(content: Text('Premium tekrar kilitlendi.')),
        );
      case PremiumRestoreResult.unavailable:
        await audio.playError();
        _setStatus(
          'Geri yuklenecek kayitli satin alim bulunamadi.',
          isError: true,
        );
    }
  }

  Future<void> _handlePurchase() async {
    setState(() => _isWorking = true);

    final messenger = ScaffoldMessenger.of(widget.hostContext);
    final navigator = Navigator.of(context);
    final audio = context.read<AudioSettingsService>();
    final premiumService = context.read<PremiumService>();

    await premiumService.purchase(_selectedPlan);
    await audio.playSuccess();

    if (!mounted) return;
    navigator.pop(true);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _selectedPlan == PremiumPlan.monthly
              ? 'Aylik Premium aktif edildi.'
              : 'Yillik Premium aktif edildi.',
        ),
      ),
    );
  }

  Future<void> _openDebugTools(
    BuildContext context,
    PremiumService premium,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5DE),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Debug Premium',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _isWorking || !premium.isPremium
                      ? null
                      : () async {
                          Navigator.of(sheetContext).pop();
                          setState(() => _isWorking = true);
                          final audio = context.read<AudioSettingsService>();
                          await premium.deactivatePremiumForDebug();
                          await audio.playTap();
                          _setStatus(
                            'Premium tekrar kilitlendi.',
                            isError: false,
                          );
                        },
                  icon: const Icon(Icons.lock_reset_rounded),
                  label: const Text('Tekrar Kilitle'),
                ),
                OutlinedButton.icon(
                  onPressed: _isWorking || !premium.hasRestorablePurchase
                      ? null
                      : () async {
                          Navigator.of(sheetContext).pop();
                          setState(() => _isWorking = true);
                          final audio = context.read<AudioSettingsService>();
                          await premium.clearPurchaseHistoryForDebug();
                          await audio.playTap();
                          _setStatus(
                            'Test satin alma gecmisi temizlendi.',
                            isError: false,
                          );
                        },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Gecmisi Temizle'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<PremiumService>();
    final title = premium.isPremium ? 'PREMIUM AKTIF' : 'PREMIUM OL';
    final description = premium.isPremium
        ? 'Tum premium icerikler acik.'
        : 'Sinirsiz erisim ve\nek paketler burada acilir.';
    final gateCompact =
        MediaQuery.sizeOf(context).height < 440 ||
        MediaQuery.sizeOf(context).width < 900;

    if (!_isUnlocked) {
      return Scaffold(
        backgroundColor: const Color(0xFF99DCFF),
        body: Stack(
          children: [
            Positioned.fill(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/anaysafa/arkaplan.webp',
                    fit: BoxFit.cover,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFFBEE9FF).withValues(alpha: 0.30),
                          const Color(0xFFFFF1BF).withValues(alpha: 0.26),
                          const Color(0xFFFFD98D).withValues(alpha: 0.40),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  gateCompact ? 12 : 18,
                  gateCompact ? 10 : 16,
                  gateCompact ? 12 : 18,
                  gateCompact ? 12 : 18,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        BackButtonWidget(
                          onTap: () async {
                            await context
                                .read<AudioSettingsService>()
                                .playBack();
                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: gateCompact ? 10 : 16),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            flex: 9,
                            child: Container(
                              padding: EdgeInsets.all(gateCompact ? 16 : 24),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF1C7),
                                borderRadius: BorderRadius.circular(
                                  gateCompact ? 24 : 32,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x2622496D),
                                    blurRadius: 24,
                                    offset: Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    'Sadece Ebeveynler',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.baloo2(
                                      fontSize: gateCompact ? 28 : 34,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF6F4C1E),
                                      height: 1,
                                    ),
                                  ),
                                  SizedBox(height: gateCompact ? 14 : 24),
                                  AnimatedBuilder(
                                    animation: _gateShakeController,
                                    builder: (context, child) {
                                      final progress =
                                          _gateShakeController.value;
                                      final offsetX =
                                          math.sin(progress * math.pi * 6) *
                                          (1 - progress) *
                                          18;
                                      return Transform.translate(
                                        offset: Offset(offsetX, 0),
                                        child: child,
                                      );
                                    },
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: Row(
                                        children: List.generate(4, (index) {
                                          final hasDigit =
                                              index < _birthYearInput.length;
                                          return Expanded(
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                right: index == 3
                                                    ? 0
                                                    : (gateCompact ? 8 : 10),
                                              ),
                                              child: _GateDigitBox(
                                                value: hasDigit
                                                    ? _birthYearInput[index]
                                                    : '',
                                                compact: gateCompact,
                                              ),
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: gateCompact ? 12 : 18),
                          Expanded(
                            flex: 8,
                            child: Container(
                              padding: EdgeInsets.all(gateCompact ? 14 : 18),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(
                                  gateCompact ? 24 : 32,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x2422496D),
                                    blurRadius: 24,
                                    offset: Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (final row in const [
                                    ['1', '2', '3'],
                                    ['4', '5', '6'],
                                    ['7', '8', '9'],
                                  ]) ...[
                                    Expanded(
                                      child: Row(
                                        children: [
                                          for (
                                            var i = 0;
                                            i < row.length;
                                            i++
                                          ) ...[
                                            Expanded(
                                              child: _GateKeypadButton(
                                                label: row[i],
                                                compact: gateCompact,
                                                onTap: () =>
                                                    _handleGateDigitTap(row[i]),
                                              ),
                                            ),
                                            if (i != row.length - 1)
                                              SizedBox(
                                                width: gateCompact ? 4 : 6,
                                              ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: gateCompact ? 4 : 6),
                                  ],
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(child: SizedBox.expand()),
                                        SizedBox(width: gateCompact ? 4 : 6),
                                        Expanded(
                                          child: _GateKeypadButton(
                                            label: '0',
                                            compact: gateCompact,
                                            onTap: () =>
                                                _handleGateDigitTap('0'),
                                          ),
                                        ),
                                        SizedBox(width: gateCompact ? 4 : 6),
                                        Expanded(
                                          child: AnimatedOpacity(
                                            opacity: _birthYearInput.isEmpty
                                                ? 0
                                                : 1,
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            child: IgnorePointer(
                                              ignoring: _birthYearInput.isEmpty,
                                              child: Center(
                                                child: IconButton(
                                                  onPressed:
                                                      _handleGateBackspace,
                                                  icon: const Icon(
                                                    Icons.backspace_outlined,
                                                  ),
                                                  iconSize: gateCompact
                                                      ? 28
                                                      : 34,
                                                  color: const Color(
                                                    0xFFF09131,
                                                  ),
                                                  splashRadius: gateCompact
                                                      ? 24
                                                      : 28,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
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
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF99DCFF),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight;
          final w = constraints.maxWidth;
          final compact = h < 460 || w < 900;
          final sidePadding = w < 860 ? 16.0 : 22.0;
          final topPadding = compact ? 44.0 : 64.0;
          final gap = compact ? 12.0 : 18.0;
          final buttonHeight = compact ? 48.0 : 58.0;
          final panelRadius = w < 860 ? 28.0 : 34.0;

          return Stack(
            children: [
              Positioned.fill(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/anaysafa/arkaplan.webp',
                      fit: BoxFit.cover,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.10),
                            const Color(0xFFFFF1BF).withValues(alpha: 0.18),
                            const Color(0xFFFFE7A5).withValues(alpha: 0.36),
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    sidePadding,
                    topPadding,
                    sidePadding,
                    sidePadding,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 9,
                        child: _PremiumMascotShowcase(
                          compact: compact,
                          message: premium.isPremium
                              ? 'Premium ile cocugunuzun gelisim yolculugunu destekliyorsunuz.'
                              : 'Premium alarak cocugunuzun gelisimine fayda saglayabilirsiniz.',
                        ),
                      ),
                      SizedBox(width: gap),
                      Expanded(
                        flex: 12,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFFFD85E), Color(0xFFFF9F43)],
                            ),
                            borderRadius: BorderRadius.circular(panelRadius),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x36D46A22),
                                blurRadius: 28,
                                offset: Offset(0, 14),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7D7),
                                borderRadius: BorderRadius.circular(
                                  panelRadius - 2,
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  compact ? 16 : 22,
                                  compact ? 14 : 18,
                                  compact ? 16 : 22,
                                  compact ? 12 : 16,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _OutlinedPremiumTitle(
                                      text: title,
                                      compact: compact,
                                    ),
                                    SizedBox(height: compact ? 2 : 4),
                                    Text(
                                      description,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.fredoka(
                                        fontSize: compact ? 13 : 16,
                                        height: 1.18,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFA85621),
                                      ),
                                    ),
                                    SizedBox(height: compact ? 10 : 14),
                                    if (!premium.isPremium) ...[
                                      _PlanPill(
                                        title: 'Aylik',
                                        price: '36 TL',
                                        compact: compact,
                                        selected:
                                            _selectedPlan ==
                                            PremiumPlan.monthly,
                                        onTap: () => setState(
                                          () =>
                                              _selectedPlan =
                                                  PremiumPlan.monthly,
                                        ),
                                      ),
                                      SizedBox(height: compact ? 12 : 14),
                                      _PlanPill(
                                        title: 'Yillik',
                                        price: '360 TL',
                                        compact: compact,
                                        selected:
                                            _selectedPlan ==
                                            PremiumPlan.yearly,
                                        onTap: () => setState(
                                          () =>
                                              _selectedPlan =
                                                  PremiumPlan.yearly,
                                        ),
                                      ),
                                    ] else ...[
                                      _ActivePremiumPanel(
                                        planLabel: premium.currentPlanLabel,
                                        purchaseDate: premium.purchaseDate,
                                      ),
                                    ],
                                    if (_statusMessage != null) ...[
                                      const SizedBox(height: 8),
                                      _StatusText(
                                        message: _statusMessage!,
                                        isError: _statusIsError,
                                      ),
                                    ],
                                    const Spacer(),
                                    SizedBox(
                                      height: buttonHeight,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: premium.isPremium
                                              ? const LinearGradient(
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                  colors: [
                                                    Color(0xFFAE4CFF),
                                                    Color(0xFF6B3BFF),
                                                  ],
                                                )
                                              : const LinearGradient(
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                  colors: [
                                                    Color(0xFFFF7B40),
                                                    Color(0xFFFF5D34),
                                                  ],
                                                ),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          boxShadow: [
                                            BoxShadow(
                                              color: premium.isPremium
                                                  ? const Color(0x555D34FF)
                                                  : const Color(0x66FF7A3D),
                                              blurRadius: 16,
                                              offset: const Offset(0, 8),
                                            ),
                                          ],
                                        ),
                                        child: FilledButton(
                                          onPressed: _isWorking
                                              ? null
                                              : premium.isPremium
                                              ? () => Navigator.of(context).pop()
                                              : _handlePurchase,
                                          style: FilledButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            shadowColor: Colors.transparent,
                                            disabledBackgroundColor:
                                                Colors.transparent,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            textStyle: GoogleFonts.fredoka(
                                              fontSize: compact ? 19 : 21,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          child: Text(
                                            premium.isPremium
                                                ? 'Premium Aktif'
                                                : 'Satin Al',
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: compact ? 6 : 8),
                                    if (premium.isPremium &&
                                        premium.hasRestorablePurchase)
                                      Align(
                                        alignment: Alignment.center,
                                        child: TextButton.icon(
                                          onPressed: _isWorking
                                              ? null
                                              : () => _handleRestoreAction(
                                                  context.read<
                                                    PremiumService
                                                  >(),
                                                ),
                                          style: TextButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFFFF4B57,
                                            ),
                                            disabledBackgroundColor:
                                                const Color(
                                                  0xFFFF4B57,
                                                ).withValues(alpha: 0.5),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              horizontal: compact ? 14 : 18,
                                              vertical: compact ? 10 : 12,
                                            ),
                                            textStyle: GoogleFonts.fredoka(
                                              fontSize: compact ? 11 : 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          icon: Icon(
                                            Icons.restore_rounded,
                                            size: compact ? 16 : 18,
                                          ),
                                          label: const Text(
                                            'Satin Alimlari Geri Yukle',
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                  child: Row(
                    children: [
                      BackButtonWidget(
                        onTap: () async {
                          if (_isWorking) return;
                          await context.read<AudioSettingsService>().playBack();
                          if (!context.mounted) return;
                          Navigator.of(context).pop();
                        },
                      ),
                      const Spacer(),
                      if (kDebugMode)
                        Offstage(
                          offstage: true,
                          child: _RoundOverlayButton(
                            icon: Icons.bug_report_rounded,
                            fillColor: Colors.black.withValues(alpha: 0.45),
                            iconColor: Colors.white,
                            onTap: () => _openDebugTools(context, premium),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RoundOverlayButton extends StatelessWidget {
  const _RoundOverlayButton({
    required this.icon,
    required this.onTap,
    this.fillColor = const Color(0xFFFFB43D),
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color fillColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
        child: Material(
          color: fillColor,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 42,
              height: 42,
              child: Icon(icon, color: iconColor, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}

class _GateDigitBox extends StatelessWidget {
  const _GateDigitBox({required this.value, this.compact = false});

  final String value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: compact ? 62 : 76,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(compact ? 18 : 22),
        border: Border.all(color: const Color(0xFFE5C77D), width: 2),
      ),
      child: Text(
        value.isEmpty ? '-' : value,
        style: GoogleFonts.baloo2(
          fontSize: compact ? 28 : 34,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF6F4C1E),
        ),
      ),
    );
  }
}

class _GateKeypadButton extends StatelessWidget {
  const _GateKeypadButton({
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final buttonSize = compact ? 72.0 : 88.0;

    return Material(
      color: Colors.transparent,
      child: Center(
        child: SizedBox(
          width: buttonSize,
          height: buttonSize,
          child: InkWell(
            borderRadius: BorderRadius.circular(buttonSize / 2),
            onTap: onTap,
            child: Ink(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFC868), Color(0xFFF09131)],
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: GoogleFonts.baloo2(
                    fontSize: compact ? 28 : 34,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumMascotShowcase extends StatelessWidget {
  const _PremiumMascotShowcase({
    required this.compact,
    required this.message,
  });

  final bool compact;
  final String message;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bubbleWidth = math.min(
          constraints.maxWidth * 0.88,
          compact ? 280.0 : 360.0,
        );
        final pandaHeight = math.min(
          constraints.maxHeight * 0.76,
          compact ? 270.0 : 380.0,
        );

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: compact ? 18 : 28,
              left: 0,
              right: 0,
              child: Align(
                alignment: Alignment.topCenter,
                child: _PremiumSpeechBubble(
                  width: bubbleWidth,
                  compact: compact,
                  message: message,
                ),
              ),
            ),
            Positioned(
              top: compact ? 128 : 156,
              left: 0,
              right: 0,
              child: Image.asset(
                'assets/anaysafa/maskot.png',
                height: pandaHeight,
                fit: BoxFit.contain,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PremiumSpeechBubble extends StatefulWidget {
  const _PremiumSpeechBubble({
    required this.width,
    required this.compact,
    required this.message,
  });

  final double width;
  final bool compact;
  final String message;

  @override
  State<_PremiumSpeechBubble> createState() => _PremiumSpeechBubbleState();
}

class _PremiumSpeechBubbleState extends State<_PremiumSpeechBubble> {
  Timer? _timer;
  int _visibleLength = 0;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  @override
  void didUpdateWidget(covariant _PremiumSpeechBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message != widget.message) {
      _startTyping();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTyping() {
    _timer?.cancel();
    _visibleLength = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 68), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_visibleLength >= widget.message.length) {
        timer.cancel();
        return;
      }
      setState(() {
        _visibleLength += 1;
      });
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.only(
      topLeft: Radius.circular(widget.compact ? 28 : 34),
      topRight: Radius.circular(widget.compact ? 28 : 34),
      bottomLeft: Radius.circular(widget.compact ? 30 : 38),
      bottomRight: Radius.circular(widget.compact ? 24 : 30),
    );
    final visibleText = widget.message.substring(
      0,
      math.min(_visibleLength, widget.message.length),
    );

    return SizedBox(
      width: widget.width,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFEFAA), Color(0xFFFFD777)],
              ),
              borderRadius: borderRadius,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2622496D),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  widget.compact ? 18 : 22,
                  widget.compact ? 15 : 18,
                  widget.compact ? 18 : 22,
                  widget.compact ? 18 : 20,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFEF8),
                  borderRadius: borderRadius,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: widget.compact ? 56 : 66,
                      height: widget.compact ? 8 : 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD777),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    SizedBox(height: widget.compact ? 10 : 12),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 120),
                      curve: Curves.easeOut,
                      alignment: Alignment.topCenter,
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: GoogleFonts.fredoka(
                            fontSize: widget.compact ? 17 : 21,
                            height: 1.28,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF704A18),
                          ),
                          children: [
                            TextSpan(text: visibleText),
                            if (_visibleLength < widget.message.length)
                              const WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: _TypingCaret(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: widget.compact ? 42 : 54,
            bottom: widget.compact ? -16 : -20,
            child: Container(
              width: widget.compact ? 24 : 30,
              height: widget.compact ? 24 : 30,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFEFAA), Color(0xFFFFD777)],
                ),
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A22496D),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Padding(
                padding: EdgeInsets.all(3),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFFFFFEF8),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: widget.compact ? 26 : 32,
            bottom: widget.compact ? -30 : -36,
            child: Container(
              width: widget.compact ? 14 : 18,
              height: widget.compact ? 14 : 18,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFEF8),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFFFDF8A),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1422496D),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingCaret extends StatefulWidget {
  const _TypingCaret();

  @override
  State<_TypingCaret> createState() => _TypingCaretState();
}

class _TypingCaretState extends State<_TypingCaret>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      child: Padding(
        padding: const EdgeInsets.only(left: 2),
        child: Text(
          '|',
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF704A18),
          ),
        ),
      ),
    );
  }
}

class _OutlinedPremiumTitle extends StatelessWidget {
  const _OutlinedPremiumTitle({required this.text, this.compact = false});

  final String text;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final fontSize = compact
        ? 31.0
        : width < 360
        ? 34.0
        : 39.0;

    final strokeStyle = GoogleFonts.baloo2(
      fontSize: fontSize,
      height: 0.95,
      fontWeight: FontWeight.w900,
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.8
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFD48BFF),
    );

    final fillStyle = GoogleFonts.baloo2(
      fontSize: fontSize,
      height: 0.95,
      fontWeight: FontWeight.w900,
      color: Colors.white,
      letterSpacing: 0.4,
    );

    return SizedBox(
      height: compact ? 46 : 58,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(text, textAlign: TextAlign.center, style: strokeStyle),
          Text(text, textAlign: TextAlign.center, style: fillStyle),
        ],
      ),
    );
  }
}

class _PlanPill extends StatelessWidget {
  const _PlanPill({
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String title;
  final String price;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF28C7F7), Color(0xFF0D9BFF)],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF8ED), Color(0xFFFFE7B5)],
          );
    final fg = selected ? Colors.white : const Color(0xFF4C2F18);
    final radioColor = selected ? Colors.white : const Color(0xFFE9812B);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTight = constraints.maxWidth < 310;
            return Ink(
              height: compact ? 56 : 64,
              padding: EdgeInsets.symmetric(
                horizontal: isTight ? 14 : (compact ? 18 : 22),
              ),
              decoration: BoxDecoration(
                gradient: bg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected
                      ? const Color(0x6627C4FF)
                      : const Color(0x30E49C2A),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: selected
                        ? const Color(0x44139CF4)
                        : const Color(0x22E49C2A),
                    blurRadius: selected ? 16 : 10,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.fredoka(
                        fontSize: isTight ? 15 : (compact ? 16 : 18),
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                  SizedBox(width: isTight ? 8 : 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(minWidth: isTight ? 52 : 64),
                    child: Text(
                      price,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.fredoka(
                        fontSize: isTight ? 15 : (compact ? 16 : 18),
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                  SizedBox(width: isTight ? 8 : 12),
                  Container(
                    width: compact ? 20 : 22,
                    height: compact ? 20 : 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: radioColor, width: 2.4),
                    ),
                    alignment: Alignment.center,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: selected ? (compact ? 9 : 10) : 0,
                      height: selected ? (compact ? 9 : 10) : 0,
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white
                            : const Color(0xFFFFA348),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ActivePremiumPanel extends StatelessWidget {
  const _ActivePremiumPanel({
    required this.planLabel,
    required this.purchaseDate,
  });

  final String planLabel;
  final DateTime? purchaseDate;

  @override
  Widget build(BuildContext context) {
    final purchaseText = purchaseDate == null
        ? 'Satin alma tarihi hazir degil'
        : '${purchaseDate!.day.toString().padLeft(2, '0')}.${purchaseDate!.month.toString().padLeft(2, '0')}.${purchaseDate!.year}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB760FF), Color(0xFF6D3CFF)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x445D34FF),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            planLabel,
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$purchaseText tarihinde alindi',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusText extends StatelessWidget {
  const _StatusText({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      textAlign: TextAlign.center,
      style: GoogleFonts.fredoka(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: isError ? const Color(0xFFB93C35) : const Color(0xFF2B874B),
      ),
    );
  }
}
