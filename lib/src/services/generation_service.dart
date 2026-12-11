import '../data/requirement_repository.dart';
import 'requirement_planner.dart';

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../data/generation_repository.dart';
import '../models/models.dart';
import 'llm_client.dart';
import 'material_search.dart';
import 'paper_planner.dart';
import 'prompt_builder.dart';
import 'app_log.dart';
import 'generation_control.dart';
import 'question_reviewer.dart';
import 'question_reviser.dart';
import 'question_validator.dart';
import 'question_type_schema.dart';
import 'question_difficulty.dart';
import 'figure_plan.dart';
import 'figure_service.dart';
import 'image_store.dart';

const _maxReviseRounds = 3;
const _reviewBatchSize = 5;

typedef _PendingQuestion = ({
  QuestionReviewInput review,
  GenerationTarget target,
  QuestionDifficulty difficulty,
  int points,
  bool requireFigure,
});

class GenerationService {
  final GenerationRepository repo;
  final LLMClient llm;
  final FigureService figures;
  final Random random;
  final Future<String> Function(Uint8List) imageSaver;
  final Map<int, FigureGenerationResult> figureResults = {};
  GenerationService({
    required this.repo,
    required this.llm,
    FigureService? figures,
    Random? random,
    Future<String> Function(Uint8List)? imageSaver,
  }) : figures = figures ?? FigureService(),
       random = random ?? Random(),
       imageSaver = imageSaver ?? ImageStore.saveBytes;

