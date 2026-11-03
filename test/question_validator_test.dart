import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/question_validator.dart';

void main() {
  test('合法题目通过', () {
    final j = {'stem': '题干', 'options': ['A', 'B', 'C', 'D'], 'answer': 0, 'explanation': 'x', 'difficulty': 'medium'};
    expect(validateGeneratedQuestion(j), isNull);
  });

  test('选项不足 4 个', () {
    expect(validateGeneratedQuestion({'stem': 's', 'options': ['A', 'B'], 'answer': 0}), contains('options'));
  });

  test('答案越界', () {
    expect(validateGeneratedQuestion({'stem': 's', 'options': ['A', 'B', 'C', 'D'], 'answer': 9}), contains('answer'));
  });
}
