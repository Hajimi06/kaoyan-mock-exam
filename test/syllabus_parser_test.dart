import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/structured_syllabus.dart';

void main() {
  test(
    'provided 408 import file parses locally into all 207 topic entries',
    () {
      final text = File('imports/2027-408-大纲导入.txt').readAsStringSync();
      final tree = tryParseStructuredSyllabus(text)!;
      expect(tree.modules.map((m) => m.name), [
        '数据结构',
        '计算机组成原理',
        '操作系统',
        '计算机网络',
      ]);
      expect(tree.modules.expand((m) => m.chapters), hasLength(24));
      final points = tree.modules
          .expand((m) => m.chapters)
          .expand((c) => c.knowledgePoints)
          .toList();
      expect(points, hasLength(207));
      expect(points.first.syllabus.single.requirement, '未标注');
    },
  );
  test(
    'unrecognized or incomplete structures fall back without dropping text',
    () {
      for (final text in [
        '普通课程大纲',
        '- 概率基础\n模块一：统计\n章节1：估计\n- 点估计',
        '模块一：学科\n章节1：章节',
        '模块一：学科\n章节1：章节\n- 考点\n还有重要补充说明',
      ]) {
        expect(tryParseStructuredSyllabus(text), isNull);
      }
    },
  );

  test('batch splitting preserves every character and avoids splitting surrogate pairs', () {
    final text = '模块说明\n${'考点🙂' * 500}\n末尾';
    final batches = splitSyllabusBatches(text, maxCharacters: 101);
    expect(batches.join(), text);
    expect(batches.every((b) => b.length <= 101), true);
    expect(
      batches.every(
        (b) =>
            !(b.codeUnitAt(b.length - 1) >= 0xD800 &&
                b.codeUnitAt(b.length - 1) <= 0xDBFF),
      ),
      true,
    );
  });
}
