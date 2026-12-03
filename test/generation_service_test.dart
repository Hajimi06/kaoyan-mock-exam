import 'package:flutter_test/flutter_test.dart';

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:mock_exam/src/services/figure_plan.dart';
import 'package:mock_exam/src/services/figure_service.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/generation_service.dart';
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
  Future<void> updatePaperStatus(int paperId, String status) async {}
  @override
  Future<void> insertPaperQuestion(
    int paperId,
    int questionId,
    int orderIndex,
  ) async => paperQuestions.add((paperId, questionId, orderIndex));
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

class _MixedLLM implements LLMClient {
  int seq = 0;
  bool rejected = false;
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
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
  Future<Uint8List> create(Map<String, dynamic> spec) async =>
      Uint8List.fromList([1, 2, 3]);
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
