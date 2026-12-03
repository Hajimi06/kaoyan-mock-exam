import '../data/requirement_repository.dart';

import 'dart:convert';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/image_store.dart';
import 'providers.dart';
import '../design_system/design_system.dart';

class ManualEntryScreen extends ConsumerStatefulWidget {
  final String type;
  final int count;
  const ManualEntryScreen({super.key, required this.type, required this.count});
  @override
  ConsumerState<ManualEntryScreen> createState() => _ManualEntryScreenState();
}

class _Draft {
  String stem = '';
  List<String> options;
  int answerIndex = 0;
  final Set<int> correctIndices = {};
  List<String> answers;
  String explanation = '';
  int? knowledgePointId;
  int? syllabusItemId;
  List<String> images = [];
  _Draft({required this.options, required this.answers});
}

class _ManualEntryScreenState extends ConsumerState<ManualEntryScreen> {
  late final List<_Draft> _drafts;
  int _index = 0;
  List<KnowledgePointInfo> _kps = [];
  List<RequirementInfo>? _requirements;
  Map<int, String> _kpLabels = {};

  bool get _isChoice =>
      widget.type == kQuestionTypeSingle ||
      widget.type == kQuestionTypeMultiple;

  @override
  void initState() {
    super.initState();
    _drafts = List.generate(
      widget.count,
      (_) => _Draft(
        options: _isChoice ? List.filled(4, '') : const [],
        answers: _isChoice ? const [] : [''],
      ),
    );
    _loadKps();
  }

  Future<void> _loadKps() async {
    final repo = ref.read(repoProvider);
    final examId = ref.read(currentExamProvider);
    final modules = await repo.getModules(examId);
    final chapters = await repo.getChapters(examId);
    final kps = await repo.getAllKnowledgePoints(examId);
    final requirements = repo is RequirementSource
        ? await (repo as RequirementSource).getRequirements(examId)
        : null;
    if (!mounted) return;
    final chapterOf = {for (final c in chapters) c.id: c};
    final moduleOf = {for (final m in modules) m.id: m.name};
    setState(() {
      _kps = kps;
      _requirements = requirements;
      _kpLabels = {
        for (final k in kps)
          k.id:
              '${moduleOf[chapterOf[k.chapterId]?.moduleId] ?? ''}/${chapterOf[k.chapterId]?.name ?? ''}/${k.name}',
      };
    });
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _addOption() {
    final d = _drafts[_index];
    if (d.options.length >= 8) return;
    setState(() => d.options.add(''));
  }

  void _removeOption(int i) {
    final d = _drafts[_index];
    if (d.options.length <= 2) return;
    setState(() {
      d.options.removeAt(i);
      if (d.answerIndex == i) {
        d.answerIndex = 0;
      } else if (d.answerIndex > i) {
        d.answerIndex--;
      }
      final shifted = <int>{};
      for (final x in d.correctIndices) {
        if (x < i) shifted.add(x);
        if (x > i) shifted.add(x - 1);
      }
      d.correctIndices
        ..clear()
        ..addAll(shifted);
    });
  }

  void _changeCount(int delta) {
    final d = _drafts[_index];
    final n = (d.answers.length + delta).clamp(1, 20);
    if (n == d.answers.length) return;
    setState(() {
      if (n > d.answers.length) {
        d.answers.addAll(List.filled(n - d.answers.length, ''));
      } else {
        d.answers.removeRange(n, d.answers.length);
      }
    });
  }

  Future<void> _pickImages() async {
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
      saved.add(await ImageStore.save(p));
    }
    if (!mounted) return;
    setState(() => _drafts[_index].images.addAll(saved));
  }

  Future<void> _save() async {
    final repo = ref.read(repoProvider);
    final examId = ref.read(currentExamProvider);
    final modules = await repo.getModules(examId);
    if (modules.isEmpty) {
      _toast('请先导入大纲建立模块');
      return;
    }
    final moduleId = modules.first.id;

    final questions = <QuestionData>[];
    for (var i = 0; i < _drafts.length; i++) {
      final d = _drafts[i];
      if (d.stem.trim().isEmpty) {
        _toast('第 ${i + 1} 题题干不能为空');
        return;
      }
      final q = _toQuestionData(d, moduleId);
      if (q == null) {
        _toast('第 ${i + 1} 题填写不完整');
        return;
      }
      questions.add(q);
    }

    for (final q in questions) {
      await repo.insertQuestion(q);
    }
    _toast('已录入 ${questions.length} 道');
    if (mounted) Navigator.pop(context);
  }

