import 'package:flutter_test/flutter_test.dart';

import 'dart:convert';
import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:mock_exam/src/services/figure_plan.dart';
import 'package:mock_exam/src/services/figure_service.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/generation_service.dart';
import 'package:mock_exam/src/services/generation_control.dart';
import 'package:mock_exam/src/services/question_difficulty.dart';
import 'package:mock_exam/src/services/llm_client.dart';

class _FakeRepo implements GenerationRepository {
  final ExamConfig exam;
  final Map<int, List<ModuleInfo>> modules;
  final Map<int, List<KnowledgePointInfo>> kps;
  final Map<int, List<SyllabusItemInfo>> syllabus;
  _FakeRepo({
    required this.exam,
    required this.modules,
    required this.kps,
    required this.syllabus,
  });
  final savedQuestions = <QuestionData>[];
  final paperQuestions = <(int, int, int)>[];
  final paperQuestionPoints = <int?>[];
  final statuses = <String>[];
  int? paperId;
  int? materialExam;
  int _paperSeq = 0;
  List<String> generatedStems = [];

  @override
  Future<ExamConfig> getExamConfig(int examId) async => exam;
  @override
  Future<List<ModuleInfo>> getModules(int examId) async =>
      modules[examId] ?? [];
  @override
  Future<List<KnowledgePointInfo>> getKnowledgePoints(int moduleId) async =>
      kps[moduleId] ?? [];
  @override
  Future<List<KnowledgePointInfo>> getAllKnowledgePoints(int examId) async =>
      [];
  @override
  Future<List<SyllabusItemInfo>> getSyllabus(int knowledgePointId) async =>
      syllabus[knowledgePointId] ?? [];
  @override
  Future<List<KpGroupInfo>> getGroups(int examId) async => [];
  @override
  Future<int> createGroup(
    int examId,
    String name,
    int fixedCount,
    List<int> kpIds,
  ) async => 0;
  @override
  Future<void> updateGroup(
    int groupId,
    String name,
    int fixedCount,
    List<int> kpIds,
  ) async {}
  @override
  Future<void> deleteGroup(int groupId) async {}
  @override
  Future<List<QuestionData>> getRealQuestions(
    int knowledgePointId, {
    int limit = 2,
  }) async => [];
  @override
  Future<List<QuestionData>> getQuestionsWithoutKnowledgePoint(
    int examId,
  ) async => [];
  @override
  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree) async {}
  @override
  Future<int> insertQuestion(QuestionData q) async {
    savedQuestions.add(q);
    return savedQuestions.length;
  }

  @override
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId) async {}
  @override
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId) async =>
      {};
  @override
  Future<void> updateKnowledgePointWeight(int kpId, double weight) async {}
  @override
  Future<int> insertPaper(PaperData p) async {
    paperId = ++_paperSeq;
    return paperId!;
  }

  @override
  Future<void> updatePaperStatus(int paperId, String status) async {
    statuses.add(status);
  }

  @override
  Future<void> insertPaperQuestion(
    int paperId,
    int questionId,
    int orderIndex, {
    int? points,
  }) async {
    paperQuestions.add((paperId, questionId, orderIndex));
    paperQuestionPoints.add(points);
  }

  @override
  Future<List<QuestionData>> getPaperQuestions(int paperId) async => [];
  @override
  Future<List<PaperData>> getPapers(int examId) async => [];
  @override
  Future<List<String>> getGeneratedStems(int examId) async => generatedStems;
  @override
  Future<void> insertAttempt(AttemptData a) async {}
  @override
  Future<List<QuestionData>> getWrongQuestions() async => [];
  @override
  Future<List<KpAccuracy>> getKnowledgePointAccuracy(int examId) async => [];
  @override
  Future<List<ChapterInfo>> getChapters(int examId) async => [];
  @override
  Future<int> addChapter(int moduleId, String name) async => 0;
  @override
  Future<void> renameChapter(int chapterId, String name) async {}
  @override
  Future<void> deleteChapter(int chapterId) async {}
  @override
  Future<Map<int, List<SyllabusItemInfo>>> getSyllabusForExam(
    int examId,
  ) async => {};
  @override
  Future<int> addKnowledgePoint(int chapterId, String name) async => 0;
  @override
  Future<void> renameKnowledgePoint(int kpId, String name) async {}
  @override
  Future<void> deleteKnowledgePoint(int kpId) async {}
  @override
  Future<List<QuestionData>> getAllQuestions(int examId) async => [];
  @override
  Future<void> deleteQuestion(int questionId) async {}
  @override
  Future<int> insertMaterial(int examId, String title, String rawText) async =>
      0;
  @override
  Future<List<String>> getAllMaterialTexts(int examId) async {
    materialExam = examId;
    return [];
  }

  @override
  Future<List<MaterialDocInfo>> getMaterials(int examId) async => [];
  @override
  Future<int> getUnassignedMaterialCount() async => 0;
  @override
  Future<void> deleteMaterial(int examId, int materialId) async {}
  @override
  Future<void> assignUnassignedMaterials(int examId) async {}
  @override
  Future<List<ExamConfig>> getAllExams() async => [];
  @override
  Future<bool> examNameExists(String name, {int? excludeId}) async => false;
  @override
  Future<int> createExam(String name) async => 0;
  @override
  Future<void> renameExam(int examId, String name) async {}
  @override
  Future<int> copyExam(int sourceId, String newName) async => 0;
  @override
  Future<void> deleteExam(int examId) async {}
  @override
  Future<ApiConfig> getApiConfig() async => ApiConfig.empty;
  @override
  Future<void> saveApiConfig(ApiConfig config) async {}
}

