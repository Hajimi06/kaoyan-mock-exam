import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/data/outline_repository.dart';
import 'package:mock_exam/src/data/requirement_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/generation_service.dart';
import 'package:mock_exam/src/services/llm_client.dart';

class RecordingLLM implements LLMClient {
  final generation = <String>[], reviews = <String>[];
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    if (systemPrompt.contains('审核')) {
      reviews.add(userPrompt);
      return '{"pass":true,"issues":[]}';
    }
    generation.add(userPrompt);
    return '{"stem":"题${generation.length}","options":["a","b","c","d"],"answer":0,"explanation":"解释","difficulty":"medium"}';
  }
}

void main() {
  test('reset sets every requirement in the current configuration to one', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftGenerationRepository(db);

    Future<RequirementRepository> seed(String name) async {
      final exam = await repo.createExam(name);
      final forest = OutlineRepository(db, exam);
      final requirements = RequirementRepository(db, exam);
      for (final weight in [0.0, 4.5]) {
        final root = await forest.addBook('科目 $weight');
        final point = await forest.addNode(
          root.id,
          '考点 $weight',
          knowledge: true,
        );
        await requirements.add(point.entityId, '要求 $weight', weight: weight);
      }
      return requirements;
    }

    final current = await seed('当前配置');
    final other = await seed('另一套配置');
    await current.resetWeights();
    expect((await current.load()).map((item) => item.weight), [1, 1]);
    expect((await other.load()).map((item) => item.weight), [0, 4.5]);
  });

  test(
    'paper numbering follows reordered outline branches across subjects',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftGenerationRepository(db);
      final exam = await repo.createExam('考纲顺序');
      final forest = OutlineRepository(db, exam);
      final requirements = RequirementRepository(db, exam);
      final first = await forest.addBook('科目一');
      final second = await forest.addBook('科目二');
      final early = await forest.addNode(first.id, '目录甲', knowledge: false);
      final late = await forest.addNode(first.id, '目录乙', knowledge: false);
      final a = await forest.addNode(early.id, '甲', knowledge: true);
      final b = await forest.addNode(late.id, '乙', knowledge: true);
      final c = await forest.addNode(second.id, '丙', knowledge: true);
      final aId = await requirements.add(a.entityId, '甲考点');
      final bId = await requirements.add(b.entityId, '乙考点');
      final cId = await requirements.add(c.entityId, '丙考点');
      await forest.reorder(late.id, -1);
      await repo.createGroup(exam, '固定选甲', 1, [a.entityId]);
      final ids = await GenerationService(
        repo: repo,
        llm: RecordingLLM(),
      ).generatePapers(examId: exam, title: '考纲顺序', totalQuestions: 3);
      final paper = await repo.getPaperQuestions(ids.single);
      expect(paper.map((question) => question.syllabusItemId), [bId, aId, cId]);
    },
  );

  test('generation sends only chosen requirement and complete moved path; copy/delete preserve links', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftGenerationRepository(db);
    final exam = await repo.createExam('course');
    final forest = OutlineRepository(db, exam);
    final root = await forest.addBook('subject');
    final heading = await forest.addNode(root.id, 'chapter', knowledge: false);
    final nested = await forest.addNode(heading.id, 'nested', knowledge: false);
    final topic = await forest.addNode(nested.id, 'topic', knowledge: true);
    final req = RequirementRepository(db, exam);
    final wanted = await req.add(
      topic.entityId,
      'required-A',
      requirement: '掌握',
      weight: 3,
    );
    final excluded = await forest.addNode(
      nested.id,
      'excluded',
      knowledge: true,
    );
    await req.add(excluded.entityId, 'excluded-B', weight: 9);
    final llm = RecordingLLM();
    final ids = await GenerationService(repo: repo, llm: llm, random: Random(1))
        .generatePapers(
          examId: exam,
          title: 'paper',
          totalQuestions: 1,
          selectedRequirementIds: {wanted},
          questionTypePoints: {kQuestionTypeSingle: 4},
        );
    final q = (await repo.getPaperQuestions(ids.single)).single;
    expect(q.paperPoints, 4);
    expect(q.syllabusItemId, wanted);
    expect(q.knowledgePointId, topic.entityId);
    expect(q.chapterId, nested.entityId);
    for (final prompt in [...llm.generation, ...llm.reviews]) {
      expect(prompt, contains('subject → chapter → nested → required-A'));
      expect(prompt, contains('required-A'));
      expect(prompt, isNot(contains('excluded-B')));
    }
    final real = await repo.insertQuestion(
      QuestionData(
        moduleId: root.entityId,
        chapterId: nested.entityId,
        knowledgePointId: topic.entityId,
        syllabusItemId: wanted,
        stem: 'real',
        options: ['a', 'b', 'c', 'd'],
        answerIndex: 0,
        explanation: '',
        source: 'real',
        difficulty: 'easy',
      ),
    );
    await repo.insertAttempt(
      AttemptData(
        questionId: real,
        userAnswer: 0,
        isCorrect: true,
        timeSpentMs: 1,
      ),
    );
    final clone = await repo.copyExam(exam, 'clone');
    final copied = (await repo.getAllQuestions(clone)).single;
    final clonedRequirements = await repo.getRequirements(clone);
    expect(
      copied.syllabusItemId,
      clonedRequirements.singleWhere((s) => s.content == 'required-A').id,
    );
    expect(
      clonedRequirements.singleWhere((s) => s.content == 'required-A').weight,
      3,
    );
    final other = await forest.addBook('other');
    await forest.move(topic.id, other.id);
    expect(
      (await req.load()).singleWhere((s) => s.id == wanted).path,
      'other → required-A',
    );
    await db.customStatement('PRAGMA foreign_keys = ON');
    await req.delete(wanted);
    expect(
      (await repo.getAllQuestions(exam)).every((q) => q.syllabusItemId == null),
      isTrue,
    );
    expect(await db.select(db.attempts).get(), hasLength(1));
  });
  test('v9 migration splits legacy weights and only infers unambiguous question labels', () async {
    final dir = await Directory.systemTemp.createTemp(
      'requirements-migration-',
    );
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });
    var repo = DriftGenerationRepository(db);
    final exam = await repo.createExam('old');
    final forest = OutlineRepository(db, exam);
    final root = await forest.addBook('subject');
    final a = await forest.addNode(root.id, 'topic', knowledge: true);
    final b = await forest.addNode(root.id, 'empty', knowledge: true);
    await repo.updateKnowledgePointWeight(a.entityId, 6);
    await repo.updateKnowledgePointWeight(b.entityId, 2);
    final req = RequirementRepository(db, exam);
    final first = await req.add(a.entityId, 'A');
    await db.customStatement('DROP INDEX syllabus_items_one_per_point');
    await db.customStatement(
      "INSERT INTO syllabus_items(knowledge_point_id,requirement,content,weight) VALUES(?, '了解','B',1)",
      [a.entityId],
    );
    for (final topic in [a, b]) {
      await repo.insertQuestion(
        QuestionData(
          moduleId: root.entityId,
          knowledgePointId: topic.entityId,
          stem: topic.name,
          options: ['a', 'b', 'c', 'd'],
          answerIndex: 0,
          explanation: '',
          source: 'real',
          difficulty: 'easy',
        ),
      );
    }
    await db.customStatement(
      'ALTER TABLE questions DROP COLUMN syllabus_item_id',
    );
    await db.customStatement('ALTER TABLE syllabus_items DROP COLUMN weight');
    await db.customStatement('ALTER TABLE paper_questions DROP COLUMN points');
    await db.customStatement('PRAGMA user_version = 9');
    await db.close();
    db = AppDatabase.forTesting(NativeDatabase(file));
    repo = DriftGenerationRepository(db);
    final items = await repo.getRequirements(exam);
    expect(items.singleWhere((s) => s.id == first).weight, 3);
    expect(
      items
          .where((s) => s.content == 'A' || s.content == 'B')
          .map((s) => s.weight),
      everyElement(3),
    );
    final fallback = items.singleWhere((s) => s.knowledgePointId == b.entityId);
    expect(fallback.content, 'empty');
    expect(fallback.requirement, '未标注');
    expect(fallback.weight, 2);
    final questions = await repo.getAllQuestions(exam);
    expect(
      questions.singleWhere((q) => q.stem == a.name).syllabusItemId,
      isNull,
    );
    expect(
      questions
          .singleWhere((q) => q.knowledgePointId == b.entityId)
          .syllabusItemId,
      fallback.id,
    );
  });
  test('frequency and assignments use individual requirements and reject another configuration', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftGenerationRepository(db);
    final exam = await repo.createExam('main');
    final forest = OutlineRepository(db, exam);
    final root = await forest.addBook('subject');
    final topic = await forest.addNode(root.id, 'topic', knowledge: true);
    final req = RequirementRepository(db, exam);
    final sibling = await forest.addNode(root.id, 'sibling', knowledge: true);
    final secondRoot = await forest.addBook('second subject');
    final secondTopic = await forest.addNode(
      secondRoot.id,
      'second topic',
      knowledge: true,
    );
    final a = await req.add(topic.entityId, 'A', weight: 9),
        b = await req.add(sibling.entityId, 'B', weight: 8),
        c = await req.add(secondTopic.entityId, 'C', weight: 7);
    final question = await repo.insertQuestion(
      QuestionData(
        moduleId: root.entityId,
        stem: 'real',
        options: ['a', 'b', 'c', 'd'],
        answerIndex: 0,
        explanation: '',
        source: 'real',
        difficulty: 'easy',
      ),
    );
    await req.assignQuestion(question, b);
    final secondQuestion = await repo.insertQuestion(
      QuestionData(
        moduleId: secondRoot.entityId,
        stem: 'another real question',
        options: ['a', 'b', 'c', 'd'],
        answerIndex: 0,
        explanation: '',
        source: 'real',
        difficulty: 'easy',
      ),
    );
    await req.assignQuestion(secondQuestion, c);
    await req.useRealQuestionFrequency();
    final items = await req.load();
    expect(items.singleWhere((s) => s.id == a).weight, 0.5);
    expect(items.singleWhere((s) => s.id == b).weight, 1.5);
    expect(items.singleWhere((s) => s.id == c).weight, 1.5);
    final another = await repo.createExam('another');
    final foreign = RequirementRepository(db, another);
    await expectLater(foreign.assignQuestion(question, b), throwsStateError);
    await expectLater(
      foreign.update(a, 'changed', requirement: '掌握', weight: 2),
      throwsStateError,
    );
    await expectLater(
      req.update(a, 'A', requirement: '掌握', weight: double.nan),
      throwsArgumentError,
    );
  });
}
