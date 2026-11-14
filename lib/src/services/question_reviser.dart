import 'dart:convert';
import '../models/models.dart';
import 'llm_client.dart';
import 'question_validator.dart';

/// 根据审核意见改进题目：把「原题 + 审核意见」发回 LLM，返回改进后的题目。
class QuestionReviser {
  final LLMClient llm;
  QuestionReviser({required this.llm});

  static const _systemPrompt = '你是考研命题专家。请根据审核意见改进下面的单选题，只输出改进后的 JSON：{"stem":"题干","options":["A","B","C","D"],"answer":0,"explanation":"解析","difficulty":"medium"}，answer 为正确选项下标(0-3)。';

  Future<GeneratedQuestion?> revise({
    required GeneratedQuestion q,
    required List<String> issues,
    required String knowledgePointName,
    required String syllabusText,
  }) async {
    try {
      final raw = await llm.generateJson(
        systemPrompt: _systemPrompt,
        userPrompt: '知识点：$knowledgePointName\n考纲：$syllabusText\n\n原题：\n'
            '题干：${q.stem}\n选项：${q.options.join('；')}\n答案：${q.options[q.answerIndex]}\n解析：${q.explanation}\n\n'
            '审核意见：\n${issues.map((e) => '- $e').join('\n')}\n\n'
            '请针对上述意见修改，输出改进后的题目 JSON。',
      );
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if (validateGeneratedQuestion(json) != null) return null;
      return GeneratedQuestion.fromJson(json);
    } catch (_) {
      return null;
    }
  }
}