class _FakeLLM implements LLMClient {
  int calls = 0;
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    calls++;
    if (systemPrompt.contains('审核')) {
      return '{"pass":true,"issues":[]}';
    }
    return '{"stem":"题$calls","options":["1","2","3","4"],"answer":0,"explanation":"解析","difficulty":"medium"}';
  }
}

class _DedupLLM implements LLMClient {
  int q = 0;
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    if (systemPrompt.contains('审核')) {
      return '{"pass":true,"issues":[]}';
    }
    q++;
    return '{"stem":"题$q","options":["1","2","3","4"],"answer":0,"explanation":"x","difficulty":"medium"}';
  }
}

class _ReviseLLM implements LLMClient {
  int reviewCalls = 0;
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    if (systemPrompt.contains('改进')) {
      return '{"stem":"改进稿","options":["1","2","3","4"],"answer":1,"explanation":"修正解析","difficulty":"medium"}';
    }
    if (systemPrompt.contains('审核')) {
      reviewCalls++;
      return reviewCalls == 1
          ? '{"pass":false,"issues":["答案错误"]}'
          : '{"pass":true,"issues":[]}';
    }
    return '{"stem":"初稿","options":["1","2","3","4"],"answer":0,"explanation":"解析","difficulty":"medium"}';
  }
}

