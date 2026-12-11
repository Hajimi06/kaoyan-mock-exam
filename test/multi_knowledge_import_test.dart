import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/data/requirement_repository.dart';
import 'package:mock_exam/src/services/question_json.dart';

void main() {
  test('unique within exam and multiple JSON links survive reload', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftGenerationRepository(db);
    Future<int> exam(String name) => db
        .into(db.exams)
        .insert(
          ExamsCompanion.insert(
            name: name,
            questionTypes: '[]',
            distribution: '{}',
            promptTemplate: '',
          ),
        );
    final e = await exam('一'), other = await exam('二');
    Future<int> chapter(int examId, String name) async {
      final m = await db
          .into(db.modules)
          .insert(
            ModulesCompanion.insert(examId: examId, name: name, orderIndex: 0),
          );
      return db
          .into(db.chapters)
          .insert(
            ChaptersCompanion.insert(moduleId: m, name: '章', orderIndex: 0),
          );
    }

    final c = await chapter(e, '数据结构'),
        c2 = await chapter(e, '网络'),
        c3 = await chapter(other, '数据结构');
    Future<int> point(int chapterId, String name) => db
        .into(db.knowledgePoints)
        .insert(
          KnowledgePointsCompanion.insert(chapterId: chapterId, name: name),
        );
    final tree = await point(c, '树');
    final stack = await point(c, '栈');
    await expectLater(point(c2, ' 树 '), throwsA(anything));
    await point(c3, '树');
    final module = (await repo.getModules(e)).first.id;
    final q = parseQuestionsJson(
      '{"questions":[{"type":"单选","stem":"题","options":["a","b"],"answer":0,"knowledgePoints":["树","栈"]}]}',
      module,
    ).single;
    final treeRequirement = await db
        .into(db.syllabusItems)
        .insert(
          SyllabusItemsCompanion.insert(
            knowledgePointId: tree,
            requirement: '未标注',
            content: '树',
          ),
        );
    final stackRequirement = await db
        .into(db.syllabusItems)
        .insert(
          SyllabusItemsCompanion.insert(
            knowledgePointId: stack,
            requirement: '未标注',
            content: '栈',
          ),
        );
    final importedId = await repo.insertQuestion(q);
    expect(
      (await repo.getAllQuestions(e)).single.knowledgePoints,
      containsAll(['树', '栈']),
    );
    final legacyId = await repo.insertQuestion(
      parseQuestionsJson(
        '{"questions":[{"type":"单选","stem":"旧题","options":["a","b"],"answer":0}]}',
        module,
      ).single,
    );
    final requirements = RequirementRepository(db, e);
    await requirements.assignQuestion(legacyId, treeRequirement);
    await requirements.assignQuestion(importedId, treeRequirement);
    expect(await requirements.realCounts(), {
      treeRequirement: 2,
      stackRequirement: 1,
    });
    expect(
      (await repo.getRequirementExamples(stackRequirement)).single.id,
      importedId,
    );
    expect(
      (await repo.getRequirementExamples(treeRequirement)).map((q) => q.id),
      unorderedEquals([legacyId, importedId]),
    );
  });
}
