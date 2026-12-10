import 'dart:convert';
import 'dart:typed_data';

import '../models/models.dart';
import 'llm_client.dart';

class ReviewResult {
  final bool pass;
  final List<String> issues;
  ReviewResult({required this.pass, this.issues = const []});
}

class QuestionReviewer {
  final LLMClient llm;
  QuestionReviewer({required this.llm});

  static const _systemPrompt =
      '你是考研命题审核专家。按题目 type 审核答案正确性、解析、考纲匹配和表述清晰度。单选须唯一正确；多选须所有正确选项与答案数组一致；填空和解答检查参考答案是否完整、可评分。只输出 JSON：{"pass":true/false,"issues":["问题"]}。';

  Future<ReviewResult> review({
    required GeneratedQuestion q,
    required String knowledgePointName,
    required String syllabusText,
    Uint8List? image,
    int? answerPoints,
  }) async {
    final prompt =
        '知识点：$knowledgePointName\n考纲：$syllabusText\n题目：${jsonEncode(q.toJson())}'
        '${answerPoints == null ? '' : '\n本题满分：$answerPoints 分。请检查小问和作答量是否与满分匹配，解析是否列出可执行的评分点、给分条件，以及各评分点分值合计是否等于满分。'}';
    final String raw;
    if (image != null) {
      if (llm is! VisionLLMClient || !(llm as VisionLLMClient).supportsVision) {
        throw StateError('带图题需要支持图片输入的审核模型');
      }
      raw = await (llm as VisionLLMClient).generateJsonWithImage(
        systemPrompt:
            '$_systemPrompt 请检查实际图片的结构、数值、坐标、标注与题干和答案是否一致，图必须对作答有用且不得标注正确答案。',
        userPrompt: prompt,
        image: image,
      );
    } else {
      raw = await llm.generateJson(
        systemPrompt: _systemPrompt,
        userPrompt: prompt,
      );
    }
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final pass = json['pass'] == true;
    final issues =
        (json['issues'] as List?)?.map((e) => e.toString()).toList() ?? [];
    return ReviewResult(pass: pass, issues: issues);
  }
}
