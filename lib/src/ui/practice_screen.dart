import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/design_system.dart';
import '../models/models.dart';
import '../models/paper_review.dart';
import '../services/app_log.dart';
import 'paper_review_widgets.dart';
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
  final _responses = <int, PaperResponse>{};
  final _scores = <int, int>{};
  final _scoreInputs = <int, String>{};
  final _written = TextEditingController();
  PaperMode _mode = PaperMode.exam;
  int _index = 0;
  bool _reviewing = false;
  bool _revealed = false;
  bool _busy = false;
  bool _archived = false;
  bool _loadFailed = false;
  DateTime _started = DateTime.now();

  bool get _exam => _mode == PaperMode.exam;
  List<QuestionData> get _items => _questions!;
  QuestionData get _question => _items[_index];
  PaperResponse get _response => _responses[_index] ?? const PaperResponse();
  bool get _last => _index == _items.length - 1;
  bool get _graded => _scores.containsKey(_index);
  bool get _allAnswered => _items.indexed.every(
    (item) => _responses[item.$1]?.hasAnswer(item.$2) ?? false,
  );
  int? get _manualScore =>
      parsePaperScore(_scoreInputs[_index] ?? '', _question.points);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _written.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final questions = await ref
          .read(repoProvider)
          .getPaperQuestions(widget.paperId);
      if (!mounted) return;
      setState(() {
        _questions = questions;
        _loadFailed = false;
        _started = DateTime.now();
      });
    } catch (error, stack) {
      AppLog.record(
        AppLogEvent.practiceRead,
        level: AppLogLevel.error,
        error: error,
        stack: stack,
      );
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _updateResponse({String? written, Set<int>? selected}) {
    final previous = _response;
    setState(() {
      _responses[_index] = PaperResponse(
        written: written ?? previous.written,
        selected: selected ?? previous.selected,
        timeMs: previous.timeMs,
      );
    });
  }

  void _recordTime() {
    final previous = _response;
    if (!previous.hasAnswer(_question)) return;
    _responses[_index] = PaperResponse(
      written: previous.written,
      selected: previous.selected,
      timeMs:
          previous.timeMs + DateTime.now().difference(_started).inMilliseconds,
    );
  }

  void _goTo(int index) {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      if (!_reviewing && !_graded) _recordTime();
      _index = index;
      _written.text = _response.written;
      _revealed = false;
      _started = DateTime.now();
    });
  }

  Future<void> _switchMode(PaperMode mode) async {
    if (_busy || _reviewing || mode == _mode) return;
    if (_responses.isNotEmpty || _revealed) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('切换作答模式？'),
          content: const Text('切换后将从第一题重新开始。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('切换模式'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _mode = mode;
      _index = 0;
      _responses.clear();
      _scores.clear();
      _scoreInputs.clear();
      _written.clear();
      _revealed = false;
      _started = DateTime.now();
    });
  }

  void _submitExam() {
    if (!_allAnswered || _reviewing) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _recordTime();
      for (final (index, question) in _items.indexed) {
        if (!isWrittenQuestion(question)) {
          _scores[index] = _responses[index]!.automaticScore(question);
        }
      }
      _index = 0;
      _reviewing = true;
    });
  }

  Future<void> _gradeDrill() async {
    if (_busy || _graded || !_response.hasAnswer(_question)) return;
    final written = isWrittenQuestion(_question);
    if (written && !_revealed) {
      _recordTime();
      FocusScope.of(context).unfocus();
      setState(() => _revealed = true);
      return;
    }
    final score = written ? _manualScore : _response.automaticScore(_question);
    if (score == null) return;
    if (!written) _recordTime();
    setState(() => _busy = true);
    try {
      if (_last) {
        await _persistArchive(finalDrillScore: score);
      } else {
        await ref
            .read(repoProvider)
            .insertAttempt(
              ReviewedPaperQuestion(
                _question,
                _response,
                score,
              ).attempt(widget.paperId),
            );
      }
      if (mounted) setState(() => _scores[_index] = score);
    } catch (error, stack) {
      AppLog.record(
        _last ? AppLogEvent.archiveSaved : AppLogEvent.attemptSaved,
        level: AppLogLevel.error,
        error: error,
        stack: stack,
      );
      _notice(_last ? '批阅档案保存失败，请重试' : '答案保存失败，请重试');
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _started = DateTime.now();
        });
      }
    }
  }

  Future<void> _persistArchive({int? finalDrillScore}) async {
    await ref
        .read(paperArchiveProvider)
        .save(
          paperId: widget.paperId,
          title: widget.title,
          mode: _mode,
          questions: [
            for (final (index, question) in _items.indexed)
              ReviewedPaperQuestion(
                question,
                _responses[index]!,
                index == _index && finalDrillScore != null
                    ? finalDrillScore
                    : _scores[index]!,
              ),
          ],
        );
    AppLog.record(AppLogEvent.archiveSaved, count: _items.length);
  }

  Future<void> _archive() async {
    if (_busy || _scores.length != _items.length) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await _persistArchive();
      if (mounted) setState(() => _archived = true);
    } catch (error, stack) {
      AppLog.record(
        AppLogEvent.archiveSaved,
        level: AppLogLevel.error,
        error: error,
        stack: stack,
      );
      _notice('批阅档案保存失败，请重试');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _notice(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) =>
      PopScope(canPop: !_busy, child: _buildPage());

  Widget _buildPage() {
    if (_loadFailed) {
      return StudyPage(
        title: widget.title,
        children: [
          StudyStateView(
            title: '试卷读取失败',
            action: StudyButton(label: '重新读取', onPressed: _load),
          ),
        ],
      );
    }
    final questions = _questions;
    if (questions == null || questions.isEmpty) {
      return StudyPage(
        title: widget.title,
        children: [
          StudyStateView(
            title: questions == null ? '正在准备题目' : '这份试卷没有可作答的题目',
            loading: questions == null,
          ),
        ],
      );
    }
    if (_archived) {
      final score = _scores.values.fold(0, (sum, value) => sum + value);
      final full = _items.fold(0, (sum, question) => sum + question.points);
      return StudyPage(
        title: '批阅完成',
        bottomAction: StudyButton(
          label: '返回上一页',
          onPressed: () => Navigator.pop(context),
        ),
        children: [
          StudyHeader(
            eyebrow: _mode.label,
            title: widget.title,
            description: '档案已保存，可在「我的试卷 → 批阅档案」再次查看。',
          ),
          StudyPanel(child: Text('得分 ${formatPaperScore(score)} / $full 分')),
          Text(
            '满分题数 ${_items.indexed.where((item) => _scores[item.$1] == item.$2.points * 100).length} / ${_items.length} 题',
          ),
        ],
      );
    }
    final question = _question;
    final written = isWrittenQuestion(question);
    final showReview = _reviewing || _revealed || _graded;
    final scoreInput = _scoreInputs[_index];
    return StudyPage(
      key: ValueKey((_mode, _reviewing, _index)),
      title: _reviewing ? '整卷批阅' : '试卷作答',
      actions: [
        if (!_reviewing)
          PopupMenuButton<PaperMode>(
            tooltip: '切换作答模式',
            enabled: !_busy,
            onSelected: _switchMode,
            itemBuilder: (_) => [
              for (final mode in PaperMode.values)
                CheckedPopupMenuItem(
                  value: mode,
                  checked: _mode == mode,
                  child: Text(mode.label),
                ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_mode.label),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
      ],
      maxWidth: StudySpace.readingMax,
      bottomAction: _buildActions(written),
      children: [
        Text(widget.title),
        if (_reviewing)
          Text('已评阅 ${_scores.length} / ${_items.length} 题。填空和解答题请对照解析给分。'),
        if (_exam && !_reviewing)
          Text(
            '已答 ${_responses.entries.where((entry) => entry.value.hasAnswer(_items[entry.key])).length} / ${_items.length} 题，交卷后查看答案。',
          ),
        StudyPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  Text('第 ${_index + 1} / ${_items.length} 题'),
                  StudyStatus(label: question.type),
                  StudyStatus(label: '${question.points} 分'),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                question.stem,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              PaperQuestionImages(question.images),
              const SizedBox(height: 16),
              if (written && !showReview)
                StudyField(
                  controller: _written,
                  maxLines: 5,
                  enabled: !_busy,
                  onChanged: (value) => _updateResponse(written: value),
                  decoration: InputDecoration(
                    labelText: '我的作答',
                    helperText: question.type == kQuestionTypeBlank
                        ? '请按各空顺序填写'
                        : null,
                  ),
                ),
              for (final (index, option) in question.options.indexed)
                AnswerOption(
                  letter: optionLetters([index]),
                  text: option,
                  selected: _response.selected.contains(index),
                  result: !showReview
                      ? AnswerResult.none
                      : correctOptions(question).contains(index)
                      ? AnswerResult.correct
                      : _response.selected.contains(index)
                      ? AnswerResult.wrong
                      : AnswerResult.neutral,
                  onSelect: showReview || _busy
                      ? null
                      : () {
                          final selected = {..._response.selected};
                          if (question.type == kQuestionTypeSingle) {
                            selected
                              ..clear()
                              ..add(index);
                          } else if (!selected.add(index)) {
                            selected.remove(index);
                          }
                          _updateResponse(selected: selected);
                        },
                ),
            ],
          ),
        ),
        if (showReview) ...[
          if (!written)
            StudyNotice(
              text: _scores[_index] == 0 ? '回答错误' : '回答正确',
              tone: _scores[_index] == 0 ? StudyTone.danger : StudyTone.success,
            ),
          PaperAnswerReview(question: question, response: _response),
          if (written && (_reviewing || !_graded))
            StudyPanel(
              child: TextFormField(
                initialValue: scoreInput,
                enabled: !_busy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '本题得分',
                  helperText: '对照答案和解析填写，范围 0–${question.points} 分',
                  errorText: scoreInput != null && _manualScore == null
                      ? '请输入 0–${question.points} 分，最多两位小数'
                      : null,
                ),
                onChanged: (value) => setState(() {
                  _scoreInputs[_index] = value;
                  if (_reviewing) {
                    final score = _manualScore;
                    if (score == null) {
                      _scores.remove(_index);
                    } else {
                      _scores[_index] = score;
                    }
                  }
                }),
              ),
            )
          else
            Text(
              '本题得分 ${formatPaperScore(_scores[_index]!)} / ${question.points} 分',
            ),
        ],
      ],
    );
  }

  Widget _buildActions(bool written) {
    if (!_exam) {
      if (_graded) {
        return StudyButton(
          label: _last ? '查看结果' : '下一题',
          busy: _busy,
          onPressed: _busy
              ? null
              : _last
              ? () => setState(() => _archived = true)
              : () => _goTo(_index + 1),
        );
      }
      return StudyButton(
        label: written ? (_revealed ? '确认得分' : '查看参考答案') : '提交答案',
        busy: _busy,
        onPressed:
            _busy ||
                !_response.hasAnswer(_question) ||
                (_revealed && _manualScore == null)
            ? null
            : _gradeDrill,
      );
    }
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: [
        if (_index > 0)
          OutlinedButton(
            onPressed: _busy ? null : () => _goTo(_index - 1),
            child: const Text('上一题'),
          ),
        if (!_last)
          StudyButton(
            label: '下一题',
            onPressed: _busy ? null : () => _goTo(_index + 1),
          ),
        if (_last)
          StudyButton(
            label: _reviewing ? '完成批阅' : '提交整卷',
            busy: _busy,
            onPressed: _busy
                ? null
                : _reviewing
                ? (_scores.length == _items.length ? _archive : null)
                : (_allAnswered ? _submitExam : null),
          ),
      ],
    );
  }
}
