enum QuestionDifficulty {
  easy('简单', '在明确、简短的条件下考查一个核心概念或一步应用。条件可以直接使用，避免纯背诵和靠选项长度猜答案。'),
  medium('中等', '给出小型具体场景，让考生结合两个相关条件，完成两步左右的推理、计算或过程跟踪。错误选项应对应真实的常见误判。'),
  hard(
    '困难',
    '围绕同一考纲要求设置相互影响的约束、边界条件或中间状态，让考生至少完成一条多步推理链。难度来自推理深度，避免偏题、冷门知识和繁琐计算。',
  );

  final String label;
  final String guidance;
  const QuestionDifficulty(this.label, this.guidance);

  String get prompt => '本题目标难度：$label（$name）。$guidance';
}

const defaultDifficultyRatio = {
  QuestionDifficulty.easy: 3,
  QuestionDifficulty.medium: 3,
  QuestionDifficulty.hard: 1,
};

bool validDifficultyRatio(Map<QuestionDifficulty, int> ratio) =>
    ratio.length == QuestionDifficulty.values.length &&
    ratio.values.every((weight) => weight >= 0 && weight <= 1000) &&
    ratio.values.any((weight) => weight > 0);

List<QuestionDifficulty> planQuestionDifficulties(
  Map<QuestionDifficulty, int> ratio,
  int total,
) {
  if (!validDifficultyRatio(ratio) || total < 1) {
    throw ArgumentError('难度比例须为 0–1000 的整数，且至少一档大于 0');
  }
  final sum = ratio.values.fold<int>(0, (total, weight) => total + weight);
  final allocations = [
    for (final difficulty in QuestionDifficulty.values)
      (difficulty: difficulty, share: ratio[difficulty]! * total),
  ];
  final counts = {
    for (final entry in allocations) entry.difficulty: entry.share ~/ sum,
  };
  final remaining = total - counts.values.fold<int>(0, (n, count) => n + count);
  allocations.sort((a, b) {
    final byRemainder = (b.share % sum).compareTo(a.share % sum);
    return byRemainder == 0
        ? a.difficulty.index.compareTo(b.difficulty.index)
        : byRemainder;
  });
  for (final entry in allocations.take(remaining)) {
    counts.update(entry.difficulty, (count) => count + 1);
  }
  final slots =
      [
        for (final difficulty in QuestionDifficulty.values)
          for (var i = 0; i < counts[difficulty]!; i++)
            (position: (i + .5) / counts[difficulty]!, difficulty: difficulty),
      ]..sort((a, b) {
        final byPosition = a.position.compareTo(b.position);
        return byPosition == 0
            ? a.difficulty.index.compareTo(b.difficulty.index)
            : byPosition;
      });
  return [for (final slot in slots) slot.difficulty];
}
