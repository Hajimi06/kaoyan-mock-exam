import 'requirement_repository.dart';
import 'outline_repository.dart';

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
  Future<List<KpGroupInfo>> getGroups(int examId);
  Future<int> createGroup(
    int examId,
    String name,
    int fixedCount,
    List<int> kpIds,
  );
  Future<void> updateGroup(
    int groupId,
    String name,
    int fixedCount,
    List<int> kpIds,
  );
  Future<void> deleteGroup(int groupId);
  Future<List<QuestionData>> getRealQuestions(
    int knowledgePointId, {
    int limit = 2,
  });
  Future<List<QuestionData>> getQuestionsWithoutKnowledgePoint(int examId);

  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree);
  Future<int> insertQuestion(QuestionData q);
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId);
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId);
  Future<void> updateKnowledgePointWeight(int kpId, double weight);

  Future<int> insertPaper(PaperData p);
  Future<void> updatePaperStatus(int paperId, String status);
  Future<void> insertPaperQuestion(
    int paperId,
    int questionId,
    int orderIndex, {
    int? points,
  });
  Future<List<QuestionData>> getPaperQuestions(int paperId);
  Future<List<PaperData>> getPapers(int examId);
  Future<List<String>> getGeneratedStems(int examId);
  Future<void> insertAttempt(AttemptData a);
  Future<List<QuestionData>> getWrongQuestions();
  Future<List<KpAccuracy>> getKnowledgePointAccuracy(int examId);
  Future<List<ChapterInfo>> getChapters(int examId);
  Future<int> addChapter(int moduleId, String name);
  Future<void> renameChapter(int chapterId, String name);
  Future<void> deleteChapter(int chapterId);
  Future<Map<int, List<SyllabusItemInfo>>> getSyllabusForExam(int examId);
  Future<int> addKnowledgePoint(int chapterId, String name);
  Future<void> renameKnowledgePoint(int kpId, String name);
  Future<void> deleteKnowledgePoint(int kpId);
  Future<List<QuestionData>> getAllQuestions(int examId);
  Future<void> deleteQuestion(int questionId);
  Future<int> insertMaterial(int examId, String title, String rawText);
  Future<void> deleteMaterial(int examId, int materialId);
  Future<List<String>> getAllMaterialTexts(int examId);
  Future<List<MaterialDocInfo>> getMaterials(int examId);
  Future<int> getUnassignedMaterialCount();
  Future<void> assignUnassignedMaterials(int examId);
  Future<List<ExamConfig>> getAllExams();
  Future<bool> examNameExists(String name, {int? excludeId});
  Future<int> createExam(String name);
  Future<void> renameExam(int examId, String name);
  Future<int> copyExam(int sourceId, String newName);
  Future<void> deleteExam(int examId);
  Future<ApiConfig> getApiConfig();
  Future<void> saveApiConfig(ApiConfig config);
}

