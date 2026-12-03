import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/image_store.dart';
import 'providers.dart';
import '../design_system/design_system.dart';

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
  final Set<int> _multiple = {};
  final _written = TextEditingController();
  bool _revealed = false;
  bool _lastCorrect = false;
  bool get _isWritten =>
      _questions != null &&
      _index < _questions!.length &&
      [_questions![_index].type]
          .any((t) => t == kQuestionTypeBlank || t == kQuestionTypeAnswer);
  bool get _hasAnswer => _isWritten
      ? _written.text.trim().isNotEmpty
      : _questions![_index].type == kQuestionTypeMultiple
      ? _multiple.isNotEmpty
      : _selected != null;
  Set<int> _correctOptions(QuestionData q) => q.type == kQuestionTypeMultiple
      ? (jsonDecode(q.answerJson!) as List).cast<int>().toSet()
      : {q.answerIndex};
  String _answerText(QuestionData q) =>
      q.type == kQuestionTypeSingle || q.type == kQuestionTypeMultiple
      ? (_correctOptions(
          q,
        ).toList()..sort()).map((i) => String.fromCharCode(65 + i)).join('、')
      : (jsonDecode(q.answerJson!) as List).join('；');
  @override
  void dispose() {
    _written.dispose();
    super.dispose();
  }

  bool _submitted = false;
  bool _submitting = false;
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
    if (!mounted) return;
    setState(() {
      _questions = qs;
      _questionStart = DateTime.now();
    });
  }

  Future<void> _submit({bool? selfCorrect}) async {
    if (!_hasAnswer || _submitted || _submitting) return;
    if (_isWritten && selfCorrect == null) {
      setState(() => _revealed = true);
      return;
    }
    setState(() => _submitting = true);
    final q = _questions![_index];
    final correct = _correctOptionsForGrading(q);
    final isCorrect =
        selfCorrect ??
        (q.type == kQuestionTypeMultiple
            ? _multiple.length == correct.length &&
                  _multiple.containsAll(correct)
            : _selected == q.answerIndex);
    final timeSpent = DateTime.now()
        .difference(_questionStart ?? DateTime.now())
        .inMilliseconds;
    final repo = ref.read(repoProvider);
    try {
      await repo.insertAttempt(
        AttemptData(
          questionId: q.id!,
          paperId: widget.paperId,
          userAnswer: _selected ?? -1,
          userAnswerJson: q.type == kQuestionTypeSingle
              ? null
              : jsonEncode(
                  _isWritten
                      ? [_written.text.trim()]
                      : (_multiple.toList()..sort()),
                ),
          gradingMethod: _isWritten ? 'self' : 'automatic',
          isCorrect: isCorrect,
          timeSpentMs: timeSpent,
        ),
      );
      if (!mounted) return;
      setState(() {
        _submitted = true;
        _lastCorrect = isCorrect;
        if (isCorrect) _correctCount++;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('答案保存失败，请重试')));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Set<int> _correctOptionsForGrading(QuestionData q) =>
      _isWritten ? <int>{} : _correctOptions(q);

  void _next() {
    if (_index + 1 >= _questions!.length) {
      setState(() => _index = _questions!.length);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _multiple.clear();
      _written.clear();
      _revealed = false;
      _submitted = false;
      _questionStart = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    final qs = _questions;
    if (qs == null) {
      return StudyPage(
        title: widget.title,
        children: const [StudyStateView(title: '正在准备题目', loading: true)],
      );
    }
    if (qs.isEmpty) {
      return StudyPage(
        title: widget.title,
        children: const [
          StudyStateView(
            title: '这份试卷还没有可作答的题目',
            description: '请返回工作台，检查知识点范围后重新生成。',
          ),
        ],
      );
    }
    if (_index >= qs.length) {
      return StudyPage(
        title: '本轮练习完成',
        bottomAction: StudyButton(
          label: '返回上一页',
          onPressed: () => Navigator.pop(context),
        ),
        children: [
          const StudyHeader(
            eyebrow: '练习 · 已完成',
            title: '本轮练习已完成',
            description: '回看解析，关注不确定的知识点，再安排下一轮练习。',
          ),
          StudyPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                Text(
                  '答对 $_correctCount / ${qs.length} 题',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: _correctCount / qs.length,
                  minHeight: 8,
                ),
                const SizedBox(height: 16),
                const Text('本轮逐题作答已记录，可在学习复盘中查看。'),
              ],
            ),
          ),
        ],
      );
    }
    final q = qs[_index];
    return StudyPage(
      key: ValueKey(_index),
      title: '逐题练习',
      maxWidth: StudySpace.readingMax + StudySpace.progressWidth + 44,
      aside: _progress(qs),
      bottomAction: _submitted
          ? StudyButton(
              label: _index + 1 >= qs.length ? '查看结果' : '下一题',
              onPressed: _next,
            )
          : _revealed && _isWritten
          ? null
          : StudyButton(
              label: _isWritten ? '查看参考答案' : '提交答案',
              busy: _submitting,
              onPressed: !_hasAnswer ? null : () => _submit(),
            ),
      children: [
        Text(
          widget.title,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        StudyPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '第 ${_index + 1} / ${qs.length} 题',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  StudyStatus(label: q.type),
                  StudyStatus(label: difficultyLabel(q.difficulty)),
                ],
              ),
              const SizedBox(height: 24),
              Text(q.stem, style: Theme.of(context).textTheme.titleMedium),
              for (final img in q.images) ...[
                const SizedBox(height: 16),
                Image.file(
                  File(ImageStore.resolve(img)),
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const StudyNotice(
                    text: '题目图片无法读取，请核对原资料。',
                    tone: StudyTone.warning,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              if (_isWritten)
                StudyField(
                  controller: _written,
                  maxLines: 5,
                  enabled: !_revealed && !_submitting && !_submitted,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: '我的作答',
                    helperText: q.type == kQuestionTypeBlank
                        ? '按各空顺序填写答案'
                        : '填写解题过程或答案',
                  ),
                ),
              if (q.type == kQuestionTypeMultiple)
                const Text('多选题：请选择全部正确选项，漏选或错选均记为错误。'),
              for (var i = 0; i < q.options.length; i++)
                AnswerOption(
                  letter: String.fromCharCode(65 + i),
                  text: q.options[i],
                  selected: q.type == kQuestionTypeMultiple
                      ? _multiple.contains(i)
                      : _selected == i,
                  result: !_submitted
                      ? AnswerResult.none
                      : _correctOptions(q).contains(i)
                      ? AnswerResult.correct
                      : (q.type == kQuestionTypeMultiple
                            ? _multiple.contains(i)
                            : _selected == i)
                      ? AnswerResult.wrong
                      : AnswerResult.neutral,
                  onSelect: _submitted || _submitting
                      ? null
                      : () => setState(() {
                          if (q.type == kQuestionTypeMultiple) {
                            if (!_multiple.add(i)) _multiple.remove(i);
                          } else {
                            _selected = i;
                          }
                        }),
                ),
              const SizedBox(height: 8),
              Text(
                q.source == 'real' ? '来源：真题' : '来源：AI 生成',
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (_revealed && _isWritten && !_submitted) ...[
          const SizedBox(height: 12),
          StudySection(
            title: '参考答案',
            child: StudyPanel(child: Text(_answerText(q))),
          ),
          if (q.explanation.isNotEmpty)
            StudySection(
              title: '解析',
              child: StudyPanel(child: Text(q.explanation)),
            ),
          const StudyNotice(text: '请对照参考答案自评，结果将记入本轮练习和学习复盘。'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              StudyButton(
                label: '自评：答错',
                busy: _submitting,
                onPressed: _submitting
                    ? null
                    : () => _submit(selfCorrect: false),
              ),
              StudyButton(
                label: '自评：答对',
                busy: _submitting,
                onPressed: _submitting
                    ? null
                    : () => _submit(selfCorrect: true),
              ),
            ],
          ),
        ],
        if (_submitted) ...[
          const SizedBox(height: 12),
          StudyNotice(
            text: _isWritten
                ? '自评结果：${_lastCorrect ? '答对' : '答错'}；参考答案：${_answerText(q)}'
                : _lastCorrect
                ? '回答正确'
                : '正确答案：${_answerText(q)}',
            tone: _lastCorrect ? StudyTone.success : StudyTone.danger,
          ),
          const SizedBox(height: 20),
          if (q.explanation.isNotEmpty)
            StudySection(
              title: '解析',
              child: StudyPanel(child: Text(q.explanation)),
            ),
        ],
      ],
    );
  }

  Widget _progress(List<QuestionData> questions) {
    final completed = (_index + (_submitted ? 1 : 0)).clamp(
      0,
      questions.length,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudyPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('本轮练习', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              Text(
                '$completed / ${questions.length}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: completed / questions.length,
                minHeight: 5,
              ),
              const SizedBox(height: 12),
              StudySummaryLine(label: '已提交', value: '$completed 题'),
              StudySummaryLine(label: '答对', value: '$_correctCount 题'),
              StudySummaryLine(
                label: '待答',
                value: '${questions.length - completed} 题',
              ),
            ],
          ),
        ),
        StudyPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('当前题目', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              StudySummaryLine(label: '题号', value: '${_index + 1}'),
              StudySummaryLine(
                label: '状态',
                value: _submitting
                    ? '保存中'
                    : _submitted
                    ? '已提交'
                    : !_hasAnswer
                    ? '未作答'
                    : '已选未提交',
              ),
              const SizedBox(height: 12),
              Text(
                '按顺序逐题练习，提交后查看答案与解析。',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
