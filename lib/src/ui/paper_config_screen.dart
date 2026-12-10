import 'dart:math';

import '../data/requirement_repository.dart';
import '../services/requirement_planner.dart';
import '../data/generation_repository.dart';
import '../data/outline_repository.dart';
import 'outline_forest_view.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/generation_service.dart';
import '../services/generation_control.dart';
import '../services/question_difficulty.dart';
import '../services/app_log.dart';
import '../services/llm_client.dart';
import 'practice_screen.dart';
import 'providers.dart';
import '../design_system/design_system.dart';
import '../services/paper_planner.dart';
import '../services/figure_plan.dart';
import '../services/figure_service.dart';
import '../services/image_generation_client.dart';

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
  List<RequirementInfo>? _requirements;
  final _parallelCtrl = TextEditingController(text: '1');
  final _difficultyCtrls = {
    for (final entry in defaultDifficultyRatio.entries)
      entry.key: TextEditingController(text: '${entry.value}'),
  };
  Map<QuestionDifficulty, int> get _difficultyRatio => {
    for (final entry in _difficultyCtrls.entries)
      entry.key: int.tryParse(entry.value.text.trim()) ?? -1,
  };
  final _pointCtrls = {
    for (final entry in defaultQuestionPoints.entries)
      if (entry.key != kQuestionTypeAnswer)
        entry.key: TextEditingController(text: '${entry.value}'),
  };
  final _answerPointInputs = <int, String>{};
  final _typeCtrls = {
    for (final type in kQuestionTypes)
      type: TextEditingController(
        text: type == kQuestionTypeSingle ? '40' : '0',
      ),
  };
  int? get _total {
    final counts = _typeCounts.values;
    return counts.any((count) => count < 0 || count > 1000)
        ? null
        : counts.fold<int>(0, (sum, count) => sum + count);
  }

  bool _dedup = true;
  bool _withFigures = false;
  RangeValues _figureRange = const RangeValues(10, 25);
  bool _loading = true;
  bool _generating = false;
  GenerationControl? _generationControl;
  GenerationProgress? _generationProgress;
  ExamConfig? _exam;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(repoProvider);
    final examId = ref.read(currentExamProvider);
    final exam = await repo.getExamConfig(examId);
    final modules = await repo.getModules(examId);
    final chapters = await repo.getChapters(examId);
    final kps = await repo.getAllKnowledgePoints(examId);
    final groups = await repo.getGroups(examId);
    final requirements = repo is RequirementSource
        ? await (repo as RequirementSource).getRequirements(examId)
        : null;
    if (!mounted) return;
    setState(() {
      _exam = exam;
      if (_loading && exam.distribution.isNotEmpty) {
        _typeCtrls[kQuestionTypeSingle]!.text = exam.distribution.values
            .fold<int>(0, (sum, n) => sum + n)
            .toString();
      }
      _modules = modules;
      _chapters = chapters;
      _kps = kps;
      _groups = groups;
      _requirements = requirements;
      final currentIds =
          requirements?.map((s) => s.id).toSet() ??
          kps.map((k) => k.id).toSet();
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
      orElse: () => ChapterInfo(id: -1, moduleId: -1, name: '', orderIndex: 0),
    );
    final module = _modules.firstWhere(
      (m) => m.id == chapter.moduleId,
      orElse: () => ModuleInfo(id: -1, name: '', orderIndex: 0),
    );
    return '${module.name}/${chapter.name}/${kp.name}';
  }

  Future<({OpenAICompatibleClient llm, FigureService figures})>
  _loadLlm() async {
    final repo = ref.read(repoProvider);
    final c = await repo.getApiConfig();
    return (
      llm: OpenAICompatibleClient(
        endpoint: c.endpoint,
        apiKey: c.apiKey,
        model: c.model,
        supportsVision: c.supportsVision,
      ),
      figures: FigureService(
        fallback: c.imageConfig.isConfigured
            ? OpenAIImageClient(
                endpoint: c.imageConfig.endpoint,
                apiKey: c.imageConfig.apiKey,
                model: c.imageConfig.model,
              )
            : null,
      ),
    );
  }

  Future<void> _generate() async {
    if (_generating) return;
    final parallel = int.tryParse(_parallelCtrl.text);
    final total = _total;
    if (parallel == null || parallel < 1 || parallel > 20) {
      setState(() => _error = '平行卷数量应为 1–20。');
      return;
    }
    if (total == null || total < 1 || total > 1000) {
      setState(() => _error = _typeError);
      return;
    }
    setState(() => _error = null);
    if (_selected.isEmpty) {
      _toast('请至少勾选一条考纲要求');
      return;
    }
    final groupTotal = _groups.fold<int>(0, (s, g) => s + g.fixedCount);
    if (groupTotal > total) {
      _toast('合并组固定题数之和（$groupTotal）超过总题数（$total），请调整');
      return;
    }
    final selected = Set<int>.of(_selected);
    final dedup = _dedup;
    final expected = _targets.fold<int>(0, (sum, target) => sum + target.count);
    if (expected != total) {
      setState(() => _error = '当前考纲范围和固定合并组只能分配 $expected 题，请调整范围、合并组或题型题数。');
      return;
    }
    final typeCounts = _typeCounts;
    final difficultyRatio = _difficultyRatio;
    if (!validDifficultyRatio(difficultyRatio)) {
      setState(() => _error = '难度比例须为 0–1000 的整数，且至少一档大于 0');
      return;
    }
    final figureOptions = FigureOptions(
      enabled: _withFigures,
      minPercent: _figureRange.start.round(),
      maxPercent: _figureRange.end.round(),
    );
    final typeError = _pointsError;
    final typePoints = _typePoints;
    final answerPoints = _answerPoints;
    if (typeError != null) {
      setState(() => _error = typeError);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final control = GenerationControl();
    setState(() {
      _generating = true;
      _generationControl = control;
      _generationProgress = (
        generated: 0,
        processed: 0,
        total: expected * parallel,
        paper: 1,
        papers: parallel,
      );
    });
    final repo = ref.read(repoProvider);

    final examId = ref.read(currentExamProvider);
    final generationTime = Stopwatch()..start();
    AppLog.record(AppLogEvent.generationStarted, expected: expected * parallel);
    try {
      final clients = await _loadLlm();
      final service = GenerationService(
        repo: repo,
        llm: clients.llm,
        figures: clients.figures,
      );
      final title =
          '${_exam?.name ?? '专业课'} · ${DateTime.now().toLocal().toString().substring(0, 16)}';
      final ids = await service.generatePapers(
        examId: examId,
        title: title,
        parallelCount: parallel,
        dedup: dedup,
        selectedKnowledgePointIds: _requirements == null ? selected : null,
        selectedRequirementIds: _requirements == null ? null : selected,
        totalQuestions: total,
        subjectDistribution: const {},
        questionTypeCounts: typeCounts,
        questionTypePoints: typePoints,
        answerQuestionPoints: answerPoints,
        difficultyRatio: difficultyRatio,
        figureOptions: figureOptions,
        control: control,
        onProgress: (progress) {
          if (mounted) setState(() => _generationProgress = progress);
        },
      );
      if (mounted) setState(() => _generationControl = null);
      final counts = <int, int>{};
      for (final id in ids) {
        counts[id] = (await repo.getPaperQuestions(id)).length;
      }
      final generated = counts.values.fold<int>(0, (sum, count) => sum + count);
      if (control.isCancelled) {
        AppLog.record(
          AppLogEvent.generationCancelled,
          count: generated,
          expected: expected * parallel,
          durationMs: generationTime.elapsedMilliseconds,
        );
        if (mounted) {
          _toast(generated == 0 ? '已取消生成' : '已取消生成，$generated 道已保存题可在「我的试卷」查看');
        }
        return;
      }
      AppLog.record(
        AppLogEvent.generationFinished,
        level: generated == 0
            ? AppLogLevel.error
            : generated < expected * parallel
            ? AppLogLevel.warning
            : AppLogLevel.info,
        count: generated,
        expected: expected * parallel,
        durationMs: generationTime.elapsedMilliseconds,
      );
      if (!mounted) return;
      if (counts.values.every((count) => count == 0)) {
        _toast('生成失败：没有产出题目');
        return;
      }
      if (ids.length == 1 &&
          (counts[ids.first] != expected || figureOptions.enabled)) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => StudyDialog(
            title: Text(counts[ids.first] == expected ? '试卷生成结果' : '试卷未完整生成'),
            content: Text(
              '已生成 ${counts[ids.first]}/$expected 题。${figureOptions.enabled ? '带图题 ${service.figureResults[ids.first]!.actual}/${service.figureResults[ids.first]!.planned} 题（实际/本次目标）。' : ''} ${counts[ids.first] == expected ? '全部题目已通过审核。' : '其余题目未能通过生成与审核。'}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('留在设置页'),
              ),
              StudyButton(
                label: '查看题目',
                onPressed: () => Navigator.pop(ctx, true),
              ),
            ],
          ),
        );
        if (proceed != true || !mounted) return;
      }
      if (ids.length == 1) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PracticeScreen(paperId: ids.first, title: title),
          ),
        );
      } else {
        await _showPapersDialog(
          ids,
          title,
          counts,
          expected,
          figureOptions.enabled ? service.figureResults : null,
        );
      }
    } catch (e, stack) {
      AppLog.record(
        AppLogEvent.generationFinished,
        level: AppLogLevel.error,
        error: e,
        stack: stack,
        durationMs: generationTime.elapsedMilliseconds,
      );
      if (mounted) _toast('生成失败：$e');
    } finally {
      if (mounted) {
        setState(() {
          _generating = false;
          _generationControl = null;
          _generationProgress = null;
        });
      }
    }
  }

  int _clampInt(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

  Future<void> _showPapersDialog(
    List<int> ids,
    String title,
    Map<int, int> counts,
    int expected,
    Map<int, FigureGenerationResult>? figures,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => StudyDialog(
        title: const Text('平行卷生成结果'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (var i = 0; i < ids.length; i++)
                ListTile(
                  title: Text('$title 第${i + 1}套'),
                  subtitle: Text(
                    '${counts[ids[i]]}/$expected 题 · ${counts[ids[i]] == expected ? '已完成' : '未完整生成'}${figures == null ? '' : ' · 带图 ${figures[ids[i]]!.actual}/${figures[ids[i]]!.planned} 题（实际/目标）'}',
                  ),
                  trailing: const Icon(Icons.play_arrow),
                  onTap: counts[ids[i]] == 0
                      ? null
                      : () {
                          Navigator.pop(ctx);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PracticeScreen(
                                paperId: ids[i],
                                title: '$title 第${i + 1}套',
                              ),
                            ),
                          );
                        },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editGroup({KpGroupInfo? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final countCtrl = TextEditingController(
      text: (existing?.fixedCount ?? 1).toString(),
    );
    var selected = <int>{...?existing?.knowledgePointIds};
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => StudyDialog(
          title: Text(existing == null ? '新建合并组' : '编辑合并组'),
          content: SizedBox(
            width: double.maxFinite,
            height: MediaQuery.sizeOf(ctx).height * .55,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StudyField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: '组名'),
                ),
                StudyField(
                  controller: countCtrl,
                  decoration: const InputDecoration(labelText: '固定题数'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final kp in _kps)
                        CheckboxListTile(
                          dense: true,
                          value: selected.contains(kp.id),
                          title: Text(
                            _kpLabel(kp),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onChanged: (v) => setDialogState(() {
                            if (v == true) {
                              selected.add(kp.id);
                            } else {
                              selected.remove(kp.id);
                            }
                          }),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消'),
            ),
            StudyButton(onPressed: () => Navigator.pop(ctx, true), label: '保存'),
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
      builder: (ctx) => StudyDialog(
        title: const Text('删除合并组'),
        content: Text('确定删除「${g.name}」吗？'),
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
    await ref.read(repoProvider).deleteGroup(g.id);
    await _load();
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _generationControl?.cancel();
    _parallelCtrl.dispose();
    for (final controller in [
      ..._typeCtrls.values,
      ..._pointCtrls.values,
      ..._difficultyCtrls.values,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _numberError(String value, int maximum) {
    final number = int.tryParse(value);
    return number == null || number < 1 || number > maximum
        ? '请输入 1–$maximum 的整数'
        : null;
  }

  List<GenerationTarget> get _targets =>
      (_total ?? 0) > 1000 || (_total ?? 0) <= 0
      ? const []
      : _requirements != null
      ? planRequirementTargets(
          requirements: _requirements!,
          distribution: const {},
          totalQuestions: _total ?? 0,
          selectedRequirementIds: _selected,
          groups: _groups,
          random: Random(0),
        )
      : planTargets(
          modules: _modules,
          kpsByModule: {
            for (final m in _modules)
              m.id: [for (final c in _chaptersOf(m.id)) ..._kpsOf(c.id)],
          },
          distribution: const {},
          totalQuestions: _total ?? 0,
          selectedKpIds: _selected,
          groups: _groups,
        );

  @override
  Widget build(BuildContext context) {
    ref.listen(outlineRevisionProvider, (_, _) {
      if (!_generating) _load();
    });
    final targets = _targets;
    final planned = targets.fold<int>(0, (sum, t) => sum + t.count);
    final control = _generationControl;
    return StudyPage(
      title: '生成模拟卷',
      aside: _loading ? null : _buildPreview(planned, targets),
      bottomAction: control != null
          ? _buildGenerationControls(control, _generationProgress!)
          : StudyButton(
              label: _generating ? '正在读取生成结果…' : '生成模拟卷',
              busy: _generating,
              onPressed: _loading || planned <= 0 ? null : _generate,
            ),
      children: [
        StudyHeader(
          eyebrow: '生成 · ${_exam?.name ?? '正在读取配置'}',
          title: '组卷设置',
          description: '选择考纲要求与组卷策略，确认分布后开始生成。生成题会经过校验与模型审核。',
        ),
        if (_loading)
          const StudyStateView(title: '正在读取组卷配置', loading: true)
        else
          AbsorbPointer(
            absorbing: _generating,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ...[
                  StudyNotice(text: _error!, tone: StudyTone.danger),
                  const SizedBox(height: 16),
                ],
                StudySection(title: '基本设置', child: _buildOptions()),
                StudySection(title: '题型与题数', child: _buildTypes()),
                StudySection(title: '难度分布', child: _buildDifficulty()),
                StudySection(title: '考纲要求范围', child: _buildKpSelection()),
                _buildAdvancedSettings(planned),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildGenerationControls(
    GenerationControl control,
    GenerationProgress progress,
  ) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('已生成 ${progress.generated} / ${progress.total} 题'),
      const SizedBox(height: 6),
      LinearProgressIndicator(value: progress.generated / progress.total),
      const SizedBox(height: 6),
      Text(
        [
          if (progress.papers > 1) '第 ${progress.paper} / ${progress.papers} 套',
          if (progress.processed > progress.generated)
            '未生成 ${progress.processed - progress.generated} 题',
          if (control.isCancelled)
            '正在取消，等待当前请求结束'
          else if (control.isPaused)
            '已暂停后续请求'
          else
            '正在生成与审核',
        ].join(' · '),
      ),
      Wrap(
        spacing: 8,
        alignment: WrapAlignment.end,
        children: [
          OutlinedButton(
            onPressed: control.isCancelled
                ? null
                : () => setState(() {
                    if (control.isPaused) {
                      control.resume();
                    } else {
                      control.pause();
                    }
                  }),
            child: Text(control.isPaused ? '继续' : '暂停'),
          ),
          TextButton(
            onPressed: control.isCancelled
                ? null
                : () => setState(control.cancel),
            child: const Text('取消生成'),
          ),
        ],
      ),
    ],
  );

  Widget _buildPreview(int planned, List<GenerationTarget> targets) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      StudyPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('组卷分布', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(
              '$planned 题 / 份',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            for (final module in _modules)
              StudySummaryLine(
                label: module.name,
                value:
                    '${targets.where((t) => t.moduleId == module.id).fold<int>(0, (sum, t) => sum + t.count)} 题',
              ),
            const Divider(height: 24),
            for (final entry in _typeCounts.entries.where((e) => e.value > 0))
              StudySummaryLine(label: entry.key, value: '${entry.value} 题'),
            StudySummaryLine(label: '平行卷', value: '${_parallelCtrl.text} 份'),
            Text(
              _groups.isNotEmpty ? '固定合并组优先' : '按考纲要求权重抽取',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      StudyPanel(
        child: Text(
          planned == 0
              ? '请选择权重大于0的考纲要求，并填写有效题数。'
              : '分布来自当前组卷策略。实际题量可能因审核不通过而减少。',
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
  Map<String, int> get _typeCounts => {
    for (final entry in _typeCtrls.entries)
      entry.key: int.tryParse(entry.value.text) ?? -1,
  };
  String? get _typeError {
    final total = _total;
    if (total == null) return '各题型题数应为 0–1000 的整数';
    return total >= 1 && total <= 1000 ? null : '每份试卷总题数须为 1–1000 题';
  }

  Map<String, int> get _typePoints => {
    for (final entry in _pointCtrls.entries)
      entry.key: int.tryParse(entry.value.text.trim()) ?? 0,
  };

  int get _answerCount {
    final count = _typeCounts[kQuestionTypeAnswer]!;
    return count >= 0 && count <= 1000 ? count : 0;
  }

  String _answerPointText(int index) =>
      _answerPointInputs[index] ??
      '${defaultQuestionPoints[kQuestionTypeAnswer]}';

  List<int> get _answerPoints => [
    for (var index = 1; index <= _answerCount; index++)
      int.tryParse(_answerPointText(index).trim()) ?? 0,
  ];

  String? get _pointsError {
    if (!_typePoints.values.every(validQuestionPoints)) {
      return '每题分值须为 1–1000 的整数';
    }
    final invalid = _answerPoints.indexWhere(
      (points) => !validQuestionPoints(points),
    );
    return invalid < 0 ? null : '第 ${invalid + 1} 道解答题分值须为 1–1000 的整数';
  }

  int? get _totalPoints {
    if (_typeError != null || _pointsError != null) return null;
    final counts = _typeCounts;
    final typePoints = _typePoints.entries.fold<int>(
      0,
      (sum, entry) => sum + counts[entry.key]! * entry.value,
    );
    return _answerPoints.fold<int>(typePoints, (sum, points) => sum + points);
  }

  Widget _buildDifficulty() {
    final ratio = _difficultyRatio;
    final valid = validDifficultyRatio(ratio);
    final total = _total ?? 0;
    final counts = <QuestionDifficulty, int>{
      for (final difficulty in QuestionDifficulty.values) difficulty: 0,
    };
    if (valid && total > 0 && total <= 1000) {
      for (final difficulty in planQuestionDifficulties(ratio, total)) {
        counts.update(difficulty, (count) => count + 1);
      }
    }
    return StudyPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('设置每份卷的相对比例。填 0 表示不生成该难度。'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final entry in _difficultyCtrls.entries)
                SizedBox(
                  width: 112,
                  child: StudyField(
                    controller: entry.value,
                    enabled: !_generating,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: '${entry.key.label}比例',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
            ],
          ),
          if (!valid)
            const StudyNotice(
              text: '请输入 0–1000 的整数，至少一档大于 0。',
              tone: StudyTone.warning,
            )
          else if (total > 0 && total <= 1000)
            Text(
              QuestionDifficulty.values
                  .map(
                    (difficulty) =>
                        '${difficulty.label} ${counts[difficulty]} 题',
                  )
                  .join(' · '),
            ),
        ],
      ),
    );
  }

  Widget _buildTypes() => StudyPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('设置每份试卷的题型题数，填 0 表示不生成该题型。'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          children: [
            for (final type in kQuestionTypes)
              SizedBox(
                width: 150,
                child: StudyField(
                  key: ValueKey('type-count-$type'),
                  controller: _typeCtrls[type],
                  enabled: !_generating,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: '$type题数'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
          ],
        ),
        if (_total case final int total)
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              Text('每份试卷共 $total 题'),
              if (_totalPoints case final int points)
                Text('总分 $points 分', key: const ValueKey('paper-total-points')),
            ],
          ),
        if (_typeError case final String error)
          StudyNotice(text: error, tone: StudyTone.warning),
        const SizedBox(height: 12),
        const Text('每题分值'),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final entry in _pointCtrls.entries)
              SizedBox(
                width: 150,
                child: StudyField(
                  controller: entry.value,
                  enabled: !_generating,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: '${entry.key}每题分值'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
          ],
        ),
        if (_answerCount > 0) ...[
          const SizedBox(height: 16),
          const Text('解答题逐题分值'),
          const Text('模型按每道题填写的满分出题并编写解析。'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (var index = 1; index <= _answerCount; index++)
                SizedBox(
                  width: 150,
                  child: TextFormField(
                    key: ValueKey('answer-points-$index'),
                    initialValue: _answerPointText(index),
                    enabled: !_generating,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: '第 $index 道解答题分值'),
                    onChanged: (value) =>
                        setState(() => _answerPointInputs[index] = value),
                  ),
                ),
            ],
          ),
        ],
        if (_pointsError case final String error)
          StudyNotice(text: error, tone: StudyTone.warning),
        const Text('选择题自动判分；填空与解答题对照参考答案自评。'),
      ],
    ),
  );

  Widget _buildAdvancedSettings(int planned) => Card(
    child: ExpansionTile(
      key: const ValueKey('paper-advanced-settings'),
      title: const Text('高级设置'),
      subtitle: const Text('带图题分配与固定合并组'),
      maintainState: true,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        StudySection(title: '配图设置', child: _buildFigureOptions(planned)),
        StudySection(title: '固定合并组', child: _buildGroups()),
      ],
    ),
  );

  Widget _buildFigureOptions(int planned) {
    final options = FigureOptions(
      enabled: _withFigures,
      minPercent: _figureRange.start.round(),
      maxPercent: _figureRange.end.round(),
    );
    final bounds = planned > 0 ? options.bounds(planned) : (0, 0);
    return StudyPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('生成带图题'),
            value: _withFigures,
            onChanged: _generating
                ? null
                : (value) => setState(() => _withFigures = value),
          ),
          if (_withFigures) ...[
            Text(
              '${_figureRange.start.round()}%–${_figureRange.end.round()}% · 每份约 ${bounds.$1}–${bounds.$2} 道带图题',
            ),
            RangeSlider(
              values: _figureRange,
              min: 0,
              max: 100,
              divisions: 100,
              labels: RangeLabels(
                '${_figureRange.start.round()}%',
                '${_figureRange.end.round()}%',
              ),
              onChanged: _generating
                  ? null
                  : (range) => setState(() => _figureRange = range),
            ),
            const Text('每份平行卷独立抽取带图数量和位置。优先程序绘图，无法绘制时调用图片生成服务。'),
            const StudyNotice(text: '需在全局设置中确认出题模型支持图片输入，并配置图片生成服务以启用复杂图片兜底。'),
          ],
        ],
      ),
    );
  }

  Widget _buildOptions() => StudyPanel(
    child: Column(
      children: [
        StudyField(
          controller: _parallelCtrl,
          enabled: !_generating,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: '平行卷数量',
            helperText: '1–20 份，同一范围生成不同题目',
            errorText: _numberError(_parallelCtrl.text, 20),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('避免与已有生成题重复'),
          value: _dedup,
          onChanged: (v) => setState(() => _dedup = v),
        ),
      ],
    ),
  );

  Widget _buildGroups() => StudyPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('固定合并组先分配题数，其余名额按权重分配。'),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _editGroup(),
          icon: const Icon(Icons.add),
          label: const Text('新建合并组'),
        ),
        for (final g in _groups)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(g.name),
            subtitle: Text(
              '${g.fixedCount} 题 · ${g.knowledgePointIds.length} 个知识点',
            ),
            trailing: PopupMenuButton<String>(
              tooltip: '管理合并组',
              onSelected: (v) =>
                  v == 'edit' ? _editGroup(existing: g) : _deleteGroup(g),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('编辑合并组')),
                PopupMenuItem(value: 'delete', child: Text('删除合并组')),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _buildKpSelection() => StudyPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '已选 ${_selected.length}/${_requirements?.length ?? _kps.length} 条考纲要求',
        ),
        Wrap(
          spacing: 12,
          children: [
            TextButton(
              onPressed: () => setState(
                () => _selected =
                    _requirements?.map((s) => s.id).toSet() ??
                    _kps.map((k) => k.id).toSet(),
              ),
              child: const Text('全选'),
            ),
            TextButton(
              onPressed: () => setState(() => _selected.clear()),
              child: const Text('清空'),
            ),
          ],
        ),
        if (_kps.isEmpty) const Text('请先在知识体系中导入大纲，建立知识点。'),
        if (ref.read(repoProvider) case DriftGenerationRepository repo)
          OutlineForestView(
            repository: OutlineRepository(
              repo.db,
              ref.read(currentExamProvider),
            ),
            editable: false,
            selectRequirements: _requirements != null,
            syllabus: {
              for (final kp in _kps)
                kp.id:
                    _requirements
                        ?.where((s) => s.knowledgePointId == kp.id)
                        .toList() ??
                    [],
            },
            revision: ref.watch(outlineRevisionProvider),
            selected: _selected,
            onSelectionChanged: (value) => setState(() => _selected = value),
          )
        else
          for (final m in _modules)
            ExpansionTile(
              title: Text(m.name),
              initiallyExpanded: true,
              children: [
                for (final c in _chaptersOf(m.id)) ...[
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        c.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  for (final kp in _kpsOf(c.id))
                    CheckboxListTile(
                      title: Text(kp.name),
                      value: _selected.contains(kp.id),
                      onChanged: (v) => setState(() {
                        if (v == true) {
                          _selected.add(kp.id);
                        } else {
                          _selected.remove(kp.id);
                        }
                      }),
                    ),
                ],
              ],
            ),
      ],
    ),
  );
}
