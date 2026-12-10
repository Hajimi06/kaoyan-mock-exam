import 'dart:convert';

import '../models/models.dart';
import 'llm_client.dart';
import 'question_validator.dart';
import 'question_type_schema.dart';
import 'question_difficulty.dart';
import 'figure_plan.dart';

/// 根据审核意见改进题目：把「原题 + 审核意见」发回 LLM，返回改进后的题目。
class QuestionReviser {
  final LLMClient llm;
  QuestionReviser({required this.llm});

  Future<GeneratedQuestion?> revise({
    required GeneratedQuestion q,
    required List<String> issues,
    required String knowledgePointName,
    required String syllabusText,
    bool? requireFigure,
    int? answerPoints,
    QuestionDifficulty? difficulty,
  }) async {
    try {
      final raw = await llm.generateJson(
        systemPrompt:
            '你是考研命题专家。根据审核意见改进题目，保留题型。${questionTypeSchema(q.type, difficulty: difficulty?.name ?? q.difficulty)} ${requireFigure == true
                ? figurePrompt
                : requireFigure == false
                ? '不要包含figure字段或图形引用。'
                : ''}',
        userPrompt:
            '知识点：$knowledgePointName\n考纲：$syllabusText\n原题：${jsonEncode(q.toJson())}\n审核意见：${issues.join('；')}'
            '${difficulty == null ? '' : '\n${difficulty.prompt}'}'
            '${answerPoints == null ? '' : '\n${answerPointsGuidance(answerPoints)}'}',
      );
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if (validateGeneratedQuestion(
            json,
            expectedType: q.type,
            requireFigure: requireFigure,
          ) !=
          null) {
        return null;
      }
      return GeneratedQuestion.fromJson({
        ...json,
        'type': q.type,
        if (difficulty != null) 'difficulty': difficulty.name,
      });
    } catch (_) {
      return null;
    }
  }
}
