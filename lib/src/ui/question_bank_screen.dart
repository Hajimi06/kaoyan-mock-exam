import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/image_store.dart';
import '../services/question_json.dart';
import 'json_import_preview_screen.dart';
import 'manual_entry_screen.dart';
import 'providers.dart';

class QuestionBankScreen extends ConsumerStatefulWidget {
  const QuestionBankScreen({super.key});
  @override
  ConsumerState<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends ConsumerState<QuestionBankScreen> {
  List<QuestionData> _questions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(repoProvider);
    final examId = ref.read(currentExamProvider);
    final qs = await repo.getAllQuestions(examId);
    if (!mounted) return;
    setState(() {
      _questions = qs.where((q) => q.source == 'real').toList();
      _loading = false;
    });
  }

  void _view(QuestionData q) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('题目详情'),
        content: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(q.stem),
            for (final img in q.images) ...[
              const SizedBox(height: 8),
              Image.file(File(ImageStore.resolve(img)), width: double.infinity, fit: BoxFit.contain),
            ],
            const SizedBox(height: 8),
            for (var i = 0; i < q.options.length; i++)
              Text('${'ABCD'[i]}. ${q.options[i]}'),
            const SizedBox(height: 8),
            Text('答案：${'ABCD'[q.answerIndex]}', style: const TextStyle(fontWeight: FontWeight.bold)),
            if (q.explanation.isNotEmpty) Text('解析：${q.explanation}'),
            const Divider(),
            Text('来源：${q.source == 'real' ? '真题' : '生成'}'),
            Text('难度：${q.difficulty}'),
            Text('知识点 ID：${q.knowledgePointId ?? '未匹配'}'),
            Text('含图：${q.hasFigure ? '是' : '否'}'),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('关闭'))],
      ),
    );
  }

  Future<void> _delete(QuestionData q) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除题目'),
        content: Text('确定删除这道题吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('删除')),
        ],
      ),
    );
    if (ok != true) return;
    final repo = ref.read(repoProvider);
    await repo.deleteQuestion(q.id!);
    await _load();
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showAddMenu() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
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
            title: const Text('导入 JSON'),
            onTap: () {
              Navigator.pop(ctx);
              _importJson();
            },
          ),
        ]),
      ),
    );
  }

  Future<void> _manualEntry() async {
    var type = kQuestionTypeSingle;
    final countCtrl = TextEditingController(text: '1');
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('手动录入'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              const Text('题型：'),
              DropdownButton<String>(
                value: type,
                items: [
                  for (final t in kQuestionTypes)
                    DropdownMenuItem(value: t, child: Text(t)),
                ],
                onChanged: (v) => setState(() => type = v!),
              ),
            ]),
            TextField(
              controller: countCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '题目数量'),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, {'type': type, 'count': countCtrl.text}),
              child: const Text('开始录入'),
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
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => ManualEntryScreen(type: result['type']!, count: count),
    ));
    await _load();
  }

  Future<void> _importJson() async {
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('导入 JSON'),
        content: SizedBox(
          width: 520,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('复制模板'),
                onPressed: () async {
                  await Clipboard.setData(
                      ClipboardData(text: buildQuestionJsonTemplate()));
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx)
                        .showSnackBar(const SnackBar(content: Text('模板已复制')));
                  }
                },
              ),
            ),
            TextField(
              controller: ctrl,
              maxLines: 12,
              decoration: const InputDecoration(
                labelText: '粘贴 JSON',
                hintText: '{"questions":[...]}',
                border: OutlineInputBorder(),
              ),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('导入')),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    try {
      final repo = ref.read(repoProvider);
      final examId = ref.read(currentExamProvider);
      final modules = await repo.getModules(examId);
      if (modules.isEmpty) {
        _toast('请先导入大纲建立模块');
        return;
      }
      final qs = parseQuestionsJson(text, modules.first.id);
      if (qs.isEmpty) {
        _toast('JSON 中没有题目');
        return;
      }
      if (!mounted) return;
      await Navigator.push(context, MaterialPageRoute(
        builder: (_) => JsonImportPreviewScreen(questions: qs),
      ));
      await _load();
    } catch (e) {
      _toast('解析失败：$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('真题库')),
      floatingActionButton: FloatingActionButton(onPressed: _showAddMenu, child: const Icon(Icons.add)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _questions.isEmpty
              ? const Center(child: Text('题库为空'))
              : ListView.builder(
                  itemCount: _questions.length,
                  itemBuilder: (_, i) {
                    final q = _questions[i];
                    return Card(
                      child: ListTile(
                        title: Text(q.stem, maxLines: 2, overflow: TextOverflow.ellipsis),
                        subtitle: Text('${q.source == 'real' ? '真题' : '生成'} · ${q.difficulty}'),
                        onTap: () => _view(q),
                        trailing: IconButton(
                            icon: const Icon(Icons.delete), onPressed: () => _delete(q)),
                      ),
                    );
                  },
                ),
    );
  }
}
