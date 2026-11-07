import 'dart:convert';
import 'package:drift/drift.dart';
import '../models/models.dart';
import 'database.dart';

abstract class GenerationRepository {
  Future<ExamConfig> getExamConfig(int examId);
  Future<List<ModuleInfo>> getModules(int examId);
  Future<List<KnowledgePointInfo>> getKnowledgePoints(int moduleId);
  Future<List<KnowledgePointInfo>> getAllKnowledgePoints(int examId);
  Future<List<SyllabusItemInfo>> getSyllabus(int knowledgePointId);
  Future<List<QuestionData>> getRealQuestions(int knowledgePointId, {int limit = 2});
  Future<List<QuestionData>> getQuestionsWithoutKnowledgePoint(int examId);

  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree);
  Future<int> insertQuestion(QuestionData q);
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId);
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId);
  Future<void> updateKnowledgePointWeight(int kpId, double weight);

  Future<int> insertPaper(PaperData p);
  Future<void> insertPaperQuestion(int paperId, int questionId, int orderIndex);
  Future<List<QuestionData>> getPaperQuestions(int paperId);
  Future<void> insertAttempt(AttemptData a);
  Future<List<QuestionData>> getWrongQuestions();
  Future<List<KpAccuracy>> getKnowledgePointAccuracy(int examId);
  Future<List<ChapterInfo>> getChapters(int examId);
  Future<int> addKnowledgePoint(int chapterId, String name);
  Future<void> renameKnowledgePoint(int kpId, String name);
  Future<void> deleteKnowledgePoint(int kpId);
  Future<List<QuestionData>> getAllQuestions(int examId);
  Future<void> deleteQuestion(int questionId);
  Future<int> insertMaterial(String title, String rawText);
  Future<List<String>> getAllMaterialTexts();
  Future<List<ExamConfig>> getAllExams();
  Future<int> createExam(String name);
  Future<void> renameExam(int examId, String name);
  Future<int> copyExam(int sourceId, String newName);
  Future<ApiConfig> getApiConfig();
  Future<void> saveApiConfig(ApiConfig config);
}

class DriftGenerationRepository implements GenerationRepository {
  final AppDatabase db;
  DriftGenerationRepository(this.db);

  @override
  Future<ExamConfig> getExamConfig(int examId) async {
    final r = await (db.select(db.exams)..where((t) => t.id.equals(examId))).getSingle();
    return ExamConfig.fromRow({
      'id': r.id, 'name': r.name,
      'questionTypes': r.questionTypes, 'distribution': r.distribution,
      'promptTemplate': r.promptTemplate,
    });
  }

