import 'package:flutter_test/flutter_test.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/knowledge_tree_builder.dart';
import 'package:mock_exam/src/services/llm_client.dart';

class _FakeLLM implements LLMClient {
  final String response;
  _FakeLLM(this.response);
  String? lastPrompt;
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    lastPrompt = userPrompt;
    return response;
  }
}

class _FakeRepo implements GenerationRepository {
  KnowledgeTreeData? savedTree;
  @override
  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree) async {
    savedTree = tree;
  }

  @override
  Future<ExamConfig> getExamConfig(int examId) async =>
      throw UnimplementedError();
  @override
  Future<List<ModuleInfo>> getModules(int examId) async => [];
  @override
  Future<List<KnowledgePointInfo>> getKnowledgePoints(int moduleId) async => [];
  @override
  Future<List<KnowledgePointInfo>> getAllKnowledgePoints(int examId) async =>
      [];
  @override
  Future<List<SyllabusItemInfo>> getSyllabus(int knowledgePointId) async => [];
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
  Future<int> insertQuestion(QuestionData q) async => 0;
  @override
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId) async {}
  @override
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId) async =>
      {};
  @override
  Future<void> updateKnowledgePointWeight(int kpId, double weight) async {}
  @override
  Future<int> insertPaper(PaperData p) async => 0;
  @override
  Future<void> updatePaperStatus(int paperId, String status) async {}
  @override
  Future<void> insertPaperQuestion(
    int paperId,
    int questionId,
    int orderIndex, {
    int? points,
  }) async {}
  @override
  Future<List<QuestionData>> getPaperQuestions(int paperId) async => [];
  @override
  Future<List<PaperData>> getPapers(int examId) async => [];
  @override
  Future<List<String>> getGeneratedStems(int examId) async => [];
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
  Future<List<String>> getAllMaterialTexts(int examId) async => [];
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

void main() {
  test('大纲文本 -> 知识点树入库', () async {
    final llm = _FakeLLM(
      '{"modules":[{"name":"数据结构","chapters":[{"name":"线性表","knowledge_points":[{"name":"顺序表","syllabus":[{"requirement":"掌握","content":"定义与操作"}]}]}]}]}',
    );
    final repo = _FakeRepo();
    final builder = KnowledgeTreeBuilder(llm: llm, repo: repo);

    final stages = <KnowledgeImportStage>[];
    await builder.build(
      examId: 1,
      syllabusText: '数据结构考试大纲...',
      onProgress: stages.add,
    );
    expect(stages, [
      KnowledgeImportStage.generating,
      KnowledgeImportStage.validating,
      KnowledgeImportStage.saving,
      KnowledgeImportStage.completed,
    ]);

    expect(llm.lastPrompt, contains('数据结构考试大纲'));
    expect(repo.savedTree, isNotNull);
    expect(
      repo
          .savedTree!
          .modules
          .single
          .chapters
          .single
          .knowledgePoints
          .single
          .name,
      '顺序表',
    );
  });

  test('LLM 返回非法 JSON 抛异常', () async {
    final llm = _FakeLLM('not json');
    final repo = _FakeRepo();
    final builder = KnowledgeTreeBuilder(llm: llm, repo: repo);
    final stages = <KnowledgeImportStage>[];
    await expectLater(
      builder.build(examId: 1, syllabusText: 'x', onProgress: stages.add),
      throwsA(isA<FormatException>()),
    );
    expect(stages, [
      KnowledgeImportStage.generating,
      KnowledgeImportStage.validating,
    ]);
  });

  test(
    'structured import skips model request and saves the complete tree',
    () async {
      final llm = _FakeLLM('must not be used');
      final repo = _FakeRepo();
      await KnowledgeTreeBuilder(llm: llm, repo: repo).build(
        examId: 1,
        syllabusText: File('imports/2027-408-大纲导入.txt').readAsStringSync(),
      );
      expect(llm.lastPrompt, isNull);
      expect(repo.savedTree!.modules, hasLength(4));
    },
  );
  test(
    'long syllabuses are batched, merged and saved once after all complete',
    () async {
      final llm = _BatchLLM();
      final repo = _FakeRepo();
      final progress = <(int, int)>[];
      await KnowledgeTreeBuilder(llm: llm, repo: repo).build(
        examId: 1,
        syllabusText: '课程考点说明。' * 500,
        onBatchProgress: (done, total) => progress.add((done, total)),
      );
      expect(llm.calls, greaterThan(1));
      expect(repo.savedTree!.modules, hasLength(1));
      expect(
        repo.savedTree!.modules.single.chapters.single.knowledgePoints,
        hasLength(llm.extractions),
      );
      expect(progress.last, (llm.extractions, llm.extractions));
    },
  );
  test('later batch timeout leaves no partial tree saved', () async {
    final repo = _FakeRepo();
    await expectLater(
      KnowledgeTreeBuilder(
        llm: _BatchLLM(failAt: 3),
        repo: repo,
      ).build(examId: 1, syllabusText: '课程考点说明。' * 500),
      throwsA(isA<FormatException>()),
    );
    expect(repo.savedTree, isNull);
  });
  test(
    'mixed layout keeps planned subject and chapter across extraction batches',
    () async {
      final repo = _FakeRepo();
      await KnowledgeTreeBuilder(llm: _MixedLayoutLLM(), repo: repo).build(
        examId: 1,
        syllabusText: '第一部分管理学\n${'组织与决策。' * 150}\n第二部分经济学\n${'供需与市场。' * 150}',
      );
      final modules = repo.savedTree!.modules;
      expect(modules.map((m) => m.name), ['管理学', '经济学']);
      expect(modules[0].chapters.single.name, '组织');
      expect(modules[1].chapters.single.name, '市场');
    },
  );
}

class _BatchLLM implements LLMClient {
  int calls = 0, extractions = 0;
  final int? failAt;
  _BatchLLM({this.failAt});
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    calls++;
    if (calls == failAt) throw TimeoutException('slow');
    if (systemPrompt.contains('章节定位助手')) {
      final blocks = jsonDecode(userPrompt.split('原文片段JSON：\n').last) as List;
      return jsonEncode({
        'sections': [
          {'module': '科目', 'chapter': '章节', 'start_unit': blocks.first['id']},
        ],
      });
    }
    extractions++;
    return '{"knowledge_points":[{"name":"考点$extractions","syllabus":[]}]}';
  }
}

class _MixedLayoutLLM implements LLMClient {
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    if (systemPrompt.contains('章节定位助手')) {
      final blocks = jsonDecode(userPrompt.split('原文片段JSON：\n').last) as List;
      final second = blocks.firstWhere(
        (b) => (b['text'] as String).contains('第二部分经济学'),
      )['id'];
      return jsonEncode({
        'sections': [
          {'module': '管理学', 'chapter': '组织', 'start_unit': blocks.first['id']},
          {'module': '经济学', 'chapter': '市场', 'start_unit': second},
        ],
      });
    }
    return '{"knowledge_points":[{"name":"考点","syllabus":[]}]}';
  }
}
