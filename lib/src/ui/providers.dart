import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/generation_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase());
final repoProvider = Provider<GenerationRepository>(
  (ref) => DriftGenerationRepository(ref.watch(databaseProvider)),
);

/// 当前选中的配置（examId）。0 = 未选择配置。
final currentExamProvider = NotifierProvider<CurrentExamNotifier, int>(
  CurrentExamNotifier.new,
);

class CurrentExamNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void setExam(int id) => state = id;
}

final currentExamNameProvider = FutureProvider<String>((ref) async {
  final examId = ref.watch(currentExamProvider);
  if (examId <= 0) return '无';
  final repo = ref.watch(repoProvider);
  return (await repo.getExamConfig(examId)).name;
});

/// 首次启动插入一条默认考试（408 示例）。需在 runApp 前 await 完成，避免竞态。
Future<void> seedDefaultExam(AppDatabase db) async {
  final count = (await db.select(db.exams).get()).length;
  if (count > 0) return;
  await db
      .into(db.exams)
      .insert(
        ExamsCompanion.insert(
          name: '408计算机学科专业基础',
          questionTypes: '["单选"]',
          distribution: '{}', // 空 = 由权重推导题量
          promptTemplate: '你是考研命题专家。请根据以下考纲要求，为「{科目名}」的「{题型}」生成题目。\n考试结构：{组卷结构}\n【本知识点考纲要求】\n{考纲内容}\n【往年真题样例（风格参考，不要照抄）】\n{真题样例}\n【参考资料】\n{参考资料}\n请生成 1 道单选题，严格按 JSON 输出：{"stem":"题干","options":["A","B","C","D"],"answer":0,"explanation":"解析","difficulty":"medium"}，answer 为正确选项下标(0-3)。',
        ),
      );
}

final outlineRevisionProvider = NotifierProvider<OutlineRevision, int>(
  OutlineRevision.new,
);

class OutlineRevision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}