  @override
  Future<List<ModuleInfo>> getModules(int examId) async {
    final rows = await (db.select(db.modules)
          ..where((t) => t.examId.equals(examId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();
    return rows.map((r) => ModuleInfo(id: r.id, name: r.name, orderIndex: r.orderIndex)).toList();
  }

  @override
  Future<List<KnowledgePointInfo>> getKnowledgePoints(int moduleId) async {
    final rows = await (db.select(db.knowledgePoints).join([
      innerJoin(db.chapters, db.chapters.id.equalsExp(db.knowledgePoints.chapterId)),
    ])..where(db.chapters.moduleId.equals(moduleId)))
        .get();
    return rows.map((r) {
      final k = r.readTable(db.knowledgePoints);
      return KnowledgePointInfo(id: k.id, chapterId: k.chapterId, name: k.name, weight: k.weight);
    }).toList();
  }

  @override
  Future<List<KnowledgePointInfo>> getAllKnowledgePoints(int examId) async {
    final rows = await (db.select(db.knowledgePoints).join([
      innerJoin(db.chapters, db.chapters.id.equalsExp(db.knowledgePoints.chapterId)),
      innerJoin(db.modules, db.modules.id.equalsExp(db.chapters.moduleId)),
    ])..where(db.modules.examId.equals(examId)))
        .get();
    return rows.map((r) {
      final k = r.readTable(db.knowledgePoints);
      return KnowledgePointInfo(id: k.id, chapterId: k.chapterId, name: k.name, weight: k.weight);
    }).toList();
  }

  @override
  Future<List<SyllabusItemInfo>> getSyllabus(int knowledgePointId) async {
    final rows = await (db.select(db.syllabusItems)
          ..where((t) => t.knowledgePointId.equals(knowledgePointId)))
        .get();
    return rows.map((r) => SyllabusItemInfo(
        id: r.id, knowledgePointId: r.knowledgePointId,
        requirement: r.requirement, content: r.content)).toList();
  }

  @override
  Future<List<QuestionData>> getRealQuestions(int knowledgePointId, {int limit = 2}) async {
    final rows = await (db.select(db.questions)
          ..where((t) => t.knowledgePointId.equals(knowledgePointId) & t.source.equals('real'))
          ..limit(limit))
        .get();
    return rows.map(_toQuestion).toList();
  }

  @override
  Future<List<QuestionData>> getQuestionsWithoutKnowledgePoint(int examId) async {
    final rows = await (db.select(db.questions).join([
      innerJoin(db.modules, db.modules.id.equalsExp(db.questions.moduleId)),
    ])..where(db.questions.knowledgePointId.isNull() & db.modules.examId.equals(examId)))
        .get();
    return rows.map((r) => _toQuestion(r.readTable(db.questions))).toList();
  }

  @override
  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree) async {
    await db.transaction(() async {
      var mOrder = 1;
      for (final m in tree.modules) {
        final moduleId = await db.into(db.modules).insert(
            ModulesCompanion.insert(examId: examId, name: m.name, orderIndex: mOrder++));
        var cOrder = 1;
        for (final c in m.chapters) {
          final chapterId = await db.into(db.chapters).insert(
              ChaptersCompanion.insert(moduleId: moduleId, name: c.name, orderIndex: cOrder++));
          for (final k in c.knowledgePoints) {
            final kpId = await db.into(db.knowledgePoints).insert(
                KnowledgePointsCompanion.insert(chapterId: chapterId, name: k.name, weight: const Value(1.0)));
            for (final s in k.syllabus) {
              await db.into(db.syllabusItems).insert(SyllabusItemsCompanion.insert(
                  knowledgePointId: kpId, requirement: s.requirement, content: s.content));
            }
          }
        }
      }
    });
  }

  @override
  Future<int> insertQuestion(QuestionData q) async {
    return db.into(db.questions).insert(QuestionsCompanion.insert(
      moduleId: q.moduleId,
      chapterId: Value(q.chapterId),
      knowledgePointId: Value(q.knowledgePointId),
      stem: q.stem,
      optionsJson: jsonEncode(q.options),
      answerIndex: q.answerIndex,
      explanation: q.explanation,
      source: q.source,
      difficulty: q.difficulty,
      hasFigure: Value(q.hasFigure),
    ));
  }

  @override
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId) async {
    await (db.update(db.questions)..where((t) => t.id.equals(questionId)))
        .write(QuestionsCompanion(knowledgePointId: Value(kpId)));
  }

  @override
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId) async {
    final rows = await (db.select(db.questions).join([
      innerJoin(db.modules, db.modules.id.equalsExp(db.questions.moduleId)),
    ])..where(db.questions.source.equals('real') & db.modules.examId.equals(examId)))
        .get();
    final map = <int, int>{};
    for (final r in rows) {
      final q = r.readTable(db.questions);
      final kp = q.knowledgePointId;
      if (kp != null) map[kp] = (map[kp] ?? 0) + 1;
    }
    return map;
  }

  @override
  Future<void> updateKnowledgePointWeight(int kpId, double weight) async {
    await (db.update(db.knowledgePoints)..where((t) => t.id.equals(kpId)))
        .write(KnowledgePointsCompanion(weight: Value(weight)));
  }

  @override
  Future<int> insertPaper(PaperData p) async {
    return db.into(db.papers).insert(PapersCompanion.insert(
      examId: p.examId, title: p.title, createdAt: DateTime.now(), status: p.status));
  }

  @override
  Future<void> insertPaperQuestion(int paperId, int questionId, int orderIndex) async {
    await db.into(db.paperQuestions).insert(PaperQuestionsCompanion.insert(
      paperId: paperId, questionId: questionId, orderIndex: orderIndex));
  }

  @override
  Future<List<QuestionData>> getPaperQuestions(int paperId) async {
    final rows = await (db.select(db.paperQuestions).join([
      innerJoin(db.questions, db.questions.id.equalsExp(db.paperQuestions.questionId)),
    ])
          ..where(db.paperQuestions.paperId.equals(paperId))
          ..orderBy([OrderingTerm.asc(db.paperQuestions.orderIndex)]))
        .get();
    return rows.map((r) => _toQuestion(r.readTable(db.questions))).toList();
  }

