import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/ui/paper_config_screen.dart';
import 'package:mock_exam/src/ui/question_bank_screen.dart';
import 'package:mock_exam/src/ui/providers.dart';

import 'screens_test.dart' show ScreenRepo, SelectedExam;

void main() {
  for (final group in [true, false]) {
    testWidgets(
      '${group ? 'group editor' : 'question entry setup'} dialog at large font',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 480));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              repoProvider.overrideWithValue(ScreenRepo()),
              currentExamProvider.overrideWith(SelectedExam.new),
            ],
            child: MaterialApp(
              theme: StudyTheme.light,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
              home: group
                  ? const PaperConfigScreen()
                  : const QuestionBankScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (group) {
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
            find.text('新建合并组'),
            250,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('新建合并组'));
        } else {
          await tester.tap(find.text('添加真题'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('手动录入'));
        }
        await tester.pumpAndSettle();
        expect(find.byType(StudyDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  test('question answers support non-single-choice imported data', () {
    QuestionData q(String type, String answer) => QuestionData(
      moduleId: 1,
      stem: '题干',
      options: ['甲', '乙', '丙', '丁'],
      answerIndex: -1,
      explanation: '',
      source: 'real',
      difficulty: 'medium',
      type: type,
      answerJson: answer,
    );
    expect(questionAnswerLabel(q(kQuestionTypeMultiple, '[0,2]')), 'A、C');
    expect(questionAnswerLabel(q(kQuestionTypeBlank, '["先进先出"]')), '先进先出');
    expect(questionAnswerLabel(q(kQuestionTypeAnswer, 'invalid')), '答案待核对');
  });
}
