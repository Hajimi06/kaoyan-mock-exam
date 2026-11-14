import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'providers.dart';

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
      builder: (ctx) => AlertDialog(
        title: const Text('删除配置'),
        content: Text('确定删除「${e.name}」吗？\n其下的知识点、真题、试卷、答题记录会一并删除。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('删除')),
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
      builder: (ctx) => AlertDialog(
        title: const Text('复制配置'),
        content: TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: '新配置名'),
            autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('复制')),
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
      builder: (ctx) => AlertDialog(
        title: const Text('重命名配置'),
        content: TextField(controller: nameCtrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('保存')),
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
      builder: (ctx) => AlertDialog(
        title: const Text('新建配置'),
        content: TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: '配置名称'),
            autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('创建')),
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
    return Scaffold(
      appBar: AppBar(title: const Text('配置管理')),
      floatingActionButton:
          FloatingActionButton(onPressed: _create, child: const Icon(Icons.add)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _exams.isEmpty
              ? const Center(child: Text('暂无配置，点右下角新建'))
              : ListView.builder(
                  itemCount: _exams.length,
                  itemBuilder: (_, i) {
                    final e = _exams[i];
                    final selected = e.id == current;
                    return ListTile(
                      title: Text(e.name),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (selected) const Icon(Icons.check_circle, color: Colors.green),
                        IconButton(
                            icon: const Icon(Icons.copy, size: 18),
                            onPressed: () => _copy(e)),
                        IconButton(
                            icon: const Icon(Icons.edit, size: 18),
                            onPressed: () => _rename(e)),
                        IconButton(
                            icon: const Icon(Icons.delete, size: 18),
                            onPressed: () => _delete(e)),
                      ]),
                      onTap: () {
                        ref.read(currentExamProvider.notifier).setExam(e.id);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
    );
  }
}
