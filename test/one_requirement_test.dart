import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/data/outline_repository.dart';
import 'package:mock_exam/src/data/requirement_repository.dart';
import 'package:mock_exam/src/models/models.dart';

void main() {
  test('one point has one requirement and editing synchronizes its single displayed content', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftGenerationRepository(db);
    final exam = await repo.createExam('course');
    final forest = OutlineRepository(db, exam);
    final book = await forest.addBook('subject');
    final point = await forest.addNode(book.id, 'name', knowledge: true);
    final req = RequirementRepository(db, exam);
    final id = await req.add(point.entityId, 'content', weight: 3);
    await expectLater(req.add(point.entityId, 'another'), throwsStateError);
    await req.update(id, 'updated', requirement: '掌握', weight: 2);
    expect(
      (await forest.load()).singleWhere((n) => n.knowledge).name,
      'updated',
    );
    expect((await req.load()).single.content, 'updated');
  });
  test('v10 split preserves requirement IDs, weights, explicit question labels and fixed-group scope', () async {
    final dir = await Directory.systemTemp.createTemp('one-requirement-');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });
    final repo = DriftGenerationRepository(db);
    final exam = await repo.createExam('course');
    final forest = OutlineRepository(db, exam);
    final book = await forest.addBook('subject');
    final point = await forest.addNode(book.id, 'old title', knowledge: true);
    await db.customStatement(
      'DROP INDEX IF EXISTS syllabus_items_one_per_point',
    );
    await db.customStatement(
      "INSERT INTO syllabus_items(knowledge_point_id,requirement,content,weight) VALUES(?, '掌握','A',3)",
      [point.entityId],
    );
    await db.customStatement(
      "INSERT INTO syllabus_items(knowledge_point_id,requirement,content,weight) VALUES(?, '了解','B',1)",
      [point.entityId],
    );
    final before = await repo.getSyllabus(point.entityId);
    await repo.createGroup(exam, 'group', 2, [point.entityId]);
    final q = await repo.insertQuestion(
      QuestionData(
        moduleId: book.entityId,
        knowledgePointId: point.entityId,
        syllabusItemId: before.last.id,
        stem: 'q',
        options: ['a', 'b', 'c', 'd'],
        answerIndex: 0,
        explanation: '',
        source: 'real',
        difficulty: 'easy',
      ),
    );
    await repo.insertAttempt(
      AttemptData(
        questionId: q,
        userAnswer: 0,
        isCorrect: true,
        timeSpentMs: 1,
      ),
    );
    await db.customStatement('ALTER TABLE paper_questions DROP COLUMN points');
    await db.customStatement('PRAGMA user_version = 10');
    await db.close();
    db = AppDatabase.forTesting(NativeDatabase(file));
    final migrated = DriftGenerationRepository(db);
    final items = await migrated.getRequirements(exam);
    expect(items.map((s) => s.id), unorderedEquals(before.map((s) => s.id)));
    expect(items.map((s) => s.knowledgePointId).toSet(), hasLength(2));
    expect(items.map((s) => s.weight), unorderedEquals([3, 1]));
    expect(items.every((s) => s.content == s.knowledgePointName), isTrue);
    expect(
      (await migrated.getAllQuestions(exam)).single.knowledgePointId,
      items.singleWhere((s) => s.content == 'B').knowledgePointId,
    );
    expect(
      (await migrated.getGroups(exam)).single.knowledgePointIds.toSet(),
      items.map((s) => s.knowledgePointId).toSet(),
    );
    expect(await db.select(db.attempts).get(), hasLength(1));
  });
  test(
    'import produces a distinct point for every independent requirement',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftGenerationRepository(db);
      final exam = await repo.createExam('import');
      await repo.insertKnowledgeTree(
        exam,
        KnowledgeTreeData([
          KtModule('subject', [
            KtChapter('chapter', [
              KtKnowledgePoint('old category', [
                KtSyllabusItem('掌握', 'A'),
                KtSyllabusItem('了解', 'B'),
              ]),
            ]),
          ]),
        ]),
      );
      final items = await repo.getRequirements(exam);
      expect(items, hasLength(2));
      expect(items.map((s) => s.knowledgePointId).toSet(), hasLength(2));
      expect(items.every((s) => s.content == s.knowledgePointName), isTrue);
    },
  );
}
