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

  test('pass 为 true 时 fixed 为 null', () async {
    final r = await QuestionReviewer(llm: _FakeLLM('{"pass":true,"issues":[]}'))
        .review(q: q, knowledgePointName: 'k', syllabusText: 's');
    expect(r.pass, isTrue);
    expect(r.fixed, isNull);
  });

  test('pass 为 false 且带修正版', () async {
    final r = await QuestionReviewer(llm: _FakeLLM(
            '{"pass":false,"issues":["答案错误"],"fixed":{"stem":"修正题干","options":["1","2","3","4"],"answer":1,"explanation":"x","difficulty":"medium"}}'))
        .review(q: q, knowledgePointName: 'k', syllabusText: 's');
    expect(r.pass, isFalse);
    expect(r.issues, contains('答案错误'));
    expect(r.fixed, isNotNull);
    expect(r.fixed!.stem, '修正题干');
  });

  test('fixed 字段非法时忽略', () async {
    final r = await QuestionReviewer(llm: _FakeLLM('{"pass":false,"issues":[],"fixed":{"bad":1}}'))
        .review(q: q, knowledgePointName: 'k', syllabusText: 's');
    expect(r.fixed, isNull);
  });
}
