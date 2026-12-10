import '../data/source_repository.dart';
import '../data/generation_repository.dart';

import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/image_store.dart';
import '../services/app_log.dart';
import 'providers.dart';
import '../design_system/design_system.dart';

class JsonImportPreviewScreen extends ConsumerStatefulWidget {
  final List<QuestionData> questions;
  final List<String> issues;
  final List<int>? originalNumbers;
  final int? targetExamId;
  final String? sourcePath;
  final String? sourceName;
  const JsonImportPreviewScreen({
    super.key,
    required this.questions,
    this.issues = const [],
    this.originalNumbers,
    this.targetExamId,
    this.sourcePath,
    this.sourceName,
  });
  @override
  ConsumerState<JsonImportPreviewScreen> createState() =>
      _JsonImportPreviewScreenState();
}

class _JsonImportPreviewScreenState
    extends ConsumerState<JsonImportPreviewScreen> {
  late final List<QuestionData> _questions = List.of(widget.questions);
  bool _importing = false;
  String? _importError;

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _addImage(int i) async {
    try {
      await _pickImages(i);
    } catch (_) {
      final number = widget.originalNumbers?[i] ?? i + 1;
      if (mounted) {
        setState(() => _importError = '第 $number 题添加图片失败，请检查相册权限或重新选择图片');
      }
    }
  }

  Future<void> _pickImages(int i) async {
    final picker = ImagePicker();
    List<XFile> files;
    try {
      files = await picker.pickMultiImage();
    } catch (_) {
      final f = await picker.pickImage(source: ImageSource.gallery);
      files = f == null ? [] : [f];
    }
    final paths = files.map((f) => f.path).toList();
    if (paths.isEmpty) return;
    final saved = <String>[];
    for (final p in paths) {
      saved.add(p);
    }
    if (!mounted) return;
    setState(() {
      final q = _questions[i];
      _questions[i] = q.copyWith(images: [...q.images, ...saved]);
    });
  }

  void _removeImage(int qi, int ii) {
    setState(() {
      final q = _questions[qi];
      final images = List.of(q.images)..removeAt(ii);
      _questions[qi] = q.copyWith(images: images);
    });
  }

  Future<void> _import() async {
    if (_importing || widget.issues.isNotEmpty) return;
    setState(() {
      _importing = true;
      _importError = null;
    });
    final created = <String>[];
    var committed = false;
    try {
      final repo = ref.read(repoProvider);
      final examId = widget.targetExamId ?? ref.read(currentExamProvider);
      if (examId == null || ref.read(currentExamProvider) != examId) {
        throw StateError('当前配置已改变，请重新导入');
      }
      final existing = (await repo.getAllQuestions(examId))
          .map((q) => q.stem)
          .toSet();

      // 先转换所有图片（任一步失败则整体失败），并按题干去重。
      final prepared = <QuestionData>[];
      final savedImages = <String, String>{};
      for (final q in _questions) {
        if (existing.contains(q.stem)) continue;
        existing.add(q.stem);
        final images = <String>[];
        for (final img in q.images) {
          var saved = savedImages[img];
          if (saved == null) {
            try {
              saved = ImageStore.isSaved(img)
                  ? img
                  : await ImageStore.save(img);
            } catch (_) {
              final index = _questions.indexOf(q);
              final number = widget.originalNumbers?[index] ?? index + 1;
              throw StateError(
                '第 $number 题图片保存失败：${img.split(RegExp(r"[/\\]")).last}。请检查文件是否存在及存储空间后重试；本次未导入题目',
              );
            }
            savedImages[img] = saved;
            if (saved != img) created.add(saved);
          }
          images.add(saved);
        }
        prepared.add(q.copyWith(images: images));
      }

      Future<void> saveAll() async {
        final sources = repo is DriftGenerationRepository
            ? SourceRepository(repo.db)
            : null;
        final documentId = sources != null && widget.sourcePath != null
            ? await sources.preserve(
                widget.sourcePath!,
                widget.sourceName ?? '题库文件',
              )
            : null;
        for (final q in prepared) {
          final id = await repo.insertQuestion(q);
          if (documentId != null) {
            final index = _questions.indexWhere(
              (original) => original.stem == q.stem,
            );
            await sources!.link(
              id,
              documentId,
              widget.originalNumbers?[index] ?? index + 1,
              q.images,
            );
          }
        }
      }

      if (repo is DriftGenerationRepository) {
        await repo.db.transaction(saveAll);
      } else {
        await saveAll();
      }
      committed = true;
      final added = prepared.length;
      AppLog.record(AppLogEvent.importSaved, count: added, expected: _questions.length);
      _toast('导入 $added 道，跳过 ${_questions.length - added} 道重复');
      if (mounted) {
        setState(() => _importing = false);
        await WidgetsBinding.instance.endOfFrame;
        if (mounted) Navigator.pop(context);
      }
    } catch (e, stack) {
      AppLog.record(AppLogEvent.importSaved, level: AppLogLevel.error, error: e, stack: stack);
      if (mounted) setState(() => _importError = '导入失败：$e');
    } finally {
      if (!committed) {
        for (final image in created) {
          await ImageStore.remove(image);
        }
      }
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_importing,
    child: StudyPage(
      title: '导入核对',
      bottomAction: StudyButton(
        label: widget.issues.isNotEmpty
            ? '无法导入，请修复文件'
            : _importing
            ? '正在导入…'
            : '确认导入 ${_questions.length} 道题',
        busy: _importing,
        onPressed: _questions.isEmpty || widget.issues.isNotEmpty
            ? null
            : _import,
      ),
      children: [
        StudyHeader(
          eyebrow:
              '准备 · ${_questions.length} 道题 · ${_questions.where((q) => q.images.isNotEmpty).length} 道含图',
          title: '核对导入内容',
          description: '检查题干、答案、解析与图片。与题库题干完全相同的题目会自动跳过。',
        ),
        if (widget.issues.isNotEmpty)
          StudyPanel(
            child: Text(
              '导入失败，整包未导入。发现 ${widget.issues.length} 项问题，请修复后重新选择文件：\n${widget.issues.join('\n')}',
            ),
          ),
        if (_importError != null)
          StudyPanel(child: SelectableText(_importError!)),
        if (_questions.isEmpty)
          const StudyStateView(
            title: '没有可导入的题目',
            description: '请返回检查 JSON 内容。',
          ),
        for (var i = 0; i < _questions.length; i++)
          StudyPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '第 ${widget.originalNumbers?[i] ?? i + 1} 题',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (_questions[i].examSource case final source?)
                  Text([
                    if (source.year case final year?) '$year 年',
                    ?source.examCode,
                    if (source.questionNumber case final number?) '原卷第 $number 题',
                  ].join(' · ')),
                if (_questions[i].knowledgePoints.isNotEmpty)
                  Text('知识点：${_questions[i].knowledgePoints.join('、')}'),
                QuestionContent(question: _questions[i]),
                if (!_importing)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _addImage(i),
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: const Text('添加图片'),
                      ),
                      for (var j = 0; j < _questions[i].images.length; j++)
                        TextButton.icon(
                          onPressed: () => _removeImage(i, j),
                          icon: const Icon(Icons.close),
                          label: Text('移除图片 ${j + 1}'),
                        ),
                    ],
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}
