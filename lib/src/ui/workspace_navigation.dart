import 'package:flutter/material.dart';

enum WorkspaceSection {
  overview('首页', '/', Icons.grid_view_outlined),
  knowledge('知识体系', '/knowledge', Icons.account_tree_outlined),
  questions('真题库', '/questions', Icons.library_books_outlined),
  generate('生成模拟卷', '/generate', Icons.auto_awesome_outlined),
  papers('我的试卷', '/papers', Icons.description_outlined),
  analysis('学习复盘', '/analysis', Icons.insights_outlined),
  configs('配置管理', '/configs', Icons.folder_open_outlined),
  settings('全局设置', '/settings', Icons.tune_outlined);

  final String label, path;
  final IconData icon;
  const WorkspaceSection(this.label, this.path, this.icon);
  bool get needsExam => switch (this) {
    overview || configs || settings => false,
    _ => true,
  };
}

class WorkspaceNavigation extends InheritedWidget {
  final ValueChanged<WorkspaceSection> open;
  const WorkspaceNavigation({
    super.key,
    required this.open,
    required super.child,
  });
  static WorkspaceNavigation? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WorkspaceNavigation>();
  @override
  bool updateShouldNotify(WorkspaceNavigation oldWidget) => false;
}
