import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/generation_service.dart';
import '../services/llm_client.dart';
import 'practice_screen.dart';
import 'providers.dart';

class PaperConfigScreen extends ConsumerStatefulWidget {
  const PaperConfigScreen({super.key});
  @override
  ConsumerState<PaperConfigScreen> createState() => _PaperConfigScreenState();
}

class _PaperConfigScreenState extends ConsumerState<PaperConfigScreen> {
  List<ModuleInfo> _modules = [];
  List<ChapterInfo> _chapters = [];
  List<KnowledgePointInfo> _kps = [];
  List<KpGroupInfo> _groups = [];
  Set<int> _selected = {};
  final _parallelCtrl = TextEditingController(text: '1');
  final _totalCtrl = TextEditingController(text: '40');
  bool _dedup = true;
  bool _loading = true;
  bool _generating = false;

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
    final groups = await repo.getGroups(examId);
    if (!mounted) return;
    setState(() {
      _modules = modules;
      _chapters = chapters;
      _kps = kps;
      _groups = groups;
      final currentIds = kps.map((k) => k.id).toSet();
      if (_loading) {
        _selected = currentIds; // 首次加载默认全选
      } else {
        _selected = _selected.intersection(currentIds); // 保留用户勾选
      }
      _loading = false;
    });
  }

  List<ChapterInfo> _chaptersOf(int moduleId) =>
      _chapters.where((c) => c.moduleId == moduleId).toList();

  List<KnowledgePointInfo> _kpsOf(int chapterId) =>
      _kps.where((k) => k.chapterId == chapterId).toList();

  String _kpLabel(KnowledgePointInfo kp) {
    final chapter = _chapters.firstWhere(
        (c) => c.id == kp.chapterId,
        orElse: () => ChapterInfo(id: -1, moduleId: -1, name: '', orderIndex: 0));
    final module = _modules.firstWhere(
        (m) => m.id == chapter.moduleId,
        orElse: () => ModuleInfo(id: -1, name: '', orderIndex: 0));
    return '${module.name}/${chapter.name}/${kp.name}';
  }

  Future<OpenAICompatibleClient> _loadLlm() async {
    final repo = ref.read(repoProvider);
    final c = await repo.getApiConfig();
    return OpenAICompatibleClient(endpoint: c.endpoint, apiKey: c.apiKey, model: c.model);
  }

  Future<void> _generate() async {
    if (_generating) return;
    final parallel = _clampInt(int.tryParse(_parallelCtrl.text) ?? 1, 1, 20);
    final total = _clampInt(int.tryParse(_totalCtrl.text) ?? 40, 1, 1000);
    if (_selected.isEmpty) {
      _toast('请至少勾选一个知识点');
      return;
    }
    final groupTotal = _groups.fold<int>(0, (s, g) => s + g.fixedCount);
    if (groupTotal > total) {
      _toast('合并组固定题数之和（$groupTotal）超过总题数（$total），请调整');
      return;
    }
    setState(() => _generating = true);
    final repo = ref.read(repoProvider);
    final llm = await _loadLlm();
    final examId = ref.read(currentExamProvider);
    try {
      final service = GenerationService(repo: repo, llm: llm);
      final title = '模拟卷 ${DateTime.now().millisecondsSinceEpoch}';
      final ids = await service.generatePapers(
        examId: examId,
        title: title,
        parallelCount: parallel,
        dedup: _dedup,
        selectedKnowledgePointIds: _selected,
        totalQuestions: total,
      );
      if (!mounted) return;
      final firstQs = await repo.getPaperQuestions(ids.first);
      if (!mounted) return;
      if (firstQs.isEmpty) {
        _toast('生成失败：没有产出题目');
        return;
      }
      if (ids.length == 1) {
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => PracticeScreen(paperId: ids.first, title: title),
        ));
      } else {
        await _showPapersDialog(ids, title);
      }
    } catch (e) {
      if (mounted) _toast('生成失败：$e');
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  int _clampInt(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

  Future<void> _showPapersDialog(List<int> ids, String title) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('已生成 ${ids.length} 套平行卷'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(shrinkWrap: true, children: [
            for (var i = 0; i < ids.length; i++)
              ListTile(
                title: Text('$title 第${i + 1}套'),
                trailing: const Icon(Icons.play_arrow),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pushReplacement(context, MaterialPageRoute(
                    builder: (_) => PracticeScreen(
                        paperId: ids[i], title: '$title 第${i + 1}套'),
                  ));
                },
              ),
          ]),
        ),
      ),
    );
  }

  Future<void> _editGroup({KpGroupInfo? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final countCtrl = TextEditingController(text: (existing?.fixedCount ?? 1).toString());
    var selected = <int>{...?existing?.knowledgePointIds};
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? '新建合并组' : '编辑合并组'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: '组名')),
              TextField(
                  controller: countCtrl,
                  decoration: const InputDecoration(labelText: '固定题数'),
                  keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(shrinkWrap: true, children: [
                  for (final kp in _kps)
                    CheckboxListTile(
                      dense: true,
                      value: selected.contains(kp.id),
                      title: Text(_kpLabel(kp),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      onChanged: (v) => setDialogState(() {
                        if (v == true) {
                          selected.add(kp.id);
                        } else {
                          selected.remove(kp.id);
                        }
                      }),
                    ),
                ]),
              ),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('取消')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('保存')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final name = nameCtrl.text.trim();
    final count = _clampInt(int.tryParse(countCtrl.text) ?? 1, 1, 100);
    if (name.isEmpty || selected.isEmpty) {
      _toast('组名和知识点不能为空');
      return;
    }
    final repo = ref.read(repoProvider);
    final examId = ref.read(currentExamProvider);
    if (existing == null) {
      await repo.createGroup(examId, name, count, selected.toList());
    } else {
      await repo.updateGroup(existing.id, name, count, selected.toList());
    }
    await _load();
  }

  Future<void> _deleteGroup(KpGroupInfo g) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除合并组'),
        content: Text('确定删除「${g.name}」吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('删除')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(repoProvider).deleteGroup(g.id);
    await _load();
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('组卷设置')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildOptions(),
                const SizedBox(height: 16),
                _buildGroups(),
                const SizedBox(height: 16),
                _buildKpSelection(),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _generating ? null : _generate,
                  child: _generating
                      ? const Text('生成中…')
                      : const Text('开始生成'),
                ),
              ],
            ),
    );
  }

  Widget _buildOptions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          TextField(
              controller: _totalCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '总题数（无固定结构时生效）')),
          TextField(
              controller: _parallelCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '平行卷数量')),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('与已生成题目去重'),
            value: _dedup,
            onChanged: (v) => setState(() => _dedup = v),
          ),
        ]),
      ),
    );
  }

  Widget _buildGroups() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('固定合并组', style: TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            TextButton.icon(
                onPressed: () => _editGroup(),
                icon: const Icon(Icons.add),
                label: const Text('新建')),
          ]),
          if (_groups.isEmpty)
            const Text('（无）每组固定出 N 题，组内按权重分配；其余知识点按权重补齐',
                style: TextStyle(color: Colors.grey, fontSize: 12)),
          for (final g in _groups)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${g.name}（${g.fixedCount} 题 · ${g.knowledgePointIds.length} 个知识点）'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                    icon: const Icon(Icons.edit, size: 18),
                    onPressed: () => _editGroup(existing: g)),
                IconButton(
                    icon: const Icon(Icons.delete, size: 18),
                    onPressed: () => _deleteGroup(g)),
              ]),
            ),
        ]),
      ),
    );
  }

  Widget _buildKpSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('知识点范围', style: TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            TextButton(
                onPressed: () =>
                    setState(() => _selected = _kps.map((k) => k.id).toSet()),
                child: const Text('全选')),
            TextButton(
                onPressed: () => setState(() => _selected = {}),
                child: const Text('清空')),
          ]),
          Text('已选 ${_selected.length} / ${_kps.length}',
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
          for (final m in _modules)
            for (final c in _chaptersOf(m.id)) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('${m.name} / ${c.name}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ),
              for (final kp in _kpsOf(c.id))
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: _selected.contains(kp.id),
                  title: Text(kp.name),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _selected.add(kp.id);
                    } else {
                      _selected.remove(kp.id);
                    }
                  }),
                ),
            ],
        ]),
      ),
    );
  }
}
