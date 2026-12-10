import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/requirement_planner.dart';

RequirementInfo item(int id, double weight, {int kp = 1, int module = 1}) =>
    RequirementInfo(
      id: id,
      knowledgePointId: kp,
      requirement: '掌握',
      content: '内容$id',
      weight: weight,
      moduleId: module,
      moduleName: '科目$module',
      chapterId: 1,
      knowledgePointName: '考点$kp',
      path: '科目$module → 目录 → 考点$kp',
    );
void main() {
  test('weighted ceilings bound repeats and still fill every slot', () {
    for (var seed = 0; seed < 100; seed++) {
      final plan = planRequirementTargets(
        requirements: [item(1, 1, kp: 1), item(2, 2, kp: 2), item(3, 7, kp: 3)],
        distribution: {},
        totalQuestions: 10,
        random: Random(seed),
      );
      final counts = {for (final t in plan) t.syllabusItem!.id: t.count};
      expect(counts.values.fold<int>(0, (a, b) => a + b), 10);
      expect(counts[1] ?? 0, lessThanOrEqualTo(1));
      expect(counts[2] ?? 0, lessThanOrEqualTo(2));
      expect(counts[3] ?? 0, lessThanOrEqualTo(7));
    }
  });
  test(
    'tiny positive weights retain minimum one ceiling and zero excluded',
    () {
      final plan = planRequirementTargets(
        requirements: [item(1, 1e-200), item(2, 1), item(3, 0)],
        distribution: {},
        totalQuestions: 3,
        random: Random(1),
      );
      expect(plan.fold<int>(0, (sum, t) => sum + t.count), 3);
      expect(
        plan
            .where((t) => t.syllabusItem!.id == 1)
            .fold<int>(0, (sum, t) => sum + t.count),
        lessThanOrEqualTo(1),
      );
      expect(plan.any((t) => t.syllabusItem!.id == 3), false);
    },
  );

  test('sampling uses individual requirement weights, never zero, with deterministic injected random', () {
    final plan = planRequirementTargets(
      requirements: [item(1, 3), item(2, 1), item(3, 0)],
      distribution: {},
      totalQuestions: 10000,
      random: Random(3),
    );
    final counts = {for (final t in plan) t.syllabusItem!.id: t.count};
    expect(counts[3], isNull);
    expect(counts.values.reduce((a, b) => a + b), 10000);
    expect(counts[1]! / 10000, closeTo(.75, .025));
  });
  test('selection and fixed module quotas apply at requirement level', () {
    final plan = planRequirementTargets(
      requirements: [item(1, 1), item(2, 99), item(3, 1, module: 2)],
      selectedRequirementIds: {1, 3},
      distribution: {'科目1': 3, '科目2': 2},
      totalQuestions: 5,
      random: Random(1),
    );
    expect({for (final t in plan) t.syllabusItem!.id: t.count}, {1: 3, 3: 2});
  });
  test(
    'fixed groups draw from member requirements without reusing free quota',
    () {
      final plan = planRequirementTargets(
        requirements: [item(1, 3), item(2, 1), item(3, 1, kp: 2)],
        distribution: {},
        totalQuestions: 7,
        groups: [
          KpGroupInfo(id: 1, name: '组', fixedCount: 4, knowledgePointIds: [1]),
        ],
        random: Random(1),
      );
      expect(
        plan
            .where((t) => t.knowledgePointId == 1)
            .fold<int>(0, (s, t) => s + t.count),
        4,
      );
      expect(plan.singleWhere((t) => t.knowledgePointId == 2).count, 3);
    },
  );
  test('all zero weights produce no candidates', () {
    expect(
      planRequirementTargets(
        requirements: [item(1, 0)],
        distribution: {},
        totalQuestions: 5,
        random: Random(1),
      ),
      isEmpty,
    );
  });
  test('overlapping fixed groups each retain their full independent quota', () {
    final plan = planRequirementTargets(
      requirements: [item(1, 1)],
      distribution: {},
      totalQuestions: 4,
      random: Random(1),
      groups: [
        KpGroupInfo(id: 1, name: 'one', fixedCount: 2, knowledgePointIds: [1]),
        KpGroupInfo(id: 2, name: 'two', fixedCount: 2, knowledgePointIds: [1]),
      ],
    );
    expect(plan.fold<int>(0, (sum, t) => sum + t.count), 4);
  });
}
