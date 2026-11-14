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

  test('范围勾选：只对选中知识点出题', () {
    final modules = [ModuleInfo(id: 1, name: 'A', orderIndex: 1)];
    final kps = {
      1: [
        KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 0.5),
        KnowledgePointInfo(id: 2, chapterId: 1, name: 'k2', weight: 0.5),
      ]
    };
    final targets = planTargets(modules: modules, kpsByModule: kps,
        distribution: {}, totalQuestions: 10, selectedKpIds: {1});
    expect(targets, hasLength(1));
    expect(targets.single.knowledgePointId, 1);
    expect(targets.single.count, 10);
  });

  test('固定合并组：组先按固定题数，其余按权重补齐', () {
    final modules = [ModuleInfo(id: 1, name: 'A', orderIndex: 1)];
    final kps = {
      1: [
        KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 1.0),
        KnowledgePointInfo(id: 2, chapterId: 1, name: 'k2', weight: 1.0),
        KnowledgePointInfo(id: 3, chapterId: 1, name: 'k3', weight: 1.0),
      ]
    };
    final groups = [
      KpGroupInfo(id: 1, name: 'g', fixedCount: 4, knowledgePointIds: [1, 2])
    ];
    final targets = planTargets(modules: modules, kpsByModule: kps,
        distribution: {}, totalQuestions: 10, groups: groups);
    final byKp = {for (final t in targets) t.knowledgePointId: t.count};
    expect(byKp[1]! + byKp[2]!, 4);
    expect(byKp[3], 6);
    expect(targets.fold<int>(0, (s, t) => s + t.count), 10);
  });

  test('固定合并组 + 固定结构：其余名额按模块分布比例补齐', () {
    final modules = [
      ModuleInfo(id: 1, name: 'A', orderIndex: 1),
      ModuleInfo(id: 2, name: 'B', orderIndex: 2),
    ];
    final kps = {
      1: [
        KnowledgePointInfo(id: 1, chapterId: 1, name: 'a1', weight: 1.0),
        KnowledgePointInfo(id: 2, chapterId: 1, name: 'a2', weight: 1.0),
      ],
      2: [
        KnowledgePointInfo(id: 3, chapterId: 2, name: 'b1', weight: 1.0),
      ],
    };
    final groups = [
      KpGroupInfo(id: 1, name: 'g', fixedCount: 4, knowledgePointIds: [1])
    ];
    final targets = planTargets(modules: modules, kpsByModule: kps,
        distribution: {'A': 6, 'B': 4}, totalQuestions: 10, groups: groups);
    final byKp = {for (final t in targets) t.knowledgePointId: t.count};
    expect(byKp[1], 4); // 组内 a1
    expect(byKp[2], 4); // A 模块剩余 a2
    expect(byKp[3], 2); // B 模块 b1
    expect(targets.fold<int>(0, (s, t) => s + t.count), 10);
  });
}
