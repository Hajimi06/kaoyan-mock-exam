import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/design_system/spring_scene.dart';

String asset(WidgetTester tester) =>
    (tester.widget<Image>(find.byKey(const ValueKey('wallpaper-image'))).image
            as AssetImage)
        .assetName;
DateTime sceneNow() => DateTime(2026, 1, 1, 12);
void main() {
  testWidgets('portrait clock and date align with the screen centre', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: SpringScene(animate: false, now: sceneNow, child: SizedBox()),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.byKey(const ValueKey('wallpaper-clock'))).dx,
      closeTo(195 + 2 * 844 / 1024, .1),
    );
    expect(
      tester.getCenter(find.byKey(const ValueKey('wallpaper-date'))).dx,
      closeTo(195, .1),
    );
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('plays restored animation with no visible pause controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SpringScene(now: sceneNow, child: Text('content')),
      ),
    );
    await tester.pump();
    expect(asset(tester), 'assets/scenery/city-day.webp');
    expect(find.byType(IconButton), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('reduced motion displays original static frame', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: SpringScene(now: sceneNow, child: Text('content')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(asset(tester), 'assets/scenery/city-day-still.png');
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
  testWidgets(
    'background pauses on lifecycle change and preserves content state',
    (tester) async {
      final controller = TextEditingController(text: '保留内容');
      addTearDown(controller.dispose);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(
        MaterialApp(
          home: SpringScene(
            now: sceneNow,
            child: Scaffold(body: TextField(controller: controller)),
          ),
        ),
      );
      await tester.pump();
      expect(asset(tester), 'assets/scenery/city-day.webp');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      expect(asset(tester), 'assets/scenery/city-day-still.png');
      expect(controller.text, '保留内容');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(asset(tester), 'assets/scenery/city-day.webp');
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'clock changes at sunset and updates the scene without replacing content',
    (tester) async {
      var now = DateTime(2026, 11, 29, 17, 59, 59);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(
        MaterialApp(
          home: SpringScene(now: () => now, child: const Text('content')),
        ),
      );
      await tester.pump();
      expect(asset(tester), 'assets/scenery/city-day.webp');
      expect(find.text('05:59 PM'), findsOneWidget);
      expect(find.text('NOV 29'), findsOneWidget);
      now = DateTime(2026, 11, 29, 18);
      await tester.pump(const Duration(seconds: 1));
      expect(asset(tester), 'assets/scenery/city-night.webp');
      expect(find.text('06:00 PM'), findsOneWidget);
      expect(find.text('content'), findsOneWidget);
      now = DateTime(2026, 11, 30, 6);
      await tester.pump(const Duration(seconds: 1));
      expect(asset(tester), 'assets/scenery/city-day.webp');
      await tester.pumpWidget(const SizedBox());
    },
  );
}
