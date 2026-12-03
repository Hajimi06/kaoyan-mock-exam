import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/design_system/design_system.dart';

void main() {
  testWidgets('task cards wrap at narrow width with large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: StudyTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: StudyPage(
          title: '准备资料',
          children: [
            StudyActionCard(
              icon: Icons.account_tree_outlined,
              title: '建立知识体系',
              description: '导入大纲，将资料整理为模块、章节与知识点。',
              onTap: () {},
            ),
            const StudyStateView(title: '暂无记录', description: '完成练习后，在这里查看记录。'),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('zero attempts is not displayed as zero percent', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: StudyTheme.light,
        home: const Scaffold(
          body: AccuracyRow(name: '树与图', correct: 0, total: 0),
        ),
      ),
    );
    expect(find.text('暂无记录'), findsOneWidget);
    expect(find.text('0%'), findsNothing);
  });
}
