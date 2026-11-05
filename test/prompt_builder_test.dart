import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/prompt_builder.dart';

void main() {
  test('槽位替换', () {
    const t = '{科目名}-{题型}-{组卷结构}-{考纲内容}-{真题样例}-{参考资料}';
    final r = buildPrompt(template: t, subjectName: '数据结构', questionType: '单选',
        structure: '共11题', syllabus: '掌握线性表', examples: '样例1', materials: '资料1');
    expect(r, '数据结构-单选-共11题-掌握线性表-样例1-资料1');
  });

  test('空样例占位', () {
    final r = buildPrompt(template: '样例[{真题样例}]', subjectName: 'a', questionType: 'b',
        structure: '', syllabus: '', examples: '', materials: '');
    expect(r, contains('暂无真题样例'));
  });

  test('空参考资料占位', () {
    final r = buildPrompt(template: '资料[{参考资料}]', subjectName: 'a', questionType: 'b',
        structure: '', syllabus: '', examples: '', materials: '');
    expect(r, contains('（无）'));
  });
}
