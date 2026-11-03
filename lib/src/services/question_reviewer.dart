import 'dart:convert';
import '../models/models.dart';
import 'llm_client.dart';

class ReviewResult {
  final bool pass;
  final List<String> issues;
  final GeneratedQuestion? fixed;
  ReviewResult({required this.pass, this.issues = const [], this.fixed});
}

class QuestionReviewer {
  final LLMClient llm;
  QuestionReviewer({required this.llm});

  static const _systemPrompt = '你是考研命题审核专家。请审核下面的单选题，检查：1) 答案正确性（答案是否真的正确、解析是否支持答案、是否贴合知识点）2) 题干通顺性与清晰度 3) 选项合理性（干扰项是否合理、是否只有一个正确项）。只输出 JSON：{"pass":true/false,"issues":["问题"],"fixed":{"stem":"...","options":["A","B","C","D"],"answer":0,"explanation":"...","difficulty":"medium"}}。pass 为 true 时 fixed 可为 null；pass 为 false 时尽量给出修正后的 fixed。';

  Future<ReviewResult> review({
    required GeneratedQuestion q,
    required String knowledgePointName,
    required String syllabusText,
  }) async {
    final raw = await llm.generateJson(
      systemPrompt: _systemPrompt,
      userPrompt: '知识点：$knowledgePointName\n考纲：$syllabusText\n\n题目：\n题干：${q.stem}\n选项：${q.options.join('；')}\n答案：${q.options[q.answerIndex]}\n解析：${q.explanation}',
    );
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final pass = json['pass'] == true;
    final issues = (json['issues'] as List?)?.map((e) => e.toString()).toList() ?? [];
    GeneratedQuestion? fixed;
    final fixedJson = json['fixed'];
    if (fixedJson is Map) {
      try {
        fixed = GeneratedQuestion.fromJson(fixedJson.cast<String, dynamic>());
      } catch (_) {
        fixed = null;
      }
    }
    return ReviewResult(pass: pass, issues: issues, fixed: fixed);
  }
}