  @override
  Future<void> insertAttempt(AttemptData a) async {
    await db.into(db.attempts).insert(AttemptsCompanion.insert(
          questionId: a.questionId,
          paperId: Value(a.paperId),
          userAnswer: a.userAnswer,
          isCorrect: a.isCorrect,
          timeSpentMs: a.timeSpentMs,
          createdAt: DateTime.now(),
        ));
  }

  @override
  Future<List<QuestionData>> getWrongQuestions() async {
    final rows = await (db.select(db.attempts).join([
      innerJoin(db.questions, db.questions.id.equalsExp(db.attempts.questionId)),
    ])
          ..where(db.attempts.isCorrect.equals(false))
          ..orderBy([OrderingTerm.desc(db.attempts.createdAt)]))
        .get();
    final seen = <int>{};
    final result = <QuestionData>[];
    for (final r in rows) {
      final q = _toQuestion(r.readTable(db.questions));
      if (seen.add(q.id!)) result.add(q);
    }
    return result;
  }

  @override
  Future<List<KpAccuracy>> getKnowledgePointAccuracy(int examId) async {
    final rows = await (db.select(db.attempts).join([
      innerJoin(db.questions, db.questions.id.equalsExp(db.attempts.questionId)),
      innerJoin(db.modules, db.modules.id.equalsExp(db.questions.moduleId)),
    ])..where(db.modules.examId.equals(examId)))
        .get();
    final kps = await getAllKnowledgePoints(examId);
    final nameOf = {for (final k in kps) k.id: k.name};

    final stats = <int, _KpStat>{};
    for (final r in rows) {
      final q = r.readTable(db.questions);
      final kpId = q.knowledgePointId;
      if (kpId == null) continue;
      final a = r.readTable(db.attempts);
      final s = stats.putIfAbsent(kpId, () => _KpStat(nameOf[kpId] ?? '未命名'));
      s.total++;
      if (a.isCorrect) s.correct++;
    }
    return stats.entries
        .map((e) => KpAccuracy(
              knowledgePointId: e.key,
              knowledgePointName: e.value.name,
              total: e.value.total,
              correct: e.value.correct,
            ))
        .toList();
  }

  @override
  Future<List<ChapterInfo>> getChapters(int examId) async {
    final rows = await (db.select(db.chapters).join([
      innerJoin(db.modules, db.modules.id.equalsExp(db.chapters.moduleId)),
    ])
          ..where(db.modules.examId.equals(examId))
          ..orderBy([OrderingTerm.asc(db.chapters.orderIndex)]))
        .get();
    return rows.map((r) {
      final c = r.readTable(db.chapters);
      return ChapterInfo(id: c.id, moduleId: c.moduleId, name: c.name, orderIndex: c.orderIndex);
    }).toList();
  }

  @override
  Future<int> addKnowledgePoint(int chapterId, String name) async {
    return db.into(db.knowledgePoints).insert(KnowledgePointsCompanion.insert(
        chapterId: chapterId, name: name, weight: const Value(1.0)));
  }

  @override
  Future<void> renameKnowledgePoint(int kpId, String name) async {
    await (db.update(db.knowledgePoints)..where((t) => t.id.equals(kpId)))
        .write(KnowledgePointsCompanion(name: Value(name)));
  }

  @override
  Future<void> deleteKnowledgePoint(int kpId) async {
    await (db.delete(db.knowledgePoints)..where((t) => t.id.equals(kpId))).go();
  }

  @override
  Future<List<QuestionData>> getAllQuestions(int examId) async {
    final rows = await (db.select(db.questions).join([
      innerJoin(db.modules, db.modules.id.equalsExp(db.questions.moduleId)),
    ])
          ..where(db.modules.examId.equals(examId))
          ..orderBy([OrderingTerm.desc(db.questions.id)]))
        .get();
    return rows.map((r) => _toQuestion(r.readTable(db.questions))).toList();
  }

  @override
  Future<void> deleteQuestion(int questionId) async {
    await (db.delete(db.questions)..where((t) => t.id.equals(questionId))).go();
  }

  @override
  Future<int> insertMaterial(String title, String rawText) async {
    return db.into(db.materialDocs).insert(MaterialDocsCompanion.insert(
          title: title,
          rawText: rawText,
          parsedStatus: 'raw',
        ));
  }

  @override
  Future<List<String>> getAllMaterialTexts() async {
    final rows = await (db.select(db.materialDocs)..where((t) => t.parsedStatus.equals('raw'))).get();
    return rows.map((r) => r.rawText).toList();
  }

