import '../models/models.dart';

KnowledgeTreeData? tryParseStructuredSyllabus(String text) {
  final modules = <KtModule>[];
  KtModule? module;
  KtChapter? chapter;
  final moduleHeader = RegExp(r'^模块[一二三四五六七八九十百0-9]+\s*[:：]\s*(.+)$');
  final chapterHeader = RegExp(r'^章节[一二三四五六七八九十百0-9]+\s*[:：]\s*(.+)$');
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final m = moduleHeader.firstMatch(line);
    if (m != null) {
      module = KtModule(m.group(1)!.trim(), []);
      modules.add(module);
      chapter = null;
      continue;
    }
    if (module == null) {
      final metadata = RegExp(r'^(用途|版本说明|整理日期|正式出版书目信息|官方书目|条目核对来源|分类要求)[:：]')
          .hasMatch(line);
      if (RegExp(r'^\d{4}\s*年\s+.+考点目录整理版$').hasMatch(line) || metadata) {
        continue;
      }
      return null;
    }
    final c = chapterHeader.firstMatch(line);
    if (c != null) {
      chapter = KtChapter(c.group(1)!.trim(), []);
      module.chapters.add(chapter);
      continue;
    }
    if (chapter == null || !line.startsWith('- ')) return null;
    final name = line.substring(2).trim();
    if (name.isEmpty) return null;
    chapter.knowledgePoints.add(
      KtKnowledgePoint(name, [KtSyllabusItem('未标注', name)]),
    );
  }
  if (modules.isEmpty ||
      modules.any(
        (m) =>
            m.chapters.isEmpty ||
            m.chapters.any((c) => c.knowledgePoints.isEmpty),
      )) {
    return null;
  }
  return KnowledgeTreeData(modules);
}

List<String> splitSyllabusBatches(String text, {int maxCharacters = 1200}) {
  if (maxCharacters < 2) throw ArgumentError('批次大小至少为2');
  final result = <String>[];
  var start = 0;
  while (start < text.length) {
    var end = (start + maxCharacters).clamp(0, text.length);
    if (end < text.length) {
      final newline = text.lastIndexOf('\n', end - 1);
      if (newline > start + maxCharacters ~/ 2) end = newline + 1;
      final last = text.codeUnitAt(end - 1);
      if (last >= 0xD800 && last <= 0xDBFF) end--;
    }
    result.add(text.substring(start, end));
    start = end;
  }
  return result;
}