  QuestionData? _toQuestionData(_Draft d, int moduleId) {
    final requirement = _requirements
        ?.where((s) => s.id == d.syllabusItemId)
        .firstOrNull;
    moduleId = requirement?.moduleId ?? moduleId;
    final stem = d.stem.trim();
    switch (widget.type) {
      case kQuestionTypeSingle:
        final options = d.options.map((e) => e.trim()).toList();
        if (options.any((e) => e.isEmpty)) return null;
        return QuestionData(
          moduleId: moduleId,
          stem: stem,
          options: options,
          answerIndex: d.answerIndex,
          explanation: d.explanation.trim(),
          source: 'real',
          difficulty: 'medium',
          type: kQuestionTypeSingle,
          images: d.images,
          knowledgePointId: requirement?.knowledgePointId ?? d.knowledgePointId,
          chapterId: requirement?.chapterId,
          syllabusItemId: requirement?.id,
        );
      case kQuestionTypeMultiple:
        final options = d.options.map((e) => e.trim()).toList();
        if (options.any((e) => e.isEmpty) || d.correctIndices.isEmpty) {
          return null;
        }
        final indices = d.correctIndices.toList()..sort();
        return QuestionData(
          moduleId: moduleId,
          stem: stem,
          options: options,
          answerIndex: -1,
          explanation: d.explanation.trim(),
          source: 'real',
          difficulty: 'medium',
          type: kQuestionTypeMultiple,
          answerJson: jsonEncode(indices),
          images: d.images,
          knowledgePointId: requirement?.knowledgePointId ?? d.knowledgePointId,
          chapterId: requirement?.chapterId,
          syllabusItemId: requirement?.id,
        );
      case kQuestionTypeBlank:
      case kQuestionTypeAnswer:
        final answers = d.answers.map((e) => e.trim()).toList();
        if (answers.any((e) => e.isEmpty)) return null;
        return QuestionData(
          moduleId: moduleId,
          stem: stem,
          options: const [],
          answerIndex: -1,
          explanation: d.explanation.trim(),
          source: 'real',
          difficulty: 'medium',
          type: widget.type,
          answerJson: jsonEncode(answers),
          images: d.images,
          knowledgePointId: requirement?.knowledgePointId ?? d.knowledgePointId,
          chapterId: requirement?.chapterId,
          syllabusItemId: requirement?.id,
        );
      default:
        return null;
    }
  }

  String _optionLetter(int i) => i < 26 ? String.fromCharCode(65 + i) : '$i';

