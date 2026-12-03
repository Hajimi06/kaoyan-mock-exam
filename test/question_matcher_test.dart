import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/llm_client.dart';
import 'package:mock_exam/src/services/question_matcher.dart';

class _FakeLLM implements LLMClient {
  final String response;
  _FakeLLM(this.response);
  String? lastUserPrompt;
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    lastUserPrompt = userPrompt;
    return response;
  }
}

void main() {
  test('把题目匹配到最相关的知识点', () async {
    final kps = [
      KnowledgePointInfo(id: 1, chapterId: 1, name: '顺序表', weight: 1.0),
      KnowledgePointInfo(id: 2, chapterId: 1, name: '栈', weight: 1.0),
    ];
    final q = QuestionData(
      moduleId: 1,
      stem: '在顺序表中删除第 i 个元素的时间复杂度是？',
      options: ['O(1)', 'O(n)', 'O(log n)', 'O(n^2)'],
      answerIndex: 1,
      explanation: '',
      source: 'real',
      difficulty: 'medium',
    );
    final matcher = QuestionMatcher(llm: _FakeLLM('{"knowledge_point_id":1}'));
    expect(await matcher.match(question: q, knowledgePoints: kps), 1);
  });

  test('匹配到不存在的 id 抛异常', () async {
    final kps = [
      KnowledgePointInfo(id: 1, chapterId: 1, name: 'a', weight: 1.0),
    ];
    final q = QuestionData(
      moduleId: 1,
      stem: 's',
      options: ['a', 'b', 'c', 'd'],
      answerIndex: 0,
      explanation: '',
      source: 'real',
      difficulty: 'medium',
    );
    final matcher = QuestionMatcher(llm: _FakeLLM('{"knowledge_point_id":99}'));
    expect(
      () => matcher.match(question: q, knowledgePoints: kps),
      throwsA(isA<FormatException>()),
    );
  });
  test('requirement matching uses path and content and supports non-choice questions', () async {
    final llm = _FakeLLM('{"syllabus_item_id":7}');
    final requirements = [
      RequirementInfo(
        id: 7,
        knowledgePointId: 1,
        requirement: '掌握',
        content: '层次遍历',
        weight: 1,
        moduleId: 1,
        moduleName: '科目',
        chapterId: 1,
        knowledgePointName: '树',
        path: '科目 → 目录 → 树',
      ),
    ];
    final question = QuestionData(
      moduleId: 1,
      stem: '解答题',
      options: [],
      answerIndex: -1,
      answerJson: '["参考答案"]',
      explanation: '',
      source: 'real',
      difficulty: 'medium',
      type: kQuestionTypeAnswer,
    );
    expect(
      await QuestionMatcher(llm: llm)
          .matchRequirement(question: question, requirements: requirements),
      7,
    );
    expect(llm.lastUserPrompt, contains('层次遍历'));
    expect(llm.lastUserPrompt, contains('科目 → 目录 → 树'));
    await expectLater(
      QuestionMatcher(llm: _FakeLLM('{"syllabus_item_id":99}'))
          .matchRequirement(question: question, requirements: requirements),
      throwsFormatException,
    );
  });
}
