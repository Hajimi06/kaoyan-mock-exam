import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/data/outline_repository.dart';
import 'package:mock_exam/src/models/models.dart';

void main() {
  test(
    'forest moves preserve topic IDs, weights, questions and attempts',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final legacy = DriftGenerationRepository(db);
      final exam = await legacy.createExam('课程');
      final repo = OutlineRepository(db, exam);
      final book = await repo.addBook('第一本');
      final other = await repo.addBook('第二本');
      final a = await repo.addNode(book.id, '第一章', knowledge: false);
      final b = await repo.addNode(book.id, '第二章', knowledge: false);
      final k = await repo.addNode(a.id, '考点', knowledge: true);
      await legacy.updateKnowledgePointWeight(k.entityId, 3);
      final q = await legacy.insertQuestion(
        QuestionData(
          moduleId: book.entityId,
          chapterId: a.entityId,
          knowledgePointId: k.entityId,
          stem: '题',
          options: ['a', 'b', 'c', 'd'],
          answerIndex: 0,
          explanation: '',
          source: 'real',
          difficulty: 'easy',
        ),
      );
      await legacy.insertAttempt(
        AttemptData(
          questionId: q,
          userAnswer: 0,
          isCorrect: true,
          timeSpentMs: 1,
        ),
      );
      await repo.demote(b.id);
      expect(
        (await repo.load()).firstWhere((n) => n.id == b.id).parentId,
        a.id,
      );
      await repo.promote(b.id);
      expect(
        (await repo.load()).firstWhere((n) => n.id == b.id).parentId,
        book.id,
      );
      await repo.move(k.id, other.id);
      final questions = await legacy.getAllQuestions(exam);
      expect(questions.single.moduleId, other.entityId);
      expect(questions.single.knowledgePointId, k.entityId);
      expect(
        (await legacy.getKnowledgePoints(other.entityId)).single.weight,
        3,
      );
      expect(await db.select(db.attempts).get(), hasLength(1));
      await expectLater(repo.move(book.id, k.id), throwsStateError);
      await repo.deleteKeepingChildren(k.id);
      expect(
        (await legacy.getAllQuestions(exam)).single.knowledgePointId,
        isNull,
      );
      expect(await db.select(db.attempts).get(), hasLength(1));
    },
  );
  test(
    'delete heading promotes children; deleting a topic keeps question history',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final legacy = DriftGenerationRepository(db);
      final exam = await legacy.createExam('课程');
      final repo = OutlineRepository(db, exam);
      final root = await repo.addBook('书');
      final h = await repo.addNode(root.id, '标题', knowledge: false);
      final k = await repo.addNode(h.id, '点', knowledge: true);
      await repo.deleteKeepingChildren(h.id);
      final nodes = await repo.load();
      expect(nodes.firstWhere((n) => n.id == k.id).parentId, root.id);
      expect((await legacy.getAllKnowledgePoints(exam)).single.id, k.entityId);
      await expectLater(repo.deleteKeepingChildren(root.id), throwsStateError);
      await repo.deleteKeepingChildren(k.id);
      await repo.deleteKeepingChildren(root.id);
      expect(await repo.load(), isEmpty);
    },
  );
  test(
    'copy preserves arbitrary topology and deletion remains scoped',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final legacy = DriftGenerationRepository(db);
      final exam = await legacy.createExam('source');
      final repo = OutlineRepository(db, exam);
      final book = await repo.addBook('book');
      final a = await repo.addNode(book.id, 'a', knowledge: false);
      final b = await repo.addNode(a.id, 'b', knowledge: true);
      final c = await repo.addNode(b.id, 'c', knowledge: false);
      await expectLater(repo.move(a.id, c.id), throwsStateError);
      final otherExam = await legacy.createExam('other');
      final other = await OutlineRepository(db, otherExam).addBook('other');
      await expectLater(repo.move(a.id, other.id), throwsStateError);
      final clone = await legacy.copyExam(exam, 'clone');
      final copied = await OutlineRepository(db, clone).load();
      final copyB = copied.firstWhere((n) => n.name == 'b');
      final copyC = copied.firstWhere((n) => n.name == 'c');
      expect(copyC.parentId, copyB.id);
      expect(copyB.entityId, isNot(b.entityId));
      await legacy.deleteExam(exam);
      expect((await OutlineRepository(db, clone).load()).length, 4);
      expect((await OutlineRepository(db, otherExam).load()).length, 1);
    },
  );
  test(
    'version 8 migration seeds editable forest without changing entity IDs',
    () async {
      final dir = await Directory.systemTemp.createTemp('outline-migration-');
      final file = File('${dir.path}/app.sqlite');
      var db = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(() async {
        await db.close();
        await dir.delete(recursive: true);
      });
      final legacy = DriftGenerationRepository(db);
      final exam = await legacy.createExam('legacy');
      final old = OutlineRepository(db, exam);
      final book = await old.addBook('book');
      final heading = await old.addNode(book.id, 'heading', knowledge: false);
      final topic = await old.addNode(heading.id, 'topic', knowledge: true);
      await db.customStatement('DROP TABLE outline_entries');
      await db.customStatement(
        'ALTER TABLE questions DROP COLUMN syllabus_item_id',
      );
      await db.customStatement('ALTER TABLE syllabus_items DROP COLUMN weight');
      await db.customStatement('ALTER TABLE paper_questions DROP COLUMN points');
      await db.customStatement('PRAGMA user_version = 8');
      await db.close();
      db = AppDatabase.forTesting(NativeDatabase(file));
      final migrated = OutlineRepository(db, exam);
      final nodes = await migrated.load();
      expect(
        nodes.map((n) => n.name),
        containsAll(['book', 'heading', 'topic']),
      );
      final preserved = nodes.singleWhere((n) => n.knowledge);
      expect(preserved.entityId, topic.entityId);
      await migrated.promote(preserved.id);
      final updated = await migrated.load();
      expect(
        updated.singleWhere((n) => n.knowledge).parentId,
        updated.singleWhere((n) => n.book).id,
      );
    },
  );
  test(
    'delete subject removes its entire branch and question dependencies only',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final legacy = DriftGenerationRepository(db);
      final exam = await legacy.createExam('course');
      final repo = OutlineRepository(db, exam);
      final root = await repo.addBook('subject');
      await db.customStatement('PRAGMA foreign_keys = ON');
      final other = await repo.addBook('keep');
      final heading = await repo.addNode(root.id, 'heading', knowledge: false);
      final topic = await repo.addNode(heading.id, 'topic', knowledge: true);
      await repo.addNode(topic.id, 'nested', knowledge: false);
      final q = await legacy.insertQuestion(
        QuestionData(
          moduleId: root.entityId,
          knowledgePointId: topic.entityId,
          chapterId: heading.entityId,
          stem: 'q',
          options: ['a', 'b', 'c', 'd'],
          answerIndex: 0,
          explanation: '',
          source: 'real',
          difficulty: 'easy',
        ),
      );
      await legacy.insertAttempt(
        AttemptData(
          questionId: q,
          userAnswer: 0,
          isCorrect: true,
          timeSpentMs: 1,
        ),
      );
      await repo.deleteSubject(root.id);
      expect((await repo.load()).single.id, other.id);
      expect(await legacy.getAllQuestions(exam), isEmpty);
      expect(await db.select(db.attempts).get(), isEmpty);
      expect(await legacy.getAllKnowledgePoints(exam), isEmpty);
      expect(await legacy.getChapters(exam), isEmpty);
      await expectLater(repo.deleteSubject(heading.id), throwsStateError);
    },
  );
}