  /// 生成一套模拟卷，返回 paperId（兼容旧调用）。
  Future<int> generatePaper({
    required int examId,
    required String title,
  }) async {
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
    Set<int>? selectedRequirementIds,
    int totalQuestions = 40,
    Map<String, int>? subjectDistribution,
    Map<String, int>? questionTypeCounts,
    Map<String, int> questionTypePoints = defaultQuestionPoints,
    List<int>? answerQuestionPoints,
    Map<QuestionDifficulty, int> difficultyRatio = defaultDifficultyRatio,
    FigureOptions figureOptions = const FigureOptions(),
    GenerationControl? control,
    void Function(GenerationProgress)? onProgress,
  }) async {
    figureResults.clear();
    if (control?.isCancelled == true) return [];
    if (figureOptions.enabled &&
        (llm is! VisionLLMClient || !(llm as VisionLLMClient).supportsVision)) {
      throw ArgumentError('请在全局设置确认出题模型支持图片输入后再启用带图题');
    }
    final exam = await repo.getExamConfig(examId);
    final modules = await repo.getModules(examId);
    final kpsByModule = <int, List<KnowledgePointInfo>>{};
    for (final m in modules) {
      kpsByModule[m.id] = await repo.getKnowledgePoints(m.id);
    }
    final distribution = subjectDistribution ?? exam.distribution;
    final groups = subjectDistribution?.isNotEmpty == true
        ? const <KpGroupInfo>[]
        : await repo.getGroups(examId);
    final hasGroups = groups.isNotEmpty;
    final source = repo is RequirementSource ? repo as RequirementSource : null;
    final legacyTargets = source == null
        ? planTargets(
            modules: modules,
            kpsByModule: kpsByModule,
            distribution: distribution,
            totalQuestions: (hasGroups || distribution.isEmpty)
                ? totalQuestions
                : 0,
            selectedKpIds: selectedKnowledgePointIds,
            groups: groups,
          )
        : <GenerationTarget>[];
    final requirements = source == null
        ? null
        : await source.getRequirements(examId);
    List<GenerationTarget> drawTargets() => requirements == null
        ? legacyTargets
        : (planRequirementTargets(
            requirements: requirements,
            distribution: distribution,
            totalQuestions: totalQuestions,
            groups: groups,
            selectedKpIds: selectedKnowledgePointIds,
            selectedRequirementIds: selectedRequirementIds,
            random: random,
          )..sort((a, b) {
            final left = a.syllabusItem as RequirementInfo;
            final right = b.syllabusItem as RequirementInfo;
            return (left.outlineOrder ?? left.id).compareTo(
              right.outlineOrder ?? right.id,
            );
          }));
    final initialTargets = drawTargets();
    if (initialTargets.isEmpty) throw StateError('所选范围没有权重大于0的考纲要求，请添加要求或调整权重');
    final points = {...defaultQuestionPoints, ...questionTypePoints};
    if (points.entries.any(
      (entry) =>
          !kQuestionTypes.contains(entry.key) ||
          !validQuestionPoints(entry.value),
    )) {
      throw ArgumentError('题型分值必须是 1–1000 的整数');
    }
    final typePlan = planQuestionTypes(
      questionTypeCounts,
      initialTargets.fold<int>(0, (sum, target) => sum + target.count),
    );
    final difficultyPlan = planQuestionDifficulties(
      difficultyRatio,
      typePlan.length,
    );
    final answerCount = typePlan
        .where((type) => type == kQuestionTypeAnswer)
        .length;
    final answerPoints = answerQuestionPoints == null
        ? List.filled(answerCount, points[kQuestionTypeAnswer]!)
        : List<int>.of(answerQuestionPoints);
    if (answerPoints.length != answerCount ||
        !answerPoints.every(validQuestionPoints)) {
      throw ArgumentError('须为每道解答题设置 1–1000 的整数分值');
    }
    final materials = await repo.getAllMaterialTexts(examId);
    final usedStems = <String>{};
    if (dedup) {
      for (final s in await repo.getGeneratedStems(examId)) {
        usedStems.add(_norm(s));
      }
    }

    final paperIds = <int>[];
    var generated = 0, processed = 0;
    int? activePaper;
    var savedInActivePaper = 0;
    void report(int paper) => onProgress?.call((
      generated: generated,
      processed: processed,
      total: typePlan.length * parallelCount,
      paper: paper,
      papers: parallelCount,
    ));
    try {
      for (var p = 0; p < parallelCount; p++) {
        await control?.checkpoint();
        final targets = p == 0 ? initialTargets : drawTargets();
        final figureSlots = figureOptions.plan(typePlan.length, random);
        var actualFigures = 0;
        final paperTitle = parallelCount > 1 ? '$title 第${p + 1}套' : title;
        final paperId = await repo.insertPaper(
          PaperData(examId: examId, title: paperTitle, status: 'generating'),
        );
        paperIds.add(paperId);
        activePaper = paperId;
        savedInActivePaper = 0;
        report(p + 1);

        var order = 1;
        var slot = 0;
        var answerIndex = 0;
        final pending = <_PendingQuestion?>[];
        final pendingStems = <String>{};
        bool isUsedStem(String stem) {
          final key = _norm(stem);
          return usedStems.contains(key) || pendingStems.contains(key);
        }

        Future<void> finishSlot(
          _PendingQuestion? candidate, {
          ReviewResult? firstReview,
        }) async {
          await control?.checkpoint();
          if (candidate != null) {
            pendingStems.remove(_norm(candidate.review.question.stem));
            final q = await _finishReview(
              candidate,
              control: control,
              firstReview: firstReview,
              isUsedStem: isUsedStem,
            );
            if (q != null) {
              if (q.hasFigure) actualFigures++;
              Future<void> save() async {
                final qid = await repo.insertQuestion(q);
                await repo.insertPaperQuestion(
                  paperId,
                  qid,
                  order,
                  points: candidate.points,
                );
              }

              final repository = repo;
              if (repository is DriftGenerationRepository) {
                await repository.db.transaction(save);
              } else {
                await save();
              }
              usedStems.add(_norm(q.stem));
              order++;
              generated++;
              savedInActivePaper++;
            }
          }
          processed++;
          report(p + 1);
        }

        Future<void> flushPending() async {
          final inputs = {
            for (var i = 0; i < pending.length; i++)
              if (pending[i] case final candidate?) i + 1: candidate.review,
          };
          var results = <int, ReviewResult>{};
          if (inputs.length > 1) {
            await control?.checkpoint();
            try {
              results = await trackModelStage(
                ModelRequestStage.review,
                () => QuestionReviewer(llm: llm).reviewBatch(inputs),
              );
            } on GenerationCancelled {
              rethrow;
            } catch (error, stack) {
              AppLog.record(
                AppLogEvent.candidateRejected,
                level: AppLogLevel.warning,
                error: error,
                stack: stack,
              );
            }
          }
          for (var i = 0; i < pending.length; i++) {
            await finishSlot(pending[i], firstReview: results[i + 1]);
          }
          pending.clear();
        }

        for (final target in targets) {
          final syllabus = target.syllabusItem == null
              ? await repo.getSyllabus(target.knowledgePointId)
              : [target.syllabusItem!];
          final examples = target.syllabusItem != null && source != null
              ? await source.getRequirementExamples(target.syllabusItem!.id)
              : await repo.getRealQuestions(target.knowledgePointId, limit: 2);
          final syllabusText = syllabus
              .map((s) => '[${s.requirement}] ${s.content}')
              .join('\n');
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
          final materialChunks = searchRelevantChunks(
            materials,
            target.knowledgePointName,
          );
          final materialsText = materialChunks.join('\n\n');
          final prompt = buildPrompt(
            template: exam.promptTemplate == legacyDefaultPromptTemplate
                ? defaultPromptTemplate
                : exam.promptTemplate,
            subjectName: target.moduleName,
            knowledgePointName: target.knowledgePointName,
            knowledgePointPath: target.path.isEmpty
                ? '${target.moduleName} → ${target.knowledgePointName}'
                : target.path,
            questionType: '{本题题型}',
            structure: distribution.entries
                .map((e) => '${e.key}:${e.value}题')
                .join('，'),
            syllabus: syllabusText,
            examples: examplesText,
            materials: materialsText,
          );

          for (var i = 0; i < target.count; i++) {
            await control?.checkpoint();
            final requireFigure = figureSlots.contains(slot);
            if (requireFigure && pending.isNotEmpty) await flushPending();
            final type = typePlan[slot];
            final difficulty = difficultyPlan[slot++];
            final questionPoints = type == kQuestionTypeAnswer
                ? answerPoints[answerIndex++]
                : points[type]!;
            final fullPoints = type == kQuestionTypeAnswer
                ? questionPoints
                : null;
            final q = await _generateCandidate(
              control: control,
              type: type,
              difficulty: difficulty,
              answerPoints: fullPoints,
              requireFigure: requireFigure,
              prompt:
                  '${prompt.replaceAll('{本题题型}', type)}\n${difficulty.prompt}\n${questionTypeSchema(type, difficulty: difficulty.name)}\n${requireFigure ? figurePrompt : '本题不配图，不输出figure字段，题干不得引用未提供的图。'}',
              isUsedStem: isUsedStem,
            );
            final _PendingQuestion? candidate = q == null
                ? null
                : (
                    review: (
                      question: q,
                      knowledgePointName: target.knowledgePointName,
                      syllabusText: '大纲路径：${target.path}\n$syllabusText',
                      answerPoints: fullPoints,
                    ),
                    target: target,
                    difficulty: difficulty,
                    points: questionPoints,
                    requireFigure: requireFigure,
                  );
            if (requireFigure) {
              await finishSlot(candidate);
            } else {
              if (q != null) pendingStems.add(_norm(q.stem));
              pending.add(candidate);
              if (pending.length == _reviewBatchSize) await flushPending();
            }
          }
        }
        await flushPending();
        if (control?.isCancelled == true &&
            savedInActivePaper < typePlan.length) {
          throw const GenerationCancelled();
        }
        figureResults[paperId] = FigureGenerationResult(
          planned: figureSlots.length,
          actual: actualFigures,
        );
        await repo.updatePaperStatus(paperId, 'done');
        activePaper = null;
      }
    } on GenerationCancelled {
      if (activePaper != null) {
        await repo.updatePaperStatus(
          activePaper,
          savedInActivePaper == 0 ? 'cancelled_empty' : 'cancelled',
        );
      }
    }
    return paperIds;
  }

  Future<GeneratedQuestion?> _generateCandidate({
    required GenerationControl? control,
    required String type,
    required QuestionDifficulty difficulty,
    required int? answerPoints,
    required bool requireFigure,
    required String prompt,
    required bool Function(String) isUsedStem,
  }) async {
    // 生成候选：最多 3 次，跳过非法 JSON 与重复题干。
    for (var i = 0; i < 3; i++) {
      await control?.checkpoint();
      try {
        final raw = await trackModelStage(
          ModelRequestStage.generation,
          () => llm.generateJson(
            systemPrompt: '你是考研命题专家，只输出 JSON。',
            userPrompt: answerPoints == null
                ? prompt
                : '$prompt\n${answerPointsGuidance(answerPoints)}',
          ),
        );
        await control?.checkpoint();
        final json = jsonDecode(raw) as Map<String, dynamic>;
        if (validateGeneratedQuestion(
              json,
              expectedType: type,
              requireFigure: requireFigure,
            ) !=
            null) {
          AppLog.record(
            AppLogEvent.candidateRejected,
            level: AppLogLevel.warning,
          );
          continue;
        }
        final g = GeneratedQuestion.fromJson({
          ...json,
          'type': type,
          'difficulty': difficulty.name,
        });
        if (!isUsedStem(g.stem)) return g;
      } on GenerationCancelled {
        rethrow;
      } catch (error, stack) {
        await control?.checkpoint();
        AppLog.record(
          AppLogEvent.candidateRejected,
          level: AppLogLevel.warning,
          error: error,
          stack: stack,
        );
        continue;
      }
    }
    return null;
  }

  Future<QuestionData?> _finishReview(
    _PendingQuestion candidate, {
    required GenerationControl? control,
    required ReviewResult? firstReview,
    required bool Function(String) isUsedStem,
  }) async {
    final reviewer = QuestionReviewer(llm: llm);
    final reviser = QuestionReviser(llm: llm);
    final (:question, :knowledgePointName, :syllabusText, :answerPoints) =
        candidate.review;
    final target = candidate.target;
    final difficulty = candidate.difficulty;
    final requireFigure = candidate.requireFigure;
    var current = question;

    Uint8List? finalImage;
    try {
      for (var round = 0; round < _maxReviseRounds; round++) {
        await control?.checkpoint();
        Uint8List? image;
        ReviewResult review;
        try {
          if (requireFigure) {
            image = await figures.create(
              current.figure!,
              beforeModelRequest: control?.checkpoint,
            );
            await control?.checkpoint();
          }
          review =
              (round == 0 ? firstReview : null) ??
              await trackModelStage(
                ModelRequestStage.review,
                () => reviewer.review(
                  q: current,
                  knowledgePointName: knowledgePointName,
                  syllabusText: syllabusText,
                  image: image,
                  answerPoints: answerPoints,
                ),
              );
        } on GenerationCancelled {
          rethrow;
        } catch (error, stack) {
          AppLog.record(
            AppLogEvent.candidateRejected,
            level: AppLogLevel.warning,
            error: error,
            stack: stack,
          );
          review = ReviewResult(pass: false, issues: ['配图生成或审核失败：$error']);
        }
        await control?.checkpoint();
        if (review.pass) {
          finalImage = image;
          break;
        }
        if (round == _maxReviseRounds - 1) {
          AppLog.record(
            AppLogEvent.candidateRejected,
            level: AppLogLevel.warning,
          );
          return null;
        }
        final revised = await trackModelStage(
          ModelRequestStage.revision,
          () => reviser.revise(
            q: current,
            issues: review.issues,
            knowledgePointName: knowledgePointName,
            syllabusText: syllabusText,
            requireFigure: requireFigure,
            difficulty: difficulty,
            answerPoints: answerPoints,
          ),
        );
        await control?.checkpoint();
        if (revised == null || isUsedStem(revised.stem)) {
          return null;
        }
        current = revised;
      }
      final images = finalImage == null
          ? <String>[]
          : [await imageSaver(finalImage)];
      return _toQuestion(
        target.moduleId,
        target.knowledgePointId,
        current,
        images,
        target.syllabusItem?.id,
        target.chapterId,
      );
    } on GenerationCancelled {
      rethrow;
    } catch (error, stack) {
      AppLog.record(
        AppLogEvent.candidateRejected,
        level: AppLogLevel.error,
        error: error,
        stack: stack,
      );
      return null;
    }
  }

  String _norm(String s) => s.replaceAll(RegExp(r'\s+'), '').toLowerCase();

  QuestionData _toQuestion(
    int moduleId,
    int knowledgePointId,
    GeneratedQuestion g,
    List<String> images,
    int? syllabusItemId,
    int? chapterId,
  ) => QuestionData(
    moduleId: moduleId,
    chapterId: chapterId,
    syllabusItemId: syllabusItemId,
    knowledgePointId: knowledgePointId,
    stem: g.stem,
    options: g.options,
    answerIndex: g.answerIndex,
    explanation: g.explanation,
    source: 'generated',
    images: images,
    hasFigure: images.isNotEmpty,
    type: g.type,
    answerJson: g.answerJson,
    difficulty: g.difficulty,
  );
}

class FigureGenerationResult {
  final int planned, actual;
  const FigureGenerationResult({required this.planned, required this.actual});
}
