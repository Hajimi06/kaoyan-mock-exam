import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../services/knowledge_tree_builder.dart';

class SyllabusImportDialog extends StatefulWidget {
  final Future<void> Function(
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
  bool _busy = false, _completed = false;
  int _completedBatches = 0, _totalBatches = 0;
  String? _error;
  KnowledgeImportStage _stage = KnowledgeImportStage.preparing;
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _completed) return;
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

  String get _stageLabel => switch (_stage) {
    KnowledgeImportStage.preparing => '正在读取模型配置',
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
          children: [
            StudyField(
              controller: _text,
              enabled: !_busy && !_completed,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: '大纲文本',
                hintText: '粘贴大纲，生成知识点树',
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
          onPressed: _completed ? null : _submit,
        ),
      ],
    ),
  );
}
