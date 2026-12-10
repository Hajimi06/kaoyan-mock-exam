import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/ui/requirement_list.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/outline_repository.dart';
import 'package:mock_exam/src/ui/outline_forest_view.dart';

class SnapshotRepository extends OutlineRepository {
  SnapshotRepository(AppDatabase db) : super(db, 1);
  @override
  Future<List<OutlineNode>> load() async => const [
    OutlineNode(
      id: 1,
      entityId: 1,
      order: 0,
      parentId: null,
      kind: 'book',
      name: 'Book',
    ),
    OutlineNode(
      id: 2,
      entityId: 1,
      order: 0,
      parentId: 1,
      kind: 'heading',
      name: 'Heading',
    ),
    OutlineNode(
      id: 3,
      entityId: 11,
      order: 0,
      parentId: 2,
      kind: 'knowledge',
      name: 'Parent topic',
    ),
    OutlineNode(
      id: 4,
      entityId: 12,
      order: 0,
      parentId: 3,
      kind: 'knowledge',
      name: 'Nested topic',
    ),
    OutlineNode(
      id: 5,
      entityId: 13,
      order: 1,
      parentId: 1,
      kind: 'knowledge',
      name: 'Other topic',
    ),
  ];
}

void main() {
  testWidgets('search includes requirement content beyond the node name', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: OutlineForestView(
              repository: SnapshotRepository(db),
              searchable: true,
              syllabus: {
                12: [
                  SyllabusItemInfo(
                    id: 9,
                    knowledgePointId: 12,
                    requirement: '掌握',
                    content: '理解二叉树的遍历算法',
                  ),
                ],
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '遍历算法');
    await tester.pumpAndSettle();
    expect(find.text('理解二叉树的遍历算法'), findsOneWidget);
    expect(find.text('找到 1 个考点'), findsOneWidget);
    expect(find.text('Other topic'), findsNothing);
  });
  testWidgets('search finds collapsed nested points and restores the forest', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: StudyTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: OutlineForestView(
              repository: SnapshotRepository(db),
              expandAll: false,
              searchable: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nested topic'), findsNothing);
    await tester.enterText(find.byType(TextField), '  NESTED  ');
    await tester.pumpAndSettle();
    expect(find.text('Nested topic'), findsOneWidget);
    expect(
      find.text('Book / Heading / Parent topic / Nested topic'),
      findsOneWidget,
    );
    expect(find.text('Other topic'), findsNothing);
    expect(find.text('找到 1 个考点'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '不存在');
    await tester.pumpAndSettle();
    expect(find.text('没有匹配的考点'), findsOneWidget);
    await tester.tap(find.byTooltip('清空搜索'));
    await tester.pumpAndSettle();
    expect(find.text('Book'), findsOneWidget);
    expect(find.text('Nested topic'), findsNothing);
  });
  testWidgets(
    'selecting a directory includes deeply nested topics and leaves siblings alone',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      Set<int> selected = {};
      await tester.pumpWidget(
        MaterialApp(
          theme: StudyTheme.light,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => OutlineForestView(
                repository: SnapshotRepository(db),
                editable: false,
                selected: selected,
                onSelectionChanged: (value) => setState(() => selected = value),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox).at(1));
      await tester.pumpAndSettle();
      expect(selected, {11, 12});
      final boxes = tester.widgetList<Checkbox>(find.byType(Checkbox)).toList();
      expect(boxes.first.value, isNull);
      expect(boxes[1].value, isTrue);
      expect(boxes.last.value, isFalse);
    },
  );
  testWidgets(
    'subject menu edits only name and confirms whole-subject deletion',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.pumpWidget(
        MaterialApp(
          theme: StudyTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: OutlineForestView(repository: SnapshotRepository(db)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pumpAndSettle();
      expect(find.text('编辑名称与权重'), findsNothing);
      await tester.tap(find.text('修改名称'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('权重'), findsNothing);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('删除科目'));
      await tester.pumpAndSettle();
      expect(find.textContaining('此操作不可撤销'), findsOneWidget);
      expect(find.text('删除整个科目'), findsOneWidget);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
    },
  );
  testWidgets(
    'one requirement displays content once with one selectable point row',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      Set<int> selected = {};
      final syllabus = {
        11: [
          SyllabusItemInfo(
            id: 101,
            knowledgePointId: 11,
            requirement: '掌握',
            content: 'Parent topic',
            weight: 3,
          ),
        ],
        12: [
          SyllabusItemInfo(
            id: 102,
            knowledgePointId: 12,
            requirement: '了解',
            content: 'Nested topic',
          ),
        ],
        13: [
          SyllabusItemInfo(
            id: 103,
            knowledgePointId: 13,
            requirement: '理解',
            content: 'Other topic',
          ),
        ],
      };
      await tester.pumpWidget(
        MaterialApp(
          theme: StudyTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) => OutlineForestView(
                  repository: SnapshotRepository(db),
                  editable: false,
                  selectRequirements: true,
                  syllabus: syllabus,
                  selected: selected,
                  onSelectionChanged: (value) =>
                      setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Parent topic'), findsOneWidget);
      expect(find.text('新增考纲要求'), findsNothing);
      expect(find.textContaining('权重 3.000'), findsOneWidget);
      await tester.tap(find.byType(Checkbox).at(1));
      await tester.pumpAndSettle();
      expect(selected, {101, 102});
      await tester.tap(find.byType(Checkbox).at(3));
      await tester.pumpAndSettle();
      expect(selected, {101});
      expect(
        tester.widgetList<Checkbox>(find.byType(Checkbox)).elementAt(1).value,
        isNull,
      );
    },
  );
  testWidgets('requirement editor rejects empty content and negative weights', (
    tester,
  ) async {
    RequirementEdit? saved;
    await tester.pumpWidget(
      MaterialApp(
        theme: StudyTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                saved = await showDialog<RequirementEdit>(
                  context: context,
                  builder: (_) => const RequirementDialog(),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.textContaining('有效的非负权重'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('已掌握').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '掌握层次遍历');
    await tester.enterText(find.byType(TextField).at(1), '-1');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(saved, isNull);
    await tester.enterText(find.byType(TextField).at(1), '2.5');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(saved!.content, '掌握层次遍历');
    expect(saved!.requirement, '已掌握');
    expect(saved!.weight, 2.5);
  });
}
