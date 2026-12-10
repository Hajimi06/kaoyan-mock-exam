import 'dart:convert';

import '../models/models.dart';

const _template = '''
{
  "questions": [
    {
      "subject": "",
      "examCode": null,
      "year": null,
      "questionNumber": null,
      "knowledgePoints": [],
      "type": "单选",
      "stem": "在单链表中删除某结点后继的时间复杂度是（　）。",
      "options": ["O(1)", "O(n)", "O(log n)", "O(n^2)"],
      "answer": 0,
      "images": ["images/二叉树.png"],
      "explanation": "修改 next 指针即可。",
      "difficulty": "easy"
    },
    {
      "type": "多选",
      "stem": "下列属于线性结构的是（　）。",
      "options": ["顺序表", "链表", "二叉树", "图"],
      "answer": [0, 1],
      "explanation": "顺序表和链表是线性结构。"
    },
    {
      "type": "填空",
      "stem": "栈是一种____进____出的线性表。",
      "answers": ["后", "先"],
      "explanation": "栈后进先出。"
    },
    {
      "type": "解答",
      "stem": "简述栈和队列的区别。",
      "answers": ["(1) 栈是后进先出；", "(2) 队列是先进先出。"],
      "explanation": "从操作受限方向说明。"
    }
  ]
}
''';

String buildQuestionJsonTemplate() => _template;

/// 解析 JSON 文本为题目列表。`moduleId` 为这些题目归属的模块。
List<QuestionData> parseQuestionsJson(
  String text,
  int moduleId, {
  Map<String, int> subjects = const {},
}) {
  final dynamic root;
  try {
    root = jsonDecode(text);
  } catch (_) {
    throw const FormatException('不是合法 JSON');
  }
  if (root is! Map<String, dynamic>) {
    throw const FormatException('顶层必须是 JSON 对象 {"questions":[...]}');
  }
  final list = root['questions'];
  if (list is! List) throw const FormatException('缺少 questions 数组');
  final out = <QuestionData>[];
  for (var i = 0; i < list.length; i++) {
    final e = list[i];
    if (e is! Map<String, dynamic>) {
      throw FormatException('第 ${i + 1} 题必须是对象');
    }
    final subject = e['subject'];
    if (subject != null && subject is! String) {
      throw FormatException('第 ${i + 1} 题：subject必须是科目名称');
    }
    final name = (subject as String? ?? '').trim();
    final resolved = name.isEmpty ? moduleId : subjects[name];
    if (resolved == null) {
      throw FormatException('第 ${i + 1} 题：当前配置找不到科目“$name”，请核对名称');
    }
    final points = e['knowledgePoints'];
    if (points != null &&
        (points is! List ||
            points.any((p) => p is! String || p.trim().isEmpty))) {
      throw FormatException('第 ${i + 1} 题：knowledgePoints必须是非空名称组成的数组');
    }
    out.add(_parseOne(e, resolved, i + 1));
  }
  return out;
}

QuestionData _parseOne(Map<String, dynamic> j, int moduleId, int idx) {
  final examSource = _parseExamFields(j, idx);
  final points = ((j['knowledgePoints'] as List?) ?? const [])
      .cast<String>()
      .map((p) => p.trim())
      .toSet()
      .toList();
  final type = j['type'] as String?;
  final stem = (j['stem'] as String? ?? '').trim();
  if (stem.isEmpty) throw FormatException('第 $idx 题缺少题干');
  final explanation = (j['explanation'] as String? ?? '').trim();
  final difficulty = j['difficulty'] as String? ?? 'medium';
  final images = _parseImages(j);
  final prefix = '第 $idx 题';

  switch (type) {
    case kQuestionTypeSingle:
      final options = _parseOptions(j, idx);
      final answer = j['answer'];
      if (answer is! int) throw FormatException('$prefix：单选 answer 必须是整数下标');
      if (answer < 0 || answer >= options.length) {
        throw FormatException('$prefix：单选 answer 越界');
      }
      return QuestionData(
        examSource: examSource,
        knowledgePoints: points,
        moduleId: moduleId,
        stem: stem,
        options: options,
        answerIndex: answer,
        explanation: explanation,
        source: 'real',
        difficulty: difficulty,
        images: images,
        type: kQuestionTypeSingle,
      );

    case kQuestionTypeMultiple:
      final options = _parseOptions(j, idx);
      final answer = j['answer'];
      if (answer is! List || answer.isEmpty) {
        throw FormatException('$prefix：多选 answer 必须是下标数组');
      }
      final indices = answer
          .map((e) => e is int ? e : throw FormatException('$prefix：多选下标必须是整数'))
          .toList();
      for (final a in indices) {
        if (a < 0 || a >= options.length) {
          throw FormatException('$prefix：多选下标越界');
        }
      }
      return QuestionData(
        examSource: examSource,
        knowledgePoints: points,
        moduleId: moduleId,
        stem: stem,
        options: options,
        answerIndex: -1,
        explanation: explanation,
        source: 'real',
        difficulty: difficulty,
        images: images,
        type: kQuestionTypeMultiple,
        answerJson: jsonEncode(indices),
      );

    case kQuestionTypeBlank:
    case kQuestionTypeAnswer:
      final answers = j['answers'];
      if (answers is! List || answers.isEmpty) {
        throw FormatException('$prefix：$type题需要 answers 数组');
      }
      final ansStrings = answers
          .map((e) => (e as String? ?? '').trim())
          .toList();
      if (ansStrings.any((e) => e.isEmpty)) {
        throw FormatException('$prefix：答案不能为空');
      }
      return QuestionData(
        examSource: examSource,
        knowledgePoints: points,
        moduleId: moduleId,
        stem: stem,
        options: const [],
        answerIndex: -1,
        explanation: explanation,
        source: 'real',
        difficulty: difficulty,
        images: images,
        type: type!,
        answerJson: jsonEncode(ansStrings),
      );

    default:
      throw FormatException('$prefix：未知题型 "$type"（应为 单选/多选/填空/解答）');
  }
}

QuestionExamSource? _parseExamFields(Map<String, dynamic> question, int index) {
  final code = question['examCode'];
  if (code != null && (code is! String || code.trim().isEmpty)) {
    throw FormatException('第 $index 题：examCode 必须是非空字符串');
  }
  final year = question['year'];
  if (year != null && (year is! int || year < 1 || year > 9999)) {
    throw FormatException('第 $index 题：year 必须是 1–9999 的整数');
  }
  final number = question['questionNumber'];
  if (number != null && (number is! int || number < 1)) {
    throw FormatException('第 $index 题：questionNumber 必须是正整数');
  }
  if (code == null && year == null && number == null) return null;
  return (examCode: (code as String?)?.trim(), year: year as int?, questionNumber: number as int?);
}

List<String> _parseOptions(Map<String, dynamic> j, int idx) {
  final options = j['options'];
  if (options is! List || options.length < 2) {
    throw FormatException('第 $idx 题：选择题需要至少 2 个选项');
  }
  return options.map((e) => (e as String? ?? '').trim()).toList();
}

List<String> _parseImages(Map<String, dynamic> j) {
  final images = j['images'];
  if (images == null) return const [];
  if (images is! List) throw const FormatException('images 必须是路径数组');
  return images
      .map((e) => (e as String? ?? '').trim())
      .where((e) => e.isNotEmpty)
      .toList();
}
