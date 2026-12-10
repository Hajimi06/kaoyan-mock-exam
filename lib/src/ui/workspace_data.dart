import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import 'providers.dart';

class WorkspaceData {
  final List<ModuleInfo> modules;
  final List<KnowledgePointInfo> points;
  final List<QuestionData> questions;
  final List<PaperData> papers;
  final List<KpAccuracy> accuracy;
  WorkspaceData({
    required this.modules,
    required this.points,
    required this.questions,
    required this.papers,
    required this.accuracy,
  });
  int get realCount => questions.where((q) => q.source == 'real').length;
  int get generatedCount =>
      questions.where((q) => q.source == 'generated').length;
  int get attempts => accuracy.fold(0, (sum, a) => sum + a.total);
  int get correct => accuracy.fold(0, (sum, a) => sum + a.correct);
}

final workspaceDataProvider = FutureProvider.autoDispose<WorkspaceData?>((
  ref,
) async {
  final examId = ref.watch(currentExamProvider);
  if (examId <= 0) return null;
  final repo = ref.watch(repoProvider);
  final results = await Future.wait<Object>([
    repo.getModules(examId),
    repo.getAllKnowledgePoints(examId),
    repo.getAllQuestions(examId),
    repo.getPapers(examId),
    repo.getKnowledgePointAccuracy(examId),
  ]);
  return WorkspaceData(
    modules: results[0] as List<ModuleInfo>,
    points: results[1] as List<KnowledgePointInfo>,
    questions: results[2] as List<QuestionData>,
    papers: (results[3] as List<PaperData>)
        .where((paper) => paper.status != 'cancelled_empty')
        .toList(),
    accuracy: results[4] as List<KpAccuracy>,
  );
});
