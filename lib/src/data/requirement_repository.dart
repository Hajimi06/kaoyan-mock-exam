import 'package:drift/drift.dart';

import '../models/models.dart';
import 'database.dart';
import 'outline_repository.dart';

abstract interface class RequirementSource {
  Future<List<RequirementInfo>> getRequirements(int examId);
  Future<List<QuestionData>> getRequirementExamples(
    int requirementId, {
    int limit = 2,
  });
}

const realQuestionRequirementLinks = '''
WITH real_question_requirements(question_id, requirement_id) AS (
  SELECT id, syllabus_item_id
  FROM questions
  WHERE source = 'real' AND syllabus_item_id IS NOT NULL
  UNION
  SELECT q.id, s.id
  FROM question_knowledge_points l
  JOIN questions q ON q.id = l.question_id
  JOIN syllabus_items s ON s.knowledge_point_id = l.knowledge_point_id
  WHERE q.source = 'real'
)
''';

class RequirementRepository {
  static const frequencyBaseWeight = 0.5;

  final AppDatabase db;
  final int examId;
  RequirementRepository(this.db, this.examId);
  Future<List<RequirementInfo>> load() async {
    final forest = await OutlineRepository(db, examId).load();
    final byId = {for (final n in forest) n.id: n};
    final children = <int?, List<OutlineNode>>{};
    for (final node in forest) {
      children.putIfAbsent(node.parentId, () => []).add(node);
    }
    final pending = [...?children[null]?.reversed];
    final outlineOrder = <int, int>{};
    while (pending.isNotEmpty) {
      final node = pending.removeLast();
      if (node.knowledge) outlineOrder[node.entityId] = outlineOrder.length;
      pending.addAll(children[node.id]?.reversed ?? const <OutlineNode>[]);
    }
    final paths = <int, String>{};
    for (final point in forest.where((n) => n.knowledge)) {
      var node = point;
      final names = [node.name];
      final visited = <int>{node.id};
      while (node.parentId != null) {
        final parent = byId[node.parentId];
        if (parent == null || !visited.add(parent.id)) {
          throw StateError('大纲路径无效');
        }
        names.insert(0, parent.name);
        node = parent;
      }
      paths[point.entityId] = names.join(' → ');
    }
    final rows =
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
              ])
              ..where(db.modules.examId.equals(examId))
              ..orderBy([OrderingTerm.asc(db.syllabusItems.id)]))
            .get();
    return rows.map((row) {
      final s = row.readTable(db.syllabusItems),
          k = row.readTable(db.knowledgePoints);
      final c = row.readTable(db.chapters), m = row.readTable(db.modules);
      return RequirementInfo(
        id: s.id,
        knowledgePointId: k.id,
        requirement: s.requirement,
        content: s.content,
        weight: s.weight,
        moduleId: m.id,
        moduleName: m.name,
        chapterId: c.id,
        knowledgePointName: k.name,
        path: paths[k.id] ?? '${m.name} → ${k.name}',
        outlineOrder: outlineOrder[k.id],
      );
    }).toList();
  }

  void _validate(String content, double weight) {
    if (content.trim().isEmpty) throw ArgumentError('考纲要求不能为空');
    if (!weight.isFinite || weight < 0) throw ArgumentError('权重必须是非负有限数');
  }

  Future<int> add(
    int kpId,
    String content, {
    String requirement = '未标注',
    double weight = 1,
  }) => db.transaction(() async {
    _validate(content, weight);
    final nodes = await OutlineRepository(db, examId).load();
    if (!nodes.any((n) => n.knowledge && n.entityId == kpId)) {
      throw StateError('考点不属于当前配置');
    }
    final existing = await (db.select(
      db.syllabusItems,
    )..where((s) => s.knowledgePointId.equals(kpId))).get();
    if (existing.isNotEmpty) throw StateError('一个考点只对应一条考纲要求，请编辑该考点或新增同级考点');
    await (db.update(db.knowledgePoints)..where((k) => k.id.equals(kpId)))
        .write(KnowledgePointsCompanion(name: Value(content.trim())));
    return db
        .into(db.syllabusItems)
        .insert(
          SyllabusItemsCompanion.insert(
            knowledgePointId: kpId,
            requirement: requirement.trim().isEmpty
                ? '未标注'
                : requirement.trim(),
            content: content.trim(),
            weight: Value(weight),
          ),
        );
  });
  Future<void> update(
    int id,
    String content, {
    required String requirement,
    required double weight,
  }) => db.transaction(() async {
    _validate(content, weight);
    final item = await _item(id);
    await (db.update(db.knowledgePoints)
          ..where((k) => k.id.equals(item.knowledgePointId)))
        .write(KnowledgePointsCompanion(name: Value(content.trim())));
    await (db.update(db.syllabusItems)..where((s) => s.id.equals(id))).write(
      SyllabusItemsCompanion(
        content: Value(content.trim()),
        requirement: Value(
          requirement.trim().isEmpty ? '未标注' : requirement.trim(),
        ),
        weight: Value(weight),
      ),
    );
  });
  Future<RequirementInfo> _item(int id) async => (await load()).firstWhere(
    (s) => s.id == id,
    orElse: () => throw StateError('要求不属于当前配置'),
  );
  Future<void> updateMastery(int id, String value) => db.transaction(() async {
    await _item(id);
    await (db.update(db.syllabusItems)..where((s) => s.id.equals(id))).write(
      SyllabusItemsCompanion(requirement: Value(value)),
    );
  });
  Future<void> delete(int id) => db.transaction(() async {
    final item = await _item(id);
    final forest = OutlineRepository(db, examId);
    final node = (await forest.load()).singleWhere(
      (n) => n.knowledge && n.entityId == item.knowledgePointId,
    );
    await forest.deleteKeepingChildren(node.id);
  });
  Future<void> assignQuestion(int questionId, int requirementId) =>
      db.transaction(() async {
        final s = await _item(requirementId);
        final question =
            await (db.select(db.questions).join([
                  innerJoin(
                    db.modules,
                    db.modules.id.equalsExp(db.questions.moduleId),
                  ),
                ])..where(
                  db.questions.id.equals(questionId) &
                      db.modules.examId.equals(examId),
                ))
                .getSingleOrNull();
        if (question == null) throw StateError('题目不属于当前配置');
        await (db.update(
          db.questions,
        )..where((q) => q.id.equals(questionId))).write(
          QuestionsCompanion(
            moduleId: Value(s.moduleId),
            chapterId: Value(s.chapterId),
            knowledgePointId: Value(s.knowledgePointId),
            syllabusItemId: Value(s.id),
          ),
        );
      });
  Future<Map<int, int>> realCounts() async {
    final ids = (await load()).map((s) => s.id).toList();
    final counts = {for (final id in ids) id: 0};
    final rows = await db
        .customSelect(
          '''$realQuestionRequirementLinks
      SELECT l.requirement_id, COUNT(*) AS question_count
      FROM real_question_requirements l
      JOIN questions q ON q.id = l.question_id
      JOIN modules m ON m.id = q.module_id
      WHERE m.exam_id = ?
      GROUP BY l.requirement_id''',
          variables: [Variable(examId)],
        )
        .get();
    for (final row in rows) {
      final id = row.read<int>('requirement_id');
      if (counts.containsKey(id)) counts[id] = row.read<int>('question_count');
    }
    return counts;
  }

  Future<void> useRealQuestionFrequency() => db.transaction(() async {
    final counts = await realCounts();
    if (!counts.values.any((count) => count > 0)) {
      throw StateError('尚无匹配到具体考纲要求的真题');
    }
    for (final entry in counts.entries) {
      final weight = frequencyBaseWeight + entry.value;
      await (db.update(db.syllabusItems)..where((s) => s.id.equals(entry.key)))
          .write(SyllabusItemsCompanion(weight: Value(weight)));
    }
  });

  Future<void> resetWeights() async {
    await db.customUpdate(
      '''UPDATE syllabus_items SET weight = 1
      WHERE knowledge_point_id IN (
        SELECT k.id
        FROM knowledge_points k
        JOIN chapters c ON c.id = k.chapter_id
        JOIN modules m ON m.id = c.module_id
        WHERE m.exam_id = ?
      )''',
      variables: [Variable(examId)],
      updates: {db.syllabusItems},
    );
  }
}
