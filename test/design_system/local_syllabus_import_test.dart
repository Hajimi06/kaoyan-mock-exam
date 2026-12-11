import 'dart:io';
import 'dart:async';

import 'package:mock_exam/src/models/models.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/ui/knowledge_tree_screen.dart';
import 'package:mock_exam/src/ui/providers.dart';
import 'package:mock_exam/src/ui/syllabus_import_dialog.dart';

import 'screens_test.dart' show SelectedExam;

class TrackingRepo extends DriftGenerationRepository {
  TrackingRepo(super.db);
  final saved = Completer<void>();
  @override
  Future<ApiConfig> getApiConfig() async => throw StateError('本地导入不得读取模型配置');
  @override
  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree) async {
    await super.insertKnowledgeTree(examId, tree);
    saved.complete();
  }
}

void main() {
  for (final isJson in [false, true]) {
    testWidgets(
      '${isJson ? 'JSON' : 'Fixed text'} imports without reading model configuration',
      (tester) async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = TrackingRepo(db);
        await repo.createExam('408');
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              repoProvider.overrideWithValue(repo),
              currentExamProvider.overrideWith(SelectedExam.new),
            ],
            child: MaterialApp(
              theme: StudyTheme.light,
              home: const KnowledgeTreeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await tester.tap(find.text('导入大纲文本'));
          await Future<void>.delayed(Duration.zero);
        });
        await tester.pumpAndSettle();
        final input = find.descendant(
          of: find.byType(SyllabusImportDialog),
          matching: find.byType(TextField),
        );
        if (isJson) {
          await tester.tap(find.text('固定格式文本'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('JSON').last);
          await tester.pumpAndSettle();
          await tester.enterText(input, '{}');
          await tester.tap(find.text('导入'));
          await tester.pumpAndSettle();
          expect(find.textContaining('JSON 字段缺失'), findsOneWidget);
          expect(await repo.getModules(1), isEmpty);

          await tester.tap(find.text('查看导入教程').last);
          await tester.pumpAndSettle();
          expect(find.text('大纲导入教程'), findsOneWidget);
          await tester.pageBack();
          await tester.pumpAndSettle();
          expect(tester.widget<TextField>(input).controller!.text, '{}');
        }
        await tester.enterText(
          input,
          isJson
              ? '{"modules":[{"name":"数据结构","chapters":[{"name":"树","knowledge_points":[{"name":"遍历","syllabus":[{"requirement":"未标注","content":"写出先序序列"}]}]}]}]}'
              : File('imports/2027-408-大纲导入.txt').readAsStringSync(),
        );
        await tester.tap(find.text(isJson ? '重新导入' : '导入'));
        for (var i = 0; i < 100 && !repo.saved.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 10));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 1)),
          );
        }
        expect(repo.saved.isCompleted, true, reason: '等待实际数据库事务完成');
        await tester.pumpAndSettle();
        expect(find.byType(SyllabusImportDialog), findsNothing);
        expect(await repo.getModules(1), hasLength(isJson ? 1 : 4));
        expect(await repo.getChapters(1), hasLength(isJson ? 1 : 24));
        final points = await repo.getAllKnowledgePoints(1);
        expect(points, hasLength(isJson ? 1 : 207));
        if (isJson) expect(points.single.name, '写出先序序列');
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
