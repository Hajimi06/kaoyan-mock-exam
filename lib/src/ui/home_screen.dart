import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'analysis_screen.dart';
import 'config_screen.dart';
import 'generated_screen.dart';
import 'knowledge_tree_screen.dart';
import 'paper_config_screen.dart';
import 'question_bank_screen.dart';
import 'settings_screen.dart';
import 'providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examName = ref.watch(currentExamNameProvider).value ?? '无';
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            tooltip: '配置管理',
            onPressed: () => _push(context, const ConfigScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: '设置',
            onPressed: () => _push(context, const SettingsScreen()),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('当前配置：$examName', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        _tile(context, ref, Icons.account_tree, '知识体系', '导入大纲、管理知识点树', const KnowledgeTreeScreen()),
        _tile(context, ref, Icons.list, '真题库', '手动录入 / 导入 JSON / 管理真题', const QuestionBankScreen()),
        _tile(context, ref, Icons.auto_awesome, '生成模拟卷', '按知识点与权重出题', const PaperConfigScreen()),
        _tile(context, ref, Icons.history, '试卷', '历史试卷与生成题', const GeneratedScreen()),
        _tile(context, ref, Icons.assessment, '记录与分析', '错题本、薄弱点、学习趋势', const AnalysisScreen()),
      ]),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _tile(BuildContext context, WidgetRef ref, IconData icon, String title, String subtitle, Widget page) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          if (ref.read(currentExamProvider) <= 0) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('尚未选择配置')));
            return;
          }
          _push(context, page);
        },
      ),
    );
  }
}
