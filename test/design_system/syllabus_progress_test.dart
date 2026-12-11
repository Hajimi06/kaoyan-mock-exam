import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/services/knowledge_tree_builder.dart';
import 'package:mock_exam/src/ui/syllabus_import_dialog.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    Future<void> Function(
      SyllabusImportMode,
      String,
      ValueChanged<KnowledgeImportStage>,
      void Function(int, int),
    )
    run,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: StudyTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (_) => SyllabusImportDialog(onImport: run),
              ),
              child: const Text('打开导入'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开导入'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'pending import shows real stage and blocks duplicate submit and back',
    (tester) async {
      final pending = Completer<void>();
      var calls = 0;
      late ValueChanged<KnowledgeImportStage> report;
      await open(tester, (mode, text, progress, batches) async {
        calls++;
        report = progress;
        progress(KnowledgeImportStage.generating);
        await pending.future;
      });
      await tester.enterText(find.byType(TextField), '考试大纲');
      await tester.tap(find.text('导入'));
      await tester.pump();
      expect(find.text('正在生成知识点树'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        isNull,
      );
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, false);
      await tester.tap(find.byType(FilledButton));
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(calls, 1);
      expect(find.byType(SyllabusImportDialog), findsOneWidget);
      report(KnowledgeImportStage.saving);
      await tester.pump();
      expect(find.text('正在保存知识点树'), findsOneWidget);
      pending.complete();
      await tester.pumpAndSettle();
      expect(find.byType(SyllabusImportDialog), findsNothing);
    },
  );
  testWidgets('failed import retains input and allows retry', (tester) async {
    var calls = 0;
    await open(tester, (mode, text, progress, batches) async {
      expect(text, '考试大纲');
      if (++calls == 1) throw const FormatException('模型返回格式不正确');
    });
    await tester.enterText(find.byType(TextField), '考试大纲');
    await tester.tap(find.text('导入'));
    await tester.pumpAndSettle();
    expect(find.textContaining('模型返回格式不正确'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '考试大纲',
    );
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await tester.tap(find.text('重新导入'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.byType(SyllabusImportDialog), findsNothing);
  });

  testWidgets('progress dialog fits phone and large text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final pending = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        theme: StudyTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: SyllabusImportDialog(
          onImport: (mode, text, report, batches) async {
            report(KnowledgeImportStage.generating);
            await pending.future;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '大纲');
    await tester.tap(find.text('导入'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    pending.complete();
    await tester.pump();
  });

  testWidgets('batch progress displays completed batch count', (tester) async {
    final pending = Completer<void>();
    await open(tester, (mode, text, stage, batches) async {
      batches(1, 3);
      stage(KnowledgeImportStage.generating);
      await pending.future;
    });
    await tester.enterText(find.byType(TextField), '长大纲');
    await tester.tap(find.text('导入'));
    await tester.pump();
    expect(find.text('已解析 1 / 3 批'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      closeTo(1 / 3, .001),
    );
    pending.complete();
    await tester.pumpAndSettle();
  });
}
