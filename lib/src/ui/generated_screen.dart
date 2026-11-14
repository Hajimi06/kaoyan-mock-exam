import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/image_store.dart';
import 'practice_screen.dart';
import 'providers.dart';

class GeneratedScreen extends ConsumerStatefulWidget {
  const GeneratedScreen({super.key});
  @override
  ConsumerState<GeneratedScreen> createState() => _GeneratedScreenState();
}

class _GeneratedScreenState extends ConsumerState<GeneratedScreen> {
  List<PaperData> _papers = [];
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
    final papers = await repo.getPapers(examId);
    final qs = await repo.getAllQuestions(examId);
    if (!mounted) return;
    setState(() {
      _papers = papers;
      _questions = qs.where((q) => q.source == 'generated').toList();
      _loading = false;
    });
  }

  void _view(QuestionData q) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('生成题详情'),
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
            Text('难度：${q.difficulty}'),
            Text('知识点 ID：${q.knowledgePointId ?? '未匹配'}'),
            Text('含图：${q.hasFigure ? '是' : '否'}'),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('关闭'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('生成'),
          bottom: const TabBar(tabs: [
            Tab(text: '试卷'),
            Tab(text: '生成题'),
          ]),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(children: [_buildPapers(), _buildQuestions()]),
      ),
    );
  }

  Widget _buildPapers() {
    if (_papers.isEmpty) {
      return const Center(child: Text('还没有生成过试卷'));
    }
    return ListView.builder(
      itemCount: _papers.length,
      itemBuilder: (_, i) {
        final p = _papers[i];
        return ListTile(
          title: Text(p.title),
          subtitle: Text(p.createdAt == null ? '' : p.createdAt!.toLocal().toString()),
          trailing: const Icon(Icons.play_arrow),
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => PracticeScreen(paperId: p.id!, title: p.title),
          )),
        );
      },
    );
  }

  Widget _buildQuestions() {
    if (_questions.isEmpty) {
      return const Center(child: Text('还没有生成题'));
    }
    return ListView.builder(
      itemCount: _questions.length,
      itemBuilder: (_, i) {
        final q = _questions[i];
        return ListTile(
          title: Text(q.stem, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text('难度：${q.difficulty}'),
          onTap: () => _view(q),
        );
      },
    );
  }
}