void main() {
  test('无图题最多五道一批，批审响应乱序也按原卷顺序保存', () async {
    final repo = _figureRepo();
    final llm = _BatchReviewLLM();
    await GenerationService(
      repo: repo,
      llm: llm,
    ).generatePapers(examId: 1, title: '批审', subjectDistribution: {'A': 8});
    expect(llm.batchSizes, [5, 3]);
    expect(llm.individualReviews, isEmpty);
    expect(llm.revisions, isEmpty);
    expect(repo.savedQuestions.map((q) => q.stem), [
      for (var i = 1; i <= 8; i++) '题$i',
    ]);
  });

  test('批审拒绝的题单独修改，漏审或编号重复的题单独重审', () async {
    final repo = _figureRepo();
    final llm = _BatchReviewLLM(partial: true);
    await GenerationService(
      repo: repo,
      llm: llm,
    ).generatePapers(examId: 1, title: '部分通过', subjectDistribution: {'A': 5});
    expect(llm.batchSizes, [5]);
    expect(llm.revisions, ['题2']);
    expect(llm.individualReviews, ['修订题2', '题3', '题4']);
    expect(repo.savedQuestions.map((q) => q.stem), [
      '题1',
      '修订题2',
      '题3',
      '题4',
      '题5',
    ]);
  });

  test('批审请求期间取消，不保存这批候选题', () async {
    final repo = _figureRepo();
    final gate = Completer<void>();
    final llm = _BatchReviewLLM(batchGate: gate.future);
    final control = GenerationControl();
    final generation = GenerationService(repo: repo, llm: llm).generatePapers(
      examId: 1,
      title: '取消批审',
      subjectDistribution: {'A': 5},
      control: control,
    );
    await llm.batchStarted.future;
    control.cancel();
    gate.complete();
    expect(await generation, [1]);
    expect(repo.savedQuestions, isEmpty);
    expect(repo.statuses, ['cancelled_empty']);
    expect(llm.individualReviews, isEmpty);
  });

  test('生成一套试卷：题数正确且已保存', () async {
    final repo = _FakeRepo(
      exam: ExamConfig(
        id: 1,
        name: '408',
        questionTypes: ['单选'],
        distribution: {'A': 2},
        promptTemplate: '{科目名}-{题型}-{组卷结构}-{考纲内容}-{真题样例}',
      ),
      modules: {
        1: [ModuleInfo(id: 1, name: 'A', orderIndex: 1)],
      },
      kps: {
        1: [
          KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 1.0),
          KnowledgePointInfo(id: 2, chapterId: 1, name: 'k2', weight: 1.0),
        ],
      },
      syllabus: {
        1: [
          SyllabusItemInfo(
            id: 1,
            knowledgePointId: 1,
            requirement: '掌握',
            content: 'c1',
          ),
        ],
      },
    );
    final llm = _FakeLLM();
    final service = GenerationService(repo: repo, llm: llm);

    final id = await service.generatePaper(examId: 1, title: '模拟卷1');

    expect(id, 1);
    expect(repo.materialExam, 1);
    expect(repo.savedQuestions.length, 2);
    expect(repo.paperQuestions.length, 2);
  });

  test('平行卷：生成指定套数，每套独立入卷', () async {
    final repo = _FakeRepo(
      exam: ExamConfig(
        id: 1,
        name: '408',
        questionTypes: ['单选'],
        distribution: {'A': 2},
        promptTemplate: '{科目名}',
      ),
      modules: {
        1: [ModuleInfo(id: 1, name: 'A', orderIndex: 1)],
      },
      kps: {
        1: [
          KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 1.0),
          KnowledgePointInfo(id: 2, chapterId: 1, name: 'k2', weight: 1.0),
        ],
      },
      syllabus: {
        1: [
          SyllabusItemInfo(
            id: 1,
            knowledgePointId: 1,
            requirement: '掌握',
            content: 'c1',
          ),
        ],
      },
    );
    final service = GenerationService(repo: repo, llm: _FakeLLM());

    final ids = await service.generatePapers(
      examId: 1,
      title: 't',
      parallelCount: 3,
    );

    expect(ids.length, 3);
    expect(repo.savedQuestions.length, 6);
    expect(repo.paperQuestions.length, 6);
  });

  test('去重：跳过与已有生成题相同的题干', () async {
    final repo = _FakeRepo(
      exam: ExamConfig(
        id: 1,
        name: '408',
        questionTypes: ['单选'],
        distribution: {'A': 1},
        promptTemplate: '{科目名}',
      ),
      modules: {
        1: [ModuleInfo(id: 1, name: 'A', orderIndex: 1)],
      },
      kps: {
        1: [KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 1.0)],
      },
      syllabus: {
        1: [
          SyllabusItemInfo(
            id: 1,
            knowledgePointId: 1,
            requirement: '掌握',
            content: 'c1',
          ),
        ],
      },
    );
    repo.generatedStems = ['题1'];
    final service = GenerationService(repo: repo, llm: _DedupLLM());

    await service.generatePapers(examId: 1, title: 't');

    expect(repo.savedQuestions, hasLength(1));
    expect(repo.savedQuestions.single.stem, '题2');
  });

  test('审核不通过：带意见+原题优化后再次审核', () async {
    final repo = _FakeRepo(
      exam: ExamConfig(
        id: 1,
        name: '408',
        questionTypes: ['单选'],
        distribution: {'A': 1},
        promptTemplate: '{科目名}',
      ),
      modules: {
        1: [ModuleInfo(id: 1, name: 'A', orderIndex: 1)],
      },
      kps: {
        1: [KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 1.0)],
      },
      syllabus: {
        1: [
          SyllabusItemInfo(
            id: 1,
            knowledgePointId: 1,
            requirement: '掌握',
            content: 'c1',
          ),
        ],
      },
    );
    final service = GenerationService(repo: repo, llm: _ReviseLLM());

    await service.generatePapers(examId: 1, title: 't');

    expect(repo.savedQuestions, hasLength(1));
    expect(repo.savedQuestions.single.stem, '改进稿');
  });

  test(
    'mixed types are preserved through revision and parallel papers',
    () async {
      final repo = _FakeRepo(
        exam: ExamConfig(
          id: 1,
          name: 'x',
          questionTypes: ['单选'],
          distribution: {'A': 4},
          promptTemplate: defaultPromptTemplate,
        ),
        modules: {
          1: [ModuleInfo(id: 1, name: 'A', orderIndex: 1)],
        },
        kps: {
          1: [KnowledgePointInfo(id: 1, chapterId: 1, name: 'k', weight: 1)],
        },
        syllabus: {},
      );
      await GenerationService(repo: repo, llm: _MixedLLM()).generatePapers(
        examId: 1,
        title: 'mixed',
        parallelCount: 2,
        questionTypeCounts: {for (final t in kQuestionTypes) t: 1},
      );
      expect(repo.savedQuestions, hasLength(8));
      for (final t in kQuestionTypes) {
        expect(repo.savedQuestions.where((q) => q.type == t), hasLength(2));
      }
      expect(
        repo.savedQuestions
            .where((q) => q.type != kQuestionTypeSingle)
            .every((q) => q.answerJson != null && q.answerIndex == -1),
        true,
      );
    },
  );
  test('reports saved progress, pauses the next request and cancels remaining work', () async {
    final repo = _figureRepo();
    final llm = _BatchReviewLLM();
    final control = GenerationControl();
    final paused = Completer<void>();
    final updates = <GenerationProgress>[];
    final generation = GenerationService(repo: repo, llm: llm).generatePapers(
      examId: 1,
      title: '可暂停套卷',
      parallelCount: 2,
      subjectDistribution: {'A': 3},
      control: control,
      onProgress: (progress) {
        updates.add(progress);
        if (progress.generated == 1 && !paused.isCompleted) {
          control.pause();
          paused.complete();
        }
        if (progress.generated == 2) control.cancel();
      },
    );
    await paused.future;
    await Future<void>.delayed(Duration.zero);
    expect(llm.batchSizes, [3]);
    expect(llm.individualReviews, isEmpty);
    expect(repo.paperQuestions, hasLength(1));
    control.resume();
    expect(await generation, [1]);
    expect(updates.map((p) => p.generated), [0, 1, 2]);
    expect(updates.last.total, 6);
    expect(repo.paperQuestions, hasLength(2));
    expect(repo.statuses, ['cancelled']);
  });

  test(
    'cancel during a model request preserves no unreviewed questions',
    () async {
      final repo = _figureRepo();
      final llm = _PendingGenerationLLM();
      final control = GenerationControl();
      final generation = GenerationService(repo: repo, llm: llm).generatePapers(
        examId: 1,
        title: '取消',
        subjectDistribution: {'A': 2},
        control: control,
      );
      await llm.started.future;
      control.cancel();
      llm.finish.complete(
        '{"type":"单选","stem":"题目","options":["甲","乙","丙","丁"],"answer":0,"explanation":"解析"}',
      );
      expect(await generation, [1]);
      expect(llm.calls, 1);
      expect(repo.savedQuestions, isEmpty);
      expect(repo.statuses, ['cancelled_empty']);
    },
  );

  test(
    'cancelling a failed last retry does not mark an empty paper done',
    () async {
      final repo = _figureRepo();
      final llm = _PendingGenerationLLM(holdAt: 3);
      final control = GenerationControl();
      final generation = GenerationService(repo: repo, llm: llm).generatePapers(
        examId: 1,
        title: '最后一次重试',
        subjectDistribution: {'A': 1},
        control: control,
      );
      await llm.started.future;
      control.cancel();
      llm.finish.complete('{}');
      await generation;
      expect(llm.calls, 3);
      expect(repo.statuses, ['cancelled_empty']);
    },
  );

  test('difficulty ratio sets per-paper quotas and each slot prompt', () async {
    final normal = planQuestionDifficulties(defaultDifficultyRatio, 40);
    expect(
      QuestionDifficulty.values.map((d) => normal.where((v) => v == d).length),
      [17, 17, 6],
    );
    final repo = _figureRepo();
    final llm = _MixedLLM()..rejected = true;
    await GenerationService(repo: repo, llm: llm).generatePapers(
      examId: 1,
      title: '分档',
      parallelCount: 2,
      subjectDistribution: {'A': 3},
      difficultyRatio: {
        QuestionDifficulty.easy: 1,
        QuestionDifficulty.medium: 0,
        QuestionDifficulty.hard: 2,
      },
    );
    expect(repo.savedQuestions.map((q) => q.difficulty), [
      'hard',
      'easy',
      'hard',
      'hard',
      'easy',
      'hard',
    ]);
    expect(
      llm.prompts.where((p) => p.contains(QuestionDifficulty.hard.prompt)),
      hasLength(4),
    );
    expect(
      llm.prompts.where((p) => p.contains(QuestionDifficulty.easy.prompt)),
      hasLength(2),
    );
  });

  test('answer points reach generation, review and revision', () async {
    final repo = _figureRepo();
    final llm = _MixedLLM();
    await GenerationService(repo: repo, llm: llm).generatePapers(
      examId: 1,
      title: '解答题',
      subjectDistribution: {'A': 1},
      questionTypeCounts: {kQuestionTypeAnswer: 1},
      questionTypePoints: {kQuestionTypeAnswer: 12},
    );
    expect(repo.savedQuestions.single.type, kQuestionTypeAnswer);
    expect(llm.prompts, hasLength(4));
    for (final prompt in llm.prompts) {
      expect(prompt, contains('本题满分：12 分'));
    }
    expect(llm.prompts.first, contains('评分点'));
    expect(llm.prompts[1], contains('合计'));
    expect(llm.prompts[2], contains('评分点'));
  });

  test(
    'distinct answer points reach the model and persist in each parallel paper',
    () async {
      final repo = _figureRepo();
      final llm = _MixedLLM();
      final ids = await GenerationService(repo: repo, llm: llm).generatePapers(
        examId: 1,
        title: '解答题',
        subjectDistribution: {'A': 3},
        questionTypeCounts: {kQuestionTypeAnswer: 2, kQuestionTypeSingle: 1},
        answerQuestionPoints: [12, 8],
        parallelCount: 2,
      );
      expect(ids, hasLength(2));
      expect(repo.paperQuestionPoints, [12, 2, 8, 12, 2, 8]);
      final score = RegExp(r'本题满分：(\d+) 分');
      final generationPrompts = llm.prompts.where(
        (prompt) => prompt.contains('本次只生成') && score.hasMatch(prompt),
      );
      expect(
        generationPrompts.map((prompt) => score.firstMatch(prompt)!.group(1)),
        ['12', '8', '12', '8'],
      );
      expect(llm.batchPoints, [
        [12, 8],
        [12, 8],
      ]);
    },
  );

  test(
    'figure quotas persist actual reviewed images across independent papers',
    () async {
      final repo = _figureRepo();
      final llm = _VisionFake();
      final service = GenerationService(
        repo: repo,
        llm: llm,
        figures: _FigureFake(),
        random: Random(12),
        imageSaver: (bytes) async {
          expect(bytes, [1, 2, 3]);
          return 'saved.png';
        },
      );
      final ids = await service.generatePapers(
        examId: 1,
        title: '图卷',
        parallelCount: 4,
        figureOptions: const FigureOptions(
          enabled: true,
          minPercent: 20,
          maxPercent: 50,
        ),
      );
      expect(repo.savedQuestions, hasLength(40));
      for (final id in ids) {
        final report = service.figureResults[id]!;
        expect(report.planned, inInclusiveRange(2, 5));
        expect(report.actual, report.planned);
      }
      expect(
        service.figureResults.values.map((r) => r.planned).toSet().length,
        greaterThan(1),
      );
      expect(
        repo.savedQuestions
            .where((q) => q.hasFigure)
            .every((q) => q.images.single == 'saved.png'),
        true,
      );
      expect(
        llm.imageReviews,
        repo.savedQuestions.where((q) => q.hasFigure).length,
      );
    },
  );
  test(
    'text-only model refuses figure requests before creating papers',
    () async {
      final repo = _figureRepo();
      await expectLater(
        GenerationService(repo: repo, llm: _FakeLLM()).generatePapers(
          examId: 1,
          title: '图',
          figureOptions: const FigureOptions(enabled: true),
        ),
        throwsArgumentError,
      );
      expect(repo.paperId, isNull);
    },
  );
  test('rejected figure is redrawn before saving, permanent failures are not inserted', () async {
    for (final rejectAll in [false, true]) {
      final repo = _figureRepo();
      final llm = _VisionFake(rejectFirst: 1, rejectAll: rejectAll);
      var saves = 0;
      final service = GenerationService(
        repo: repo,
        llm: llm,
        figures: _FigureFake(),
        imageSaver: (bytes) async {
          saves++;
          return 'final.png';
        },
      );
      final ids = await service.generatePapers(
        examId: 1,
        title: '修图',
        figureOptions: const FigureOptions(
          enabled: true,
          minPercent: 100,
          maxPercent: 100,
        ),
      );
      expect(repo.savedQuestions.length, rejectAll ? 0 : 10);
      expect(saves, rejectAll ? 0 : 10);
      expect(service.figureResults[ids.single]!.actual, rejectAll ? 0 : 10);
      expect(llm.imageReviews, rejectAll ? 30 : 11);
    }
  });
}

