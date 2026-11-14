import '../models/models.dart';

/// 生成组卷目标列表。
/// - selectedKpIds 非空：只对勾选的知识点出题。
/// - groups 非空：固定合并组先按固定题数出题，剩余名额按权重分配给非组知识点。
/// - groups 为空 + distribution 非空：固定结构，模块内按权重分配各知识点题数。
/// - groups 为空 + distribution 为空：用 totalQuestions 按权重全局分配。
List<GenerationTarget> planTargets({
  required List<ModuleInfo> modules,
  required Map<int, List<KnowledgePointInfo>> kpsByModule,
  required Map<String, int> distribution,
  required int totalQuestions,
  Set<int>? selectedKpIds,
  List<KpGroupInfo> groups = const [],
}) {
  final all = <(ModuleInfo, KnowledgePointInfo)>[];
  for (final m in modules) {
    for (final k in kpsByModule[m.id] ?? []) {
      if (selectedKpIds != null && !selectedKpIds.contains(k.id)) continue;
      all.add((m, k));
    }
  }
  if (all.isEmpty) return [];

  if (groups.isNotEmpty) {
    return _withGroups(all, groups, totalQuestions, distribution);
  }

  final targets = <GenerationTarget>[];
  if (distribution.isNotEmpty) {
    for (final m in modules) {
      final want = distribution[m.name] ?? 0;
      final entries = all.where((e) => e.$1.id == m.id).toList();
      if (entries.isEmpty || want <= 0) continue;
      targets.addAll(_allocateByWeight(entries, want));
    }
  } else if (totalQuestions > 0) {
    targets.addAll(_allocateByWeight(all, totalQuestions));
  }
  return targets;
}

List<GenerationTarget> _withGroups(
    List<(ModuleInfo, KnowledgePointInfo)> all,
    List<KpGroupInfo> groups,
    int totalQuestions,
    Map<String, int> distribution) {
  final targets = <GenerationTarget>[];
  final kpById = {for (final e in all) e.$2.id: e};
  final groupedKpIds = <int>{};
  var used = 0;
  for (final g in groups) {
    final entries = <(ModuleInfo, KnowledgePointInfo)>[];
    for (final kpId in g.knowledgePointIds) {
      final e = kpById[kpId];
      if (e != null) entries.add(e);
    }
    if (entries.isEmpty) continue;
    targets.addAll(_allocateByWeight(entries, g.fixedCount));
    groupedKpIds.addAll(entries.map((e) => e.$2.id));
    used += g.fixedCount;
  }
  final free = all.where((e) => !groupedKpIds.contains(e.$2.id)).toList();
  final remaining = totalQuestions - used;
  if (free.isEmpty || remaining <= 0) return targets;

  if (distribution.isNotEmpty) {
    // 组之外的名额按各模块分布比例分配，再在模块内按知识点权重。
    final freeByModule = <ModuleInfo, List<(ModuleInfo, KnowledgePointInfo)>>{};
    for (final e in free) {
      freeByModule.putIfAbsent(e.$1, () => []).add(e);
    }
    final modules = freeByModule.keys.toList();
    final weightSum =
        modules.fold<int>(0, (s, m) => s + (distribution[m.name] ?? 0));
    var rem = remaining;
    for (var i = 0; i < modules.length; i++) {
      final m = modules[i];
      final entries = freeByModule[m]!;
      final isLast = i == modules.length - 1;
      final count = isLast
          ? rem
          : (weightSum == 0
              ? remaining ~/ modules.length
              : (remaining * (distribution[m.name] ?? 0) / weightSum).round());
      rem -= count;
      if (count > 0) targets.addAll(_allocateByWeight(entries, count));
    }
  } else {
    targets.addAll(_allocateByWeight(free, remaining));
  }
  return targets;
}

List<GenerationTarget> _allocateByWeight(
    List<(ModuleInfo, KnowledgePointInfo)> entries, int n) {
  final out = <GenerationTarget>[];
  if (entries.isEmpty || n <= 0) return out;
  final totalWeight = entries.fold<double>(0, (s, e) => s + e.$2.weight);
  var remaining = n;
  for (var i = 0; i < entries.length; i++) {
    final (m, k) = entries[i];
    final isLast = i == entries.length - 1;
    final count = isLast
        ? remaining
        : (totalWeight == 0
            ? (n ~/ entries.length)
            : (n * k.weight / totalWeight).round());
    remaining -= count;
    if (count > 0) {
      out.add(GenerationTarget(
          moduleId: m.id,
          moduleName: m.name,
          knowledgePointId: k.id,
          knowledgePointName: k.name,
          count: count));
    }
  }
  return out;
}
