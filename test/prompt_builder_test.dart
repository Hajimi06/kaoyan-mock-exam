import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/prompt_builder.dart';

void main() {
  test('考纲正文只出现一次，旧模板缺少槽位时仍补上正文', () {
    for (final template in ['请出题：{考纲内容}', '请出题']) {
      final prompt = buildPrompt(
        template: template,
        subjectName: '数据结构',
        questionType: '单选',
        structure: '',
        syllabus: '由先序和中序还原二叉树',
        examples: '',
        materials: '',
        knowledgePointName: '二叉树',
        knowledgePointPath: '数据结构 → 二叉树',
      );
      expect('由先序和中序还原二叉树'.allMatches(prompt), hasLength(1));
      expect(prompt, contains('只围绕此条命题'));
      expect(prompt, contains('大纲路径：数据结构 → 二叉树'));
    }
  });
  test('槽位替换', () {
    const t = '{科目名}-{题型}-{组卷结构}-{考纲内容}-{真题样例}-{参考资料}';
    final r = buildPrompt(
      template: t,
      subjectName: '数据结构',
      questionType: '单选',
      structure: '共11题',
      syllabus: '掌握线性表',
      examples: '样例1',
      materials: '资料1',
    );
    expect(r, '数据结构-单选-共11题-掌握线性表-样例1-资料1');
  });

  test('空样例占位', () {
    final r = buildPrompt(
      template: '样例[{真题样例}]',
      subjectName: 'a',
      questionType: 'b',
      structure: '',
      syllabus: '',
      examples: '',
      materials: '',
    );
    expect(r, contains('暂无真题样例'));
  });

  test('空参考资料占位', () {
    final r = buildPrompt(
      template: '资料[{参考资料}]',
      subjectName: 'a',
      questionType: 'b',
      structure: '',
      syllabus: '',
      examples: '',
      materials: '',
    );
    expect(r, contains('（无）'));
  });
  test(
    'manual topic without syllabus always includes target and full path',
    () {
      final prompt = buildPrompt(
        template: '请出题：{考纲内容}',
        subjectName: '数据结构',
        questionType: '单选',
        structure: '',
        syllabus: '',
        examples: '',
        materials: '',
        knowledgePointName: '二叉树遍历',
        knowledgePointPath: '数据结构 → 树 → 二叉树 → 二叉树遍历',
      );
      expect(prompt, contains('考点：二叉树遍历'));
      expect(prompt, contains('大纲路径：数据结构 → 树 → 二叉树 → 二叉树遍历'));
    },
  );
}
