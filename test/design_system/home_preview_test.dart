import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/design_system/spring_scene.dart';
import 'package:mock_exam/src/ui/workspace_screen.dart';
import 'package:mock_exam/src/ui/providers.dart';
import 'package:mock_exam/src/ui/launch_quote.dart';

import 'screens_test.dart' show ScreenRepo, SelectedExam;

import 'dart:math';

void main() {
  test('launch quote excludes previous selection', () {
    for (var i = 0; i < 100; i++) {
      expect(nextQuoteIndex(2, Random(i)), isNot(2));
    }
  });
  for (final entry in [
    ('mobile', const Size(390, 844)),
    ('desktop', const Size(1440, 900)),
  ]) {
    testWidgets('immersive home ${entry.$1}', (tester) async {
      await tester.binding.setSurfaceSize(entry.$2);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.runAsync(() async {
        for (final entry in [
          ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
          ('Inter', 'assets/fonts/Inter.ttf'),
          ('Noto Sans SC', 'assets/fonts/NotoSansSC.ttf'),
          ('Silkscreen', 'assets/fonts/Silkscreen-Regular.ttf'),
        ]) {
          await (FontLoader(
            entry.$1,
          )..addFont(rootBundle.load(entry.$2))).load();
        }
      });
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            repoProvider.overrideWithValue(ScreenRepo()),
            currentExamProvider.overrideWith(SelectedExam.new),
            launchQuoteProvider.overrideWithValue(0),
          ],
          child: MaterialApp(
            theme: StudyTheme.light,
            builder: (context, child) => RepaintBoundary(
              key: key,
              child: SpringScene(
                animate: false,
                now: () => DateTime(2026, 11, 29, 10, 15),
                child: child!,
              ),
            ),
            home: const WorkspaceScreen(),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
      expect(find.text('不积跬步，无以至千里。'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final dir = Directory('output/previews');
        await dir.create(recursive: true);
        await File('${dir.path}/home-${entry.$1}.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
      await tester.pumpWidget(const SizedBox());
    });
  }
}
