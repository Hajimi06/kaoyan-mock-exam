import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/ui/workspace_screen.dart';
import 'package:mock_exam/src/ui/providers.dart';

import 'screens_test.dart' show ScreenRepo, SelectedExam;

class CountingRepo extends ScreenRepo {
  int loads = 0;
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getModules) loads++;
    return super.noSuchMethod(invocation);
  }
}

void main() {
  testWidgets('compact glass sidebar fits an 800px window', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800,900));addTearDown(()=>tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(overrides:[repoProvider.overrideWithValue(ScreenRepo()),currentExamProvider.overrideWith(SelectedExam.new)],child:MaterialApp(theme:StudyTheme.light,home:const WorkspaceScreen())));
    await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(tester.getSize(find.byKey(const ValueKey('workspace-sidebar'))).width,64);
  });
  testWidgets('desktop workspace navigates to existing features', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repoProvider.overrideWithValue(ScreenRepo()),
          currentExamProvider.overrideWith(SelectedExam.new),
        ],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const WorkspaceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('workspace-sidebar')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('workspace-sidebar'))).width,
      186,
    );
    expect(find.text('今日学习目标'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('nav-questions')));
    await tester.pumpAndSettle();
    expect(find.text('添加真题'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('supporting information moves below content on mobile', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: StudyTheme.light,
        home: const StudyPage(
          title: '练习',
          aside: Text('真实进度'),
          children: [Text('题目内容')],
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('真实进度')).dy,
      greaterThan(tester.getTopLeft(find.text('题目内容')).dy),
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('switching exam resets pages carrying the old selection', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repoProvider.overrideWithValue(ScreenRepo()),
          currentExamProvider.overrideWith(SelectedExam.new),
        ],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const WorkspaceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-generate')));
    await tester.pumpAndSettle();
    expect(find.text('组卷设置'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(WorkspaceScreen)),
    );
    container.read(currentExamProvider.notifier).setExam(2);
    await tester.pumpAndSettle();
    expect(find.text('组卷设置'), findsNothing);
    expect(find.text('学习概览'), findsOneWidget);
  });
  testWidgets('system back returns within the workspace', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repoProvider.overrideWithValue(ScreenRepo()),
          currentExamProvider.overrideWith(SelectedExam.new),
        ],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const WorkspaceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-questions')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('添加真题'), findsNothing);
    expect(find.text('学习概览'), findsOneWidget);
  });
  testWidgets('returning to overview refreshes real statistics', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = CountingRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repoProvider.overrideWithValue(repo),
          currentExamProvider.overrideWith(SelectedExam.new),
        ],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const WorkspaceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-knowledge')));
    await tester.pumpAndSettle();
    final before = repo.loads;
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(repo.loads, greaterThan(before));
  });
  testWidgets('mobile drawer opens existing question bank', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repoProvider.overrideWithValue(ScreenRepo()),
          currentExamProvider.overrideWith(SelectedExam.new),
        ],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const WorkspaceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('workspace-sidebar')), findsNothing);
    await tester.tap(find.byTooltip('导航菜单'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-questions')));
    await tester.pumpAndSettle();
    expect(find.text('添加真题'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('primary section fades briefly then settles', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repoProvider.overrideWithValue(ScreenRepo()),
          currentExamProvider.overrideWith(SelectedExam.new),
        ],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const WorkspaceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-questions')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final route = ModalRoute.of(tester.element(find.text('添加真题')))!;
    expect(route.animation!.value, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 180));
    expect(route.animation!.isCompleted, true);
  });
}
