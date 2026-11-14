import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/knowledge_tree_builder.dart';
import 'package:mock_exam/src/services/llm_client.dart';

class _FakeLLM implements LLMClient {
  final String response;
  _FakeLLM(this.response);
  String? lastPrompt;
  @override
  Future<String> generateJson({required String systemPrompt, required String userPrompt}) async {
    lastPrompt = userPrompt;
    return response;
  }
}

class _FakeRepo implements GenerationRepository {
  KnowledgeTreeData? savedTree;
  @override
  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree) async { savedTree = tree; }
  @override
  Future<ExamConfig> getExamConfig(int examId) async => throw UnimplementedError();
  @override
  Future<List<ModuleInfo>> getModules(int examId) async => [];
  @override
  Future<List<KnowledgePointInfo>> getKnowledgePoints(int moduleId) async => [];
  @override
  Future<List<KnowledgePointInfo>> getAllKnowledgePoints(int examId) async => [];
  @override
  Future<List<SyllabusItemInfo>> getSyllabus(int knowledgePointId) async => [];
  @override
  Future<List<KpGroupInfo>> getGroups(int examId) async => [];
  @override
  Future<int> createGroup(int examId, String name, int fixedCount, List<int> kpIds) async => 0;
  @override
  Future<void> updateGroup(int groupId, String name, int fixedCount, List<int> kpIds) async {}
  @override
  Future<void> deleteGroup(int groupId) async {}
  @override
  Future<List<QuestionData>> getRealQuestions(int knowledgePointId, {int limit = 2}) async => [];
  @override
  Future<List<QuestionData>> getQuestionsWithoutKnowledgePoint(int examId) async => [];
  @override
  Future<int> insertQuestion(QuestionData q) async => 0;
  @override
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId) async {}
  @override
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId) async => {};
  @override
  Future<void> updateKnowledgePointWeight(int kpId, double weight) async {}
  @override
  Future<int> insertPaper(PaperData p) async => 0;
  @override
  Future<void> updatePaperStatus(int paperId, String status) async {}
  @override
  Future<void> insertPaperQuestion(int paperId, int questionId, int orderIndex) async {}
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
  Future<Map<int, List<SyllabusItemInfo>>> getSyllabusForExam(int examId) async => {};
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
  Future<int> insertMaterial(String title, String rawText) async => 0;
  @override
  Future<List<String>> getAllMaterialTexts() async => [];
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
    final llm = _FakeLLM('{"modules":[{"name":"数据结构","chapters":[{"name":"线性表","knowledge_points":[{"name":"顺序表","syllabus":[{"requirement":"掌握","content":"定义与操作"}]}]}]}]}');
    final repo = _FakeRepo();
    final builder = KnowledgeTreeBuilder(llm: llm, repo: repo);

    await builder.build(examId: 1, syllabusText: '数据结构考试大纲...');

    expect(llm.lastPrompt, contains('数据结构考试大纲'));
    expect(repo.savedTree, isNotNull);
    expect(repo.savedTree!.modules.single.chapters.single.knowledgePoints.single.name, '顺序表');
  });

  test('LLM 返回非法 JSON 抛异常', () async {
    final llm = _FakeLLM('not json');
    final repo = _FakeRepo();
    final builder = KnowledgeTreeBuilder(llm: llm, repo: repo);
    expect(() => builder.build(examId: 1, syllabusText: 'x'), throwsA(isA<FormatException>()));
  });
}
