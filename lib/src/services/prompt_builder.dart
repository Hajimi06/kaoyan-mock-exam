String buildPrompt({
  required String template,
  required String subjectName,
  required String questionType,
  required String structure,
  required String syllabus,
  required String examples,
  required String materials,
}) {
  return template
      .replaceAll('{科目名}', subjectName)
      .replaceAll('{题型}', questionType)
      .replaceAll('{组卷结构}', structure)
      .replaceAll('{考纲内容}', syllabus.isEmpty ? '（无）' : syllabus)
      .replaceAll('{真题样例}', examples.isEmpty ? '（暂无真题样例，请按考纲命题）' : examples)
      .replaceAll('{参考资料}', materials.isEmpty ? '（无）' : materials);
}
