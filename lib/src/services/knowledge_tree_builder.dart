import 'dart:convert';
import '../data/generation_repository.dart';
import '../models/models.dart';
import 'llm_client.dart';

class KnowledgeTreeBuilder {
  final LLMClient llm;
  final GenerationRepository repo;
  KnowledgeTreeBuilder({required this.llm, required this.repo});

  static const _systemPrompt = '你是考研专业课命题专家。请根据考试大纲，把知识点组织成「模块→章节→知识点」的分类树，并附每个知识点的考纲要求。只输出 JSON，不要输出其他文字。JSON 结构：{"modules":[{"name":"模块名","chapters":[{"name":"章节名","knowledge_points":[{"name":"知识点名","syllabus":[{"requirement":"掌握|理解|了解","content":"要求内容"}]}]}]}]}';

  Future<void> build({required int examId, required String syllabusText}) async {
    final raw = await llm.generateJson(
      systemPrompt: _systemPrompt,
      userPrompt: '以下是考试大纲内容，请据此生成知识点分类树：\n\n$syllabusText',
    );
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final tree = KnowledgeTreeData.fromJson(json);
    await repo.insertKnowledgeTree(examId, tree);
  }
}
