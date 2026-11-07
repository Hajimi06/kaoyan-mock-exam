import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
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
      _questions = qs;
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

  Future<void> _add() async {
    final stem = TextEditingController();
    final a = TextEditingController();
    final b = TextEditingController();
    final c = TextEditingController();
    final d = TextEditingController();
    final answer = TextEditingController(text: 'A');
    final explanation = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('新增真题'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: stem, decoration: const InputDecoration(labelText: '题干')),
            TextField(controller: a, decoration: const InputDecoration(labelText: '选项 A')),
            TextField(controller: b, decoration: const InputDecoration(labelText: '选项 B')),
            TextField(controller: c, decoration: const InputDecoration(labelText: '选项 C')),
            TextField(controller: d, decoration: const InputDecoration(labelText: '选项 D')),
            TextField(controller: answer, decoration: const InputDecoration(labelText: '答案（A/B/C/D）')),
            TextField(controller: explanation, decoration: const InputDecoration(labelText: '解析（可选）')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('添加')),
        ],
      ),
    );
    if (ok != true) return;
    final opts = [a.text.trim(), b.text.trim(), c.text.trim(), d.text.trim()];
    final idx = 'ABCD'.indexOf(answer.text.trim().toUpperCase());
    if (stem.text.trim().isEmpty || opts.any((o) => o.isEmpty) || idx < 0 || idx > 3) {
      return;
    }
    final repo = ref.read(repoProvider);
    await repo.insertQuestion(QuestionData(
      moduleId: 1,
      stem: stem.text.trim(),
      options: opts,
      answerIndex: idx,
      explanation: explanation.text.trim(),
      source: 'real',
      difficulty: 'medium',
    ));
    await _load();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('题库')),
      floatingActionButton: FloatingActionButton(onPressed: _add, child: const Icon(Icons.add)),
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
