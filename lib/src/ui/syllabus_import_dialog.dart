import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../services/knowledge_tree_builder.dart';
import 'syllabus_import_guide.dart';

class SyllabusImportDialog extends StatefulWidget {
  final Future<void> Function(
    SyllabusImportMode,
    String,
    ValueChanged<KnowledgeImportStage>,
    void Function(int, int),
  )
  onImport;
  const SyllabusImportDialog({super.key, required this.onImport});
  @override
  State<SyllabusImportDialog> createState() => _SyllabusImportDialogState();
}

class _SyllabusImportDialogState extends State<SyllabusImportDialog> {
  final _text = TextEditingController();
  SyllabusImportMode _mode = SyllabusImportMode.fixedText;
  bool _busy = false, _completed = false;
  bool _readingFile = false;
  int _completedBatches = 0, _totalBatches = 0;
  String? _error;
  KnowledgeImportStage _stage = KnowledgeImportStage.preparing;
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _completed || _readingFile) return;
    final text = _text.text.trim();
    if (text.isEmpty) {
      setState(() => _error = '请先填写大纲文本');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _stage = KnowledgeImportStage.preparing;
      _completedBatches = 0;
      _totalBatches = 0;
    });
    try {
      await widget.onImport(
        _mode,
        text,
        (stage) {
          if (mounted) setState(() => _stage = stage);
        },
        (done, total) {
          if (mounted) {
            setState(() {
              _completedBatches = done;
              _totalBatches = total;
            });
          }
        },
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _completed = true;
      });
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = '导入失败：${error is FormatException ? error.message : error}';
      });
    }
  }

  Future<void> _openFile() async {
    setState(() => _readingFile = true);
    try {
      final file = await openFile(
        acceptedTypeGroups: [
          if (_mode == SyllabusImportMode.json)
            const XTypeGroup(
              label: 'JSON',
              extensions: ['json'],
              uniformTypeIdentifiers: ['public.json'],
            )
          else
            const XTypeGroup(
              label: '文本',
              extensions: ['txt'],
              uniformTypeIdentifiers: ['public.plain-text'],
            ),
        ],
      );
      if (file == null || !mounted) return;
      final text = await file.readAsString();
      if (!mounted) return;
      _text.text = text;
      setState(() => _error = null);
    } catch (_) {
      if (mounted) setState(() => _error = '无法读取文件，请选择 UTF-8 编码的文件。');
    } finally {
      if (mounted) setState(() => _readingFile = false);
    }
  }

  String get _stageLabel => switch (_stage) {
    KnowledgeImportStage.preparing =>
      _mode == SyllabusImportMode.model ? '正在读取模型配置' : '正在准备本地导入',
    KnowledgeImportStage.parsing => '正在本地解析大纲条目',
    KnowledgeImportStage.structuring => '正在识别科目与章节',
    KnowledgeImportStage.generating => '正在生成知识点树',
    KnowledgeImportStage.validating => '正在校验知识点结构',
    KnowledgeImportStage.saving => '正在保存知识点树',
    KnowledgeImportStage.completed => '知识点树已保存',
  };

  @override
  Widget build(BuildContext context) => PopScope<bool>(
    canPop: !_busy,
    child: StudyDialog(
      title: const Text('导入大纲'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<SyllabusImportMode>(
              initialValue: _mode,
              isExpanded: true,
              decoration: const InputDecoration(labelText: '导入方式'),
              items: [
                for (final mode in SyllabusImportMode.values)
                  DropdownMenuItem(value: mode, child: Text(mode.label)),
              ],
              onChanged: _busy || _completed || _readingFile
                  ? null
                  : (mode) {
                      if (mode == null) return;
                      setState(() {
                        _mode = mode;
                        _error = null;
                      });
                    },
            ),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: _busy || _readingFile ? null : _openFile,
                  icon: const Icon(Icons.upload_file_outlined),
                  label: const Text('选择文件'),
                ),
                TextButton(
                  onPressed: _busy || _readingFile
                      ? null
                      : () => SyllabusImportGuide.open(context),
                  child: const Text('查看导入教程'),
                ),
              ],
            ),
            StudyField(
              controller: _text,
              enabled: !_busy && !_completed && !_readingFile,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: _mode == SyllabusImportMode.json
                    ? '大纲 JSON'
                    : '大纲文本',
                hintText: switch (_mode) {
                  SyllabusImportMode.fixedText => '粘贴按教程格式整理的大纲',
                  SyllabusImportMode.json => '粘贴 JSON 内容',
                  SyllabusImportMode.model => '粘贴大纲原文',
                },
              ),
            ),
            if (_busy) ...[
              LinearProgressIndicator(
                semanticsLabel: _stageLabel,
                value:
                    _totalBatches > 1 &&
                        (_stage == KnowledgeImportStage.generating ||
                            _stage == KnowledgeImportStage.validating)
                    ? _completedBatches / _totalBatches
                    : null,
              ),
              const SizedBox(height: 12),
              Text(_stageLabel, style: Theme.of(context).textTheme.titleMedium),
              if (_totalBatches > 1)
                Text('已解析 $_completedBatches / $_totalBatches 批'),
              if (_mode == SyllabusImportMode.model)
                const Text('模型处理时间取决于大纲长度和服务响应，期间请保持页面打开。'),
            ],
            if (_error != null)
              StudyNotice(text: _error!, tone: StudyTone.danger),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: const Text('取消'),
        ),
        StudyButton(
          label: _busy
              ? '导入中…'
              : _error == null
              ? '导入'
              : '重新导入',
          busy: _busy,
          onPressed: _completed || _readingFile ? null : _submit,
        ),
      ],
    ),
  );
}