  @override
  Future<List<ExamConfig>> getAllExams() async {
    final rows = await (db.select(db.exams)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return rows.map((r) => ExamConfig.fromRow({
          'id': r.id, 'name': r.name,
          'questionTypes': r.questionTypes, 'distribution': r.distribution,
          'promptTemplate': r.promptTemplate,
        })).toList();
  }

  @override
  Future<int> createExam(String name) async {
    return db.into(db.exams).insert(ExamsCompanion.insert(
          name: name,
          questionTypes: '["单选"]',
          distribution: '{}',
          promptTemplate: defaultPromptTemplate,
        ));
  }

  @override
  Future<void> renameExam(int examId, String name) async {
    await (db.update(db.exams)..where((t) => t.id.equals(examId)))
        .write(ExamsCompanion(name: Value(name)));
  }

  @override
  Future<int> copyExam(int sourceId, String newName) async {
    final src = await getExamConfig(sourceId);
    final newId = await db.into(db.exams).insert(ExamsCompanion.insert(
          name: newName,
          questionTypes: jsonEncode(src.questionTypes),
          distribution: jsonEncode(src.distribution),
          promptTemplate: src.promptTemplate,
        ));

    final moduleIdMap = <int, int>{};
    for (final m in await getModules(sourceId)) {
      final newMid = await db.into(db.modules).insert(
          ModulesCompanion.insert(examId: newId, name: m.name, orderIndex: m.orderIndex));
      moduleIdMap[m.id] = newMid;
    }

    final chapterIdMap = <int, int>{};
    for (final c in await getChapters(sourceId)) {
      final newCid = await db.into(db.chapters).insert(ChaptersCompanion.insert(
          moduleId: moduleIdMap[c.moduleId]!, name: c.name, orderIndex: c.orderIndex));
      chapterIdMap[c.id] = newCid;
    }

    final kpIdMap = <int, int>{};
    for (final kp in await getAllKnowledgePoints(sourceId)) {
      final newKpId = await db.into(db.knowledgePoints).insert(KnowledgePointsCompanion.insert(
          chapterId: chapterIdMap[kp.chapterId]!, name: kp.name, weight: Value(kp.weight)));
      kpIdMap[kp.id] = newKpId;
      for (final s in await getSyllabus(kp.id)) {
        await db.into(db.syllabusItems).insert(SyllabusItemsCompanion.insert(
            knowledgePointId: newKpId, requirement: s.requirement, content: s.content));
      }
    }

    for (final q in await getAllQuestions(sourceId)) {
      if (q.source != 'real') continue;
      await db.into(db.questions).insert(QuestionsCompanion.insert(
            moduleId: moduleIdMap[q.moduleId]!,
            chapterId: Value(q.chapterId == null ? null : chapterIdMap[q.chapterId]),
            knowledgePointId:
                Value(q.knowledgePointId == null ? null : kpIdMap[q.knowledgePointId]),
            stem: q.stem,
            optionsJson: jsonEncode(q.options),
            answerIndex: q.answerIndex,
            explanation: q.explanation,
            source: q.source,
            difficulty: q.difficulty,
            hasFigure: Value(q.hasFigure),
          ));
    }

    return newId;
  }

  @override
  Future<ApiConfig> getApiConfig() async {
    final rows = await db.select(db.userConfigs).get();
    if (rows.isEmpty) return ApiConfig.empty;
    final r = rows.first;
    return ApiConfig(endpoint: r.endpoint, apiKey: r.apiKey, model: r.model);
  }

  @override
  Future<void> saveApiConfig(ApiConfig config) async {
    final rows = await db.select(db.userConfigs).get();
    if (rows.isEmpty) {
      await db.into(db.userConfigs).insert(UserConfigsCompanion.insert(
          apiKey: config.apiKey, endpoint: config.endpoint, model: config.model));
    } else {
      await (db.update(db.userConfigs)..where((t) => t.id.equals(rows.first.id)))
          .write(UserConfigsCompanion(
        apiKey: Value(config.apiKey),
        endpoint: Value(config.endpoint),
        model: Value(config.model),
      ));
    }
  }

  QuestionData _toQuestion(dynamic q) => QuestionData(
        id: q.id, moduleId: q.moduleId, chapterId: q.chapterId,
        knowledgePointId: q.knowledgePointId, stem: q.stem,
        options: (jsonDecode(q.optionsJson) as List).cast<String>(),
        answerIndex: q.answerIndex, explanation: q.explanation,
        source: q.source, difficulty: q.difficulty, hasFigure: q.hasFigure,
      );
}

class _KpStat {
  final String name;
  int total = 0;
  int correct = 0;
  _KpStat(this.name);
}
