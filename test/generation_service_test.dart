import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/generation_service.dart';
import 'package:mock_exam/src/services/llm_client.dart';

class _FakeRepo implements GenerationRepository {
  final ExamConfig exam;
  final Map<int, List<ModuleInfo>> modules;
  final Map<int, List<KnowledgePointInfo>> kps;
  final Map<int, List<SyllabusItemInfo>> syllabus;
  _FakeRepo({required this.exam, required this.modules, required this.kps, required this.syllabus});
  final savedQuestions = <QuestionData>[];
  final paperQuestions = <(int, int, int)>[];
  int? paperId;

  @override
  Future<ExamConfig> getExamConfig(int examId) async => exam;
  @override
  Future<List<ModuleInfo>> getModules(int examId) async => modules[examId] ?? [];
  @override
  Future<List<KnowledgePointInfo>> getKnowledgePoints(int moduleId) async => kps[moduleId] ?? [];
  @override
  Future<List<KnowledgePointInfo>> getAllKnowledgePoints(int examId) async => [];
  @override
  Future<List<SyllabusItemInfo>> getSyllabus(int knowledgePointId) async => syllabus[knowledgePointId] ?? [];
  @override
  Future<List<QuestionData>> getRealQuestions(int knowledgePointId, {int limit = 2}) async => [];
  @override
  Future<List<QuestionData>> getQuestionsWithoutKnowledgePoint(int examId) async => [];
  @override
  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree) async {}
  @override
  Future<int> insertQuestion(QuestionData q) async { savedQuestions.add(q); return savedQuestions.length; }
  @override
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId) async {}
  @override
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId) async => {};
  @override
  Future<void> updateKnowledgePointWeight(int kpId, double weight) async {}
  @override
  Future<int> insertPaper(PaperData p) async { paperId = 1; return 1; }
  @override
  Future<void> insertPaperQuestion(int paperId, int questionId, int orderIndex) async =>
      paperQuestions.add((paperId, questionId, orderIndex));
  @override
  Future<List<QuestionData>> getPaperQuestions(int paperId) async => [];
  @override
  Future<void> insertAttempt(AttemptData a) async {}
  @override
  Future<List<QuestionData>> getWrongQuestions() async => [];
  @override
  Future<List<KpAccuracy>> getKnowledgePointAccuracy(int examId) async => [];
  @override
  Future<List<ChapterInfo>> getChapters(int examId) async => [];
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
  Future<int> createExam(String name) async => 0;
  @override
  Future<void> renameExam(int examId, String name) async {}
  @override
  Future<int> copyExam(int sourceId, String newName) async => 0;
  @override
  Future<ApiConfig> getApiConfig() async => ApiConfig.empty;
  @override
  Future<void> saveApiConfig(ApiConfig config) async {}
}

class _FakeLLM implements LLMClient {
  int calls = 0;
  @override
  Future<String> generateJson({required String systemPrompt, required String userPrompt}) async {
    calls++;
    if (systemPrompt.contains('审核')) {
      return '{"pass":true,"issues":[]}';
    }
    return '{"stem":"题$calls","options":["1","2","3","4"],"answer":0,"explanation":"解析","difficulty":"medium"}';
  }
}

void main() {
  test('生成一套试卷：题数正确且已保存', () async {
    final repo = _FakeRepo(
      exam: ExamConfig(id: 1, name: '408', questionTypes: ['单选'],
          distribution: {'A': 2}, promptTemplate: '{科目名}-{题型}-{组卷结构}-{考纲内容}-{真题样例}'),
      modules: {1: [ModuleInfo(id: 1, name: 'A', orderIndex: 1)]},
      kps: {1: [KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 1.0),
                 KnowledgePointInfo(id: 2, chapterId: 1, name: 'k2', weight: 1.0)]},
      syllabus: {1: [SyllabusItemInfo(id: 1, knowledgePointId: 1, requirement: '掌握', content: 'c1')]},
    );
    final llm = _FakeLLM();
    final service = GenerationService(repo: repo, llm: llm);

    final id = await service.generatePaper(examId: 1, title: '模拟卷1');

    expect(id, 1);
    expect(repo.savedQuestions.length, 2);
    expect(repo.paperQuestions.length, 2);
  });
}
