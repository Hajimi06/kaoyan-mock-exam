import 'dart:convert';
import '../data/generation_repository.dart';
import '../models/models.dart';
import 'llm_client.dart';
import 'material_search.dart';
import 'paper_planner.dart';
import 'prompt_builder.dart';
import 'question_reviewer.dart';
import 'question_reviser.dart';
import 'question_validator.dart';

const _maxReviseRounds = 3;

class GenerationService {
  final GenerationRepository repo;
  final LLMClient llm;
  GenerationService({required this.repo, required this.llm});

  /// 生成一套模拟卷，返回 paperId（兼容旧调用）。
  Future<int> generatePaper({required int examId, required String title}) async {
    final ids = await generatePapers(examId: examId, title: title);
    return ids.first;
  }

  /// 生成 [parallelCount] 套平行卷，返回 paperId 列表。
  /// - [selectedKnowledgePointIds]：参与组卷的知识点范围（null = 全部）。
  /// - [dedup]：与已有生成题去重。
  /// - [totalQuestions]：无固定结构时的卷面总题数。
  Future<List<int>> generatePapers({
    required int examId,
    required String title,
    int parallelCount = 1,
    bool dedup = true,
    Set<int>? selectedKnowledgePointIds,
    int totalQuestions = 40,
  }) async {
    final exam = await repo.getExamConfig(examId);
    final modules = await repo.getModules(examId);
    final kpsByModule = <int, List<KnowledgePointInfo>>{};
    for (final m in modules) {
      kpsByModule[m.id] = await repo.getKnowledgePoints(m.id);
    }
    final groups = await repo.getGroups(examId);
    final hasGroups = groups.isNotEmpty;
    final targets = planTargets(
      modules: modules,
      kpsByModule: kpsByModule,
      distribution: exam.distribution,
      totalQuestions: (hasGroups || exam.distribution.isEmpty) ? totalQuestions : 0,
      selectedKpIds: selectedKnowledgePointIds,
      groups: groups,
    );

    final materials = await repo.getAllMaterialTexts();
    final usedStems = <String>{};
    if (dedup) {
      for (final s in await repo.getGeneratedStems(examId)) {
        usedStems.add(_norm(s));
      }
    }

    final paperIds = <int>[];
    for (var p = 0; p < parallelCount; p++) {
      final paperTitle = parallelCount > 1 ? '$title 第${p + 1}套' : title;
      final paperId = await repo.insertPaper(
          PaperData(examId: examId, title: paperTitle, status: 'generating'));
      paperIds.add(paperId);

      var order = 1;
      for (final target in targets) {
        final syllabus = await repo.getSyllabus(target.knowledgePointId);
        final examples = await repo.getRealQuestions(target.knowledgePointId, limit: 2);
        final syllabusText =
            syllabus.map((s) => '[${s.requirement}] ${s.content}').join('\n');
        final examplesText = examples
            .map((q) {
              final parts = ['题干：${q.stem}'];
              if (q.answerIndex >= 0 && q.answerIndex < q.options.length) {
                parts.add('选项：${q.options.join('；')}');
                parts.add('答案：${q.options[q.answerIndex]}');
              }
              if (q.explanation.isNotEmpty) {
                parts.add('解析：${q.explanation}');
              }
              return parts.join('\n');
            })
            .join('\n\n');
        final materialChunks =
            searchRelevantChunks(materials, target.knowledgePointName);
        final materialsText = materialChunks.join('\n\n');
        final prompt = buildPrompt(
          template: exam.promptTemplate,
          subjectName: target.moduleName,
          questionType: exam.questionTypes.join('、'),
          structure: exam.distribution.entries
              .map((e) => '${e.key}:${e.value}题')
              .join('，'),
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
              prompt: prompt,
              usedStems: usedStems);
          if (q != null) {
            final qid = await repo.insertQuestion(q);
            await repo.insertPaperQuestion(paperId, qid, order++);
          }
        }
      }
      await repo.updatePaperStatus(paperId, 'done');
    }
    return paperIds;
  }

  Future<QuestionData?> _generateOne({
    required int moduleId,
    required int knowledgePointId,
    required String knowledgePointName,
    required String syllabusText,
    required String prompt,
    required Set<String> usedStems,
  }) async {
    final reviewer = QuestionReviewer(llm: llm);
    final reviser = QuestionReviser(llm: llm);

    // 生成候选：最多 3 次，跳过非法 JSON 与重复题干。
    GeneratedQuestion? q;
    for (var i = 0; i < 3; i++) {
      try {
        final raw = await llm.generateJson(
            systemPrompt: '你是考研命题专家，只输出 JSON。', userPrompt: prompt);
        final json = jsonDecode(raw) as Map<String, dynamic>;
        if (validateGeneratedQuestion(json) != null) continue;
        final g = GeneratedQuestion.fromJson(json);
        if (usedStems.contains(_norm(g.stem))) continue;
        q = g;
        break;
      } catch (_) {
        continue;
      }
    }
    if (q == null) return null;
    var current = q;

    // 审核-优化循环：不通过就把「审核意见 + 原题」发回 LLM 优化，再审核。
    try {
      for (var round = 0; round < _maxReviseRounds; round++) {
        final review = await reviewer.review(
            q: current, knowledgePointName: knowledgePointName, syllabusText: syllabusText);
        if (review.pass) break;
        if (round == _maxReviseRounds - 1) return null;
        final revised = await reviser.revise(
            q: current,
            issues: review.issues,
            knowledgePointName: knowledgePointName,
            syllabusText: syllabusText);
        if (revised == null) return null;
        if (usedStems.contains(_norm(revised.stem))) return null;
        current = revised;
      }
    } catch (_) {
      return null; // 审核/优化出错，放弃该题，避免中断整卷
    }

    usedStems.add(_norm(current.stem));
    return _toQuestion(moduleId, knowledgePointId, current);
  }

  String _norm(String s) => s.replaceAll(RegExp(r'\s+'), '').toLowerCase();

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
