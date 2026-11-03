/// 校验 LLM 返回的题目 JSON。合法返回 null，否则返回错误描述。
String? validateGeneratedQuestion(Map<String, dynamic> json) {
  final stem = json['stem'];
  if (stem is! String || stem.trim().isEmpty) return 'stem 缺失或为空';
  final options = json['options'];
  if (options is! List || options.length != 4) return 'options 必须是 4 项';
  if (options.any((o) => o is! String || o.trim().isEmpty)) return 'options 含空项';
  final answer = json['answer'];
  if (answer is! num || answer < 0 || answer > 3) return 'answer 必须是 0-3';
  final difficulty = json['difficulty'];
  if (difficulty != null && !['easy', 'medium', 'hard'].contains(difficulty)) return 'difficulty 非法';
  return null;
}
