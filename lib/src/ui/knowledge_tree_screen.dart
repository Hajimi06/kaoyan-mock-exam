import '../data/requirement_repository.dart';
import '../data/generation_repository.dart';
import '../data/outline_repository.dart';
import 'outline_forest_view.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/knowledge_tree_builder.dart';
import '../services/llm_client.dart';
import 'providers.dart';
import 'word_material_dialog.dart';
import 'syllabus_import_dialog.dart';
import 'syllabus_import_guide.dart';
import '../design_system/design_system.dart';

class KnowledgeTreeScreen extends ConsumerStatefulWidget {
  const KnowledgeTreeScreen({super.key});
  @override
  ConsumerState<KnowledgeTreeScreen> createState() =>
      _KnowledgeTreeScreenState();
}

class _KnowledgeTreeScreenState extends ConsumerState<KnowledgeTreeScreen> {
  List<ModuleInfo> _modules = [];
  List<ChapterInfo> _chapters = [];
  List<KnowledgePointInfo> _kps = [];
  Map<int, int> _realCounts = {};
  Map<int, List<SyllabusItemInfo>> _syllabusByKp = {};
  bool _loading = true;
  bool _importingSyllabus = false;
  bool _expandAll = false;
  int _expandToken = 0;
  int _forestRevision = 0;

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
      _forestRevision++;
    });
    ref.read(outlineRevisionProvider.notifier).bump();
  }

  List<ChapterInfo> _chaptersOf(int moduleId) =>
      _chapters.where((c) => c.moduleId == moduleId).toList();

  List<KnowledgePointInfo> _kpsOf(int chapterId) =>
      _kps.where((k) => k.chapterId == chapterId).toList();

  int _chapterRealCount(int chapterId) =>
      _kpsOf(chapterId).fold<int>(0, (s, k) => s + (_realCounts[k.id] ?? 0));

  int _moduleRealCount(int moduleId) =>
      _chaptersOf(moduleId).fold<int>(0, (s, c) => s + _chapterRealCount(c.id));

  double _moduleWeight(int moduleId) => _chaptersOf(moduleId).fold<double>(
    0,
    (s, c) => s + _kpsOf(c.id).fold<double>(0, (t, k) => t + k.weight),
  );

  void _toggleExpandAll() {
    setState(() {
      _expandAll = !_expandAll;
      _expandToken++;
    });
  }

  Future<OpenAICompatibleClient> _loadLlm() async {
    final repo = ref.read(repoProvider);
    final c = await repo.getApiConfig();
    if (c.apiKey.trim().isEmpty ||
        c.endpoint.trim().isEmpty ||
        c.model.trim().isEmpty) {
      throw const FormatException('请先在全局设置中配置大模型。');
    }
    return OpenAICompatibleClient(
      endpoint: c.endpoint,
      apiKey: c.apiKey,
      model: c.model,
      requestTimeout: const Duration(minutes: 3),
    );
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _importSyllabus() async {
    if (_importingSyllabus) return;
    setState(() => _importingSyllabus = true);
    final repo = ref.read(repoProvider);
    final examId = ref.read(currentExamProvider);
    try {
      final modules = await repo.getModules(examId);
      if (!mounted) return;
      if (modules.isNotEmpty) {
        _toast('当前配置已有知识点树，请直接在树内增删改');
        return;
      }
      final imported = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => SyllabusImportDialog(
          onImport: (mode, text, progress, batchProgress) async {
            final llm = mode == SyllabusImportMode.model
                ? await _loadLlm()
                : null;
            await KnowledgeTreeBuilder(llm: llm, repo: repo).build(
              examId: examId,
              syllabusText: text,
              mode: mode,
              onProgress: progress,
              onBatchProgress: batchProgress,
            );
          },
        ),
      );
      if (imported != true || !mounted) return;
      try {
        await _load();
        _toast('大纲已导入');
      } catch (_) {
        _toast('知识点树已保存，页面刷新失败，请重新打开知识体系');
      }
    } catch (error) {
      _toast('无法打开大纲导入：$error');
    } finally {
      if (mounted) setState(() => _importingSyllabus = false);
    }
  }

  Future<void> _importMaterials() async {
    final repo = ref.read(repoProvider);
    final examId = ref.read(currentExamProvider);
    try {
      final exam = await repo.getExamConfig(examId);
      final legacyCount = await repo.getUnassignedMaterialCount();
      final materials = await repo.getMaterials(examId);
      if (!mounted) return;
      final result = await showDialog<MaterialImportResult>(
        context: context,
        builder: (_) => WordMaterialDialog(
          examName: exam.name,
          legacyCount: legacyCount,
          materials: materials,
          onDelete: (id) => repo.deleteMaterial(examId, id),
        ),
      );
      if (!mounted || result == null) return;
      if (result.claim) {
        await repo.assignUnassignedMaterials(examId);
        _toast('未归属资料已归入「${exam.name}」');
      } else if (result.material != null) {
        await repo.insertMaterial(
          examId,
          result.material!.fileName,
          result.material!.text,
        );
        _toast('参考资料已导入「${exam.name}」');
      }
    } catch (_) {
      _toast('参考资料操作失败，请重试');
    }
  }

  Future<void> _useFrequency() async {
    final source = ref.read(repoProvider);
    if (source is! DriftGenerationRepository) return;
    final examId = ref.read(currentExamProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StudyDialog(
        title: const Text('按真题频率更新权重'),
        content: const Text(
          '将当前配置各条考纲要求的权重重新设为 '
          '${RequirementRepository.frequencyBaseWeight} 加上关联的真题道数。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          StudyButton(
            label: '更新要求权重',
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await RequirementRepository(source.db, examId).useRealQuestionFrequency();
      await _load();
      _toast('考纲要求权重已更新');
    } catch (error) {
      _toast('$error');
    }
  }

  Future<void> _resetWeights() async {
    final source = ref.read(repoProvider);
    if (source is! DriftGenerationRepository) return;
    final examId = ref.read(currentExamProvider);
    final confirmed = await _confirm(
      '重置权重',
      '将当前配置所有考纲要求的权重设为 1，覆盖现有权重。',
    );
    if (confirmed != true || !mounted) return;
    try {
      await RequirementRepository(source.db, examId).resetWeights();
      if (!mounted) return;
      await _load();
      _toast('当前配置的考纲要求权重已全部设为 1');
    } catch (_) {
      _toast('重置权重失败，请重试');
    }
  }

  Future<void> _editKp(KnowledgePointInfo kp) async {
    final nameCtrl = TextEditingController(text: kp.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StudyDialog(
        title: const Text('编辑知识点'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StudyField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: '名称'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          StudyButton(onPressed: () => Navigator.pop(ctx, true), label: '保存'),
        ],
      ),
    );
    if (ok != true) return;
    final repo = ref.read(repoProvider);
    await repo.renameKnowledgePoint(kp.id, nameCtrl.text);
    await _load();
  }

  Future<void> _addKp(int chapterId) async {
    final nameCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StudyDialog(
        title: const Text('新增知识点'),
        content: StudyField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: '名称'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          StudyButton(onPressed: () => Navigator.pop(ctx, true), label: '添加'),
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
      builder: (ctx) => StudyDialog(
        title: const Text('新增章节'),
        content: StudyField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: '名称'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          StudyButton(onPressed: () => Navigator.pop(ctx, true), label: '添加'),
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
      builder: (ctx) => StudyDialog(
        title: const Text('重命名章节'),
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
    final repo = ref.read(repoProvider);
    await repo.renameChapter(c.id, nameCtrl.text.trim());
    await _load();
  }

  Future<void> _deleteChapter(ChapterInfo c) async {
    final ok = await _confirm(
      '删除章节',
      '确定删除「${c.name}」及其下所有知识点吗？\n相关题目会解除知识点关联。',
    );
    if (ok != true) return;
    final repo = ref.read(repoProvider);
    await repo.deleteChapter(c.id);
    await _load();
  }

  Future<bool?> _confirm(String title, String content) => showDialog<bool>(
    context: context,
    builder: (ctx) => StudyDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('取消'),
        ),
        StudyButton(onPressed: () => Navigator.pop(ctx, true), label: '确定'),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => StudyPage(
    title: '知识体系',
    children: [
      StudyHeader(
        eyebrow: '准备 · ${_modules.length} 个模块 · ${_kps.length} 个知识点',
        title: '科目与大纲森林',
        description: '每个科目是一棵树，可自由增加层级、提升、降低或移动节点。每条考纲要求独立设置抽取权重。',
      ),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          StudyButton(
            label: '导入大纲文本',
            onPressed: _importingSyllabus ? null : _importSyllabus,
          ),
          TextButton(
            onPressed: () => SyllabusImportGuide.open(context),
            child: const Text('查看导入教程'),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.library_add_outlined),
            label: const Text('参考资料'),
            onPressed: _importMaterials,
          ),
          if (ref.read(repoProvider) is DriftGenerationRepository) ...[
            TextButton.icon(
              onPressed: _useFrequency,
              icon: const Icon(Icons.balance),
              label: const Text('按真题频率更新权重'),
            ),
            TextButton.icon(
              onPressed: _resetWeights,
              icon: const Icon(Icons.restart_alt),
              label: const Text('重置权重'),
            ),
          ],
          TextButton.icon(
            icon: Icon(_expandAll ? Icons.unfold_less : Icons.unfold_more),
            label: Text(_expandAll ? '收起全部' : '展开全部'),
            onPressed: _toggleExpandAll,
          ),
        ],
      ),
      const SizedBox(height: 24),
      if (_loading)
        const StudyStateView(title: '正在读取知识体系', loading: true)
      else if (ref.read(repoProvider) case DriftGenerationRepository repo)
        OutlineForestView(
          searchable: true,
          repository: OutlineRepository(repo.db, ref.read(currentExamProvider)),
          revision: _forestRevision,
          expandAll: _expandAll,
          questionCounts: _realCounts,
          syllabus: _syllabusByKp,
          onChanged: _load,
        )
      else if (_modules.isEmpty)
        const StudyStateView(
          title: '从一份大纲开始',
          description: '选择固定格式文本、JSON 或大模型识别来导入大纲。',
          icon: Icons.account_tree_outlined,
        )
      else
        for (final m in _modules) _buildModule(m),
    ],
  );
  Widget _buildModule(ModuleInfo m) {
    final chapters = _chaptersOf(m.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        key: ValueKey('m${_expandToken}_${m.id}'),
        initiallyExpanded: _expandAll,
        title: Text(
          m.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '真题 ${_moduleRealCount(m.id)} 道 · 权重和 ${_moduleWeight(m.id).toStringAsFixed(2)}',
        ),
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

  Widget _buildChapter(ChapterInfo c) => Padding(
    padding: const EdgeInsets.only(left: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text(c.name),
          subtitle: Text('真题 ${_chapterRealCount(c.id)} 道'),
          trailing: PopupMenuButton<String>(
            tooltip: '管理章节',
            onSelected: (value) {
              switch (value) {
                case 'add':
                  _addKp(c.id);
                case 'rename':
                  _renameChapter(c);
                case 'delete':
                  _deleteChapter(c);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'add', child: Text('添加知识点')),
              PopupMenuItem(value: 'rename', child: Text('重命名章节')),
              PopupMenuItem(value: 'delete', child: Text('删除章节')),
            ],
          ),
        ),
        if (_kpsOf(c.id).isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('暂无知识点，请在章节菜单中添加。'),
          ),
        for (final kp in _kpsOf(c.id)) _buildKp(kp),
      ],
    ),
  );

  Widget _buildKp(KnowledgePointInfo kp) {
    final syllabus = _syllabusByKp[kp.id] ?? const <SyllabusItemInfo>[];
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text(kp.name),
            subtitle: Text('真题 ${_realCounts[kp.id] ?? 0} 道'),
            trailing: PopupMenuButton<String>(
              tooltip: '管理知识点',
              onSelected: (v) => v == 'edit' ? _editKp(kp) : _deleteKp(kp),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('修改名称')),
                PopupMenuItem(value: 'delete', child: Text('删除知识点')),
              ],
            ),
          ),
          for (final s in syllabus)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                '[${s.requirement}] ${s.content}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