  @override
  Widget build(BuildContext context) => StudyPage(
    key: ValueKey('editor_$_index'),
    title: '录入真题',
    bottomAction: _buildBottomBar(),
    children: [
      StudyHeader(
        eyebrow: '${widget.type} · 第 ${_index + 1}/${_drafts.length} 题',
        title: '录入题目',
        description: '补全题干、选项、答案与解析，全部核对后保存。',
      ),
      _buildNavigator(),
      const SizedBox(height: 16),
      StudyPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _buildEditor(),
        ),
      ),
    ],
  );
  Widget _buildNavigator() {
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: _drafts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (_, i) => ChoiceChip(
          label: Text('${i + 1}'),
          selected: i == _index,
          onSelected: (_) => setState(() => _index = i),
        ),
      ),
    );
  }

  List<Widget> _buildEditor() {
    final d = _drafts[_index];
    return [
      StudyFormField(
        initialValue: d.stem,
        onChanged: (v) => d.stem = v,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: '题干',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 12),
      ...(_isChoice ? _buildOptions(d) : _buildAnswers(d)),
      const SizedBox(height: 12),
      StudyFormField(
        initialValue: d.explanation,
        onChanged: (v) => d.explanation = v,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: '解析',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 12),
      DropdownMenu<int>(
        width: double.infinity,
        label: Text(_requirements == null ? '知识点' : '考纲要求'),
        hintText: '选择具体考纲要求',
        enableFilter: true,
        requestFocusOnTap: true,
        initialSelection:
            (_requirements == null ? d.knowledgePointId : d.syllabusItemId) ??
            0,
        dropdownMenuEntries: [
          const DropdownMenuEntry(value: 0, label: '未指定'),
          if (_requirements != null)
            for (final s in _requirements!)
              DropdownMenuEntry(
                value: s.id,
                label: '[${s.requirement}] ${s.path}',
              )
          else
            for (final k in _kps)
              DropdownMenuEntry(value: k.id, label: _kpLabels[k.id]!),
        ],
        onSelected: (id) => setState(() {
          if (_requirements == null) {
            d.knowledgePointId = (id == 0 ? null : id);
          } else {
            d.syllabusItemId = (id == 0 ? null : id);
          }
        }),
      ),
      const SizedBox(height: 12),
      _buildImageSection(d),
    ];
  }

  Widget _buildImageSection(_Draft d) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('题目配图', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (var i = 0; i < d.images.length; i++)
            SizedBox(
              width: 120,
              child: Column(
                children: [
                  Image.file(
                    File(ImageStore.resolve(d.images[i])),
                    width: 120,
                    height: 96,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.broken_image_outlined),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => d.images.removeAt(i)),
                    icon: const Icon(Icons.close),
                    label: const Text('移除'),
                  ),
                ],
              ),
            ),
        ],
      ),
      TextButton.icon(
        icon: const Icon(Icons.add_photo_alternate),
        label: const Text('添加图片'),
        onPressed: _pickImages,
      ),
    ],
  );
  List<Widget> _buildOptions(_Draft d) {
    final single = widget.type == kQuestionTypeSingle;
    final optionRows = <Widget>[
      for (var i = 0; i < d.options.length; i++)
        Row(
          children: [
            if (single)
              Radio<int>(value: i)
            else
              Checkbox(
                value: d.correctIndices.contains(i),
                onChanged: (v) => setState(() {
                  if (v == true) {
                    d.correctIndices.add(i);
                  } else {
                    d.correctIndices.remove(i);
                  }
                }),
              ),
            Expanded(
              child: StudyFormField(
                initialValue: d.options[i],
                onChanged: (v) => d.options[i] = v,
                decoration: InputDecoration(
                  labelText: '选项 ${_optionLetter(i)}',
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: d.options.length > 2 ? () => _removeOption(i) : null,
            ),
          ],
        ),
    ];

    final optionColumn = single
        ? RadioGroup<int>(
            groupValue: d.answerIndex,
            onChanged: (v) => setState(() => d.answerIndex = v ?? 0),
            child: Column(children: optionRows),
          )
        : Column(children: optionRows);

    return [
      Text(
        single ? '勾选正确选项' : '勾选所有正确选项',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      optionColumn,
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('加选项'),
          onPressed: d.options.length >= 8 ? null : _addOption,
        ),
      ),
    ];
  }

  List<Widget> _buildAnswers(_Draft d) {
    final label = widget.type == kQuestionTypeBlank ? '空的数量' : '小题数量';
    return [
      Row(
        children: [
          Text(label),
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: () => _changeCount(-1),
          ),
          Text('${d.answers.length}'),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _changeCount(1),
          ),
        ],
      ),
      for (var i = 0; i < d.answers.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: StudyFormField(
            initialValue: d.answers[i],
            onChanged: (v) => d.answers[i] = v,
            decoration: InputDecoration(
              labelText:
                  '${widget.type == kQuestionTypeBlank ? '空' : '小题'} ${i + 1} 答案',
              border: const OutlineInputBorder(),
            ),
          ),
        ),
    ];
  }

  Widget _buildBottomBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _index > 0 ? () => setState(() => _index--) : null,
              child: const Text('上一题'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StudyButton(
              onPressed: _index < _drafts.length - 1
                  ? () => setState(() => _index++)
                  : _save,
              label: _index < _drafts.length - 1 ? '下一题' : '保存全部真题',
            ),
          ),
        ],
      ),
    );
  }
}
