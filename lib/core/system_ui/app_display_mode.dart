import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

final ValueNotifier<bool> portraitFullscreenMode = ValueNotifier<bool>(false);
final ValueNotifier<bool> displayModeTransitioning = ValueNotifier<bool>(false);
final ValueNotifier<bool> displayModeTargetIsPortrait = ValueNotifier<bool>(
  false,
);

Future<void> lockAppToLandscape({bool waitForFrame = true}) async {
  displayModeTransitioning.value = true;
  displayModeTargetIsPortrait.value = false;
  if (kIsWeb) {
    portraitFullscreenMode.value = false;
    displayModeTransitioning.value = false;
    return;
  }
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await applyImmersiveUi();
  await _settleDisplayModeTransition(waitForFrame: waitForFrame);
  portraitFullscreenMode.value = false;
  displayModeTransitioning.value = false;
}

Future<void> enterPortraitFullscreenMode({bool waitForFrame = true}) async {
  displayModeTransitioning.value = true;
  displayModeTargetIsPortrait.value = true;
  portraitFullscreenMode.value = true;
  if (kIsWeb) {
    displayModeTransitioning.value = false;
    return;
  }
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await applyImmersiveUi();
  await _settleDisplayModeTransition(waitForFrame: waitForFrame);
  displayModeTransitioning.value = false;
}

Future<void> applyImmersiveUi() async {
  if (kIsWeb) return;
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarContrastEnforced: false,
    ),
  );
}

Future<void> _settleDisplayModeTransition({required bool waitForFrame}) async {
  await Future<void>.delayed(const Duration(milliseconds: 140));
  if (!waitForFrame) return;
  await WidgetsBinding.instance.endOfFrame;
  await WidgetsBinding.instance.endOfFrame;
  await WidgetsBinding.instance.endOfFrame;
}
