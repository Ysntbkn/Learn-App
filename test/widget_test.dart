import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/core/services/language_service.dart';
import 'package:mini_kasif/main.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('home screen shows key sections', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AudioSettingsService()),
          ChangeNotifierProvider(create: (_) => LanguageService()),
        ],
        child: const MiniKasifApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Merhaba!'), findsOneWidget);
    expect(find.text('Bugün ne öğrenmek istersin?'), findsOneWidget);
    expect(find.text('Öğren'), findsOneWidget);
    expect(find.text('Sınıflar'), findsOneWidget);
    expect(find.text('Oyunlar'), findsOneWidget);
  });
}
