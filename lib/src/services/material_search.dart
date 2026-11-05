/// 简单关键词检索：从参考资料文本里找出包含 query 的段落。
/// 首版用子串匹配（query = 知识点名），后续可升级为嵌入 + 相似度检索。
List<String> searchRelevantChunks(List<String> materials, String query, {int maxChunks = 2}) {
  if (query.trim().isEmpty) return [];
  final result = <String>[];
  for (final text in materials) {
    for (final para in text.split(RegExp(r'\n\s*\n'))) {
      final p = para.trim();
      if (p.isEmpty) continue;
      if (p.contains(query)) {
        result.add(p);
        if (result.length >= maxChunks) return result;
      }
    }
  }
  return result;
}
