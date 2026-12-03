import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/design_system/design_system.dart';

void main() {
  testWidgets('busy action cannot be submitted again', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StudyButton(
            label: '生成模拟卷',
            busy: true,
            onPressed: () => calls++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('生成模拟卷'));
    expect(calls, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('answer feedback preserves the selected wrong answer', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: StudyTheme.light,
        home: Scaffold(
          body: AnswerOption(
            letter: 'A',
            text: '选项内容',
            selected: true,
            result: AnswerResult.wrong,
            onSelect: null,
          ),
        ),
      ),
    );
    expect(find.text('回答错误'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('reading content supports narrow screens and large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: StudyTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: StudyPage(
          title: '组件示例',
          children: [
            AnswerOption(
              letter: 'B',
              text: List.filled(30, '这是一段较长的选项内容。').join(),
              selected: false,
              onSelect: () {},
            ),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
