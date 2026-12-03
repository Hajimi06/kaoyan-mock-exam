import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import 'providers.dart';
import '../design_system/design_system.dart';

class ConfigScreen extends ConsumerStatefulWidget {
  const ConfigScreen({super.key});
  @override
  ConsumerState<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends ConsumerState<ConfigScreen> {
  List<ExamConfig> _exams = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(repoProvider);
    final exams = await repo.getAllExams();
    if (!mounted) return;
    setState(() {
      _exams = exams;
      _loading = false;
    });
  }

  Future<void> _delete(ExamConfig e) async {
    if (_exams.length <= 1) {
      _toast('至少保留一个配置');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StudyDialog(
        title: const Text('删除配置'),
        content: Text('确定删除「${e.name}」吗？\n其下的知识点、真题、试卷、答题记录会一并删除。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          StudyButton(onPressed: () => Navigator.pop(ctx, true), label: '删除'),
        ],
      ),
    );
    if (ok != true) return;
    final repo = ref.read(repoProvider);
    await repo.deleteExam(e.id);
    if (ref.read(currentExamProvider) == e.id) {
      final remaining = await repo.getAllExams();
      if (remaining.isNotEmpty) {
        ref.read(currentExamProvider.notifier).setExam(remaining.first.id);
      }
    }
    await _load();
  }

  Future<bool> _nameTaken(String name, {int? excludeId}) =>
      ref.read(repoProvider).examNameExists(name, excludeId: excludeId);

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _copy(ExamConfig e) async {
    final nameCtrl = TextEditingController(text: '${e.name} 副本');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StudyDialog(
        title: const Text('复制配置'),
        content: StudyField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: '新配置名'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          StudyButton(onPressed: () => Navigator.pop(ctx, true), label: '复制'),
        ],
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty) return;
    if (await _nameTaken(nameCtrl.text.trim())) {
      _toast('配置名已存在：${nameCtrl.text.trim()}');
      return;
    }
    final repo = ref.read(repoProvider);
    final id = await repo.copyExam(e.id, nameCtrl.text.trim());
    ref.read(currentExamProvider.notifier).setExam(id);
    await _load();
  }

  Future<void> _rename(ExamConfig e) async {
    final nameCtrl = TextEditingController(text: e.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StudyDialog(
        title: const Text('重命名配置'),
        content: StudyField(controller: nameCtrl, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          StudyButton(onPressed: () => Navigator.pop(ctx, true), label: '保存'),
        ],
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty) return;
    if (await _nameTaken(nameCtrl.text.trim(), excludeId: e.id)) {
      _toast('配置名已存在：${nameCtrl.text.trim()}');
      return;
    }
    final repo = ref.read(repoProvider);
    await repo.renameExam(e.id, nameCtrl.text.trim());
    await _load();
  }

  Future<void> _create() async {
    final nameCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StudyDialog(
        title: const Text('新建配置'),
        content: StudyField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: '配置名称'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          StudyButton(onPressed: () => Navigator.pop(ctx, true), label: '创建'),
        ],
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty) return;
    if (await _nameTaken(nameCtrl.text.trim())) {
      _toast('配置名已存在：${nameCtrl.text.trim()}');
      return;
    }
    final repo = ref.read(repoProvider);
    final id = await repo.createExam(nameCtrl.text.trim());
    ref.read(currentExamProvider.notifier).setExam(id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(currentExamProvider);
    return StudyPage(
      title: '备考配置',
      bottomAction: StudyButton(label: '新建备考配置', onPressed: _create),
      children: [
        const StudyHeader(
          eyebrow: '我的资料空间',
          title: '管理备考配置',
          description: '每份配置保存独立的知识体系、真题与组卷策略。模型服务在全局设置中管理。',
        ),
        if (_loading)
          const StudyStateView(title: '正在读取配置', loading: true)
        else if (_exams.isEmpty)
          const StudyStateView(
            title: '还没有备考配置',
            description: '点击下方按钮，创建第一份资料空间。',
          )
        else
          for (final e in _exams)
            StudyActionCard(
              icon: e.id == current
                  ? Icons.folder_special_outlined
                  : Icons.folder_outlined,
              title: e.name,
              description: e.id == current ? '当前使用 · 点击返回工作台' : '点击使用这份配置',
              trailing: PopupMenuButton<String>(
                tooltip: '管理 ${e.name}',
                onSelected: (action) {
                  switch (action) {
                    case 'copy':
                      _copy(e);
                    case 'rename':
                      _rename(e);
                    case 'delete':
                      _delete(e);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'copy', child: Text('复制配置')),
                  PopupMenuItem(value: 'rename', child: Text('重命名')),
                  PopupMenuItem(value: 'delete', child: Text('删除配置')),
                ],
              ),
              onTap: () {
                ref.read(currentExamProvider.notifier).setExam(e.id);
                Navigator.pop(context);
              },
            ),
      ],
    );
  }
}
