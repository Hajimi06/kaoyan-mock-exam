import '../data/source_repository.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';

import '../services/question_package.dart';
import '../services/app_log.dart';
import '../data/generation_repository.dart';
import '../data/requirement_repository.dart';
import 'requirement_picker.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../design_system/design_system.dart';
import '../services/question_json.dart';
import 'json_import_preview_screen.dart';
import 'manual_entry_screen.dart';
import 'providers.dart';
import 'workspace_data.dart';

class QuestionBankScreen extends ConsumerStatefulWidget {
  final String? sourceKey;
  final String? sourceTitle;
  const QuestionBankScreen({super.key, this.sourceKey, this.sourceTitle});
  @override
  ConsumerState<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends ConsumerState<QuestionBankScreen> {
  List<QuestionData> _questions = [];
  final Map<int, String> _sourceKeys = {};
  final Map<String, String> _sourceTitles = {};
  final Map<String, int> _sourceYears = {};
  bool _ascending = false;
  final Map<int, int> _sourceNumbers = {};
  bool _loading = true;
  bool _readingFile = false;
  bool _deleting = false;
  List<RequirementInfo> _requirements = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(repoProvider);
    final examId = ref.read(currentExamProvider);
    final qs = await repo.getAllQuestions(examId);
    final requirements = repo is RequirementSource
        ? await (repo as RequirementSource).getRequirements(examId)
        : <RequirementInfo>[];
    if (repo is DriftGenerationRepository) {
      final rows = await repo.db
          .customSelect(
            'SELECT q.id,e.exam_code,e.year,e.question_number,s.original_number,'
            'd.id AS document_id,d.file_name FROM questions q '
            'LEFT JOIN question_exam_sources e ON e.question_id=q.id '
            'LEFT JOIN question_sources s ON s.question_id=q.id '
            'LEFT JOIN source_documents d ON d.id=s.source_doc_id',
          )
          .get();
      _sourceKeys.clear();
      _sourceTitles.clear();
      _sourceYears.clear();
      _sourceNumbers.clear();
      for (final row in rows) {
        final id = row.read<int>('id');
        final code = row.readNullable<String>('exam_code');
        final year = row.readNullable<int>('year');
        final document = row.readNullable<int>('document_id');
        final key = code != null || year != null
            ? 'exam:${code ?? ""}:${year ?? ""}'
            : document != null
            ? 'document:$document'
            : 'unknown';
        _sourceKeys[id] = key;
        if (year != null) _sourceYears[key] = year;
        _sourceTitles[key] = code != null || year != null
            ? [if (year != null) '$year 年', ?code, '真题'].join(' · ')
            : row.readNullable<String>('file_name') ?? '未标注来源';
        final number =
            row.readNullable<int>('question_number') ??
            row.readNullable<int>('original_number');
        if (number != null) _sourceNumbers[id] = number;
      }
    }
    if (!mounted) return;
    setState(() {
      _questions =
          qs
              .where(
                (q) =>
                    q.source == 'real' &&
                    (widget.sourceKey == null ||
                        (_sourceKeys[q.id] ?? 'unknown') == widget.sourceKey),
              )
              .toList()
            ..sort((a, b) {
              final order = (_sourceNumbers[a.id] ?? 2147483647).compareTo(
                _sourceNumbers[b.id] ?? 2147483647,
              );
              return order != 0 ? order : (a.id ?? 0).compareTo(b.id ?? 0);
            });
      _loading = false;
      _requirements = requirements;
    });
  }

