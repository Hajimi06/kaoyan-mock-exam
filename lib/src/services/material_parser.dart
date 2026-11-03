import '../models/models.dart';

/// 解析文本真题为题目列表。支持「题干 + A/B/C/D 选项 + 答案 + 解析」格式。
/// 选项可同行（A. xx  B. yy  C. zz  D. ww）或分行（每行一个选项）。
/// 模块归属由调用方回填（moduleId），知识点匹配在后续步骤由 LLM 完成。
List<QuestionData> parseQuestions(String text, {required int moduleId}) {
  final result = <QuestionData>[];
  for (final block in text.split(RegExp(r'\n\s*\n'))) {
    final q = _parseBlock(block, moduleId);
    if (q != null) result.add(q);
  }
  return result;
}

QuestionData? _parseBlock(String block, int moduleId) {
  final lines = block.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  if (lines.length < 2) return null;
  final stem = lines.first.replaceFirst(RegExp(r'^\d+[.、]\s*'), '');
  var answer = '';
  var explanation = '';
  final optionLines = <String>[];
  for (final line in lines.skip(1)) {
    if (RegExp(r'^答案[:：]').hasMatch(line)) {
      answer = line.replaceFirst(RegExp(r'^答案[:：]\s*'), '');
    } else if (RegExp(r'^解析[:：]').hasMatch(line)) {
      explanation = line.replaceFirst(RegExp(r'^解析[:：]\s*'), '');
    } else if (RegExp(r'[A-D][.、．]').hasMatch(line)) {
      optionLines.add(line);
    }
  }
  final options = _extractOptions(optionLines.join('\n'));
  if (stem.isEmpty || options.length != 4 || answer.isEmpty) return null;
  final idx = 'ABCD'.indexOf(answer.trim()[0].toUpperCase());
  if (idx < 0 || idx > 3) return null;
  return QuestionData(
    moduleId: moduleId,
    stem: stem,
    options: options,
    answerIndex: idx,
    explanation: explanation,
    source: 'real',
    difficulty: 'medium',
  );
}

/// 从选项文本里提取 A/B/C/D 四项（兼容同行与分行）。
List<String> _extractOptions(String text) {
  final options = <String>[];
  final re = RegExp(r'[A-D][.、．]\s*(.*?)(?=\s+[A-D][.、．]\s*|$)', dotAll: true);
  for (final m in re.allMatches(text)) {
    final content = m.group(1)?.trim() ?? '';
    if (content.isNotEmpty) options.add(content);
  }
  return options;
}
