import '../models/models.dart';

String? validateGeneratedQuestion(
  Map<String, dynamic> json, {
  String? expectedType,
  bool? requireFigure,
}) {
  final type = json['type'] ?? expectedType ?? kQuestionTypeSingle;
  if (!kQuestionTypes.contains(type) ||
      (expectedType != null && type != expectedType)) {
    return 'type 与要求题型不一致';
  }
  final figure = json['figure'];
  if (requireFigure == true &&
      (figure is! Map<String, dynamic> ||
          figure['prompt'] is! String ||
          (figure['prompt'] as String).trim().isEmpty ||
          figure['kind'] is! String)) {
    return '带图题必须提供figure结构和完整绘图描述';
  }
  if (requireFigure == false && figure != null) return '此题不应包含配图';
  final stem = json['stem'];
  if (stem is! String || stem.trim().isEmpty) return 'stem 缺失或为空';
  if (json['explanation'] != null && json['explanation'] is! String) {
    return 'explanation 必须是文字';
  }
  if (type == kQuestionTypeSingle || type == kQuestionTypeMultiple) {
    final options = json['options'];
    if (options is! List || options.length != 4) return 'options 必须是 4 项';
    if (options.any((o) => o is! String || o.trim().isEmpty)) {
      return 'options 含空项';
    }
    final answer = json['answer'];
    if (type == kQuestionTypeSingle) {
      if (answer is! int || answer < 0 || answer > 3) {
        return 'answer 必须是 0-3 整数';
      }
    } else {
      if (answer is! List ||
          answer.length < 2 ||
          answer.toSet().length != answer.length ||
          answer.any((v) => v is! int || v < 0 || v > 3)) {
        return 'answer 必须是至少两个不同的 0-3 整数';
      }
    }
  } else {
    final answers = json['answers'];
    if (answers is! List ||
        answers.isEmpty ||
        answers.any((v) => v is! String || v.trim().isEmpty)) {
      return 'answers 必须是非空答案数组';
    }
  }
  final difficulty = json['difficulty'];
  if (difficulty != null && !['easy', 'medium', 'hard'].contains(difficulty)) {
    return 'difficulty 非法';
  }
  return null;
}