class DriftGenerationRepository
    implements GenerationRepository, RequirementSource {
  final AppDatabase db;
  DriftGenerationRepository(this.db);

  @override
  Future<List<RequirementInfo>> getRequirements(int examId) =>
      RequirementRepository(db, examId).load();
  @override
  Future<List<QuestionData>> getRequirementExamples(
    int requirementId, {
    int limit = 2,
  }) async {
    final rows = await db
        .customSelect(
          '''$realQuestionRequirementLinks
      SELECT q.*
      FROM real_question_requirements l
      JOIN questions q ON q.id = l.question_id
      WHERE l.requirement_id = ?
      ORDER BY random()
      LIMIT ?''',
          variables: [Variable(requirementId), Variable(limit)],
        )
        .get();
    return rows.map((row) => _toQuestion(db.questions.map(row.data))).toList();
  }

  @override
  Future<ExamConfig> getExamConfig(int examId) async {
    final r = await (db.select(
      db.exams,
    )..where((t) => t.id.equals(examId))).getSingle();
    return ExamConfig.fromRow({
      'id': r.id,
      'name': r.name,
      'questionTypes': r.questionTypes,
      'distribution': r.distribution,
      'promptTemplate': r.promptTemplate,
    });
  }

  @override
  Future<List<ModuleInfo>> getModules(int examId) async {
    final rows =
        await (db.select(db.modules)
              ..where((t) => t.examId.equals(examId))
              ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
            .get();
    return rows
        .map(
          (r) => ModuleInfo(id: r.id, name: r.name, orderIndex: r.orderIndex),
        )
        .toList();
  }

  @override
  Future<List<KnowledgePointInfo>> getKnowledgePoints(int moduleId) async {
    final rows = await (db.select(db.knowledgePoints).join([
      innerJoin(
        db.chapters,
        db.chapters.id.equalsExp(db.knowledgePoints.chapterId),
      ),
    ])..where(db.chapters.moduleId.equals(moduleId))).get();
    return rows.map((r) {
      final k = r.readTable(db.knowledgePoints);
      return KnowledgePointInfo(
        id: k.id,
        chapterId: k.chapterId,
        name: k.name,
        weight: k.weight,
      );
    }).toList();
  }

  @override
  Future<List<KnowledgePointInfo>> getAllKnowledgePoints(int examId) async {
    final rows = await (db.select(db.knowledgePoints).join([
      innerJoin(
        db.chapters,
        db.chapters.id.equalsExp(db.knowledgePoints.chapterId),
      ),
      innerJoin(db.modules, db.modules.id.equalsExp(db.chapters.moduleId)),
    ])..where(db.modules.examId.equals(examId))).get();
    return rows.map((r) {
      final k = r.readTable(db.knowledgePoints);
      return KnowledgePointInfo(
        id: k.id,
        chapterId: k.chapterId,
        name: k.name,
        weight: k.weight,
      );
    }).toList();
  }

  @override
  Future<List<SyllabusItemInfo>> getSyllabus(int knowledgePointId) async {
    final rows = await (db.select(
      db.syllabusItems,
    )..where((t) => t.knowledgePointId.equals(knowledgePointId))).get();
    return rows
        .map(
          (r) => SyllabusItemInfo(
            id: r.id,
            knowledgePointId: r.knowledgePointId,
            requirement: r.requirement,
            content: r.content,
            weight: r.weight,
          ),
        )
        .toList();
  }

  @override
  Future<List<KpGroupInfo>> getGroups(int examId) async {
    final groupRows =
        await (db.select(db.kpGroups)
              ..where((t) => t.examId.equals(examId))
              ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
            .get();
    if (groupRows.isEmpty) return [];
    final itemRows = await (db.select(db.kpGroupItems).join([
      innerJoin(db.kpGroups, db.kpGroups.id.equalsExp(db.kpGroupItems.groupId)),
    ])..where(db.kpGroups.examId.equals(examId))).get();
    final itemsByGroup = <int, List<int>>{};
    for (final r in itemRows) {
      final item = r.readTable(db.kpGroupItems);
      itemsByGroup
          .putIfAbsent(item.groupId, () => [])
          .add(item.knowledgePointId);
    }
    return groupRows
        .map(
          (g) => KpGroupInfo(
            id: g.id,
            name: g.name,
            fixedCount: g.fixedCount,
            knowledgePointIds: itemsByGroup[g.id] ?? const [],
          ),
        )
        .toList();
  }

  @override
  Future<int> createGroup(
    int examId,
    String name,
    int fixedCount,
    List<int> kpIds,
  ) async {
    return db.transaction(() async {
      final maxOrder =
          await (db.selectOnly(db.kpGroups)
                ..addColumns([db.kpGroups.orderIndex.max()])
                ..where(db.kpGroups.examId.equals(examId)))
              .map((r) => r.read(db.kpGroups.orderIndex.max()))
              .getSingle();
      final order = (maxOrder ?? 0) + 1;
      final groupId = await db
          .into(db.kpGroups)
          .insert(
            KpGroupsCompanion.insert(
              examId: examId,
              name: name,
              fixedCount: fixedCount,
              orderIndex: order,
            ),
          );
      await _setGroupItems(groupId, kpIds);
      return groupId;
    });
  }

  @override
  Future<void> updateGroup(
    int groupId,
    String name,
    int fixedCount,
    List<int> kpIds,
  ) async {
    await db.transaction(() async {
      await (db.update(db.kpGroups)..where((t) => t.id.equals(groupId))).write(
        KpGroupsCompanion(name: Value(name), fixedCount: Value(fixedCount)),
      );
      await (db.delete(
        db.kpGroupItems,
      )..where((t) => t.groupId.equals(groupId))).go();
      await _setGroupItems(groupId, kpIds);
    });
  }

  Future<void> _setGroupItems(int groupId, List<int> kpIds) async {
    for (final kpId in kpIds) {
      await db
          .into(db.kpGroupItems)
          .insert(
            KpGroupItemsCompanion.insert(
              groupId: groupId,
              knowledgePointId: kpId,
            ),
          );
    }
  }

  @override
  Future<void> deleteGroup(int groupId) async {
    await db.transaction(() async {
      await (db.delete(
        db.kpGroupItems,
      )..where((t) => t.groupId.equals(groupId))).go();
      await (db.delete(db.kpGroups)..where((t) => t.id.equals(groupId))).go();
    });
  }

  @override
  Future<List<QuestionData>> getRealQuestions(
    int knowledgePointId, {
    int limit = 2,
  }) async {
    final rows =
        await (db.select(db.questions)
              ..where(
                (t) =>
                    t.knowledgePointId.equals(knowledgePointId) &
                    t.source.equals('real'),
              )
              ..orderBy([
                (q) =>
                    OrderingTerm.asc(const CustomExpression<int>('random()')),
              ])
              ..limit(limit))
            .get();
    return rows.map(_toQuestion).toList();
  }

  @override
  Future<List<QuestionData>> getQuestionsWithoutKnowledgePoint(
    int examId,
  ) async {
    final rows =
        await (db.select(db.questions).join([
              innerJoin(
                db.modules,
                db.modules.id.equalsExp(db.questions.moduleId),
              ),
            ])..where(
              db.questions.knowledgePointId.isNull() &
                  db.modules.examId.equals(examId),
            ))
            .get();
    return rows.map((r) => _toQuestion(r.readTable(db.questions))).toList();
  }

  @override
  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree) async {
    await db.transaction(() async {
      var mOrder = 1;
      for (final m in tree.modules) {
        final moduleId = await db
            .into(db.modules)
            .insert(
              ModulesCompanion.insert(
                examId: examId,
                name: m.name,
                orderIndex: mOrder++,
              ),
            );
        var cOrder = 1;
        for (final c in m.chapters) {
          final chapterId = await db
              .into(db.chapters)
              .insert(
                ChaptersCompanion.insert(
                  moduleId: moduleId,
                  name: c.name,
                  orderIndex: cOrder++,
                ),
              );
          for (final k in c.knowledgePoints) {
            final items = k.syllabus.isEmpty
                ? [KtSyllabusItem('未标注', k.name)]
                : k.syllabus;
            for (final item in items) {
              final kpId = await db
                  .into(db.knowledgePoints)
                  .insert(
                    KnowledgePointsCompanion.insert(
                      chapterId: chapterId,
                      name: item.content,
                    ),
                  );
              await db
                  .into(db.syllabusItems)
                  .insert(
                    SyllabusItemsCompanion.insert(
                      knowledgePointId: kpId,
                      requirement: item.requirement,
                      content: item.content,
                    ),
                  );
            }
          }
        }
      }
    });
  }

  @override
  Future<int> insertQuestion(QuestionData q) => db.transaction(() async {
    var moduleId = q.moduleId;
    if (moduleId < 0) {
      final examId = -moduleId;
      final exam = await (db.select(
        db.exams,
      )..where((e) => e.id.equals(examId))).getSingleOrNull();
      if (exam == null) throw StateError('导入配置不存在');
      final pending =
          await (db.select(db.modules)
                ..where((m) => m.examId.equals(examId) & m.name.equals('待分类')))
              .getSingleOrNull();
      moduleId =
          pending?.id ??
          await db
              .into(db.modules)
              .insert(
                ModulesCompanion.insert(
                  examId: examId,
                  name: '待分类',
                  orderIndex: 9999,
                ),
              );
    }

    var chapterId = q.chapterId;
    var kpId = q.knowledgePointId;
    if (q.syllabusItemId != null) {
      final row =
          await (db.select(db.syllabusItems).join([
                innerJoin(
                  db.knowledgePoints,
                  db.knowledgePoints.id.equalsExp(
                    db.syllabusItems.knowledgePointId,
                  ),
                ),
                innerJoin(
                  db.chapters,
                  db.chapters.id.equalsExp(db.knowledgePoints.chapterId),
                ),
                innerJoin(
                  db.modules,
                  db.modules.id.equalsExp(db.chapters.moduleId),
                ),
              ])..where(db.syllabusItems.id.equals(q.syllabusItemId!)))
              .getSingleOrNull();
      if (row == null) throw StateError('考纲要求不存在');
      final module = row.readTable(db.modules),
          chapter = row.readTable(db.chapters),
          point = row.readTable(db.knowledgePoints);
      final originalModule = await (db.select(
        db.modules,
      )..where((m) => m.id.equals(q.moduleId))).getSingleOrNull();
      if (originalModule == null || originalModule.examId != module.examId) {
        throw StateError('题目与考纲要求不属于同一配置');
      }
      moduleId = module.id;
      chapterId = chapter.id;
      kpId = point.id;
    }
    final questionId = await db
        .into(db.questions)
        .insert(
          QuestionsCompanion.insert(
            moduleId: moduleId,
            chapterId: Value(chapterId),
            knowledgePointId: Value(kpId),
            syllabusItemId: Value(q.syllabusItemId),
            stem: q.stem,
            optionsJson: jsonEncode(q.options),
            answerIndex: q.answerIndex,
            explanation: q.explanation,
            source: q.source,
            difficulty: q.difficulty,
            type: Value(q.type),
            answerJson: Value(q.answerJson),
            imagesJson: Value(q.images.isEmpty ? null : jsonEncode(q.images)),
            hasFigure: Value(q.hasFigure || q.images.isNotEmpty),
          ),
        );
    if (q.examSource case final source?) {
      await db.customInsert(
        'INSERT INTO question_exam_sources(question_id,exam_code,year,question_number) VALUES(?,?,?,?)',
        variables: [
          Variable(questionId),
          Variable<String>(source.examCode),
          Variable<int>(source.year),
          Variable<int>(source.questionNumber),
        ],
      );
    }
    for (final name in q.knowledgePoints) {
      final rows = await db
          .customSelect(
            'SELECT k.id FROM knowledge_points k JOIN chapters c ON c.id=k.chapter_id JOIN modules m ON m.id=c.module_id WHERE trim(k.name)=? AND m.exam_id=(SELECT exam_id FROM modules WHERE id=?)',
            variables: [Variable(name), Variable(moduleId)],
          )
          .get();
      if (rows.length != 1) throw StateError('知识点“$name”不存在或重名，请检查当前配置');
      final pointId = rows.single.read<int>('id');
      final pointModule = await db
          .customSelect(
            'SELECT c.module_id FROM knowledge_points k JOIN chapters c ON c.id=k.chapter_id WHERE k.id=?',
            variables: [Variable(pointId)],
          )
          .getSingle();
      if (q.moduleId > 0 && pointModule.read<int>('module_id') != moduleId) {
        throw StateError('知识点“$name”与题目科目不一致');
      }
      await db.customInsert(
        'INSERT INTO question_knowledge_points(question_id,knowledge_point_id) VALUES(?,?)',
        variables: [Variable(questionId), Variable(pointId)],
      );
    }
    return questionId;
  });

  @override
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId) async {
    await (db.update(
      db.questions,
    )..where((t) => t.id.equals(questionId))).write(
      QuestionsCompanion(
        knowledgePointId: Value(kpId),
        syllabusItemId: const Value(null),
      ),
    );
  }

  @override
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId) async {
    final rows =
        await (db.select(db.questions).join([
              innerJoin(
                db.modules,
                db.modules.id.equalsExp(db.questions.moduleId),
              ),
            ])..where(
              db.questions.source.equals('real') &
                  db.modules.examId.equals(examId),
            ))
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
    return db
        .into(db.papers)
        .insert(
          PapersCompanion.insert(
            examId: p.examId,
            title: p.title,
            createdAt: DateTime.now(),
            status: p.status,
          ),
        );
  }

  @override
  Future<void> updatePaperStatus(int paperId, String status) async {
    await (db.update(db.papers)..where((t) => t.id.equals(paperId))).write(
      PapersCompanion(status: Value(status)),
    );
  }

  @override
  Future<void> insertPaperQuestion(
    int paperId,
    int questionId,
    int orderIndex, {
    int? points,
  }) async {
    await db
        .into(db.paperQuestions)
        .insert(
          PaperQuestionsCompanion.insert(
            paperId: paperId,
            questionId: questionId,
            orderIndex: orderIndex,
            points: Value(points),
          ),
        );
  }

  @override
  Future<List<QuestionData>> getPaperQuestions(int paperId) async {
    final rows =
        await (db.select(db.paperQuestions).join([
                innerJoin(
                  db.questions,
                  db.questions.id.equalsExp(db.paperQuestions.questionId),
                ),
              ])
              ..where(db.paperQuestions.paperId.equals(paperId))
              ..orderBy([OrderingTerm.asc(db.paperQuestions.orderIndex)]))
            .get();
    return rows
        .map(
          (r) => _toQuestion(
            r.readTable(db.questions),
            paperPoints: r.readTable(db.paperQuestions).points,
          ),
        )
        .toList();
  }

  Future<void> deletePaper(int examId, int paperId) => db.transaction(() async {
    final paper =
        await (db.select(db.papers)..where(
              (row) => row.id.equals(paperId) & row.examId.equals(examId),
            ))
            .getSingleOrNull();
    if (paper == null) throw StateError('试卷不属于当前配置或已被删除');
    if (paper.status == 'generating') throw StateError('生成中的试卷无法删除');
    await (db.update(db.attempts)..where((row) => row.paperId.equals(paperId)))
        .write(const AttemptsCompanion(paperId: Value(null)));
    await (db.delete(
      db.paperQuestions,
    )..where((row) => row.paperId.equals(paperId))).go();
    await (db.delete(db.papers)..where((row) => row.id.equals(paperId))).go();
  });

  Future<void> updateAnswerPoints(
    int paperId,
    Map<int, int> pointsByQuestion,
  ) async {
    await db.transaction(() async {
      final editable = {
        for (final question in await getPaperQuestions(paperId))
          if (question.type == kQuestionTypeAnswer) question.id!,
      };
      for (final entry in pointsByQuestion.entries) {
        if (!editable.contains(entry.key) ||
            !validQuestionPoints(entry.value)) {
          throw ArgumentError('解答题分值无效');
        }
        await (db.update(db.paperQuestions)..where(
              (row) =>
                  row.paperId.equals(paperId) &
                  row.questionId.equals(entry.key),
            ))
            .write(PaperQuestionsCompanion(points: Value(entry.value)));
      }
    });
  }

  @override
  Future<List<PaperData>> getPapers(int examId) async {
    final rows =
        await (db.select(db.papers)
              ..where((t) => t.examId.equals(examId))
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    return rows
        .map(
          (r) => PaperData(
            id: r.id,
            examId: r.examId,
            title: r.title,
            status: r.status,
            createdAt: r.createdAt,
          ),
        )
        .toList();
  }

  @override
  Future<List<String>> getGeneratedStems(int examId) async {
    final rows =
        await (db.select(db.questions).join([
              innerJoin(
                db.modules,
                db.modules.id.equalsExp(db.questions.moduleId),
              ),
            ])..where(
              db.questions.source.equals('generated') &
                  db.modules.examId.equals(examId),
            ))
            .get();
    return rows.map((r) => r.readTable(db.questions).stem).toList();
  }

  @override
  Future<void> insertAttempt(AttemptData a) async {
    await db
        .into(db.attempts)
        .insert(
          AttemptsCompanion.insert(
            questionId: a.questionId,
            paperId: Value(a.paperId),
            userAnswer: a.userAnswer,
            userAnswerJson: Value(a.userAnswerJson),
            gradingMethod: Value(a.gradingMethod),
            isCorrect: a.isCorrect,
            timeSpentMs: a.timeSpentMs,
            createdAt: DateTime.now(),
          ),
        );
  }

  @override
  Future<List<QuestionData>> getWrongQuestions() async {
    final rows =
        await (db.select(db.attempts).join([
                innerJoin(
                  db.questions,
                  db.questions.id.equalsExp(db.attempts.questionId),
                ),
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
      innerJoin(
        db.questions,
        db.questions.id.equalsExp(db.attempts.questionId),
      ),
      innerJoin(db.modules, db.modules.id.equalsExp(db.questions.moduleId)),
    ])..where(db.modules.examId.equals(examId))).get();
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
        .map(
          (e) => KpAccuracy(
            knowledgePointId: e.key,
            knowledgePointName: e.value.name,
            total: e.value.total,
            correct: e.value.correct,
          ),
        )
        .toList();
  }

  @override
  Future<List<ChapterInfo>> getChapters(int examId) async {
    final rows =
        await (db.select(db.chapters).join([
                innerJoin(
                  db.modules,
                  db.modules.id.equalsExp(db.chapters.moduleId),
                ),
              ])
              ..where(db.modules.examId.equals(examId))
              ..orderBy([OrderingTerm.asc(db.chapters.orderIndex)]))
            .get();
    return rows.map((r) {
      final c = r.readTable(db.chapters);
      return ChapterInfo(
        id: c.id,
        moduleId: c.moduleId,
        name: c.name,
        orderIndex: c.orderIndex,
      );
    }).toList();
  }

  @override
  Future<int> addChapter(int moduleId, String name) async {
    final maxOrder =
        await (db.selectOnly(db.chapters)
              ..addColumns([db.chapters.orderIndex.max()])
              ..where(db.chapters.moduleId.equals(moduleId)))
            .map((r) => r.read(db.chapters.orderIndex.max()))
            .getSingle();
    return db
        .into(db.chapters)
        .insert(
          ChaptersCompanion.insert(
            moduleId: moduleId,
            name: name,
            orderIndex: (maxOrder ?? 0) + 1,
          ),
        );
  }

  @override
  Future<void> renameChapter(int chapterId, String name) async {
    await (db.update(db.chapters)..where((t) => t.id.equals(chapterId))).write(
      ChaptersCompanion(name: Value(name)),
    );
  }

  @override
  Future<void> deleteChapter(int chapterId) async {
    await db.transaction(() async {
      final kps = await (db.select(
        db.knowledgePoints,
      )..where((t) => t.chapterId.equals(chapterId))).get();
      for (final kp in kps) {
        await (db.delete(
          db.kpGroupItems,
        )..where((t) => t.knowledgePointId.equals(kp.id))).go();
        await (db.update(db.questions)
              ..where((q) => q.knowledgePointId.equals(kp.id)))
            .write(const QuestionsCompanion(syllabusItemId: Value(null)));
        await (db.delete(
          db.syllabusItems,
        )..where((t) => t.knowledgePointId.equals(kp.id))).go();
        await (db.update(db.questions)
              ..where((t) => t.knowledgePointId.equals(kp.id)))
            .write(QuestionsCompanion(knowledgePointId: Value<int?>(null)));
      }
      await (db.delete(
        db.knowledgePoints,
      )..where((t) => t.chapterId.equals(chapterId))).go();
      await (db.update(db.questions)
            ..where((t) => t.chapterId.equals(chapterId)))
          .write(QuestionsCompanion(chapterId: Value<int?>(null)));
      await (db.delete(db.chapters)..where((t) => t.id.equals(chapterId))).go();
    });
  }

  @override
  Future<Map<int, List<SyllabusItemInfo>>> getSyllabusForExam(
    int examId,
  ) async {
    final rows = await (db.select(db.syllabusItems).join([
      innerJoin(
        db.knowledgePoints,
        db.knowledgePoints.id.equalsExp(db.syllabusItems.knowledgePointId),
      ),
      innerJoin(
        db.chapters,
        db.chapters.id.equalsExp(db.knowledgePoints.chapterId),
      ),
      innerJoin(db.modules, db.modules.id.equalsExp(db.chapters.moduleId)),
    ])..where(db.modules.examId.equals(examId))).get();
    final map = <int, List<SyllabusItemInfo>>{};
    for (final r in rows) {
      final s = r.readTable(db.syllabusItems);
      map
          .putIfAbsent(s.knowledgePointId, () => [])
          .add(
            SyllabusItemInfo(
              id: s.id,
              knowledgePointId: s.knowledgePointId,
              requirement: s.requirement,
              content: s.content,
              weight: s.weight,
            ),
          );
    }
    return map;
  }

  @override
  Future<int> addKnowledgePoint(int chapterId, String name) async {
    return db
        .into(db.knowledgePoints)
        .insert(
          KnowledgePointsCompanion.insert(
            chapterId: chapterId,
            name: name,
            weight: const Value(1.0),
          ),
        );
  }

  @override
  Future<void> renameKnowledgePoint(int kpId, String name) async {
    await (db.update(db.knowledgePoints)..where((t) => t.id.equals(kpId)))
        .write(KnowledgePointsCompanion(name: Value(name)));
  }

  @override
  Future<void> deleteKnowledgePoint(int kpId) async {
    await db.transaction(() async {
      await (db.delete(
        db.kpGroupItems,
      )..where((t) => t.knowledgePointId.equals(kpId))).go();
      await (db.update(db.questions)
            ..where((q) => q.knowledgePointId.equals(kpId)))
          .write(const QuestionsCompanion(syllabusItemId: Value(null)));
      await (db.delete(
        db.syllabusItems,
      )..where((t) => t.knowledgePointId.equals(kpId))).go();
      await (db.update(db.questions)
            ..where((t) => t.knowledgePointId.equals(kpId)))
          .write(QuestionsCompanion(knowledgePointId: Value<int?>(null)));
      await (db.delete(
        db.knowledgePoints,
      )..where((t) => t.id.equals(kpId))).go();
    });
  }

  @override
  Future<List<QuestionData>> getAllQuestions(int examId) async {
    final rows =
        await (db.select(db.questions).join([
                innerJoin(
                  db.modules,
                  db.modules.id.equalsExp(db.questions.moduleId),
                ),
              ])
              ..where(db.modules.examId.equals(examId))
              ..orderBy([OrderingTerm.desc(db.questions.id)]))
            .get();
    final result = <QuestionData>[];
    for (final row in rows) {
      final q = _toQuestion(row.readTable(db.questions));
      final links = await db
          .customSelect(
            'SELECT k.name FROM question_knowledge_points l JOIN knowledge_points k ON k.id=l.knowledge_point_id WHERE l.question_id=? ORDER BY k.id',
            variables: [Variable(q.id!)],
          )
          .get();
      result.add(
        q.copyWith(
          knowledgePoints: [
            for (final link in links) link.read<String>('name'),
          ],
        ),
      );
    }
    return result;
  }

  Future<void> deleteRealQuestions(
    int examId,
    List<int> ids,
  ) => db.transaction(() async {
    for (var start = 0; start < ids.length; start += 400) {
      final batch = ids.skip(start).take(400).toList();
      final params = List.filled(batch.length, '?').join(',');
      final args = batch.map((id) => Variable<int>(id)).toList();
      final used = await db
          .customSelect(
            'SELECT 1 FROM paper_questions WHERE question_id IN ($params) '
            'UNION ALL SELECT 1 FROM attempts WHERE question_id IN ($params) LIMIT 1',
            variables: [...args, ...args],
          )
          .get();
      if (used.isNotEmpty) {
        throw StateError('这组真题中有题目已用于试卷或作答记录，无法整套删除。');
      }
      for (final table in [
        'question_exam_sources',
        'question_sources',
        'question_knowledge_points',
        'image_chunks',
      ]) {
        await db.customUpdate(
          'DELETE FROM $table WHERE question_id IN ($params)',
          variables: args,
        );
      }
      final count = await db.customUpdate(
        "DELETE FROM questions WHERE source='real' AND id IN ($params) "
        'AND module_id IN (SELECT id FROM modules WHERE exam_id=?)',
        variables: [...args, Variable(examId)],
        updates: {db.questions},
      );
      if (count != batch.length) {
        throw StateError('真题列表已变化，请刷新后重试。');
      }
    }
  });

  @override
  Future<void> deleteQuestion(int questionId) async {
    await db.transaction(() async {
      await db.customUpdate(
        'DELETE FROM question_exam_sources WHERE question_id=?',
        variables: [Variable(questionId)],
      );
      await (db.delete(
        db.questions,
      )..where((t) => t.id.equals(questionId))).go();
    });
  }

  @override
  Future<int> insertMaterial(int examId, String title, String rawText) async {
    return db
        .into(db.materialDocs)
        .insert(
          MaterialDocsCompanion.insert(
            examId: Value(examId),
            title: title,
            rawText: rawText,
            parsedStatus: 'raw',
          ),
        );
  }

  @override
  Future<void> deleteMaterial(int examId, int materialId) async {
    final deleted = await (db.delete(
      db.materialDocs,
    )..where((t) => t.examId.equals(examId) & t.id.equals(materialId))).go();
    if (deleted == 0) throw StateError('当前配置中找不到该资料');
  }

  @override
  Future<List<String>> getAllMaterialTexts(int examId) async {
    final rows =
        await (db.select(db.materialDocs)
              ..where(
                (t) => t.parsedStatus.equals('raw') & t.examId.equals(examId),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return rows.map((r) => r.rawText).toList();
  }

  @override
  Future<List<MaterialDocInfo>> getMaterials(int examId) async {
    final rows =
        await (db.select(db.materialDocs)
              ..where((t) => t.examId.equals(examId))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return rows
        .map(
          (row) => MaterialDocInfo(
            id: row.id,
            title: row.title,
            rawText: row.rawText,
          ),
        )
        .toList();
  }

  @override
  Future<int> getUnassignedMaterialCount() async {
    final count = db.materialDocs.id.count();
    final row =
        await (db.selectOnly(db.materialDocs)
              ..addColumns([count])
              ..where(db.materialDocs.examId.isNull()))
            .getSingle();
    return row.read(count) ?? 0;
  }

  @override
  Future<void> assignUnassignedMaterials(int examId) async {
    await getExamConfig(examId);
    await (db.update(db.materialDocs)..where((t) => t.examId.isNull())).write(
      MaterialDocsCompanion(examId: Value(examId)),
    );
  }

  @override
  Future<List<ExamConfig>> getAllExams() async {
    final rows = await (db.select(
      db.exams,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return rows
        .map(
          (r) => ExamConfig.fromRow({
            'id': r.id,
            'name': r.name,
            'questionTypes': r.questionTypes,
            'distribution': r.distribution,
            'promptTemplate': r.promptTemplate,
          }),
        )
        .toList();
  }

  @override
  Future<bool> examNameExists(String name, {int? excludeId}) async {
    final rows =
        await (db.select(db.exams)..where(
              (t) => excludeId == null
                  ? t.name.equals(name)
                  : (t.name.equals(name) & t.id.equals(excludeId).not()),
            ))
            .get();
    return rows.isNotEmpty;
  }

  @override
  Future<int> createExam(String name) async {
    if (await examNameExists(name)) {
      throw StateError('配置名已存在：$name');
    }
    return db
        .into(db.exams)
        .insert(
          ExamsCompanion.insert(
            name: name,
            questionTypes: '["单选"]',
            distribution: '{}',
            promptTemplate: defaultPromptTemplate,
          ),
        );
  }

  @override
  Future<void> renameExam(int examId, String name) async {
    if (await examNameExists(name, excludeId: examId)) {
      throw StateError('配置名已存在：$name');
    }
    await (db.update(db.exams)..where((t) => t.id.equals(examId))).write(
      ExamsCompanion(name: Value(name)),
    );
  }

  @override
  Future<int> copyExam(int sourceId, String newName) async {
    if (await examNameExists(newName)) {
      throw StateError('配置名已存在：$newName');
    }
    final src = await getExamConfig(sourceId);
    final newId = await db
        .into(db.exams)
        .insert(
          ExamsCompanion.insert(
            name: newName,
            questionTypes: jsonEncode(src.questionTypes),
            distribution: jsonEncode(src.distribution),
            promptTemplate: src.promptTemplate,
          ),
        );

    final moduleIdMap = <int, int>{};
    for (final m in await getModules(sourceId)) {
      final newMid = await db
          .into(db.modules)
          .insert(
            ModulesCompanion.insert(
              examId: newId,
              name: m.name,
              orderIndex: m.orderIndex,
            ),
          );
      moduleIdMap[m.id] = newMid;
    }

    final chapterIdMap = <int, int>{};
    for (final c in await getChapters(sourceId)) {
      final newCid = await db
          .into(db.chapters)
          .insert(
            ChaptersCompanion.insert(
              moduleId: moduleIdMap[c.moduleId]!,
              name: c.name,
              orderIndex: c.orderIndex,
            ),
          );
      chapterIdMap[c.id] = newCid;
    }

    final kpIdMap = <int, int>{};
    final syllabusIdMap = <int, int>{};
    for (final kp in await getAllKnowledgePoints(sourceId)) {
      final newKpId = await db
          .into(db.knowledgePoints)
          .insert(
            KnowledgePointsCompanion.insert(
              chapterId: chapterIdMap[kp.chapterId]!,
              name: kp.name,
              weight: Value(kp.weight),
            ),
          );
      kpIdMap[kp.id] = newKpId;
      for (final s in await getSyllabus(kp.id)) {
        syllabusIdMap[s.id] = await db
            .into(db.syllabusItems)
            .insert(
              SyllabusItemsCompanion.insert(
                knowledgePointId: newKpId,
                requirement: s.requirement,
                content: s.content,
                weight: Value(s.weight),
              ),
            );
      }
    }

    var gOrder = 1;
    for (final g in await getGroups(sourceId)) {
      final newGid = await db
          .into(db.kpGroups)
          .insert(
            KpGroupsCompanion.insert(
              examId: newId,
              name: g.name,
              fixedCount: g.fixedCount,
              orderIndex: gOrder++,
            ),
          );
      for (final kpId in g.knowledgePointIds) {
        final mapped = kpIdMap[kpId];
        if (mapped == null) continue;
        await db
            .into(db.kpGroupItems)
            .insert(
              KpGroupItemsCompanion.insert(
                groupId: newGid,
                knowledgePointId: mapped,
              ),
            );
      }
    }

    for (final q in await getAllQuestions(sourceId)) {
      if (q.source != 'real') continue;
      final copiedQuestionId = await db
          .into(db.questions)
          .insert(
            QuestionsCompanion.insert(
              moduleId: moduleIdMap[q.moduleId]!,
              chapterId: Value(
                q.chapterId == null ? null : chapterIdMap[q.chapterId],
              ),
              knowledgePointId: Value(
                q.knowledgePointId == null ? null : kpIdMap[q.knowledgePointId],
              ),
              syllabusItemId: Value(
                q.syllabusItemId == null
                    ? null
                    : syllabusIdMap[q.syllabusItemId],
              ),
              stem: q.stem,
              optionsJson: jsonEncode(q.options),
              answerIndex: q.answerIndex,
              explanation: q.explanation,
              source: q.source,
              difficulty: q.difficulty,
              type: Value(q.type),
              answerJson: Value(q.answerJson),
              imagesJson: Value(q.images.isEmpty ? null : jsonEncode(q.images)),
              hasFigure: Value(q.hasFigure || q.images.isNotEmpty),
            ),
          );
      await db.customInsert(
        'INSERT INTO question_exam_sources(question_id,exam_code,year,question_number) '
        'SELECT ?,exam_code,year,question_number FROM question_exam_sources WHERE question_id=?',
        variables: [Variable(copiedQuestionId), Variable(q.id!)],
      );
      for (final name in q.knowledgePoints) {
        final point = await db
            .customSelect(
              'SELECT k.id FROM knowledge_points k JOIN chapters c ON c.id=k.chapter_id JOIN modules m ON m.id=c.module_id WHERE m.exam_id=? AND trim(k.name)=?',
              variables: [Variable(newId), Variable(name)],
            )
            .getSingle();
        await db.customInsert(
          'INSERT INTO question_knowledge_points(question_id,knowledge_point_id) VALUES(?,?)',
          variables: [
            Variable(copiedQuestionId),
            Variable(point.read<int>('id')),
          ],
        );
      }
    }

    final materials = await (db.select(
      db.materialDocs,
    )..where((t) => t.examId.equals(sourceId))).get();
    for (final material in materials) {
      await db
          .into(db.materialDocs)
          .insert(
            MaterialDocsCompanion.insert(
              examId: Value(newId),
              title: material.title,
              rawText: material.rawText,
              parsedStatus: material.parsedStatus,
            ),
          );
    }
    await OutlineRepository(
      db,
      newId,
    ).copyFrom(sourceId, moduleIdMap, chapterIdMap, kpIdMap);
    return newId;
  }

  @override
  Future<void> deleteExam(int examId) async {
    await db.transaction(() async {
      await db.customUpdate(
        'DELETE FROM question_exam_sources WHERE question_id IN '
        '(SELECT q.id FROM questions q JOIN modules m ON m.id=q.module_id WHERE m.exam_id=?)',
        variables: [Variable(examId)],
      );
      await db.customUpdate(
        'DELETE FROM paper_archives WHERE exam_id=?',
        variables: [Variable(examId)],
      );
      await db.customUpdate(
        'DELETE FROM outline_entries WHERE exam_id=?',
        variables: [Variable(examId)],
      );
      final moduleRows = await (db.select(
        db.modules,
      )..where((t) => t.examId.equals(examId))).get();
      final moduleIds = moduleRows.map((m) => m.id).toList();

      final chapterRows = moduleIds.isEmpty
          ? const <Chapter>[]
          : await (db.select(
              db.chapters,
            )..where((t) => t.moduleId.isIn(moduleIds))).get();
      final chapterIds = chapterRows.map((c) => c.id).toList();

      final kpRows = chapterIds.isEmpty
          ? const <KnowledgePoint>[]
          : await (db.select(
              db.knowledgePoints,
            )..where((t) => t.chapterId.isIn(chapterIds))).get();
      final kpIds = kpRows.map((k) => k.id).toList();

      final questionRows = moduleIds.isEmpty
          ? const <Question>[]
          : await (db.select(
              db.questions,
            )..where((t) => t.moduleId.isIn(moduleIds))).get();
      final questionIds = questionRows.map((q) => q.id).toList();

      final paperRows = await (db.select(
        db.papers,
      )..where((t) => t.examId.equals(examId))).get();
      final paperIds = paperRows.map((p) => p.id).toList();

      final groupRows = await (db.select(
        db.kpGroups,
      )..where((t) => t.examId.equals(examId))).get();
      final groupIds = groupRows.map((g) => g.id).toList();

      // 反向依赖顺序：先删引用方，再删被引用方。
      if (questionIds.isNotEmpty) {
        await (db.delete(
          db.attempts,
        )..where((t) => t.questionId.isIn(questionIds))).go();
      }
      if (paperIds.isNotEmpty) {
        await (db.delete(
          db.paperQuestions,
        )..where((t) => t.paperId.isIn(paperIds))).go();
      }
      await (db.delete(db.papers)..where((t) => t.examId.equals(examId))).go();

      if (groupIds.isNotEmpty) {
        await (db.delete(
          db.kpGroupItems,
        )..where((t) => t.groupId.isIn(groupIds))).go();
      }
      await (db.delete(
        db.kpGroups,
      )..where((t) => t.examId.equals(examId))).go();

      if (kpIds.isNotEmpty) {
        await (db.delete(
          db.syllabusItems,
        )..where((t) => t.knowledgePointId.isIn(kpIds))).go();
      }
      if (questionIds.isNotEmpty) {
        await (db.delete(
          db.questions,
        )..where((t) => t.id.isIn(questionIds))).go();
      }
      if (kpIds.isNotEmpty) {
        await (db.delete(
          db.knowledgePoints,
        )..where((t) => t.id.isIn(kpIds))).go();
      }
      if (chapterIds.isNotEmpty) {
        await (db.delete(
          db.chapters,
        )..where((t) => t.id.isIn(chapterIds))).go();
      }
      if (moduleIds.isNotEmpty) {
        await (db.delete(db.modules)..where((t) => t.id.isIn(moduleIds))).go();
      }
      await (db.delete(
        db.materialDocs,
      )..where((t) => t.examId.equals(examId))).go();
      await (db.delete(db.exams)..where((t) => t.id.equals(examId))).go();
    });
  }

  @override
  Future<ApiConfig> getApiConfig() async {
    final rows = await db.select(db.userConfigs).get();
    if (rows.isEmpty) return ApiConfig.empty;
    final r = rows.first;
    return ApiConfig(
      endpoint: r.endpoint,
      apiKey: r.apiKey,
      model: r.model,
      supportsVision: r.supportsVision,
      imageConfig: ImageApiConfig.fromJson(
        jsonDecode(r.imageConfigJson) as Map<String, dynamic>,
      ),
    );
  }

  @override
  Future<void> saveApiConfig(ApiConfig config) async {
    final rows = await db.select(db.userConfigs).get();
    if (rows.isEmpty) {
      await db
          .into(db.userConfigs)
          .insert(
            UserConfigsCompanion.insert(
              apiKey: config.apiKey,
              endpoint: config.endpoint,
              model: config.model,
              supportsVision: Value(config.supportsVision),
              imageConfigJson: Value(jsonEncode(config.imageConfig.toJson())),
            ),
          );
    } else {
      await (db.update(
        db.userConfigs,
      )..where((t) => t.id.equals(rows.first.id))).write(
        UserConfigsCompanion(
          apiKey: Value(config.apiKey),
          endpoint: Value(config.endpoint),
          model: Value(config.model),
          supportsVision: Value(config.supportsVision),
          imageConfigJson: Value(jsonEncode(config.imageConfig.toJson())),
        ),
      );
    }
  }

  QuestionData _toQuestion(dynamic q, {int? paperPoints}) => QuestionData(
    paperPoints: paperPoints,
    id: q.id,
    moduleId: q.moduleId,
    chapterId: q.chapterId,
    knowledgePointId: q.knowledgePointId,
    syllabusItemId: q.syllabusItemId,
    stem: q.stem,
    options: (jsonDecode(q.optionsJson) as List).cast<String>(),
    answerIndex: q.answerIndex,
    explanation: q.explanation,
    source: q.source,
    difficulty: q.difficulty,
    type: q.type,
    answerJson: q.answerJson,
    images: q.imagesJson == null
        ? const []
        : (jsonDecode(q.imagesJson) as List).cast<String>(),
    hasFigure: q.hasFigure,
  );
}

class _KpStat {
  final String name;
  int total = 0;
  int correct = 0;
  _KpStat(this.name);
}
