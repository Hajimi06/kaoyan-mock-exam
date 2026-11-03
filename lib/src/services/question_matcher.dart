import 'dart:convert';
import '../models/models.dart';
import 'llm_client.dart';

class QuestionMatcher {
  final LLMClient llm;
  QuestionMatcher({required this.llm});

  static const _systemPrompt = '你是考研命题专家。请把给定真题匹配到最相关的知识点。只输出 JSON：{"knowledge_point_id": 数字ID}。';

  Future<int> match({required QuestionData question, required List<KnowledgePointInfo> knowledgePoints}) async {
    final kpList = knowledgePoints
        .map((k) => '${k.id}. ${k.name}')
        .join('\n');
    final raw = await llm.generateJson(
      systemPrompt: _systemPrompt,
      userPrompt: '知识点列表：\n$kpList\n\n题目：\n${question.stem}\n选项：${question.options.join('；')}\n答案：${question.options[question.answerIndex]}',
    );
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final id = (json['knowledge_point_id'] as num).toInt();
    if (!knowledgePoints.any((k) => k.id == id)) {
      throw FormatException('匹配到的知识点 id 不在列表内: $id');
    }
    return id;
  }
}
