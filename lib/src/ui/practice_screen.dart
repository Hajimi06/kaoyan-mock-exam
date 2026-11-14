import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/image_store.dart';
import 'providers.dart';

class PracticeScreen extends ConsumerStatefulWidget {
  final int paperId;
  final String title;
  const PracticeScreen({super.key, required this.paperId, required this.title});

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  List<QuestionData>? _questions;
  int _index = 0;
  int? _selected;
  bool _submitted = false;
  int _correctCount = 0;
  DateTime? _questionStart;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(repoProvider);
    final qs = await repo.getPaperQuestions(widget.paperId);
    setState(() {
      _questions = qs;
      _questionStart = DateTime.now();
    });
  }

  Future<void> _submit() async {
    if (_selected == null || _submitted) return;
    final q = _questions![_index];
    final isCorrect = _selected == q.answerIndex;
    final timeSpent =
        DateTime.now().difference(_questionStart ?? DateTime.now()).inMilliseconds;
    final repo = ref.read(repoProvider);
    await repo.insertAttempt(AttemptData(
      questionId: q.id!,
      paperId: widget.paperId,
      userAnswer: _selected!,
      isCorrect: isCorrect,
      timeSpentMs: timeSpent,
    ));
    setState(() {
      _submitted = true;
      if (isCorrect) _correctCount++;
    });
  }

  void _next() {
    if (_index + 1 >= _questions!.length) {
      setState(() => _index = _questions!.length);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _submitted = false;
      _questionStart = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    final qs = _questions;
    if (qs == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_index >= qs.length) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('完成！', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text('答对 $_correctCount / ${qs.length} 题'),
          ]),
        ),
      );
    }
    final q = qs[_index];
    return Scaffold(
      appBar: AppBar(title: Text('${widget.title}（${_index + 1}/${qs.length}）')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(q.stem, style: Theme.of(context).textTheme.titleMedium),
          for (final img in q.images) ...[
            const SizedBox(height: 8),
            Image.file(File(ImageStore.resolve(img)), height: 200, fit: BoxFit.contain),
          ],
          const SizedBox(height: 16),
          RadioGroup<int>(
            groupValue: _selected,
            onChanged: (v) {
              if (v != null) setState(() => _selected = v);
            },
            child: Column(children: [
              for (var i = 0; i < q.options.length; i++)
                RadioListTile<int>(
                  value: i,
                  enabled: !_submitted,
                  title: Text('${'ABCD'[i]}. ${q.options[i]}'),
                ),
            ]),
          ),
          if (_submitted) ...[
            const Divider(),
            Text(
              _selected == q.answerIndex ? '正确' : '错误，正确答案：${'ABCD'[q.answerIndex]}',
              style: TextStyle(
                color: _selected == q.answerIndex ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (q.explanation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('解析：${q.explanation}'),
            ],
          ],
        ]),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: _submitted
            ? FilledButton(
                onPressed: _next,
                child: Text(_index + 1 >= qs.length ? '查看结果' : '下一题'))
            : FilledButton(
                onPressed: _selected == null ? null : _submit,
                child: const Text('提交')),
      ),
    );
  }
}