class _PendingGenerationLLM implements LLMClient {
  final int holdAt;
  _PendingGenerationLLM({this.holdAt = 1});
  final started = Completer<void>();
  final finish = Completer<String>();
  int calls = 0;

  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    calls++;
    if (calls < holdAt) return '{}';
    if (!started.isCompleted) started.complete();
    return finish.future;
  }
}

class _MixedLLM implements LLMClient {
  int seq = 0;
  bool rejected = false;
  final prompts = <String>[];
  final batchPoints = <List<int>>[];
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    prompts.add(userPrompt);
    if (systemPrompt.contains('逐题独立审核')) {
      final rows = jsonDecode(userPrompt) as List;
      batchPoints.add([
        for (final row in rows)
          if (row['满分'] case final int points) points,
      ]);
      return jsonEncode({
        'reviews': [
          for (final row in rows) {'id': row['id'], 'pass': true, 'issues': []},
        ],
      });
    }
    if (systemPrompt.contains('审核专家')) {
      if (!rejected) {
        rejected = true;
        return '{"pass":false,"issues":["请优化"]}';
      }
      return '{"pass":true}';
    }
    final prompt = '$systemPrompt $userPrompt';
    final type = kQuestionTypes.firstWhere(
      (t) => prompt.contains('"type":"$t"'),
    );
    final answer = type == kQuestionTypeSingle
        ? '"options":["a","b","c","d"],"answer":0'
        : type == kQuestionTypeMultiple
        ? '"options":["a","b","c","d"],"answer":[0,2]'
        : '"answers":["参考"]';
    return '{"type":"$type","stem":"题${++seq}",$answer,"explanation":"解析"}';
  }
}

