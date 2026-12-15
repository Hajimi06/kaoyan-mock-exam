import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/design_system.dart';
import '../services/word_material_import.dart';
import '../services/app_log.dart';
import 'word_material_provider.dart';
import '../models/models.dart';
import 'material_preview_screen.dart';

typedef MaterialImportResult = ({WordMaterial? material, bool claim});

class WordMaterialDialog extends ConsumerStatefulWidget {
  final String examName;
  final int legacyCount;
  final List<MaterialDocInfo> materials;
  final Future<void> Function(int id)? onDelete;
  const WordMaterialDialog({
    this.onDelete,
    super.key,
    required this.examName,
    required this.legacyCount,
    this.materials = const [],
  });
  @override
  ConsumerState<WordMaterialDialog> createState() => _WordMaterialDialogState();
}

class _WordMaterialDialogState extends ConsumerState<WordMaterialDialog> {
  late final _docs = widget.materials.toList();
  bool _deleting = false;

  Future<void> _delete(MaterialDocInfo doc) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StudyDialog(
        title: const Text('删除参考资料？'),
        content: Text(
          '从「${widget.examName}」删除「${doc.title}」后，今后组卷将不再检索这份资料。原文件和已生成的试卷会保留。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确认删除'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await widget.onDelete!(doc.id);
      if (mounted) setState(() => _docs.remove(doc));
    } catch (_) {
      if (mounted) setState(() => _error = '删除失败，请重新打开参考资料后重试');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  WordMaterial? _material;
  bool _loading = false;
  String? _error;

  Future<void> _select() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final material = await ref.read(wordMaterialPickerProvider)();
      if (material != null) AppLog.record(AppLogEvent.materialRead);
      if (mounted && material != null) setState(() => _material = material);
    } catch (error, stack) {
      AppLog.record(
        AppLogEvent.materialRead,
        level: AppLogLevel.error,
        error: error,
        stack: stack,
      );
      if (!mounted) return;
      setState(() {
        _material = null;
        _error = error is FormatException
            ? error.message.toString()
            : '文件读取失败，请重新选择 Word 文件';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _preview(String title, String text) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MaterialPreviewScreen(title: title, text: text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final material = _material;
    return StudyDialog(
      title: const Text('参考资料'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('所属配置：${widget.examName}。资料仅用于此配置的出题检索。'),
            const SizedBox(height: 12),
            if (_docs.isNotEmpty) ...[
              Text(
                '已导入 ${_docs.length} 份资料',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final doc in _docs)
                StudyPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doc.title),
                      Text('${doc.rawText.length} 字符'),
                      Wrap(
                        children: [
                          TextButton(
                            onPressed: () => _preview(doc.title, doc.rawText),
                            child: const Text('查看正文'),
                          ),
                          if (widget.onDelete != null)
                            TextButton.icon(
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('删除'),
                              style: TextButton.styleFrom(
                                foregroundColor: Theme.of(context)
                                    .colorScheme
                                    .error,
                              ),
                              onPressed: _loading || _deleting
                                  ? null
                                  : () => _delete(doc),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
            ] else
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('当前配置还没有参考资料'),
              ),
            const Text('支持 .docx 的正文和表格文字。旧版 .doc 请先另存为 .docx；图片、公式和页眉页脚不导入。'),
            const SizedBox(height: 12),
            StudyButton(
              label: _loading ? '正在读取与解析…' : '选择 Word 文件',
              busy: _loading,
              onPressed: _loading || _deleting ? null : _select,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              StudyNotice(text: _error!, tone: StudyTone.danger),
            ],
            if (material != null && !_loading) ...[
              const SizedBox(height: 16),
              Text(
                material.fileName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text('已提取 ${material.text.length} 字符 · 正文预览'),
              const SizedBox(height: 8),
              StudyPanel(
                child: Text(
                  material.text.length > 1000
                      ? '${material.text.substring(0, 1000)}\n…（预览已截取，导入会保存全部文字）'
                      : material.text,
                ),
              ),
              TextButton(
                onPressed: () => _preview(material.fileName, material.text),
                child: const Text('查看完整正文'),
              ),
            ],
            if (widget.legacyCount > 0) ...[
              const SizedBox(height: 16),
              StudyNotice(
                text:
                    '有 ${widget.legacyCount} 份旧资料尚未归属配置，暂不参与出题。若都属于「${widget.examName}」，可将它们归入当前配置。',
              ),
              TextButton(
                onPressed: _loading || _deleting
                    ? null
                    : () => Navigator.pop<MaterialImportResult>(context, (
                        material: null,
                        claim: true,
                      )),
                child: const Text('将全部未归属资料归入当前配置'),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        StudyButton(
          label: '导入',
          onPressed: material == null || _loading || _deleting
              ? null
              : () => Navigator.pop<MaterialImportResult>(context, (
                  material: material,
                  claim: false,
                )),
        ),
      ],
    );
  }
}
