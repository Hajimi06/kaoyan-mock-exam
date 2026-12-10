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
    distribution: {'数据结构': 40},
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

  testWidgets('each planned answer question has a separate points field', (
    tester,
  ) async {
    await load(tester, PendingConfigRepo());
    final count = find.byKey(const ValueKey('type-count-解答'));
    await tester.scrollUntilVisible(
      count,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.descendant(of: count, matching: find.byType(TextField)),
      '2',
    );
    await tester.pump();
    final total = find.byKey(const ValueKey('paper-total-points'));
    await tester.scrollUntilVisible(
      total,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.widget<Text>(total).data, '总分 100 分');
    final first = find.byKey(const ValueKey('answer-points-1'));
    final second = find.byKey(const ValueKey('answer-points-2'));
    await tester.scrollUntilVisible(
      first,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('解答题默认分值'), findsNothing);
    expect(find.text('默认分值'), findsNothing);
    for (final field in [first, second]) {
      final input = tester.widget<TextField>(
        find.descendant(of: field, matching: find.byType(TextField)),
      );
      expect(input.controller!.text, '10');
      expect(input.decoration!.hintText, isNull);
    }
    await tester.enterText(first, '17');
    await tester.enterText(second, '8');
    await tester.pump();
    expect(
      find.descendant(of: first, matching: find.text('17')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: second, matching: find.text('8')),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      total,
      -100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.widget<Text>(total).data, '总分 105 分');
  });

  testWidgets('top-level total and subject count inputs are absent', (
    tester,
  ) async {
    await load(tester, PendingConfigRepo());
    expect(find.text('每份试卷题数'), findsNothing);
    expect(find.text('自定义科目题数'), findsNothing);
  });

  testWidgets('invalid question count explains the input error', (
    tester,
  ) async {
    await load(tester, PendingConfigRepo());
    final single = find.byKey(const ValueKey('type-count-单选'));
    await tester.scrollUntilVisible(
      single,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.descendant(of: single, matching: find.byType(TextField)),
      '0',
    );
    await tester.pump();
    expect(find.text('每份试卷总题数须为 1–1000 题'), findsOneWidget);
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
      expect(find.text('已生成 0 / 40 题'), findsOneWidget);
      await tester.tap(find.text('暂停'));
      await tester.pump();
      expect(find.text('继续'), findsOneWidget);
      await tester.tap(find.text('继续'));
      await tester.pump();
      expect(find.text('暂停'), findsOneWidget);
      await tester.tap(find.text('取消生成'));
      await tester.pump();
      expect(find.text('正在取消，等待当前请求结束'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('the paper plan follows the sum of the question types', (
    tester,
  ) async {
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
    expect(find.text('每份试卷共 42 题'), findsOneWidget);
    await tester.tap(find.byType(StudyButton).first);
    await tester.pump();
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const ValueKey('type-count-多选')),
              matching: find.byType(TextField),
            ),
          )
          .enabled,
      false,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
