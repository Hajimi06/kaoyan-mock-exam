import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/llm_client.dart';
import 'package:mock_exam/src/services/syllabus_structure.dart';

class PlanClient implements LLMClient {
  final bool invalid;
  final bool revisit;
  PlanClient({this.invalid = false, this.revisit = false});
  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    final blocks = jsonDecode(userPrompt.split('原文片段JSON：\n').last) as List;
    final first = blocks.first['id'] as int;
    if (revisit && first > 0) expect(userPrompt, contains('上批结束位置：专业课 / 第一章'));
    return jsonEncode({
      'sections': [
        {
          'module': '专业课',
          'chapter': '第一章',
          'start_unit': first + (invalid ? 1 : 0),
        },
        if (blocks.length > 2)
          {
            'module': '专业课',
            'chapter': '第二章',
            'start_unit': blocks[blocks.length ~/ 2]['id'],
          },
        if (revisit && blocks.length > 3)
          {'module': '专业课', 'chapter': '第一章', 'start_unit': blocks.last['id']},
      ],
    });
  }
}

void main() {
  test(
    'structure planning preserves all source text across different layouts',
    () async {
      for (final text in [
        '一、经济学基础\n需求与供给。\n二、市场分析\n竞争市场。',
        'Part A Management\nChapter One Organisation\nroles and decisions\nChapter Two Strategy',
        '没有任何编号的大纲正文。' * 150,
      ]) {
        final sections = await SyllabusStructurePlanner(PlanClient())
            .plan(text);
        expect(sections.map((s) => s.text).join(), text);
        expect(
          sections.every((s) => s.module == '专业课' && s.chapter.isNotEmpty),
          true,
        );
      }
    },
  );
  test('missing initial source coverage is rejected', () async {
    await expectLater(
      SyllabusStructurePlanner(PlanClient(invalid: true))
          .plan('原文第一行\n第二行\n第三行'),
      throwsFormatException,
    );
  });

  test(
    'very long documents retain exact text over multiple planning windows',
    () async {
      final text = List.generate(400, (i) => '第$i段课程内容，保持原文顺序。\n').join();
      final sections = await SyllabusStructurePlanner(PlanClient()).plan(text);
      expect(sections.map((s) => s.text).join(), text);
      expect(sections.length, greaterThan(2));
    },
  );

  test('revisited chapter remains the actual continuation context after deduplication', () async {
    final text = List.generate(220, (i) => '第$i行考点\n').join();
    final sections = await SyllabusStructurePlanner(PlanClient(revisit: true))
        .plan(text);
    expect(sections.map((s) => s.text).join(), text);
  });
}
