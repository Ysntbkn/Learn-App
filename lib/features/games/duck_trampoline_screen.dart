import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mini_kasif/core/constants/app_text_styles.dart';

const _basketHoopWidth = 141.0;
const _basketHoopHeight = 250.0;

class DuckTrampolineScreen extends StatefulWidget {
  const DuckTrampolineScreen({super.key});

  @override
  State<DuckTrampolineScreen> createState() => _DuckTrampolineScreenState();
}

class _DuckTrampolineScreenState extends State<DuckTrampolineScreen>
    with TickerProviderStateMixin {
  static const _slotCount = 9;
  static const _baseCost = 50;
  static const _basketCycleDuration = Duration(milliseconds: 4200);

  late final AnimationController _bounceController;
  late final AnimationController _gainController;
  late final AnimationController _tutorialController;
  Timer? _coinTimer;
  Timer? _levelUpTimer;
  final List<_DuckPiece?> _slots = List.filled(_slotCount, null);
  final Set<int> _seenDuckLevels = <int>{};
  _ActiveDuck? _activeDuck;
  int? _newDuckPopupLevel;
  int _coins = 120;
  int _nextDuckId = 1;
  int _lastGain = 0;
  int _stageLevel = 1;
  int _jumpLevel = 1;
  bool _upgradePending = false;
  bool _wasOnTrampoline = false;
  bool _heartGlow = false;
  bool _showDeveloperPanel = false;
  double _lastBounceValue = 0;
  _TutorialStep _tutorialStep = _TutorialStep.buy;

  @override
  void initState() {
    super.initState();
    _bounceController =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 900),
          )
          ..addListener(_handleBounceFrame)
          ..repeat();
    _gainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _tutorialController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _coinTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      final activeDuck = _activeDuck;
      if (!mounted || activeDuck == null || _stageLevel == 2) {
        return;
      }
      _grantCoinGain(activeDuck.level);
    });
  }

  @override
  void dispose() {
    _coinTimer?.cancel();
    _levelUpTimer?.cancel();
    _tutorialController.dispose();
    _gainController.dispose();
    _bounceController.removeListener(_handleBounceFrame);
    _bounceController.dispose();
    super.dispose();
  }

  void _buyToFirstEmpty() {
    final index = _slots.indexWhere((slot) => slot == null);
    if (index == -1 || _coins < _baseCost) {
      return;
    }
    final duckLevel = _shopDuckLevel;
    setState(() {
      _coins -= _baseCost;
      _slots[index] = _DuckPiece(id: _nextDuckId++, level: duckLevel);
      _showNewDuckIfNeeded(duckLevel);
      _advanceTutorialAfterBuy();
    });
  }

  void _acceptOnSlot(int targetIndex, _DuckDrag drag) {
    setState(() {
      if (drag.fromShop) {
        if (_coins < _baseCost || _slots[targetIndex] != null) {
          return;
        }
        final duckLevel = _shopDuckLevel;
        _coins -= _baseCost;
        _slots[targetIndex] = _DuckPiece(id: _nextDuckId++, level: duckLevel);
        _showNewDuckIfNeeded(duckLevel);
        _advanceTutorialAfterBuy();
        return;
      }

      final sourceIndex = drag.slotIndex;
      if (sourceIndex == null || sourceIndex == targetIndex) {
        return;
      }

      final source = _slots[sourceIndex];
      final target = _slots[targetIndex];
      if (source == null) {
        return;
      }

      if (target == null) {
        _slots[targetIndex] = source;
        _slots[sourceIndex] = null;
        return;
      }

      if (target.level == source.level) {
        final newLevel = source.level + 1;
        _slots[targetIndex] = _DuckPiece(id: _nextDuckId++, level: newLevel);
        _slots[sourceIndex] = null;
        _showNewDuckIfNeeded(newLevel);
        if (_tutorialStep == _TutorialStep.merge) {
          _tutorialStep = _TutorialStep.done;
        }
      }
    });
  }

  void _showNewDuckIfNeeded(int level) {
    if (level <= 1) {
      return;
    }
    if (_seenDuckLevels.add(level)) {
      _newDuckPopupLevel = level;
    }
  }

  void _closeNewDuckPopup() {
    setState(() => _newDuckPopupLevel = null);
  }

  int get _shopDuckLevel => _stageLevel == 2 ? 2 : 1;

  void _advanceTutorialAfterBuy() {
    if (_tutorialStep == _TutorialStep.buy) {
      _tutorialStep = _TutorialStep.dragToTrampoline;
      return;
    }
    if (_tutorialStep == _TutorialStep.buyMergeFirst) {
      _tutorialStep = _TutorialStep.buyMergeSecond;
      return;
    }
    if (_tutorialStep == _TutorialStep.buyMergeSecond &&
        _slots.length > 1 &&
        _slots[0] != null &&
        _slots[1] != null) {
      _tutorialStep = _TutorialStep.merge;
    }
  }

  void _acceptOnTrampoline(_DuckDrag drag) {
    var acceptedDuck = false;
    setState(() {
      if (drag.fromShop) {
        if (_coins < _baseCost || _activeDuck != null) {
          return;
        }
        _coins -= _baseCost;
        _activeDuck = _ActiveDuck(
          id: _nextDuckId++,
          level: _shopDuckLevel,
          phase: math.Random().nextDouble(),
        );
        acceptedDuck = true;
        if (_tutorialStep == _TutorialStep.dragToTrampoline) {
          _tutorialStep = _TutorialStep.buyMergeFirst;
        }
        return;
      }

      final sourceIndex = drag.slotIndex;
      if (sourceIndex == null) {
        return;
      }
      final source = _slots[sourceIndex];
      if (source == null) {
        return;
      }
      final activeDuck = _activeDuck;
      if (activeDuck != null && source.level <= activeDuck.level) {
        return;
      }
      _slots[sourceIndex] = null;
      final entryLevel = activeDuck == null && _stageLevel == 2
          ? 2
          : source.level;
      _activeDuck = _ActiveDuck(
        id: source.id,
        level: entryLevel,
        phase: math.Random(source.id).nextDouble(),
      );
      acceptedDuck = true;
      if (_tutorialStep == _TutorialStep.dragToTrampoline) {
        _tutorialStep = _TutorialStep.buyMergeFirst;
      }
    });
    if (acceptedDuck) {
      _restartBasketIfNeeded();
    }
  }

  void _restartBasketIfNeeded() {
    if (_stageLevel != 2) {
      return;
    }
    _bounceController
      ..duration = _basketCycleDuration
      ..value = 0
      ..repeat();
    _lastBounceValue = 0;
  }

  bool _canAcceptSlot(int targetIndex, _DuckDrag drag) {
    if (drag.fromShop) {
      return _coins >= _baseCost && _slots[targetIndex] == null;
    }
    final sourceIndex = drag.slotIndex;
    if (sourceIndex == null || sourceIndex == targetIndex) {
      return false;
    }
    final source = _slots[sourceIndex];
    final target = _slots[targetIndex];
    return source != null && (target == null || target.level == source.level);
  }

  bool _canAcceptTrampoline(_DuckDrag drag) {
    final activeDuck = _activeDuck;
    if (drag.fromShop) {
      return _coins >= _baseCost && activeDuck == null;
    }
    final sourceIndex = drag.slotIndex;
    if (sourceIndex == null) {
      return false;
    }
    final source = _slots[sourceIndex];
    if (source == null) {
      return false;
    }
    return activeDuck == null || source.level > activeDuck.level;
  }

  bool get _canUpgradeJump {
    return !_upgradePending &&
        (_activeDuck?.level ?? 0) >= 3 &&
        _jumpLevel < 3 &&
        _coins >= _currentUpgradeCost;
  }

  int get _currentUpgradeCost {
    if (_stageLevel == 2) {
      return switch (_jumpLevel) {
        0 => 1000,
        1 => 1500,
        _ => 2000,
      };
    }
    return _jumpLevel <= 1 ? 300 : 900;
  }

  int _coinGainForDuck(int level) {
    if (level <= 1) {
      return 5;
    }
    if (level == 4) {
      return 25;
    }
    return 10 * math.pow(2, level - 2).toInt();
  }

  void _grantCoinGain(int duckLevel) {
    final gain = _coinGainForDuck(duckLevel);
    setState(() {
      _coins += gain;
      _lastGain = gain;
    });
    _gainController
      ..value = 0
      ..forward();
  }

  void _upgradeJump() {
    if (!_canUpgradeJump) {
      return;
    }
    if (_stageLevel == 2) {
      setState(() {
        _coins -= _currentUpgradeCost;
        _upgradePending = true;
      });
      return;
    }
    setState(() {
      _coins -= _currentUpgradeCost;
      _upgradePending = true;
    });
  }

  void _handleBounceFrame() {
    final tick = _bounceController.value;
    final basketCycleFinished =
        _stageLevel == 2 && _lastBounceValue > 0.95 && tick < 0.05;
    _lastBounceValue = tick;
    if (basketCycleFinished && _upgradePending) {
      _applyPendingBasketUpgrade();
    }

    final activeDuck = _activeDuck;
    if (activeDuck == null) {
      _wasOnTrampoline = false;
      return;
    }
    final duckContact = _stageLevel == 2
        ? _basketDuckContactValue(tick) > 0.96
        : _duckLandingValue(activeDuck, tick) > 0.96;
    final heartContact =
        _stageLevel == 2 &&
        _jumpLevel >= 3 &&
        _basketHeartContactValue(tick) > 0.96;
    final isOnTrampoline = duckContact || heartContact;
    final hasNewContact = isOnTrampoline && !_wasOnTrampoline;
    if (hasNewContact) {
      if (_stageLevel == 2 && duckContact) {
        _grantCoinGain(activeDuck.level);
      }
      if (_stageLevel == 2 && heartContact) {
        _completeBasketStage();
      } else if (_upgradePending && _stageLevel != 2) {
        _applyPendingUpgrade();
      }
    }
    _wasOnTrampoline = isOnTrampoline;
  }

  double _duckLandingValue(_ActiveDuck duck, double tick) {
    final wave = math.sin((tick + duck.phase) * math.pi * 2);
    return ((-wave + 1) / 2).clamp(0.0, 1.0);
  }

  double _basketDuckContactValue(double tick) {
    final distance = (tick - 0.32).abs();
    if (distance < 0.025) {
      return 1;
    }
    return (1 - ((distance - 0.025) / 0.05)).clamp(0.0, 1.0);
  }

  double _basketHeartContactValue(double tick) {
    final distance = (tick - 0.74).abs();
    if (distance < 0.025) {
      return 1;
    }
    return (1 - ((distance - 0.025) / 0.04)).clamp(0.0, 1.0);
  }

  void _applyPendingUpgrade() {
    setState(() {
      _upgradePending = false;
      _jumpLevel++;
      if (_jumpLevel == 3) {
        _heartGlow = true;
      }
    });

    if (_jumpLevel == 3) {
      _levelUpTimer?.cancel();
      _levelUpTimer = Timer(const Duration(milliseconds: 1200), () {
        if (!mounted) {
          return;
        }
        _bounceController.duration = _basketCycleDuration;
        setState(() {
          _stageLevel++;
          _jumpLevel = 0;
          _activeDuck = null;
          _slots[0] = _DuckPiece(id: _nextDuckId++, level: 2);
          _upgradePending = false;
          _heartGlow = false;
          _lastGain = 0;
        });
      });
    }
  }

  void _applyPendingBasketUpgrade() {
    if (!mounted || _stageLevel != 2 || !_upgradePending) {
      return;
    }
    setState(() {
      _upgradePending = false;
      _jumpLevel++;
      _heartGlow = _jumpLevel == 3;
    });
  }

  void _completeBasketStage() {
    _levelUpTimer?.cancel();
    _levelUpTimer = Timer(const Duration(milliseconds: 800), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _stageLevel++;
        _jumpLevel = 1;
        _activeDuck = null;
        _upgradePending = false;
        _heartGlow = false;
        _lastGain = 0;
      });
    });
  }

  double _trampolinePress(double tick) {
    final activeDuck = _activeDuck;
    if (activeDuck == null) {
      return 0;
    }
    final power = 0.75 + (_jumpLevel * 0.18);
    return (_duckLandingValue(activeDuck, tick) * power).clamp(0.0, 1.0);
  }

  void _selectDeveloperLevel(int level) {
    _levelUpTimer?.cancel();
    final activeLevel = level == 2 ? 3 : math.max(1, level);
    setState(() {
      _showDeveloperPanel = false;
      _stageLevel = level;
      _jumpLevel = level == 2 ? 0 : 1;
      _activeDuck = _ActiveDuck(
        id: _nextDuckId++,
        level: activeLevel,
        phase: 0,
      );
      _coins = 5000;
      _upgradePending = false;
      _wasOnTrampoline = false;
      _heartGlow = false;
      _lastBounceValue = 0;
      _lastGain = 0;
      _newDuckPopupLevel = null;
      _tutorialStep = _TutorialStep.done;
    });
    _bounceController
      ..duration = level == 2
          ? _basketCycleDuration
          : const Duration(milliseconds: 900)
      ..value = 0
      ..repeat();
  }

  @override
  Widget build(BuildContext context) {
    final canBuy = _coins >= _baseCost && _slots.any((slot) => slot == null);

    return Scaffold(
      backgroundColor: const Color(0xFF301E22),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final useVerticalLayout = constraints.maxWidth < 620;
              final shopWidth = constraints.maxWidth < 920 ? 270.0 : 330.0;
              final upgradePanel = _UpgradeButton(
                cost: _currentUpgradeCost,
                jumpLevel: _jumpLevel,
                enabled: _canUpgradeJump,
                onTap: _upgradeJump,
              );
              final playArea = useVerticalLayout
                  ? Column(
                      children: [
                        Expanded(child: _buildStage()),
                        const SizedBox(height: 10),
                        SizedBox(height: 230, child: _buildShopPanel(canBuy)),
                      ],
                    )
                  : Row(
                      children: [
                        SizedBox(
                          width: shopWidth,
                          child: _buildShopPanel(canBuy),
                        ),
                        const SizedBox(width: 18),
                        Expanded(child: _buildStage()),
                      ],
                    );

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: playArea),
                  if ((_activeDuck?.level ?? 0) >= 3)
                    Positioned(
                      right: 0,
                      bottom: 130,
                      child: SizedBox(
                        width: useVerticalLayout ? 112 : 128,
                        child: upgradePanel,
                      ),
                    ),
                  if (_newDuckPopupLevel case final level?)
                    Positioned.fill(
                      child: _NewDuckPopup(
                        level: level,
                        onContinue: _closeNewDuckPopup,
                      ),
                    ),
                  if (_showDeveloperPanel)
                    Positioned.fill(
                      child: _DeveloperLevelPanel(
                        onSelectLevel: _selectDeveloperLevel,
                        onClose: () {
                          setState(() => _showDeveloperPanel = false);
                        },
                      ),
                    ),
                  if (_tutorialStep != _TutorialStep.done &&
                      _newDuckPopupLevel == null &&
                      !_showDeveloperPanel)
                    Positioned.fill(
                      child: _TutorialOverlay(
                        step: _tutorialStep,
                        controller: _tutorialController,
                        useVerticalLayout: useVerticalLayout,
                        shopWidth: shopWidth,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildShopPanel(bool canBuy) {
    return Column(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF493A3A),
              borderRadius: BorderRadius.circular(24),
            ),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _slotCount,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                final duck = _slots[index];
                return _DuckSlot(
                  duck: duck,
                  canAccept: (drag) => _canAcceptSlot(index, drag),
                  onAccept: (drag) => _acceptOnSlot(index, drag),
                  child: duck == null
                      ? null
                      : _DuckDraggable(
                          drag: _DuckDrag.slot(index, duck.level),
                          child: _DuckBadge(level: duck.level),
                        ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 62,
              height: 62,
              child: _DuckDraggable(
                enabled: _coins >= _baseCost,
                drag: _DuckDrag.shop(level: _shopDuckLevel),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1B1212),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Center(
                    child: _DuckBadge(
                      level: _shopDuckLevel,
                      showLevel: _shopDuckLevel > 1,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: canBuy ? _buyToFirstEmpty : null,
                child: AnimatedOpacity(
                  opacity: canBuy ? 1 : 0.45,
                  duration: const Duration(milliseconds: 160),
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFF59B900),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x66000000),
                          blurRadius: 0,
                          offset: Offset(10, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'AL',
                          style: AppTextStyles.pageTitle.copyWith(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const _CoinIcon(size: 15),
                        const SizedBox(width: 5),
                        Text(
                          '$_baseCost',
                          style: AppTextStyles.pageTitle.copyWith(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStage() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF4A3C3B),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 38,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _CoinCounter(coins: _coins, compact: true),
                ),
                Text(
                  'Seviye $_stageLevel',
                  style: AppTextStyles.pageTitle.copyWith(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: _CloseGameButton(
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: DragTarget<_DuckDrag>(
              onWillAcceptWithDetails: (details) {
                return _canAcceptTrampoline(details.data);
              },
              onAcceptWithDetails: (details) =>
                  _acceptOnTrampoline(details.data),
              builder: (context, candidates, rejects) {
                final drag = candidates.isEmpty ? null : candidates.first;
                final canAccept = drag == null || _canAcceptTrampoline(drag);
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF050518), Color(0xFF28385E)],
                    ),
                    border: Border.all(
                      color: candidates.isEmpty || !canAccept
                          ? Colors.transparent
                          : const Color(0xFF7CEAFF),
                      width: 4,
                    ),
                  ),
                  child: _stageLevel == 2
                      ? _BasketCourt(
                          activeDuck: _activeDuck,
                          jumpLevel: _jumpLevel,
                          heartGlow: _heartGlow,
                          tick: _bounceController,
                          lastGain: _lastGain,
                          gainAnimation: _gainController,
                        )
                      : _TrampolineCourt(
                          activeDuck: _activeDuck,
                          jumpLevel: _jumpLevel,
                          heartGlow: _heartGlow,
                          tick: _bounceController,
                          lastGain: _lastGain,
                          gainAnimation: _gainController,
                          trampolinePress: _trampolinePress,
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TrampolineCourt extends StatelessWidget {
  const _TrampolineCourt({
    required this.activeDuck,
    required this.jumpLevel,
    required this.heartGlow,
    required this.tick,
    required this.lastGain,
    required this.gainAnimation,
    required this.trampolinePress,
  });

  final _ActiveDuck? activeDuck;
  final int jumpLevel;
  final bool heartGlow;
  final Animation<double> tick;
  final int lastGain;
  final Animation<double> gainAnimation;
  final double Function(double tick) trampolinePress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: _StarField()),
        Positioned(
          top: 28,
          left: 0,
          right: 0,
          child: AnimatedScale(
            scale: heartGlow ? 1.22 : 1,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: Icon(
              Icons.favorite_rounded,
              color: heartGlow
                  ? const Color(0xFFFF5A91)
                  : const Color(0xFFFF2F70),
              size: 42,
              shadows: [
                Shadow(
                  color: heartGlow
                      ? const Color(0xFFFFB4CF)
                      : const Color(0x99100020),
                  blurRadius: heartGlow ? 18 : 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 14,
          height: 148,
          child: AnimatedBuilder(
            animation: tick,
            builder: (context, _) {
              final press = trampolinePress(tick.value);
              return Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    bottom: 0,
                    child: Transform.scale(
                      scaleX: 1 + (press * 0.10),
                      scaleY: 1 - (press * 0.05),
                      alignment: Alignment.bottomCenter,
                      child: const Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          _Trampoline(
                            width: 180,
                            height: 64,
                            layer: _TrampolineLayer.back,
                          ),
                          _Trampoline(
                            width: 180,
                            height: 64,
                            layer: _TrampolineLayer.front,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (activeDuck case final duck?)
                    _BouncingDuck(
                      duck: duck,
                      jumpLevel: jumpLevel,
                      tick: tick.value,
                    ),
                  if (lastGain > 0)
                    Positioned(
                      bottom: 82,
                      child: _GainPopup(
                        gain: lastGain,
                        animation: gainAnimation,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BasketCourt extends StatelessWidget {
  const _BasketCourt({
    required this.activeDuck,
    required this.jumpLevel,
    required this.heartGlow,
    required this.tick,
    required this.lastGain,
    required this.gainAnimation,
  });

  final _ActiveDuck? activeDuck;
  final int jumpLevel;
  final bool heartGlow;
  final Animation<double> tick;
  final int lastGain;
  final Animation<double> gainAnimation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: tick,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final ball = _basketBallPosition(size, tick.value, jumpLevel);
            final ballOpacity = _basketBallOpacity(tick.value);
            final ballRotation = _basketBallRotation(tick.value);
            final hoopImpact = _basketHoopImpact(tick.value, jumpLevel);
            final heartCenter = _basketHeartCenter(size);
            final duckLeft = size.width * 0.11;
            final duckBottom = size.height * 0.12;
            final duckJump = _basketDuckJump(tick.value, size);

            return Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned.fill(child: _BasketBackground()),
                Positioned(
                  left: duckLeft,
                  bottom: duckBottom + duckJump,
                  child: Transform.scale(
                    scale: 1.08 + (_basketDuckPop(tick.value) * 0.08),
                    child: activeDuck == null
                        ? const SizedBox.shrink()
                        : _DuckBadge(level: activeDuck!.level, showLevel: true),
                  ),
                ),
                Positioned(
                  left: heartCenter.dx - 21,
                  top: heartCenter.dy - 21,
                  child: AnimatedScale(
                    scale: heartGlow ? 1.18 : 1,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      Icons.favorite_rounded,
                      color: const Color(0xFFFF2F70),
                      size: 42,
                      shadows: [
                        Shadow(
                          color: heartGlow
                              ? const Color(0xFFFFB4CF)
                              : const Color(0x99100020),
                          blurRadius: heartGlow ? 18 : 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
                if (activeDuck != null && jumpLevel >= 3)
                  Positioned(
                    left: ball.dx - 22,
                    top: ball.dy - 22,
                    child: Opacity(
                      opacity: ballOpacity,
                      child: Transform.rotate(
                        angle: ballRotation,
                        child: const _BasketBall(size: 44),
                      ),
                    ),
                  ),
                Positioned(
                  right: size.width * 0.11,
                  bottom: size.height * 0.02,
                  child: _BasketHoop(
                    width: _basketHoopWidth,
                    height: _basketHoopHeight,
                    impact: hoopImpact,
                  ),
                ),
                if (activeDuck != null && jumpLevel < 3)
                  Positioned(
                    left: ball.dx - 22,
                    top: ball.dy - 22,
                    child: Opacity(
                      opacity: ballOpacity,
                      child: Transform.rotate(
                        angle: ballRotation,
                        child: const _BasketBall(size: 44),
                      ),
                    ),
                  ),
                if (lastGain > 0)
                  Positioned(
                    left: duckLeft + 78,
                    bottom: duckBottom + 42,
                    child: _GainPopup(gain: lastGain, animation: gainAnimation),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Offset _basketBallPosition(Size size, double tick, int jumpLevel) {
    const duckScale = 1.08;
    const duckWidth = 64.0;
    const duckHeight = 56.0;
    final duckLeft = size.width * 0.11;
    final duckBottom = size.height * 0.12;
    final duckCenterX = duckLeft + (duckWidth * duckScale / 2);
    final duckTop = size.height - duckBottom - (duckHeight * duckScale);
    final hit = Offset(duckCenterX, duckTop - 20);
    final start = Offset(hit.dx, math.max(34, hit.dy - size.height * 0.34));
    final hoopLeft = size.width - (size.width * 0.11) - _basketHoopWidth;
    final hoopTop = size.height - (size.height * 0.02) - _basketHoopHeight;
    final rimHit = Offset(
      hoopLeft + (_basketHoopWidth * 0.20),
      hoopTop + (_basketHoopHeight * 0.13),
    );
    final hoopEntryTop = Offset(
      rimHit.dx + (_basketHoopWidth * 0.02),
      rimHit.dy - (_basketHoopHeight * 0.06),
    );
    final heartCenter = _basketHeartCenter(size);
    final shortTarget = Offset(size.width * 0.62, size.height * 0.50);
    final reboundTarget = Offset(duckCenterX + size.width * 0.12, duckTop + 12);
    final target = jumpLevel <= 1
        ? shortTarget
        : jumpLevel == 2
        ? rimHit
        : hoopEntryTop;

    if (tick < 0.18) {
      return start;
    }

    if (tick < 0.32) {
      final u = Curves.easeInCubic.transform((tick - 0.18) / 0.14);
      return Offset.lerp(start, hit, u)!;
    }

    if (tick < 0.62) {
      final u = (tick - 0.32) / 0.30;
      final base = Offset.lerp(hit, target, u)!;
      final arc = math.sin(u * math.pi) * size.height * 0.27;
      return Offset(base.dx, base.dy - arc);
    }

    if (jumpLevel <= 1) {
      final u = (tick - 0.62) / 0.38;
      final fallEnd = Offset(target.dx + size.width * 0.02, size.height + 28);
      return Offset.lerp(target, fallEnd, Curves.easeIn.transform(u))!;
    }

    if (jumpLevel == 2) {
      if (tick < 0.84) {
        final u = Curves.easeOut.transform((tick - 0.62) / 0.22);
        final base = Offset.lerp(target, reboundTarget, u)!;
        final arc = math.sin(u * math.pi) * size.height * 0.10;
        return Offset(base.dx, base.dy - arc);
      }
      final u = (tick - 0.84) / 0.16;
      final fallEnd = Offset(reboundTarget.dx, size.height + 28);
      return Offset.lerp(reboundTarget, fallEnd, Curves.easeIn.transform(u))!;
    }

    if (tick < 0.74) {
      final u = Curves.easeIn.transform((tick - 0.62) / 0.12);
      return Offset.lerp(target, heartCenter, u)!;
    }

    final u = (tick - 0.74) / 0.26;
    final fallEnd = Offset(
      heartCenter.dx - size.width * 0.01,
      size.height + 28,
    );
    return Offset.lerp(heartCenter, fallEnd, Curves.easeIn.transform(u))!;
  }

  double _basketBallOpacity(double tick) {
    if (tick < 0.90) {
      return 1;
    }
    return (1 - ((tick - 0.90) / 0.10)).clamp(0.0, 1.0);
  }

  Offset _basketHeartCenter(Size size) {
    final hoopLeft = size.width - (size.width * 0.11) - _basketHoopWidth;
    final hoopTop = size.height - (size.height * 0.02) - _basketHoopHeight;
    return Offset(
      hoopLeft + (_basketHoopWidth * 0.22),
      math.min(size.height * 0.74, hoopTop + (_basketHoopHeight * 0.53)),
    );
  }

  double _basketBallRotation(double tick) {
    if (tick < 0.32) {
      return 0;
    }
    final spin = (tick - 0.32) / 0.68;
    return spin * math.pi * 8;
  }

  double _basketHoopImpact(double tick, int jumpLevel) {
    if (jumpLevel <= 1 || tick < 0.60 || tick > 0.82) {
      return 0;
    }
    final u = (tick - 0.60) / 0.22;
    return math.sin(u * math.pi) * (1 - (u * 0.32));
  }

  double _basketDuckJump(double tick, Size size) {
    if (tick < 0.32 || tick > 0.46) {
      return 0;
    }
    final u = (tick - 0.32) / 0.14;
    return math.sin(u * math.pi) * math.min(54, size.height * 0.13);
  }

  double _basketDuckPop(double tick) {
    if (tick < 0.30 || tick > 0.42) {
      return 0;
    }
    final u = (tick - 0.30) / 0.12;
    return math.sin(u * math.pi);
  }
}

class _GainPopup extends StatelessWidget {
  const _GainPopup({required this.gain, required this.animation});

  final int gain;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final value = Curves.easeOutCubic.transform(animation.value);
        return Opacity(
          opacity: (1 - value).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, -24 * value),
            child: Transform.scale(
              scale: 0.86 + ((1 - value) * 0.14),
              child: child,
            ),
          ),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '+ $gain',
            style: AppTextStyles.pageTitle.copyWith(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 6),
          const _CoinIcon(size: 18),
        ],
      ),
    );
  }
}

class _UpgradeButton extends StatelessWidget {
  const _UpgradeButton({
    required this.cost,
    required this.jumpLevel,
    required this.enabled,
    required this.onTap,
  });

  final int cost;
  final int jumpLevel;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.42,
          duration: const Duration(milliseconds: 160),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 68,
                padding: const EdgeInsets.fromLTRB(9, 6, 9, 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF35A8F4),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 0,
                      offset: Offset(8, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'YUKSELT',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.pageTitle.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const _CoinIcon(size: 18),
                        const SizedBox(width: 6),
                        Text(
                          '$cost',
                          style: AppTextStyles.pageTitle.copyWith(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (index) => Container(
                    width: 18,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: index < jumpLevel
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _TutorialStep {
  buy,
  dragToTrampoline,
  buyMergeFirst,
  buyMergeSecond,
  merge,
  done,
}

class _TutorialOverlay extends StatelessWidget {
  const _TutorialOverlay({
    required this.step,
    required this.controller,
    required this.useVerticalLayout,
    required this.shopWidth,
  });

  final _TutorialStep step;
  final Animation<double> controller;
  final bool useVerticalLayout;
  final double shopWidth;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final value = Curves.easeInOut.transform(controller.value);
              if (step == _TutorialStep.buy ||
                  step == _TutorialStep.buyMergeFirst ||
                  step == _TutorialStep.buyMergeSecond) {
                final left = useVerticalLayout
                    ? constraints.maxWidth * 0.42
                    : math.min(shopWidth * 0.58, constraints.maxWidth - 90);
                final bottom = useVerticalLayout ? 20.0 : 2.0;
                return Stack(
                  children: [
                    Positioned(
                      left: left,
                      bottom: bottom + (value * 8),
                      child: _TutorialHand(progress: value),
                    ),
                  ],
                );
              }

              final panelWidth = useVerticalLayout
                  ? constraints.maxWidth
                  : shopWidth;
              final cell = (panelWidth - 44) / 3;
              final slotTop = useVerticalLayout
                  ? constraints.maxHeight - 218
                  : 12.0;
              final firstSlot = Offset(12 + (cell / 2), slotTop + (cell / 2));
              final secondSlot = Offset(
                22 + (cell * 1.5),
                slotTop + (cell / 2),
              );
              final start = step == _TutorialStep.merge
                  ? secondSlot
                  : useVerticalLayout
                  ? Offset(
                      constraints.maxWidth * 0.18,
                      constraints.maxHeight - 210,
                    )
                  : firstSlot;
              final end = step == _TutorialStep.merge
                  ? firstSlot
                  : useVerticalLayout
                  ? Offset(
                      constraints.maxWidth * 0.58,
                      constraints.maxHeight * 0.34,
                    )
                  : Offset(
                      shopWidth + ((constraints.maxWidth - shopWidth) * 0.50),
                      constraints.maxHeight * 0.58,
                    );
              final point = Offset.lerp(start, end, value)!;

              return Stack(
                children: [
                  CustomPaint(
                    size: constraints.biggest,
                    painter: _TutorialPathPainter(start: start, end: end),
                  ),
                  Positioned(
                    left: point.dx - 18,
                    top: point.dy - 18,
                    child: _TutorialHand(progress: value),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _TutorialHand extends StatelessWidget {
  const _TutorialHand({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final pulse = math.sin(progress * math.pi * 2);
    final scale = 1.0 + (((pulse + 1) / 2) * 0.22);
    return Transform.rotate(
      angle: -0.35,
      child: Transform.scale(
        scale: scale,
        child: const Icon(
          Icons.touch_app_rounded,
          size: 52,
          color: Colors.white,
          shadows: [
            Shadow(
              color: Color(0xAA000000),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
      ),
    );
  }
}

class _TutorialPathPainter extends CustomPainter {
  const _TutorialPathPainter({required this.start, required this.end});

  final Offset start;
  final Offset end;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(
        (start.dx + end.dx) / 2,
        math.min(start.dy, end.dy) - 48,
        end.dx,
        end.dy,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TutorialPathPainter oldDelegate) {
    return oldDelegate.start != start || oldDelegate.end != end;
  }
}

class _NewDuckPopup extends StatelessWidget {
  const _NewDuckPopup({required this.level, required this.onContinue});

  final int level;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.72),
      child: Center(
        child: Container(
          width: 330,
          height: 430,
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
          decoration: BoxDecoration(
            color: const Color(0xFF35201F),
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 0,
                offset: Offset(10, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                'Seviye $level',
                textAlign: TextAlign.center,
                style: AppTextStyles.pageTitle.copyWith(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _BurstPainter()),
                    ),
                    Transform.scale(
                      scale: 2.0,
                      child: _DuckBadge(level: level, showLevel: false),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: onContinue,
                child: Container(
                  width: 150,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFF35A8F4),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x66000000),
                        blurRadius: 0,
                        offset: Offset(7, 7),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'DEVAM',
                      style: AppTextStyles.pageTitle.copyWith(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeveloperLevelPanel extends StatelessWidget {
  const _DeveloperLevelPanel({
    required this.onSelectLevel,
    required this.onClose,
  });

  final ValueChanged<int> onSelectLevel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.68),
      child: Center(
        child: Container(
          width: 360,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
          decoration: BoxDecoration(
            color: const Color(0xFF2D2430),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFFFD66B), width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 0,
                offset: Offset(9, 9),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Developer',
                      style: AppTextStyles.pageTitle.copyWith(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded),
                    color: Colors.white,
                    tooltip: 'Kapat',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              for (var level = 1; level <= 4; level++) ...[
                _DeveloperLevelButton(
                  level: level,
                  onTap: () => onSelectLevel(level),
                ),
                if (level < 4) const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DeveloperLevelButton extends StatelessWidget {
  const _DeveloperLevelButton({required this.level, required this.onTap});

  final int level;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          height: 58,
          decoration: BoxDecoration(
            color: const Color(0xFF35A8F4),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 0,
                offset: Offset(5, 5),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '$level. Seviye',
              style: AppTextStyles.pageTitle.copyWith(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.max(size.width, size.height);
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.06);
    for (var i = 0; i < 12; i++) {
      final start = (math.pi * 2 / 12) * i;
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + math.cos(start - 0.12) * radius,
          center.dy + math.sin(start - 0.12) * radius,
        )
        ..lineTo(
          center.dx + math.cos(start + 0.12) * radius,
          center.dy + math.sin(start + 0.12) * radius,
        )
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CloseGameButton extends StatelessWidget {
  const _CloseGameButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFF7777), Color(0xFFE53B3B)],
            ),
            border: Border.all(color: const Color(0xFFB82424), width: 1.4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x44200A0A),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.close_rounded,
            color: Colors.white,
            size: 28,
            shadows: [
              Shadow(
                color: Color(0x88140000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DuckSlot extends StatelessWidget {
  const _DuckSlot({
    required this.duck,
    required this.canAccept,
    required this.onAccept,
    required this.child,
  });

  final _DuckPiece? duck;
  final bool Function(_DuckDrag drag) canAccept;
  final void Function(_DuckDrag drag) onAccept;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DragTarget<_DuckDrag>(
      onWillAcceptWithDetails: (details) => canAccept(details.data),
      onAcceptWithDetails: (details) => onAccept(details.data),
      builder: (context, candidates, rejects) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: candidates.isEmpty
                ? const Color(0xFF170E0E)
                : const Color(0xFF2C5B3B),
            border: Border.all(
              color: candidates.isEmpty
                  ? Colors.transparent
                  : const Color(0xFF8BFF8B),
              width: 4,
            ),
          ),
          child: Center(child: child),
        );
      },
    );
  }
}

class _DuckDraggable extends StatelessWidget {
  const _DuckDraggable({
    required this.drag,
    required this.child,
    this.enabled = true,
  });

  final _DuckDrag drag;
  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return Opacity(opacity: 0.45, child: child);
    }
    return Draggable<_DuckDrag>(
      data: drag,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(width: 100, height: 100, child: child),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: child),
      child: child,
    );
  }
}

class _BouncingDuck extends StatelessWidget {
  const _BouncingDuck({
    required this.duck,
    required this.jumpLevel,
    required this.tick,
  });

  final _ActiveDuck duck;
  final int jumpLevel;
  final double tick;

  @override
  Widget build(BuildContext context) {
    final wave = math.sin((tick + duck.phase) * math.pi * 2);
    final maxLift = switch (jumpLevel) {
      1 => 34.0,
      2 => 58.0,
      _ => 92.0,
    };
    final lift = ((wave + 1) / 2) * maxLift;
    final landing = ((-wave + 1) / 2).clamp(0.0, 1.0);
    final stretch = ((wave + 1) / 2).clamp(0.0, 1.0);
    final scaleX = 1 + (landing * 0.13) - (stretch * 0.04);
    final scaleY = 1 - (landing * 0.12) + (stretch * 0.05);
    final angle = math.sin((tick + duck.phase) * math.pi * 4) * 0.08;

    return Positioned(
      bottom: 42 + lift,
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: Offset.zero,
        child: Center(
          child: Transform.rotate(
            angle: angle,
            child: Transform.scale(
              scaleX: scaleX,
              scaleY: scaleY,
              child: _DuckBadge(level: duck.level),
            ),
          ),
        ),
      ),
    );
  }
}

class _DuckBadge extends StatelessWidget {
  const _DuckBadge({required this.level, this.showLevel = true});

  final int level;
  final bool showLevel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 56,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: _DuckPainter(level))),
          if (showLevel)
            Positioned(
              right: -2,
              bottom: 2,
              child: Text(
                '$level',
                style: AppTextStyles.pageTitle.copyWith(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  shadows: const [
                    Shadow(
                      color: Colors.black,
                      blurRadius: 3,
                      offset: Offset(2, 2),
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

class _DuckPainter extends CustomPainter {
  const _DuckPainter(this.level);

  final int level;

  @override
  void paint(Canvas canvas, Size size) {
    const colors = [
      Color(0xFFFFB92E),
      Color(0xFFFF4F9A),
      Color(0xFF35BFFF),
      Color(0xFF8B5CFF),
      Color(0xFF39D66F),
      Color(0xFFFF5A42),
      Color(0xFF16D8C8),
      Color(0xFFFFD900),
      Color(0xFFB146FF),
      Color(0xFF2F67FF),
      Color(0xFFECECEC),
      Color(0xFF7A4A24),
    ];
    final bodyColor = level <= colors.length
        ? colors[level - 1]
        : HSLColor.fromAHSL(
            1,
            ((level * 137.508) % 360),
            0.78,
            level.isEven ? 0.58 : 0.48,
          ).toColor();
    final stroke = Paint()
      ..color = const Color(0xFF190E0E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeJoin = StrokeJoin.round;

    final body = Path()
      ..moveTo(size.width * 0.12, size.height * 0.55)
      ..quadraticBezierTo(
        size.width * 0.20,
        size.height * 0.20,
        size.width * 0.57,
        size.height * 0.29,
      )
      ..quadraticBezierTo(
        size.width * 0.90,
        size.height * 0.36,
        size.width * 0.80,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.46,
        size.height * 0.90,
        size.width * 0.16,
        size.height * 0.68,
      )
      ..close();

    canvas.drawPath(body, Paint()..color = bodyColor);
    canvas.drawPath(body, stroke);

    canvas.drawCircle(
      Offset(size.width * 0.62, size.height * 0.36),
      4,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(size.width * 0.62, size.height * 0.36),
      2,
      Paint()..color = const Color(0xFF1D1212),
    );

    final beak = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.68,
        size.height * 0.44,
        size.width * 0.28,
        size.height * 0.10,
      ),
      const Radius.circular(12),
    );
    canvas.drawRRect(beak, Paint()..color = const Color(0xFFFF8018));
    canvas.drawRRect(beak, stroke);

    final wing = Path()
      ..moveTo(size.width * 0.25, size.height * 0.58)
      ..quadraticBezierTo(
        size.width * 0.40,
        size.height * 0.70,
        size.width * 0.56,
        size.height * 0.58,
      )
      ..quadraticBezierTo(
        size.width * 0.38,
        size.height * 0.64,
        size.width * 0.25,
        size.height * 0.58,
      );
    canvas.drawPath(
      wing,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    final legPaint = Paint()
      ..color = const Color(0xFFFF8018)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.34, size.height * 0.82),
      Offset(size.width * 0.34, size.height * 0.93),
      legPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.56, size.height * 0.82),
      Offset(size.width * 0.56, size.height * 0.93),
      legPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DuckPainter oldDelegate) {
    return oldDelegate.level != level;
  }
}

class _BasketBackground extends StatelessWidget {
  const _BasketBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8F8DCE), Color(0xFF63A2BA)],
        ),
      ),
      child: CustomPaint(painter: _BasketBackgroundPainter()),
    );
  }
}

class _BasketBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final buildingPaint = Paint()..color = const Color(0x33658AA8);
    final windowPaint = Paint()..color = const Color(0x33D9F1FF);
    final groundPaint = Paint()..color = const Color(0xFF26364C);

    final buildings = [
      Rect.fromLTWH(
        size.width * 0.04,
        size.height * 0.20,
        72,
        size.height * 0.45,
      ),
      Rect.fromLTWH(
        size.width * 0.24,
        size.height * 0.33,
        86,
        size.height * 0.32,
      ),
      Rect.fromLTWH(
        size.width * 0.44,
        size.height * 0.26,
        74,
        size.height * 0.39,
      ),
      Rect.fromLTWH(
        size.width * 0.70,
        size.height * 0.18,
        100,
        size.height * 0.47,
      ),
    ];

    for (final rect in buildings) {
      canvas.drawRect(rect, buildingPaint);
      canvas.drawRect(
        Rect.fromLTWH(rect.left + 18, rect.top + 34, 16, 24),
        windowPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(rect.left + 42, rect.top + 86, 15, 22),
        windowPaint,
      );
    }

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.78, size.width, size.height * 0.22),
      groundPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.78),
      Offset(size.width, size.height * 0.78),
      Paint()
        ..color = const Color(0xFF0E1721)
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BasketHoop extends StatelessWidget {
  const _BasketHoop({
    required this.width,
    required this.height,
    required this.impact,
  });

  final double width;
  final double height;
  final double impact;

  @override
  Widget build(BuildContext context) {
    final tilt = -0.085 * impact;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(
            'assets/oyunlar/basket_hoop_static.svg',
            fit: BoxFit.contain,
          ),
          Transform.rotate(
            angle: tilt,
            alignment: const Alignment(-0.23, -0.74),
            child: Transform.translate(
              offset: Offset(12, 3.5 * impact),
              child: Transform.scale(
                scaleX: 1.12,
                scaleY: 1.04,
                alignment: Alignment.centerRight,
                child: SvgPicture.asset(
                  'assets/oyunlar/basket_hoop_animated.svg',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ignore: unused_element
class _BasketHoopPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = const Color(0xFF24324A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    final softShadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.20)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final poleX = size.width * 0.76;
    final polePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF70E1D5), Color(0xFF1B8FA3)],
      ).createShader(Rect.fromLTWH(poleX - 8, 0, 16, size.height))
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(poleX + 6, size.height * 0.16),
      Offset(poleX + 6, size.height * 0.89),
      softShadow..strokeWidth = 15,
    );
    canvas.drawLine(
      Offset(poleX, size.height * 0.15),
      Offset(poleX, size.height * 0.89),
      polePaint,
    );

    canvas.drawLine(
      Offset(poleX, size.height * 0.47),
      Offset(size.width * 0.57, size.height * 0.38),
      polePaint,
    );

    final basePath = Path()
      ..moveTo(size.width * 0.47, size.height * 0.91)
      ..quadraticBezierTo(
        size.width * 0.61,
        size.height * 0.82,
        size.width * 0.78,
        size.height * 0.88,
      )
      ..quadraticBezierTo(
        size.width * 0.95,
        size.height * 0.95,
        size.width * 0.85,
        size.height * 0.99,
      )
      ..lineTo(size.width * 0.45, size.height * 0.99)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.96,
        size.width * 0.47,
        size.height * 0.91,
      )
      ..close();
    canvas.drawPath(basePath.shift(const Offset(4, 5)), softShadow);
    canvas.drawPath(
      basePath,
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFE66D), Color(0xFFFFA33D)],
            ).createShader(
              Rect.fromCenter(
                center: Offset(poleX, size.height * 0.94),
                width: size.width * 0.58,
                height: size.height * 0.18,
              ),
            ),
    );
    canvas.drawPath(basePath, outline);

    final boardOuter = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.13,
        size.height * 0.12,
        size.width * 0.64,
        size.height * 0.35,
      ),
      const Radius.circular(18),
    );
    final boardInner = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.19,
        size.height * 0.17,
        size.width * 0.52,
        size.height * 0.25,
      ),
      const Radius.circular(13),
    );
    canvas.drawRRect(boardOuter.shift(const Offset(4, 5)), softShadow);
    canvas.drawRRect(
      boardOuter,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF7FB0), Color(0xFF7C5CFF)],
        ).createShader(boardOuter.outerRect),
    );
    canvas.drawRRect(boardOuter, outline);
    canvas.drawRRect(
      boardInner,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFDFF8FF)],
        ).createShader(boardInner.outerRect),
    );
    canvas.drawRRect(
      boardInner,
      Paint()
        ..color = const Color(0xFF54B9FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final shine = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.23, size.height * 0.20),
      Offset(size.width * 0.42, size.height * 0.18),
      shine,
    );
    canvas.drawCircle(
      Offset(size.width * 0.66, size.height * 0.20),
      size.width * 0.025,
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );

    final targetBox = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.36,
        size.height * 0.24,
        size.width * 0.20,
        size.height * 0.13,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      targetBox,
      Paint()
        ..color = const Color(0xFF2D7FB8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final rimStart = Offset(size.width * 0.27, size.height * 0.405);
    final rimEnd = Offset(size.width * 0.67, size.height * 0.405);
    final rimOval = Rect.fromCenter(
      center: Offset(size.width * 0.47, size.height * 0.415),
      width: size.width * 0.46,
      height: size.height * 0.075,
    );
    canvas.drawOval(
      rimOval.translate(3, 4),
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );
    canvas.drawOval(
      rimOval,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFB347), Color(0xFFFF3D24)],
        ).createShader(rimOval)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9,
    );
    canvas.drawOval(
      rimOval,
      Paint()
        ..color = const Color(0xFF8E1F16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawLine(
      rimStart,
      rimEnd,
      Paint()
        ..color = const Color(0xFFFF4D2E)
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(rimStart, rimEnd, outline);

    final netPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final netAccentPaint = Paint()
      ..color = const Color(0xFFB9F3FF).withValues(alpha: 0.82)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final netTopY = size.height * 0.445;
    final netBottomY = size.height * 0.66;
    final netLeft = size.width * 0.30;
    final netRight = size.width * 0.64;
    for (var i = 0; i < 6; i++) {
      final x = netLeft + ((netRight - netLeft) / 5 * i);
      final slant = i.isEven ? 9.0 : 5.0;
      canvas.drawLine(
        Offset(x, netTopY),
        Offset(x + slant, netBottomY),
        i.isEven ? netPaint : netAccentPaint,
      );
      canvas.drawLine(
        Offset(x + slant, netTopY),
        Offset(x, netBottomY),
        i.isEven ? netAccentPaint : netPaint,
      );
    }
    canvas.drawArc(
      Rect.fromLTWH(
        size.width * 0.32,
        size.height * 0.58,
        size.width * 0.30,
        size.height * 0.14,
      ),
      0,
      math.pi,
      false,
      netPaint,
    );

    final boltPaint = Paint()..color = const Color(0xFFFFF7A8);
    for (final bolt in [
      Offset(size.width * 0.22, size.height * 0.16),
      Offset(size.width * 0.68, size.height * 0.16),
      Offset(size.width * 0.22, size.height * 0.42),
      Offset(size.width * 0.68, size.height * 0.42),
    ]) {
      canvas.drawCircle(bolt, 3.2, boltPaint);
      canvas.drawCircle(bolt, 3.2, outline..strokeWidth = 1.4);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BasketBall extends StatelessWidget {
  const _BasketBall({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Text('🏀', style: TextStyle(fontSize: size, height: 1)),
      ),
    );
  }
}

class _Trampoline extends StatelessWidget {
  const _Trampoline({
    required this.width,
    required this.height,
    required this.layer,
  });

  final double width;
  final double height;
  final _TrampolineLayer layer;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _TrampolinePainter(layer)),
    );
  }
}

enum _TrampolineLayer { back, front }

class _TrampolinePainter extends CustomPainter {
  const _TrampolinePainter(this.layer);

  final _TrampolineLayer layer;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.36);
    final outer = Rect.fromCenter(
      center: center,
      width: size.width * 0.92,
      height: size.height * 0.55,
    );
    final inner = Rect.fromCenter(
      center: center,
      width: size.width * 0.72,
      height: size.height * 0.36,
    );

    if (layer == _TrampolineLayer.front) {
      canvas.drawOval(outer, Paint()..color = const Color(0xFF69BEFF));
      canvas.drawOval(
        outer,
        Paint()
          ..color = const Color(0xFF07101D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
      );
      canvas.drawOval(inner, Paint()..color = const Color(0xFF050606));
      canvas.drawArc(
        outer.deflate(size.height * 0.05),
        0,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xFFB6E7FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      return;
    }

    canvas.drawOval(outer, Paint()..color = const Color(0xFF69BEFF));
    canvas.drawOval(inner, Paint()..color = const Color(0xFF050606));

    final legPaint = Paint()
      ..color = const Color(0xFF151515)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    for (final x in [0.18, 0.50, 0.82]) {
      final start = Offset(size.width * x, size.height * 0.60);
      final end = Offset(size.width * x, size.height * 0.94);
      canvas.drawLine(start, end, legPaint);
      canvas.drawCircle(end, 7, Paint()..color = const Color(0xFF030303));
    }

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.92),
        width: size.width * 0.72,
        height: 18,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.24),
    );
  }

  @override
  bool shouldRepaint(covariant _TrampolinePainter oldDelegate) {
    return oldDelegate.layer != layer;
  }
}

class _StarField extends StatelessWidget {
  const _StarField();

  @override
  Widget build(BuildContext context) {
    const stars = [
      Offset(0.18, 0.12),
      Offset(0.34, 0.34),
      Offset(0.62, 0.20),
      Offset(0.78, 0.44),
      Offset(0.44, 0.12),
    ];
    return CustomPaint(painter: _StarPainter(stars));
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.stars);

  final List<Offset> stars;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.55);
    for (final star in stars) {
      canvas.drawCircle(
        Offset(size.width * star.dx, size.height * star.dy),
        3,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CoinCounter extends StatelessWidget {
  const _CoinCounter({required this.coins, this.compact = false});

  final int coins;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 0,
        vertical: compact ? 6 : 0,
      ),
      decoration: compact
          ? BoxDecoration(
              color: const Color(0x99190E0E),
              borderRadius: BorderRadius.circular(999),
            )
          : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CoinIcon(size: compact ? 22 : 30),
          SizedBox(width: compact ? 7 : 10),
          Text(
            '$coins',
            style: AppTextStyles.pageTitle.copyWith(
              color: Colors.white,
              fontSize: compact ? 24 : 32,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoinIcon extends StatelessWidget {
  const _CoinIcon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF066), Color(0xFFFFA600)],
          ),
          border: Border.all(color: const Color(0xFF6E3F00), width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x55FFC400), blurRadius: 14),
          ],
        ),
      ),
    );
  }
}

class _DuckPiece {
  const _DuckPiece({required this.id, required this.level});

  final int id;
  final int level;
}

class _ActiveDuck {
  const _ActiveDuck({
    required this.id,
    required this.level,
    required this.phase,
  });

  final int id;
  final int level;
  final double phase;
}

class _DuckDrag {
  const _DuckDrag.shop({this.level = 1}) : fromShop = true, slotIndex = null;

  const _DuckDrag.slot(this.slotIndex, this.level) : fromShop = false;

  final bool fromShop;
  final int? slotIndex;
  final int level;
}
