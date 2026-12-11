String buildPrompt({
  required String template,
  required String subjectName,
  required String questionType,
  required String structure,
  required String syllabus,
  required String examples,
  required String materials,
  String knowledgePointName = '',
  String knowledgePointPath = '',
}) {
  final context = [
    if (knowledgePointName.isNotEmpty) '考点：$knowledgePointName',
    if (knowledgePointPath.isNotEmpty) '大纲路径：$knowledgePointPath',
  ];
  if (context.isNotEmpty && syllabus.isNotEmpty) {
    context.add(
      template.contains('{考纲内容}')
          ? '考纲要求见下文，只围绕此条命题。'
          : '本题选中的考纲要求（只围绕此条命题）：\n$syllabus',
    );
  }
  final body = template
      .replaceAll('{考点名称}', knowledgePointName)
      .replaceAll('{大纲路径}', knowledgePointPath)
      .replaceAll('{科目名}', subjectName)
      .replaceAll('{题型}', questionType)
      .replaceAll('{组卷结构}', structure)
      .replaceAll('{考纲内容}', syllabus.isEmpty ? '（无）' : syllabus)
      .replaceAll('{真题样例}', examples.isEmpty ? '（暂无真题样例，请按考纲命题）' : examples)
      .replaceAll('{参考资料}', materials.isEmpty ? '（无）' : materials);
  return [...context, body].join('\n');
}
