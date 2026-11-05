import 'dart:convert';
import '../data/generation_repository.dart';
import '../models/models.dart';
import 'llm_client.dart';
import 'material_search.dart';
import 'paper_planner.dart';
import 'prompt_builder.dart';
import 'question_reviewer.dart';
import 'question_validator.dart';

class GenerationService {
  final GenerationRepository repo;
  final LLMClient llm;
  GenerationService({required this.repo, required this.llm});

  /// 生成一套完整模拟卷，返回 paperId。单题失败重试/丢弃，保证组卷完成。
  Future<int> generatePaper({required int examId, required String title}) async {
    final exam = await repo.getExamConfig(examId);
    final modules = await repo.getModules(examId);
    final kpsByModule = <int, List<KnowledgePointInfo>>{};
    for (final m in modules) {
      kpsByModule[m.id] = await repo.getKnowledgePoints(m.id);
    }
    final targets = planTargets(
      modules: modules,
      kpsByModule: kpsByModule,
      distribution: exam.distribution,
      totalQuestions: exam.distribution.isEmpty ? 40 : 0,
    );

    final paperId = await repo.insertPaper(
        PaperData(examId: examId, title: title, status: 'generating'));

    final materials = await repo.getAllMaterialTexts();
    var order = 1;
    for (final target in targets) {
      final syllabus = await repo.getSyllabus(target.knowledgePointId);
      final examples = await repo.getRealQuestions(target.knowledgePointId, limit: 2);
      final syllabusText = syllabus.map((s) => '[${s.requirement}] ${s.content}').join('\n');
      final examplesText = examples.map((q) =>
          '题干：${q.stem}\n选项：${q.options.join('；')}\n答案：${q.options[q.answerIndex]}\n解析：${q.explanation}').join('\n\n');
      final materialChunks = searchRelevantChunks(materials, target.knowledgePointName);
      final materialsText = materialChunks.join('\n\n');
      final prompt = buildPrompt(
        template: exam.promptTemplate,
        subjectName: target.moduleName,
        questionType: exam.questionTypes.join('、'),
        structure: exam.distribution.entries.map((e) => '${e.key}:${e.value}题').join('，'),
        syllabus: syllabusText,
        examples: examplesText,
        materials: materialsText,
      );

      for (var i = 0; i < target.count; i++) {
        final q = await _generateOne(
            moduleId: target.moduleId,
            knowledgePointId: target.knowledgePointId,
            knowledgePointName: target.knowledgePointName,
            syllabusText: syllabusText,
            prompt: prompt);
        if (q != null) {
          final qid = await repo.insertQuestion(q);
          await repo.insertPaperQuestion(paperId, qid, order++);
        }
      }
    }
    return paperId;
  }

  Future<QuestionData?> _generateOne({
    required int moduleId,
    required int knowledgePointId,
    required String knowledgePointName,
    required String syllabusText,
    required String prompt,
  }) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final raw = await llm.generateJson(
            systemPrompt: '你是考研命题专家，只输出 JSON。', userPrompt: prompt);
        final json = jsonDecode(raw) as Map<String, dynamic>;
        if (validateGeneratedQuestion(json) != null) continue;
        final g = GeneratedQuestion.fromJson(json);

        final review = await QuestionReviewer(llm: llm).review(
            q: g, knowledgePointName: knowledgePointName, syllabusText: syllabusText);
        if (review.pass) return _toQuestion(moduleId, knowledgePointId, g);
        final fixed = review.fixed;
        if (fixed != null && _isValidGenerated(fixed)) {
          return _toQuestion(moduleId, knowledgePointId, fixed);
        }
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  bool _isValidGenerated(GeneratedQuestion q) =>
      q.stem.trim().isNotEmpty &&
      q.options.length == 4 &&
      q.options.every((o) => o.trim().isNotEmpty) &&
      q.answerIndex >= 0 &&
      q.answerIndex <= 3;

  QuestionData _toQuestion(int moduleId, int knowledgePointId, GeneratedQuestion g) =>
      QuestionData(
        moduleId: moduleId,
        knowledgePointId: knowledgePointId,
        stem: g.stem,
        options: g.options,
        answerIndex: g.answerIndex,
        explanation: g.explanation,
        source: 'generated',
        difficulty: g.difficulty,
      );
}