class _BatchReviewLLM implements LLMClient {
  _BatchReviewLLM({this.partial = false, this.batchGate});
  final bool partial;
  final Future<void>? batchGate;
  final batchStarted = Completer<void>();
  final batchSizes = <int>[];
  final individualReviews = <String>[];
  final revisions = <String>[];
  int _generated = 0;

  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    if (systemPrompt.contains('逐题独立审核')) {
      final input = jsonDecode(userPrompt) as List<dynamic>;
      final ids = input.map((entry) => entry['id'] as int).toList();
      batchSizes.add(ids.length);
      if (!batchStarted.isCompleted) batchStarted.complete();
      await batchGate;
      return jsonEncode({
        'reviews': partial
            ? [
                {'id': 5, 'pass': true, 'issues': []},
                {'id': 4, 'pass': true, 'issues': []},
                {'id': 4, 'pass': true, 'issues': []},
                {
                  'id': 2,
                  'pass': false,
                  'issues': ['修正答案'],
                },
                {'id': 1, 'pass': true, 'issues': []},
              ]
            : [
                for (final id in ids.reversed)
                  {'id': id, 'pass': true, 'issues': []},
              ],
      });
    }
    if (systemPrompt.contains('审核专家')) {
      individualReviews.add(_stem(userPrompt));
      return '{"pass":true,"issues":[]}';
    }
    final String stem;
    if (systemPrompt.contains('改进题目')) {
      final oldStem = _stem(userPrompt);
      revisions.add(oldStem);
      stem = '修订$oldStem';
    } else {
      stem = '题${++_generated}';
    }
    return jsonEncode({
      'stem': stem,
      'options': ['a', 'b', 'c', 'd'],
      'answer': 0,
      'explanation': '解析',
    });
  }

  String _stem(String prompt) =>
      RegExp(r'"stem":"([^"]+)"').firstMatch(prompt)!.group(1)!;
}

