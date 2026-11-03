import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/services/generation_service.dart';
import 'package:mock_exam/src/services/knowledge_tree_builder.dart';
import 'package:mock_exam/src/services/llm_client.dart';
import 'package:mock_exam/src/services/material_parser.dart';
import 'package:mock_exam/src/services/question_matcher.dart';
import 'package:mock_exam/src/services/weight_calculator.dart';
import 'package:mock_exam/src/ui/providers.dart';

class _ScriptedLLM implements LLMClient {
  @override
  Future<String> generateJson({required String systemPrompt, required String userPrompt}) async {
    if (systemPrompt.contains('分类树')) {
      return '{"modules":[{"name":"数据结构","chapters":[{"name":"线性表","knowledge_points":[{"name":"顺序表","syllabus":[{"requirement":"掌握","content":"顺序表定义与操作"}]},{"name":"链表","syllabus":[{"requirement":"掌握","content":"链表操作"}]}]}]}]}';
    }
    if (systemPrompt.contains('匹配')) {
      return '{"knowledge_point_id":1}';
    }
    if (systemPrompt.contains('审核')) {
      return '{"pass":true,"issues":[]}';
    }
    return '{"stem":"测试题","options":["A","B","C","D"],"answer":0,"explanation":"解析","difficulty":"medium"}';
  }
}

void main() {
  test('完整流水线：导入大纲/真题 -> 匹配 -> 权重 -> 生成模拟卷', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedDefaultExam(db);
    final repo = DriftGenerationRepository(db);
    final llm = _ScriptedLLM();

    // 1. 大纲 -> 知识点树
    await KnowledgeTreeBuilder(llm: llm, repo: repo)
        .build(examId: 1, syllabusText: '考试大纲');
    final kps = await repo.getAllKnowledgePoints(1);
    expect(kps, hasLength(2));

    // 2. 真题 -> 匹配
    final qs = parseQuestions(
        '1. 顺序表删除元素的时间复杂度？\nA. O(1)\nB. O(n)\nC. O(log n)\nD. O(n^2)\n答案：B\n解析：略',
        moduleId: 1);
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
    final paperId = await GenerationService(repo: repo, llm: llm)
        .generatePaper(examId: 1, title: '集成测试卷');
    final paperQs = await repo.getPaperQuestions(paperId);

    expect(paperQs.length, 40);
    expect(paperQs.every((q) => q.source == 'generated'), isTrue);
  });
}
