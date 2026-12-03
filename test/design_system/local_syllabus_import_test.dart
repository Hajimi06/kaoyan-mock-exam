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
  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree) async {
    await super.insertKnowledgeTree(examId, tree);
    saved.complete();
  }
}

void main() {
  testWidgets(
    'provided file imports through the real UI and database without a model key',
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
      await tester.enterText(
        find.descendant(
          of: find.byType(SyllabusImportDialog),
          matching: find.byType(TextField),
        ),
        File('imports/2027-408-大纲导入.txt').readAsStringSync(),
      );
      await tester.tap(find.text('导入'));
      for (var i = 0; i < 100 && !repo.saved.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 1)),
        );
      }
      expect(repo.saved.isCompleted, true, reason: '等待实际数据库事务完成');
      await tester.pumpAndSettle();
      expect(find.byType(SyllabusImportDialog), findsNothing);
      expect(await repo.getModules(1), hasLength(4));
      expect(await repo.getChapters(1), hasLength(24));
      expect(await repo.getAllKnowledgePoints(1), hasLength(207));
      await tester.pumpWidget(const SizedBox());
    },
  );
}
