import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/question_json.dart';

void main() {
  test('top-level exam fields are independently optional', () {
    QuestionData parse(String fields) => parseQuestionsJson(
      '{"questions":[{"type":"单选","stem":"题","options":["甲","乙"],"answer":0$fields}]}',
      1,
    ).single;

    expect(parse('').examSource, isNull);
    expect(parse(',"examCode":" 408 "').examSource,
        (examCode: '408', year: null, questionNumber: null));
    expect(parse(',"year":2025').examSource,
        (examCode: null, year: 2025, questionNumber: null));
    expect(parse(',"questionNumber":23').examSource,
        (examCode: null, year: null, questionNumber: 23));
    expect(() => parse(',"questionNumber":0'), throwsFormatException);
  });
  test('subject resolves module and missing subject keeps fallback', () {
    final text =
        '{"questions":[{"subject":" 数据结构 ","type":"单选","stem":"题","options":["甲","乙"],"answer":0}]}';
    expect(
      parseQuestionsJson(text, -1, subjects: {'数据结构': 7}).single.moduleId,
      7,
    );
    expect(
      () => parseQuestionsJson(text, -1, subjects: {}),
      throwsFormatException,
    );
  });

  test('解析单选/多选/填空/解答', () {
    const json = '''
    {"questions":[
      {"type":"单选","stem":"s1","options":["A","B","C","D"],"answer":0},
      {"type":"多选","stem":"s2","options":["A","B","C","D"],"answer":[0,2]},
      {"type":"填空","stem":"s3","answers":["后","先"]},
      {"type":"解答","stem":"s4","answers":["(1) 答"]}
    ]}
    ''';
    final qs = parseQuestionsJson(json, 1);
    expect(qs, hasLength(4));
    expect(qs[0].type, kQuestionTypeSingle);
    expect(qs[0].answerIndex, 0);
    expect(qs[1].type, kQuestionTypeMultiple);
    expect(qs[1].answerJson, '[0,2]');
    expect(qs[2].type, kQuestionTypeBlank);
    expect(qs[2].answerJson, '["后","先"]');
    expect(qs[3].type, kQuestionTypeAnswer);
  });

  test('模板可解析', () {
    final qs = parseQuestionsJson(buildQuestionJsonTemplate(), 1);
    expect(qs, hasLength(4));
  });

  test('解析 images 字段', () {
    final qs = parseQuestionsJson(
      '{"questions":[{"type":"单选","stem":"s","options":["A","B"],"answer":0,"images":["C:/a.png","C:/b.png"]}]}',
      1,
    );
    expect(qs.single.images, ['C:/a.png', 'C:/b.png']);
  });

  test('非法题型抛异常', () {
    expect(
      () => parseQuestionsJson('{"questions":[{"type":"判断","stem":"s"}]}', 1),
      throwsA(isA<FormatException>()),
    );
  });

  test('单选 answer 越界抛异常', () {
    expect(
      () => parseQuestionsJson(
        '{"questions":[{"type":"单选","stem":"s","options":["A","B"],"answer":5}]}',
        1,
      ),
      throwsA(isA<FormatException>()),
    );
  });
}
