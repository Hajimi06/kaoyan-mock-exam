import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/question_validator.dart';
import 'package:mock_exam/src/services/question_type_schema.dart';

void main() {
  test('multiple-choice JSON passes validation', () {
    expect(
      validateGeneratedQuestion({
        'type': '多选',
        'stem': 's',
        'options': ['a', 'b', 'c', 'd'],
        'answer': [0, 2],
      }),
      isNull,
    );
  });
  test('written-answer JSON passes validation', () {
    for (final type in ['填空', '解答']) {
      expect(
        validateGeneratedQuestion({
          'type': type,
          'stem': 's',
          'answers': ['参考答案'],
        }),
        isNull,
      );
    }
  });
  test('single-choice answer rejects fractions', () {
    expect(
      validateGeneratedQuestion({
        'stem': 's',
        'options': ['a', 'b', 'c', 'd'],
        'answer': 0.5,
      }),
      isNotNull,
    );
  });
  test('multiple-choice rejects duplicate or out-of-range answers', () {
    for (final answer in [
      [0, 0],
      [0, 4],
      [1.5],
    ]) {
      expect(
        validateGeneratedQuestion({
          'type': '多选',
          'stem': 's',
          'options': ['a', 'b', 'c', 'd'],
          'answer': answer,
        }),
        isNotNull,
      );
    }
  });

  test('type allocation keeps exact totals and rejects invalid plans', () {
    final plan = planQuestionTypes({'单选': 6, '多选': 2, '填空': 1, '解答': 1}, 10);
    expect(plan.where((t) => t == '单选'), hasLength(6));
    expect(plan.where((t) => t == '多选'), hasLength(2));
    expect(planQuestionTypes(null, 3), ['单选', '单选', '单选']);
    for (final counts in [{'单选': 2}, {'单选': 4, '多选': -1}, {'未知': 3}]) {
      expect(() => planQuestionTypes(counts, 3), throwsArgumentError);
    }
  });
  test('generation rejects a response with the wrong question type', () {
    expect(validateGeneratedQuestion({'type': '单选', 'stem': 's',
      'options': ['a', 'b', 'c', 'd'], 'answer': 0}, expectedType: '多选'), isNotNull);
  });
}
