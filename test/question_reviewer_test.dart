import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/llm_client.dart';
import 'package:mock_exam/src/services/question_reviewer.dart';

class _FakeLLM implements LLMClient {
  final String response;
  _FakeLLM(this.response);
  @override
  Future<String> generateJson({required String systemPrompt, required String userPrompt}) async =>
      response;
}

void main() {
  final q = GeneratedQuestion(
    stem: '题干', options: ['A', 'B', 'C', 'D'], answerIndex: 0,
    explanation: '解析', difficulty: 'medium');

  test('pass 为 true', () async {
    final r = await QuestionReviewer(llm: _FakeLLM('{"pass":true,"issues":[]}'))
        .review(q: q, knowledgePointName: 'k', syllabusText: 's');
    expect(r.pass, isTrue);
    expect(r.issues, isEmpty);
  });

  test('pass 为 false 且带 issues', () async {
    final r = await QuestionReviewer(llm: _FakeLLM('{"pass":false,"issues":["答案错误"]}'))
        .review(q: q, knowledgePointName: 'k', syllabusText: 's');
    expect(r.pass, isFalse);
    expect(r.issues, contains('答案错误'));
  });

  test('缺少 issues 时为空列表', () async {
    final r = await QuestionReviewer(llm: _FakeLLM('{"pass":false}'))
        .review(q: q, knowledgePointName: 'k', syllabusText: 's');
    expect(r.pass, isFalse);
    expect(r.issues, isEmpty);
  });
}