  void _view(QuestionData q) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => QuestionDetailScreen(question: q)),
  );
  List<String> _sortedSources() {
    final keys = _questions.map((q) => _sourceKeys[q.id] ?? 'unknown').toSet();
    return keys.toList()..sort((a, b) {
      final left = _sourceYears[a];
      final right = _sourceYears[b];
      if (left != right) {
        if (left == null) return 1;
        if (right == null) return -1;
        return _ascending ? left.compareTo(right) : right.compareTo(left);
      }
      final byTitle = (_sourceTitles[a] ?? '').compareTo(
        _sourceTitles[b] ?? '',
      );
      return byTitle != 0 ? byTitle : a.compareTo(b);
    });
  }

  Future<void> _deleteSource(String key) async {
    final repo = ref.read(repoProvider);
    if (_deleting || repo is! DriftGenerationRepository) return;
    final exam = ref.read(currentExamProvider);
    final ids = [
      for (final q in _questions)
        if ((_sourceKeys[q.id] ?? 'unknown') == key) q.id!,
    ];
    final title = _sourceTitles[key] ?? '未标注来源';
    setState(() => _deleting = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => StudyDialog(
          title: const Text('删除整套真题？'),
          content: Text('将永久删除「$title」下全部 ${ids.length} 道真题及其考纲关联。此操作无法撤销。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(ctx).colorScheme.error,
              ),
              child: const Text('确认删除'),
            ),
          ],
        ),
      );
      if (!mounted ||
          confirmed != true ||
          ref.read(currentExamProvider) != exam) {
        return;
      }
      await repo.deleteRealQuestions(exam, ids);
      if (!mounted) return;
      ref.read(outlineRevisionProvider.notifier).bump();
      ref.invalidate(workspaceDataProvider);
      setState(
        () => _questions.removeWhere(
          (q) => (_sourceKeys[q.id] ?? 'unknown') == key,
        ),
      );
      _toast('已删除 ${ids.length} 道真题');
    } on StateError catch (e) {
      _toast(e.message);
    } catch (_) {
      _toast('删除失败，请重试');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _delete(QuestionData q) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StudyDialog(
        title: const Text('删除题目'),
        content: Text('确定删除这道题吗？'),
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
    await repo.deleteQuestion(q.id!);
    await _load();
  }

  Future<void> _linkRequirement(QuestionData question) async {
    final source = ref.read(repoProvider);
    if (source is! DriftGenerationRepository) return;
    final examId = ref.read(currentExamProvider);
    final id = await showDialog<int>(
      context: context,
      builder: (_) => RequirementPicker(requirements: _requirements),
    );
    if (id == null || !mounted) return;
    try {
      await RequirementRepository(
        source.db,
        examId,
      ).assignQuestion(question.id!, id);
      await _load();
      ref.read(outlineRevisionProvider.notifier).bump();
    } catch (error) {
      _toast('$error');
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showAddMenu() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_note),
                title: const Text('手动录入'),
                onTap: () {
                  Navigator.pop(ctx);
                  _manualEntry();
                },
              ),
              ListTile(
                leading: const Icon(Icons.data_object),
                title: const Text('导入题库文件（ZIP / JSON）'),
                onTap: () {
                  Navigator.pop(ctx);
                  _importFile();
                },
              ),
              ListTile(
                leading: const Icon(Icons.data_object),
                title: const Text('粘贴 JSON'),
                onTap: () {
                  Navigator.pop(ctx);
                  _importJson();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _manualEntry() async {
    var type = kQuestionTypeSingle;
    final countCtrl = TextEditingController(text: '1');
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => StudyDialog(
          title: const Text('手动录入'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('题型：'),
                  DropdownButton<String>(
                    value: type,
                    items: [
                      for (final t in kQuestionTypes)
                        DropdownMenuItem(value: t, child: Text(t)),
                    ],
                    onChanged: (v) => setState(() => type = v!),
                  ),
                ],
              ),
              StudyField(
                controller: countCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: '题目数量'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            StudyButton(
              onPressed: () =>
                  Navigator.pop(ctx, {'type': type, 'count': countCtrl.text}),
              label: '开始录入',
            ),
          ],
        ),
      ),
    );
    if (result == null) return;
    final count = int.tryParse(result['count']!) ?? 1;
    if (count <= 0) {
      _toast('数量需大于 0');
      return;
    }
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ManualEntryScreen(type: result['type']!, count: count),
      ),
    );
    await _load();
  }

  Future<void> _importFile() async {
    if (_readingFile) return;
    setState(() => _readingFile = true);
    Directory? temporary;
    try {
      final examId = ref.read(currentExamProvider);
      if (examId <= 0) {
        _toast('请先选择配置');
        return;
      }
      final moduleId = -examId;
      final modules = await ref.read(repoProvider).getModules(examId);
      final subjects = {for (final m in modules) m.name.trim(): m.id};
      final file = await openFile(
        acceptedTypeGroups: [
          const XTypeGroup(
            label: '题库文件',
            extensions: ['zip', 'json'],
            uniformTypeIdentifiers: ['public.zip-archive', 'public.json'],
          ),
        ],
      );
      if (file == null) return;
      if (await file.length() > 50 * 1024 * 1024) {
        throw const FormatException('题库文件不能超过50MB');
      }
      final bytes = await file.readAsBytes();
      final zipped = file.name.toLowerCase().endsWith('.zip');
      final package = await parseQuestionPackageInBackground(
        bytes,
        zipped: zipped,
        moduleId: moduleId,
        subjects: subjects,
      );
      temporary = await Directory.systemTemp.createTemp('question-import-');
      final paths = <String, String>{};
      for (final entry in package.images.entries) {
        final target = File('${temporary.path}/${entry.key.split('/').last}');
        // Use an index so identical basenames in different folders remain distinct.
        final unique = File(
          '${temporary.path}/${paths.length}_${target.uri.pathSegments.last}',
        );
        try {
          final codec = await ui.instantiateImageCodec(
            entry.value,
            targetWidth: 1600,
          );
          final frame = await codec.getNextFrame();
          frame.image.dispose();
          codec.dispose();
        } catch (_) {
          package.rejectImage(entry.key, '图片损坏或格式不支持');
          continue;
        }
        await unique.writeAsBytes(entry.value);
        paths[entry.key] = unique.path;
      }
      if (!mounted || ref.read(currentExamProvider) != examId) return;
      AppLog.record(
        AppLogEvent.importRead,
        level: package.issues.isEmpty ? AppLogLevel.info : AppLogLevel.warning,
        count: package.questions.length,
      );
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => JsonImportPreviewScreen(
            questions: [
              for (final q in package.questions)
                q.copyWith(
                  images: [for (final image in q.images) paths[image]!],
                ),
            ],
            issues: package.issues,
            sourcePath: file.path,
            sourceName: file.name,
            originalNumbers: [
              for (final q in package.questions) package.originalNumbers[q]!,
            ],
            targetExamId: examId,
          ),
        ),
      );
      await _load();
    } catch (e, stack) {
      AppLog.record(
        AppLogEvent.importRead,
        level: AppLogLevel.error,
        error: e,
        stack: stack,
      );
      _toast(e is FormatException ? '题库读取失败：${e.message}' : '题库读取失败，请检查文件后重试');
    } finally {
      if (temporary != null) await temporary.delete(recursive: true);
      if (mounted) setState(() => _readingFile = false);
    }
  }

  Future<void> _importJson() async {
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => StudyDialog(
        title: const Text('导入 JSON'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('复制模板'),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: buildQuestionJsonTemplate()),
                    );
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx)
                          .showSnackBar(const SnackBar(content: Text('模板已复制')));
                    }
                  },
                ),
              ),
              StudyField(
                controller: ctrl,
                maxLines: 12,
                decoration: const InputDecoration(
                  labelText: '粘贴 JSON',
                  hintText: '{"questions":[...]}',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          StudyButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            label: '导入',
          ),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    try {
      final repo = ref.read(repoProvider);
      final examId = ref.read(currentExamProvider);
      final modules = await repo.getModules(examId);
      final qs = parseQuestionsJson(
        text,
        -examId,
        subjects: {for (final m in modules) m.name.trim(): m.id},
      );
      if (qs.isEmpty) {
        _toast('JSON 中没有题目');
        return;
      }
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => JsonImportPreviewScreen(questions: qs),
        ),
      );
      await _load();
    } catch (e, stack) {
      AppLog.record(
        AppLogEvent.importRead,
        level: AppLogLevel.error,
        error: e,
        stack: stack,
      );
      _toast('解析失败：$e');
    }
  }

  @override
  Widget build(BuildContext context) => StudyPage(
    title: widget.sourceTitle ?? '真题库',
    bottomAction: StudyButton(
      label: _readingFile ? '正在读取题库…' : '添加真题',
      busy: _readingFile,
      onPressed: _showAddMenu,
    ),
    children: [
      StudyHeader(
        eyebrow: '准备 · ${_questions.length} 道真题',
        title: widget.sourceTitle ?? '真题来源',
        description: widget.sourceKey == null
            ? '按考试代码和年份查看真题；未标注考试的题目按导入文件归类。'
            : '按原卷题号排序；未记录题号的题目排在最后。',
      ),
      if (_loading)
        const StudyStateView(title: '正在读取真题', loading: true)
      else if (_questions.isEmpty)
        const StudyStateView(
          title: '建立你的第一份真题库',
          description: '点击下方按钮录入真题，或导入已有的 JSON 数据。',
          icon: Icons.library_books_outlined,
        )
      else if (widget.sourceKey == null) ...[
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('年份倒序')),
            ButtonSegment(value: true, label: Text('年份正序')),
          ],
          selected: {_ascending},
          onSelectionChanged: (values) =>
              setState(() => _ascending = values.single),
        ),
        for (final key in _sortedSources())
          StudyActionCard(
            icon: Icons.folder_outlined,
            title: _sourceTitles[key] ?? '未标注来源',
            trailing: ref.read(repoProvider) is DriftGenerationRepository
                ? TextButton(
                    onPressed: _deleting ? null : () => _deleteSource(key),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    child: const Text('删除整套'),
                  )
                : null,
            description:
                '${_questions.where((q) => (_sourceKeys[q.id] ?? 'unknown') == key).length} 道真题',
            onTap: () async {
              await Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => QuestionBankScreen(
                    sourceKey: key,
                    sourceTitle: _sourceTitles[key] ?? '未标注来源',
                  ),
                ),
              );
              await _load();
            },
          ),
      ] else
        for (final q in _questions)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ref.read(repoProvider) is DriftGenerationRepository)
                TextButton.icon(
                  icon: const Icon(Icons.source_outlined),
                  label: const Text('查看真题来源'),
                  onPressed: () async {
                    final repo =
                        ref.read(repoProvider) as DriftGenerationRepository;
                    final text = await SourceRepository(repo.db)
                        .describe(q.id!);
                    if (!context.mounted) return;
                    await showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('真题来源'),
                        content: SingleChildScrollView(
                          child: SelectableText(text),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () async {
                              try {
                                final original = await SourceRepository(repo.db)
                                    .originalText(q.id!);
                                if (!ctx.mounted) return;
                                await showDialog<void>(
                                  context: ctx,
                                  builder: (inner) => AlertDialog(
                                    title: const Text('来源原件正文'),
                                    content: SizedBox(
                                      width: 600,
                                      child: SingleChildScrollView(
                                        child: SelectableText(original),
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(inner),
                                        child: const Text('关闭'),
                                      ),
                                    ],
                                  ),
                                );
                              } catch (_) {
                                _toast('原件读取失败，请检查本地文件');
                              }
                            },
                            child: const Text('查看原件'),
                          ),

                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('关闭'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              Text(
                _sourceNumbers[q.id] == null
                    ? '题号未记录'
                    : '第 ${_sourceNumbers[q.id]} 题',
              ),
              QuestionCard(
                question: q,
                onTap: () => _view(q),
                onDelete: () => _delete(q),
              ),
              if (ref.read(repoProvider) is DriftGenerationRepository)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_requirements
                              .where((s) => s.id == q.syllabusItemId)
                              .firstOrNull
                          case final requirement?)
                        Text(
                          '单条关联：[${requirement.requirement}] ${requirement.path}',
                        )
                      else if (q.knowledgePoints.isEmpty)
                        const Text('尚未关联到具体考纲要求'),
                      if (q.knowledgePoints.isNotEmpty)
                        Text('导入关联：${q.knowledgePoints.join('、')}'),
                      TextButton(
                        onPressed: () => _linkRequirement(q),
                        child: const Text('设置单条关联'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
    ],
  );
}
