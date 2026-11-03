import '../models/models.dart';

/// 生成组卷目标列表。
/// - distribution 非空：固定结构，模块内按权重分配各知识点题数。
/// - distribution 为空：用 totalQuestions 按权重全局分配。
List<GenerationTarget> planTargets({
  required List<ModuleInfo> modules,
  required Map<int, List<KnowledgePointInfo>> kpsByModule,
  required Map<String, int> distribution,
  required int totalQuestions,
}) {
  final targets = <GenerationTarget>[];
  if (distribution.isNotEmpty) {
    for (final m in modules) {
      final want = distribution[m.name] ?? 0;
      final kps = kpsByModule[m.id] ?? [];
      if (kps.isEmpty || want <= 0) continue;
      targets.addAll(_allocate(m, kps, want));
    }
  } else if (totalQuestions > 0) {
    final all = <(ModuleInfo, KnowledgePointInfo)>[];
    for (final m in modules) {
      for (final k in kpsByModule[m.id] ?? []) {
        all.add((m, k));
      }
    }
    if (all.isEmpty) return targets;
    final totalWeight = all.fold<double>(0, (s, e) => s + e.$2.weight);
    var remaining = totalQuestions;
    for (var i = 0; i < all.length; i++) {
      final (m, k) = all[i];
      final isLast = i == all.length - 1;
      final count = isLast
          ? remaining
          : (totalWeight == 0
              ? (totalQuestions ~/ all.length)
              : (totalQuestions * k.weight / totalWeight).round());
      remaining -= count;
      if (count > 0) {
        targets.add(GenerationTarget(
            moduleId: m.id, moduleName: m.name,
            knowledgePointId: k.id, knowledgePointName: k.name, count: count));
      }
    }
  }
  return targets;
}

List<GenerationTarget> _allocate(ModuleInfo m, List<KnowledgePointInfo> kps, int n) {
  final totalWeight = kps.fold<double>(0, (s, k) => s + k.weight);
  final out = <GenerationTarget>[];
  var remaining = n;
  for (var i = 0; i < kps.length; i++) {
    final k = kps[i];
    final isLast = i == kps.length - 1;
    final count = isLast
        ? remaining
        : (totalWeight == 0 ? (n ~/ kps.length) : (n * k.weight / totalWeight).round());
    remaining -= count;
    if (count > 0) {
      out.add(GenerationTarget(
          moduleId: m.id, moduleName: m.name,
          knowledgePointId: k.id, knowledgePointName: k.name, count: count));
    }
  }
  return out;
}
