export 'immersive_home_screen.dart' show HomeScreen;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/design_system.dart';
import '../design_system/catalog_screen.dart';
import 'analysis_screen.dart';
import 'config_screen.dart';
import 'generated_screen.dart';
import 'knowledge_tree_screen.dart';
import 'paper_config_screen.dart';
import 'practice_screen.dart';
import 'question_bank_screen.dart';
import 'settings_screen.dart';
import 'providers.dart';
import 'workspace_data.dart';
import 'workspace_navigation.dart';

class StudyOverviewScreen extends ConsumerWidget {
  const StudyOverviewScreen({super.key});
  void _open(BuildContext context, WorkspaceSection section) {
    final navigation = WorkspaceNavigation.maybeOf(context);
    if (navigation != null) {
      navigation.open(section);
      return;
    }
    final page = switch (section) {
      WorkspaceSection.configs => const ConfigScreen(),
      WorkspaceSection.knowledge => const KnowledgeTreeScreen(),
      WorkspaceSection.questions => const QuestionBankScreen(),
      WorkspaceSection.generate => const PaperConfigScreen(),
      WorkspaceSection.papers => const GeneratedScreen(),
      WorkspaceSection.analysis => const AnalysisScreen(),
      WorkspaceSection.settings => const SettingsScreen(),
      _ => const ConfigScreen(),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(currentExamProvider) > 0;
    final examName = ref.watch(currentExamNameProvider).value ?? '读取配置…';
    final state = ref.watch(workspaceDataProvider);
    final data = state.value;
    return StudyPage(
      title: '学习概览',
      actions: [
        IconButton(
          tooltip: '全局设置',
          icon: const Icon(Icons.tune_rounded),
          onPressed: () => _open(context, WorkspaceSection.settings),
        ),
        PopupMenuButton<String>(
          tooltip: '更多',
          onSelected: (_) => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DesignSystemCatalog()),
          ),
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'design', child: Text('设计系统')),
          ],
        ),
      ],
      aside: data == null ? null : _summary(context, data),
      children: [
        StudyPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '当前备考配置',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                selected ? examName : '选择或创建备考配置',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  StudyButton(
                    label: selected ? '生成模拟卷' : '选择配置',
                    onPressed: () => _open(
                      context,
                      selected
                          ? WorkspaceSection.generate
                          : WorkspaceSection.configs,
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => _open(context, WorkspaceSection.configs),
                    child: const Text('管理配置'),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!selected)
          const StudyStateView(
            title: '先建立自己的资料空间',
            description: '选择配置后，导入大纲、整理真题，再生成模拟卷。',
            icon: Icons.folder_open_outlined,
          )
        else
          state.when(
            loading: () =>
                const StudyStateView(title: '正在读取学习资料', loading: true),
            error: (_, _) => StudyStateView(
              title: '资料读取失败',
              action: StudyButton(
                label: '重新读取',
                onPressed: () => ref.invalidate(workspaceDataProvider),
              ),
            ),
            data: (data) =>
                data == null ? const SizedBox() : _content(context, data),
          ),
      ],
    );
  }

  Widget _content(BuildContext context, WorkspaceData data) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 6),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = MediaQuery.textScalerOf(context).scale(14) > 20
              ? 1
              : 3;
          final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(
            spacing: 12,
            children: [
              SizedBox(
                width: width,
                child: StudyMetric(
                  label: '知识点',
                  value: '${data.points.length}',
                ),
              ),
              SizedBox(
                width: width,
                child: StudyMetric(label: '真题', value: '${data.realCount}'),
              ),
              SizedBox(
                width: width,
                child: StudyMetric(
                  label: '模拟试卷',
                  value: '${data.papers.length}',
                ),
              ),
            ],
          );
        },
      ),
      const SizedBox(height: 14),
      StudySection(
        title: '资料与知识体系',
        child: StudyPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (data.modules.isEmpty) const Text('还没有知识体系，请先导入大纲文本。'),
              for (final module in data.modules)
                StudySummaryLine(
                  label: module.name,
                  value:
                      '${data.questions.where((q) => q.moduleId == module.id && q.source == 'real').length} 道真题',
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.account_tree_outlined, size: 17),
                    onPressed: () => _open(context, WorkspaceSection.knowledge),
                    label: const Text('知识体系'),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.library_books_outlined, size: 17),
                    onPressed: () => _open(context, WorkspaceSection.questions),
                    label: const Text('真题库'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      StudySection(
        title: '最近试卷',
        child: Column(
          children: [
            if (data.papers.isEmpty)
              const StudyPanel(child: Text('还没有试卷。准备好资料后，即可生成第一份模拟卷。')),
            for (final paper in data.papers.take(3))
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    Icons.description_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(paper.title),
                  subtitle: Text(switch (paper.status) {
                    'generating' => '生成未完成',
                    'cancelled' => '已取消生成 · 可练习已保存题目',
                    _ => '逐题练习 · 查看解析',
                  }),
                  trailing: paper.status == 'generating'
                      ? null
                      : const Icon(Icons.chevron_right),
                  onTap: paper.status == 'generating'
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PracticeScreen(
                              paperId: paper.id!,
                              title: paper.title,
                            ),
                          ),
                        ),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => _open(context, WorkspaceSection.papers),
                child: const Text('查看全部试卷'),
              ),
            ),
          ],
        ),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => _open(context, WorkspaceSection.analysis),
          icon: const Icon(Icons.insights_outlined),
          label: const Text('查看错题与知识点记录'),
        ),
      ),
    ],
  );
  Widget _summary(BuildContext context, WorkspaceData data) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      StudyPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('资料概况', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            StudySummaryLine(label: '模块', value: '${data.modules.length}'),
            StudySummaryLine(label: '知识点', value: '${data.points.length}'),
            StudySummaryLine(label: '真题', value: '${data.realCount}'),
            StudySummaryLine(label: 'AI 生成题', value: '${data.generatedCount}'),
          ],
        ),
      ),
      StudyPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('知识点作答', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            if (data.attempts == 0)
              const Text('暂无已归类的作答记录。')
            else ...[
              StudySummaryLine(label: '作答次数', value: '${data.attempts}'),
              StudySummaryLine(
                label: '正确率',
                value: '${(100 * data.correct / data.attempts).round()}%',
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: data.correct / data.attempts,
                minHeight: 5,
              ),
            ],
            const SizedBox(height: 12),
            Text(
              '统计已关联知识点的作答记录。',
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
