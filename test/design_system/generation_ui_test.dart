import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/ui/paper_config_screen.dart';
import 'package:mock_exam/src/ui/providers.dart';

import 'screens_test.dart' show ScreenRepo, SelectedExam;

class PendingConfigRepo extends ScreenRepo {
  final pending = Completer<ApiConfig>();
  @override
  Future<ExamConfig> getExamConfig(int id) async => ExamConfig(
    id: 1,
    name: '专业课',
    questionTypes: ['单选'],
    distribution: {},
    promptTemplate: '',
  );
  @override
  Future<ApiConfig> getApiConfig() => pending.future;
}

void main() {
  Future<void> load(WidgetTester tester, PendingConfigRepo repo) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repoProvider.overrideWithValue(repo),
          currentExamProvider.overrideWith(SelectedExam.new),
        ],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const PaperConfigScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('invalid question count explains the input error', (
    tester,
  ) async {
    await load(tester, PendingConfigRepo());
    await tester.enterText(find.byType(TextField).first, '0');
    await tester.pump();
    expect(find.text('请输入 1–1000 的整数'), findsOneWidget);
  });
  testWidgets(
    'generation freezes keyboard editing before loading API settings',
    (tester) async {
      await load(tester, PendingConfigRepo());
      await tester.tap(find.byType(StudyButton).first);
      await tester.pump();
      for (final field in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(field.enabled, false);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('question type counts must match the paper plan', (tester) async {
    await load(tester, PendingConfigRepo());
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('type-count-多选')),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('type-count-多选')),
        matching: find.byType(TextField),
      ),
      '2',
    );
    await tester.pump();
    expect(find.textContaining('题型合计 42'), findsWidgets);
    await tester.tap(find.byType(StudyButton).first);
    await tester.pump();
    expect(find.textContaining('题型合计 42'), findsWidgets);
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const ValueKey('type-count-多选')),
              matching: find.byType(TextField),
            ),
          )
          .enabled,
      true,
    );
  });
}
