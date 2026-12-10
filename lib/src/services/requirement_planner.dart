import 'dart:math';

import '../models/models.dart';

List<GenerationTarget> planRequirementTargets({
  required List<RequirementInfo> requirements,
  required Map<String, int> distribution,
  required int totalQuestions,
  required Random random,
  Set<int>? selectedRequirementIds,
  Set<int>? selectedKpIds,
  List<KpGroupInfo> groups = const [],
}) {
  final all = requirements
      .where(
        (s) =>
            s.weight.isFinite &&
            s.weight > 0 &&
            (selectedRequirementIds == null ||
                selectedRequirementIds.contains(s.id)) &&
            (selectedKpIds == null ||
                selectedKpIds.contains(s.knowledgePointId)),
      )
      .toList();
  final result = <GenerationTarget>[];
  void draw(List<RequirementInfo> candidates, int n) {
    if (candidates.isEmpty || n <= 0) return;
    final maxWeight = candidates.map((s) => s.weight).reduce(max);
    final sum = candidates.fold<double>(0, (v, s) => v + s.weight / maxWeight);
    final limits = {
      for (final item in candidates)
        item.id: max(1, (n * (item.weight / maxWeight) / sum).ceil()),
    };
    final counts = <int, int>{};
    final available = List<RequirementInfo>.of(candidates);
    for (var i = 0; i < n; i++) {
      final activeMax = available.map((s) => s.weight).reduce(max);
      final activeSum = available.fold<double>(
        0,
        (v, s) => v + s.weight / activeMax,
      );
      var ticket = random.nextDouble() * activeSum;
      var chosen = available.last;
      for (final item in available) {
        ticket -= item.weight / activeMax;
        if (ticket < 0) {
          chosen = item;
          break;
        }
      }
      final count = (counts[chosen.id] ?? 0) + 1;
      counts[chosen.id] = count;
      if (count >= limits[chosen.id]!) {
        available.removeWhere((s) => s.id == chosen.id);
      }
    }
    for (final item in candidates) {
      final count = counts[item.id] ?? 0;
      if (count > 0) {
        result.add(
          GenerationTarget(
            moduleId: item.moduleId,
            moduleName: item.moduleName,
            knowledgePointId: item.knowledgePointId,
            knowledgePointName: item.knowledgePointName,
            count: count,
            syllabusItem: item,
            path: item.path,
            chapterId: item.chapterId,
          ),
        );
      }
    }
  }

  void distribute(
    List<RequirementInfo> candidates,
    int n, {
    required bool fixed,
  }) {
    if (distribution.isEmpty) {
      draw(candidates, n);
      return;
    }
    final modules = <int, List<RequirementInfo>>{};
    for (final item in candidates) {
      modules.putIfAbsent(item.moduleId, () => []).add(item);
    }
    final weights = {
      for (final e in modules.entries)
        e.key: max(0, distribution[e.value.first.moduleName] ?? 0),
    };
    final sum = weights.values.fold<int>(0, (a, b) => a + b);
    var remaining = n;
    var remainingWeight = sum;
    for (final entry in modules.entries) {
      final weight = weights[entry.key]!;
      final count = fixed
          ? weight
          : (remainingWeight <= 0
                ? 0
                : (remaining * weight / remainingWeight).round());
      if (!fixed) {
        remaining -= count;
        remainingWeight -= weight;
      }
      draw(entry.value, count);
    }
  }

  if (groups.isEmpty) {
    distribute(all, totalQuestions, fixed: distribution.isNotEmpty);
    return result;
  }
  final grouped = <int>{};
  var used = 0;
  for (final group in groups) {
    final items = all
        .where((s) => group.knowledgePointIds.contains(s.knowledgePointId))
        .toList();
    if (items.isEmpty) continue;
    if (group.fixedCount <= 0) continue;
    draw(items, group.fixedCount);
    used += group.fixedCount;
    grouped.addAll(items.map((s) => s.id));
  }
  distribute(
    all.where((s) => !grouped.contains(s.id)).toList(),
    max(0, totalQuestions - used),
    fixed: false,
  );
  return result;
}
