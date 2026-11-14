import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/knowledge_tree_builder.dart';
import '../services/llm_client.dart';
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
  Map<int, int> _realCounts = {};
  Map<int, List<SyllabusItemInfo>> _syllabusByKp = {};
  bool _loading = true;
  bool _expandAll = false;
  int _expandToken = 0;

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
    final realCounts = await repo.getQuestionCountsByKnowledgePoint(examId);
    final syllabusByKp = await repo.getSyllabusForExam(examId);
    if (!mounted) return;
    setState(() {
      _modules = modules;
      _chapters = chapters;
      _kps = kps;
      _realCounts = realCounts;
      _syllabusByKp = syllabusByKp;
      _loading = false;
    });
  }

  List<ChapterInfo> _chaptersOf(int moduleId) =>
      _chapters.where((c) => c.moduleId == moduleId).toList();

  List<KnowledgePointInfo> _kpsOf(int chapterId) =>
      _kps.where((k) => k.chapterId == chapterId).toList();

  int _chapterRealCount(int chapterId) =>
      _kpsOf(chapterId).fold<int>(0, (s, k) => s + (_realCounts[k.id] ?? 0));

  int _moduleRealCount(int moduleId) =>
      _chaptersOf(moduleId).fold<int>(0, (s, c) => s + _chapterRealCount(c.id));

  double _moduleWeight(int moduleId) => _chaptersOf(moduleId)
      .fold<double>(0, (s, c) => s + _kpsOf(c.id).fold<double>(0, (t, k) => t + k.weight));

  void _toggleExpandAll() {
    setState(() {
      _expandAll = !_expandAll;
      _expandToken++;
    });
  }

  Future<OpenAICompatibleClient> _loadLlm() async {
    final repo = ref.read(repoProvider);
    final c = await repo.getApiConfig();
    return OpenAICompatibleClient(endpoint: c.endpoint, apiKey: c.apiKey, model: c.model);
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _importSyllabus() async {
    final repo = ref.read(repoProvider);
    final examId = ref.read(currentExamProvider);
    final modules = await repo.getModules(examId);
    if (!mounted) return;
    if (modules.isNotEmpty) {
      _toast('当前配置已有知识点树，请直接在树内增删改');
      return;
    }
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('导入大纲'),
        content: TextField(
          controller: ctrl,
          maxLines: 8,
          decoration: const InputDecoration(
              labelText: '大纲文本',
              hintText: '粘贴大纲，LLM 生成知识点树',
              border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('导入')),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    try {
      final llm = await _loadLlm();
      await KnowledgeTreeBuilder(llm: llm, repo: repo)
          .build(examId: examId, syllabusText: text.trim());
      await _load();
      _toast('知识点树生成完成');
    } catch (e) {
      _toast('失败：$e');
    }
  }

  Future<void> _importMaterials() async {
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('导入参考资料'),
        content: TextField(
          controller: ctrl,
          maxLines: 8,
          decoration: const InputDecoration(
              labelText: '参考资料',
              hintText: '粘贴教材/讲义等，用于出题检索',
              border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('导入')),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    final repo = ref.read(repoProvider);
    await repo.insertMaterial('参考资料', text.trim());
    _toast('参考资料已导入');
  }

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
    final ok = await _confirm('删除知识点', '确定删除「${kp.name}」吗？');
    if (ok != true) return;
    final repo = ref.read(repoProvider);
    await repo.deleteKnowledgePoint(kp.id);
    await _load();
  }

  Future<void> _addChapter(int moduleId) async {
    final nameCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('新增章节'),
        content: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: '名称')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('添加')),
        ],
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty) return;
    final repo = ref.read(repoProvider);
    await repo.addChapter(moduleId, nameCtrl.text.trim());
    await _load();
  }

  Future<void> _renameChapter(ChapterInfo c) async {
    final nameCtrl = TextEditingController(text: c.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('重命名章节'),
        content: TextField(controller: nameCtrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('保存')),
        ],
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty) return;
    final repo = ref.read(repoProvider);
    await repo.renameChapter(c.id, nameCtrl.text.trim());
    await _load();
  }

  Future<void> _deleteChapter(ChapterInfo c) async {
    final ok = await _confirm('删除章节',
        '确定删除「${c.name}」及其下所有知识点吗？\n相关题目会解除知识点关联。');
    if (ok != true) return;
    final repo = ref.read(repoProvider);
    await repo.deleteChapter(c.id);
    await _load();
  }

  Future<bool?> _confirm(String title, String content) => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('确定')),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('知识体系'),
        actions: [
          IconButton(
            icon: const Icon(Icons.post_add),
            tooltip: '导入大纲',
            onPressed: _importSyllabus,
          ),
          IconButton(
            icon: const Icon(Icons.library_add),
            tooltip: '导入参考资料',
            onPressed: _importMaterials,
          ),
          IconButton(
            icon: Icon(_expandAll ? Icons.unfold_less : Icons.unfold_more),
            tooltip: _expandAll ? '收起全部' : '展开全部',
            onPressed: _toggleExpandAll,
          ),
        ],
      ),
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
        key: ValueKey('m${_expandToken}_${m.id}'),
        initiallyExpanded: _expandAll,
        title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('真题 ${_moduleRealCount(m.id)} 道 · 权重和 ${_moduleWeight(m.id).toStringAsFixed(2)}'),
        children: [
          for (final c in chapters) _buildChapter(c),
          ListTile(
            dense: true,
            leading: const Icon(Icons.add, size: 18),
            title: const Text('添加章节'),
            onTap: () => _addChapter(m.id),
          ),
        ],
      ),
    );
  }

  Widget _buildChapter(ChapterInfo c) {
    final kps = _kpsOf(c.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
          child: Row(children: [
            Expanded(
              child: Text('${c.name} · 真题 ${_chapterRealCount(c.id)} 道',
                  style: const TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.w600)),
            ),
            IconButton(icon: const Icon(Icons.add, size: 18), onPressed: () => _addKp(c.id)),
            IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () => _renameChapter(c)),
            IconButton(icon: const Icon(Icons.delete, size: 18), onPressed: () => _deleteChapter(c)),
          ]),
        ),
        if (kps.isEmpty)
          const Padding(
            padding: EdgeInsets.only(left: 16, bottom: 8),
            child: Text('（暂无知识点）', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
        for (final kp in kps) _buildKp(kp),
      ],
    );
  }

  Widget _buildKp(KnowledgePointInfo kp) {
    final syllabus = _syllabusByKp[kp.id] ?? const <SyllabusItemInfo>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          dense: true,
          title: Text(kp.name),
          subtitle: Text(
              '权重 ${kp.weight.toStringAsFixed(2)} · 真题 ${_realCounts[kp.id] ?? 0} 道'
              '${syllabus.isNotEmpty ? ' · 考纲 ${syllabus.length} 条' : ''}'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () => _editKp(kp)),
            IconButton(icon: const Icon(Icons.delete, size: 18), onPressed: () => _deleteKp(kp)),
          ]),
        ),
        for (final s in syllabus)
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 16, 4),
            child: Text('[${s.requirement}] ${s.content}',
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ),
      ],
    );
  }
}
