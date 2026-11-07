import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'providers.dart';

class KnowledgeTreeScreen extends ConsumerStatefulWidget {
  const KnowledgeTreeScreen({super.key});
  @override
  ConsumerState<KnowledgeTreeScreen> createState() => _KnowledgeTreeScreenState();
}

class _KnowledgeTreeScreenState extends ConsumerState<KnowledgeTreeScreen> {
  List<ModuleInfo> _modules = [];
  List<ChapterInfo> _chapters = [];
  List<KnowledgePointInfo> _kps = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(repoProvider);
    final examId = ref.read(currentExamProvider);
    final modules = await repo.getModules(examId);
    final chapters = await repo.getChapters(examId);
    final kps = await repo.getAllKnowledgePoints(examId);
    if (!mounted) return;
    setState(() {
      _modules = modules;
      _chapters = chapters;
      _kps = kps;
      _loading = false;
    });
  }

  List<ChapterInfo> _chaptersOf(int moduleId) =>
      _chapters.where((c) => c.moduleId == moduleId).toList();

  List<KnowledgePointInfo> _kpsOf(int chapterId) =>
      _kps.where((k) => k.chapterId == chapterId).toList();

  Future<void> _editKp(KnowledgePointInfo kp) async {
    final nameCtrl = TextEditingController(text: kp.name);
    final weightCtrl = TextEditingController(text: kp.weight.toStringAsFixed(2));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('编辑知识点'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: '名称')),
          TextField(controller: weightCtrl,
              decoration: const InputDecoration(labelText: '权重'),
              keyboardType: TextInputType.number),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('保存')),
        ],
      ),
    );
    if (ok != true) return;
    final repo = ref.read(repoProvider);
    await repo.renameKnowledgePoint(kp.id, nameCtrl.text);
    await repo.updateKnowledgePointWeight(kp.id, double.tryParse(weightCtrl.text) ?? kp.weight);
    await _load();
  }

  Future<void> _addKp(int chapterId) async {
    final nameCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('新增知识点'),
        content: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: '名称')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('添加')),
        ],
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty) return;
    final repo = ref.read(repoProvider);
    await repo.addKnowledgePoint(chapterId, nameCtrl.text.trim());
    await _load();
  }

  Future<void> _deleteKp(KnowledgePointInfo kp) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除知识点'),
        content: Text('确定删除「${kp.name}」吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('删除')),
        ],
      ),
    );
    if (ok != true) return;
    final repo = ref.read(repoProvider);
    await repo.deleteKnowledgePoint(kp.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('知识体系')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(children: [
              for (final m in _modules) _buildModule(m),
            ]),
    );
  }

  Widget _buildModule(ModuleInfo m) {
    final chapters = _chaptersOf(m.id);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ExpansionTile(
        title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        children: [
          for (final c in chapters)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    Expanded(child: Text(c.name, style: const TextStyle(color: Colors.grey))),
                    IconButton(
                        icon: const Icon(Icons.add, size: 18),
                        onPressed: () => _addKp(c.id)),
                  ]),
                ),
                for (final kp in _kpsOf(c.id))
                  ListTile(
                    dense: true,
                    title: Text(kp.name),
                    subtitle: Text('权重 ${kp.weight.toStringAsFixed(2)}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () => _editKp(kp)),
                      IconButton(icon: const Icon(Icons.delete, size: 18), onPressed: () => _deleteKp(kp)),
                    ]),
                  ),
              ]),
            ),
        ],
      ),
    );
  }
}