_FakeRepo _figureRepo() => _FakeRepo(
  exam: ExamConfig(
    id: 1,
    name: '图卷',
    questionTypes: ['单选'],
    distribution: {'A': 10},
    promptTemplate: defaultPromptTemplate,
  ),
  modules: {
    1: [ModuleInfo(id: 1, name: 'A', orderIndex: 1)],
  },
  kps: {
    1: [KnowledgePointInfo(id: 1, chapterId: 1, name: '知识点', weight: 1)],
  },
  syllabus: {},
);

class _FigureFake extends FigureService {
  @override
  Future<Uint8List> create(
    Map<String, dynamic> spec, {
    Future<void> Function()? beforeModelRequest,
  }) async => Uint8List.fromList([1, 2, 3]);
}

class _VisionFake implements VisionLLMClient {
  int seq = 0, imageReviews = 0;
  final int rejectFirst;
  final bool rejectAll;
  _VisionFake({this.rejectFirst = 0, this.rejectAll = false});
  @override
  bool get supportsVision => true;
  @override
  Future<String> generateJsonWithImage({
    required String systemPrompt,
    required String userPrompt,
    required Uint8List image,
  }) async {
    expect(image, [1, 2, 3]);
    imageReviews++;
    if (rejectAll || imageReviews <= rejectFirst) {
      return '{"pass":false,"issues":["配图需要修正"]}';
    }
    return '{"pass":true}';
  }

  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    if (systemPrompt.contains('审核专家')) return '{"pass":true}';
    final withFigure = '$systemPrompt $userPrompt'.contains('本题必须包含一张');
    return jsonEncode({
      'stem': '题${++seq}',
      'options': ['a', 'b', 'c', 'd'],
      'answer': 0,
      'explanation': '解析',
      if (withFigure)
        'figure': {
          'kind': 'bar',
          'prompt': '图',
          'categories': ['甲'],
          'values': [1],
        },
    });
  }
}
