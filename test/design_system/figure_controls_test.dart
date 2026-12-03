import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/ui/providers.dart';
import 'package:mock_exam/src/ui/settings_screen.dart';
import 'package:mock_exam/src/ui/paper_config_screen.dart';

import 'screens_test.dart' show ScreenRepo, SelectedExam;

class ConfigRepo extends ScreenRepo {
  ApiConfig? saved;
  @override
  Future<void> saveApiConfig(ApiConfig config) async {
    saved = config;
  }
}

void main() {
  testWidgets('paper has optional figure ratio range', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repoProvider.overrideWithValue(ScreenRepo()),
          currentExamProvider.overrideWith(SelectedExam.new),
        ],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const PaperConfigScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('生成带图题'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('高级设置'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('高级设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('高级设置'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('生成带图题'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('生成带图题'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('生成带图题'));
    await tester.pumpAndSettle();
    expect(find.byType(RangeSlider), findsOneWidget);
    expect(find.textContaining('10%–25%'), findsWidgets);
    await tester.ensureVisible(find.text('高级设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('高级设置'));
    await tester.pumpAndSettle();
    expect(find.byType(RangeSlider), findsNothing);
    await tester.tap(find.text('高级设置'));
    await tester.pumpAndSettle();
    expect(find.byType(RangeSlider), findsOneWidget);
  });
  testWidgets('settings expose vision capability and independent image model', (
    tester,
  ) async {
    final repo = ConfigRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repoProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('模型支持图片输入'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('模型支持图片输入'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('图片生成模型'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('图片生成模型'), findsOneWidget);
  });
}
