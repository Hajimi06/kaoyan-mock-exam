import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/generation_service.dart';
import 'package:mock_exam/src/services/knowledge_tree_builder.dart';
import 'package:mock_exam/src/services/llm_client.dart';
import 'package:mock_exam/src/services/material_parser.dart';
import 'package:mock_exam/src/services/question_matcher.dart';
import 'package:mock_exam/src/services/weight_calculator.dart';
import 'package:mock_exam/src/ui/providers.dart';

class _ScriptedLLM implements LLMClient {
  int _gen = 0;
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    if (systemPrompt.contains('分类树')) {
      return '{"modules":[{"name":"数据结构","chapters":[{"name":"线性表","knowledge_points":[{"name":"顺序表","syllabus":[{"requirement":"掌握","content":"顺序表定义与操作"}]},{"name":"链表","syllabus":[{"requirement":"掌握","content":"链表操作"}]}]}]}]}';
    }
    if (systemPrompt.contains('knowledge_point_id')) {
      return '{"knowledge_point_id":1}';
    }
    if (systemPrompt.contains('审核')) {
      return '{"pass":true,"issues":[]}';
    }
    return '{"stem":"测试题${++_gen}","options":["A","B","C","D"],"answer":0,"explanation":"解析","difficulty":"medium"}';
  }
}

