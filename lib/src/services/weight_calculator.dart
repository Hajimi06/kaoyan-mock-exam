/// 把「知识点 -> 真题出现次数」归一化为权重（和为 1）。
Map<int, double> computeWeights(Map<int, int> counts) {
  if (counts.isEmpty) return {};
  final total = counts.values.fold<int>(0, (a, b) => a + b);
  if (total == 0) {
    final each = 1.0 / counts.length;
    return counts.map((k, _) => MapEntry(k, each));
  }
  return counts.map((k, v) => MapEntry(k, v / total));
}
