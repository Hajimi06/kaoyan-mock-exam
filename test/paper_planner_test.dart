import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/paper_planner.dart';

void main() {
  test('固定结构：模块内按权重分配', () {
    final modules = [ModuleInfo(id: 1, name: 'A', orderIndex: 1)];
    final kps = {
      1: [
        KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 0.8),
        KnowledgePointInfo(id: 2, chapterId: 1, name: 'k2', weight: 0.2),
      ]
    };
    final targets = planTargets(modules: modules, kpsByModule: kps,
        distribution: {'A': 10}, totalQuestions: 0);
    expect(targets.fold<int>(0, (s, t) => s + t.count), 10);
    expect(targets.firstWhere((t) => t.knowledgePointId == 1).count, 8);
  });

  test('无结构：按权重全局分配', () {
    final modules = [ModuleInfo(id: 1, name: 'A', orderIndex: 1), ModuleInfo(id: 2, name: 'B', orderIndex: 2)];
    final kps = {
      1: [KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 0.5)],
      2: [KnowledgePointInfo(id: 2, chapterId: 2, name: 'k2', weight: 0.5)],
    };
    final targets = planTargets(modules: modules, kpsByModule: kps, distribution: {}, totalQuestions: 10);
    expect(targets.fold<int>(0, (s, t) => s + t.count), 10);
  });
}
