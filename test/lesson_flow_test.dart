import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_kasif/core/services/audio_settings_service.dart';
import 'package:mini_kasif/features/learn/subject_lesson_screen.dart';
import 'package:mini_kasif/features/learn/turkish_lesson_screen.dart';
import 'package:provider/provider.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(800, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AudioSettingsService(),
        child: MaterialApp(home: child),
      ),
    );
  }

  testWidgets('subject next advances lesson', (tester) async {
    await pump(
      tester,
      const SubjectLessonScreen(subject: 'Ingilizce', activity: 'Renkler'),
    );
    expect(find.text('1/20'), findsOneWidget);
    await tester.tap(find.text('Devam Et'));
    await tester.pump();
    expect(find.text('2/20'), findsOneWidget);
  });

  testWidgets('turkish next advances lesson', (tester) async {
    await pump(
      tester,
      const TurkishLessonScreen(kind: TurkishLessonKind.letters),
    );
    expect(find.text('1/20'), findsOneWidget);
    await tester.tap(find.text('Hikâyeye Devam Et'));
    await tester.pump();
    expect(find.text('2/20'), findsOneWidget);
  });
}