void main() {
  test('完整流水线：导入大纲/真题 -> 匹配 -> 权重 -> 生成模拟卷', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedDefaultExam(db);
    final repo = DriftGenerationRepository(db);
    final llm = _ScriptedLLM();

    // 1. 大纲 -> 知识点树
    await KnowledgeTreeBuilder(
      llm: llm,
      repo: repo,
    ).build(examId: 1, syllabusText: '考试大纲');
    final kps = await repo.getAllKnowledgePoints(1);
    expect(kps, hasLength(2));

    // 2. 真题 -> 匹配
    final qs = parseQuestions(
      '1. 顺序表删除元素的时间复杂度？\nA. O(1)\nB. O(n)\nC. O(log n)\nD. O(n^2)\n答案：B\n解析：略',
      moduleId: 1,
    );
    expect(qs, hasLength(1));
    final matcher = QuestionMatcher(llm: llm);
    for (final q in qs) {
      final qid = await repo.insertQuestion(q);
      final kpId = await matcher.match(question: q, knowledgePoints: kps);
      await repo.updateQuestionKnowledgePoint(qid, kpId);
    }

    // 3. 频率 -> 权重
    final counts = await repo.getQuestionCountsByKnowledgePoint(1);
    expect(counts, isNotEmpty);
    final weights = computeWeights(counts);
    for (final e in weights.entries) {
      await repo.updateKnowledgePointWeight(e.key, e.value);
    }

    // 4. 生成模拟卷（默认 distribution 为空 -> 权重推导 40 题）
    final paperId = await GenerationService(
      repo: repo,
      llm: llm,
    ).generatePaper(examId: 1, title: '集成测试卷');
    final paperQs = await repo.getPaperQuestions(paperId);

    expect(paperQs.length, 40);
    expect(paperQs.every((q) => q.source == 'generated'), isTrue);
  });

  test('删除章节：级联删除知识点/考纲，并解除题目关联', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedDefaultExam(db);
    final repo = DriftGenerationRepository(db);

    final moduleId = await db
        .into(db.modules)
        .insert(ModulesCompanion.insert(examId: 1, name: 'M', orderIndex: 1));
    final chapterId = await repo.addChapter(moduleId, 'C');
    final kpId = await repo.addKnowledgePoint(chapterId, 'K');
    await db
        .into(db.syllabusItems)
        .insert(
          SyllabusItemsCompanion.insert(
            knowledgePointId: kpId,
            requirement: '掌握',
            content: 'c',
          ),
        );
    await repo.insertQuestion(
      QuestionData(
        moduleId: moduleId,
        chapterId: chapterId,
        knowledgePointId: kpId,
        stem: 's',
        options: ['a', 'b', 'c', 'd'],
        answerIndex: 0,
        explanation: '',
        source: 'real',
        difficulty: 'medium',
      ),
    );

    await repo.deleteChapter(chapterId);

    expect(await repo.getChapters(1), isEmpty);
    expect(await repo.getAllKnowledgePoints(1), isEmpty);
    expect(await repo.getSyllabusForExam(1), isEmpty);
    final qs = await repo.getAllQuestions(1);
    expect(qs, hasLength(1));
    expect(qs.first.knowledgePointId, isNull);
    expect(qs.first.chapterId, isNull);
  });

  test('v2→v9 增量迁移：保留旧数据并新增表/列', () async {
    final dir = Directory.systemTemp.createTempSync('drift_mig');
    final file = File('${dir.path}/test.sqlite');
    try {
      var db = AppDatabase.forTesting(NativeDatabase(file));
      await db
          .into(db.exams)
          .insert(
            ExamsCompanion.insert(
              name: '我的配置',
              questionTypes: '["单选"]',
              distribution: '{}',
              promptTemplate: 'x',
            ),
          );
      // 模拟旧库：删掉 v3 新增的表、v4 新增的列，并把 user_version 降到 2
      await db.customStatement('DROP TABLE outline_entries');
      await db.customStatement('DROP TABLE kp_group_items');
      await db.customStatement('DROP TABLE kp_groups');
      await db.customStatement('ALTER TABLE questions DROP COLUMN type');
      await db.customStatement('ALTER TABLE questions DROP COLUMN answer_json');
      await db.customStatement('ALTER TABLE questions DROP COLUMN images_json');
      await db.customStatement(
        'ALTER TABLE attempts DROP COLUMN user_answer_json',
      );
      await db.customStatement(
        'ALTER TABLE attempts DROP COLUMN grading_method',
      );
      await db.customStatement('ALTER TABLE material_docs DROP COLUMN exam_id');
      await db.customStatement(
        'ALTER TABLE user_configs DROP COLUMN supports_vision',
      );
      await db.customStatement(
        'ALTER TABLE user_configs DROP COLUMN image_config_json',
      );
      await db.customStatement(
        'ALTER TABLE questions DROP COLUMN syllabus_item_id',
      );
      await db.customStatement('ALTER TABLE syllabus_items DROP COLUMN weight');
      await db.customStatement('ALTER TABLE paper_questions DROP COLUMN points');
      await db.customStatement('PRAGMA user_version = 2');
      await db.close();

      db = AppDatabase.forTesting(NativeDatabase(file));
      final exams = await db.select(db.exams).get();
      expect(exams.map((e) => e.name), contains('我的配置'));
      // 新表已重建
      await db
          .into(db.kpGroups)
          .insert(
            KpGroupsCompanion.insert(
              examId: exams.first.id,
              name: 'g',
              fixedCount: 1,
              orderIndex: 1,
            ),
          );
      // 新列已加：能插入带题型/答案的题目并读回
      final qid = await db
          .into(db.questions)
          .insert(
            QuestionsCompanion.insert(
              moduleId: 1,
              stem: 's',
              optionsJson: '["A","B","C","D"]',
              answerIndex: 0,
              explanation: '',
              source: 'real',
              difficulty: 'medium',
              type: Value(kQuestionTypeMultiple),
              answerJson: Value('[0,2]'),
            ),
          );
      final q = await (db.select(
        db.questions,
      )..where((t) => t.id.equals(qid))).getSingle();
      expect(q.type, kQuestionTypeMultiple);
      expect(q.answerJson, '[0,2]');
      await db.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });

  test('配置名去重：新建/重命名冲突抛异常', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedDefaultExam(db);
    final repo = DriftGenerationRepository(db);

    await repo.createExam('自定义');
    expect(() => repo.createExam('自定义'), throwsStateError);
    expect(() => repo.renameExam(1, '自定义'), throwsStateError);
    // 重命名为自身（excludeId 生效）不冲突
    await repo.renameExam(1, '408计算机学科专业基础');
  });

  test('删除配置：级联删除其下所有数据', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedDefaultExam(db);
    final repo = DriftGenerationRepository(db);
    final examId = await repo.createExam('待删配置');

    final moduleId = await db
        .into(db.modules)
        .insert(
          ModulesCompanion.insert(examId: examId, name: 'M', orderIndex: 1),
        );
    final chapterId = await repo.addChapter(moduleId, 'C');
    final kpId = await repo.addKnowledgePoint(chapterId, 'K');
    await db
        .into(db.syllabusItems)
        .insert(
          SyllabusItemsCompanion.insert(
            knowledgePointId: kpId,
            requirement: '掌握',
            content: 'c',
          ),
        );
    final qid = await repo.insertQuestion(
      QuestionData(
        moduleId: moduleId,
        chapterId: chapterId,
        knowledgePointId: kpId,
        stem: 's',
        options: ['a', 'b', 'c', 'd'],
        answerIndex: 0,
        explanation: '',
        source: 'real',
        difficulty: 'medium',
      ),
    );
    final paperId = await repo.insertPaper(
      PaperData(examId: examId, title: 'p', status: 'done'),
    );
    await repo.insertPaperQuestion(paperId, qid, 1);
    await repo.insertAttempt(
      AttemptData(
        questionId: qid,
        paperId: paperId,
        userAnswer: 0,
        isCorrect: true,
        timeSpentMs: 100,
      ),
    );
    await repo.createGroup(examId, 'g', 1, [kpId]);

    await repo.deleteExam(examId);

    expect((await repo.getAllExams()).map((e) => e.id), [1]);
    expect(await repo.getModules(examId), isEmpty);
    expect(await repo.getChapters(examId), isEmpty);
    expect(await repo.getAllKnowledgePoints(examId), isEmpty);
    expect(await repo.getAllQuestions(examId), isEmpty);
    expect(await repo.getPapers(examId), isEmpty);
    expect(await repo.getGroups(examId), isEmpty);
  });
}
