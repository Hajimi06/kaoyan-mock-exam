import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/material_parser.dart';

void main() {
  test('解析带题号的单选真题', () {
    const text = '''
1. 在单链表中删除某结点后继的时间复杂度是（　）。
A. O(1)  B. O(n)  C. O(log n)  D. O(n^2)
答案：A
解析：修改 next 指针即可。
''';
    final qs = parseQuestions(text, moduleId: 1);
    expect(qs, hasLength(1));
    expect(qs.first.answerIndex, 0);
    expect(qs.first.options, hasLength(4));
    expect(qs.first.source, 'real');
  });

  test('无题目文本返回空', () {
    expect(parseQuestions('这是大纲说明。', moduleId: 1), isEmpty);
  });
}
