import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/design_system.dart';
import '../models/paper_review.dart';
import 'paper_review_widgets.dart';
import 'providers.dart';

class PaperArchiveScreen extends ConsumerStatefulWidget {
  final int examId;
  const PaperArchiveScreen({super.key, required this.examId});

  @override
  ConsumerState<PaperArchiveScreen> createState() => _PaperArchiveScreenState();
}

class _PaperArchiveScreenState extends ConsumerState<PaperArchiveScreen> {
  late Future<List<PaperArchiveSummary>> _archives;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _archives = _load();
  }

  Future<List<PaperArchiveSummary>> _load() =>
      ref.read(paperArchiveProvider).list(widget.examId);

  Future<void> _delete(PaperArchiveSummary archive) async {
    if (_deleting) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除批阅档案？'),
        content: Text('将删除「${archive.title}」的这份批阅档案。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除档案'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _deleting) return;
    setState(() => _deleting = true);
    try {
      await ref.read(paperArchiveProvider).delete(widget.examId, archive.id);
      if (mounted) setState(() => _archives = _load());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('档案删除失败，请重试')));
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  void _open(PaperArchiveSummary archive) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            _PaperArchiveDetail(archive: archive, examId: widget.examId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _archives,
    builder: (context, snapshot) {
      final archives = snapshot.data;
      return StudyPage(
        title: '批阅档案',
        children: [
          if (snapshot.hasError)
            StudyStateView(
              title: '批阅档案读取失败',
              action: StudyButton(
                label: '重新读取',
                onPressed: () => setState(() => _archives = _load()),
              ),
            )
          else if (snapshot.connectionState != ConnectionState.done)
            const StudyStateView(title: '正在读取档案', loading: true)
          else if (archives == null || archives.isEmpty)
            const StudyStateView(title: '还没有批阅档案')
          else
            for (final archive in archives)
              Card(
                child: ListTile(
                  title: Text(archive.title),
                  subtitle: Text(
                    '${archive.mode.label} · ${formatPaperScore(archive.score)} / ${archive.maxPoints} 分\n'
                    '${MaterialLocalizations.of(context).formatShortDate(archive.createdAt)} '
                    '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(archive.createdAt))}',
                  ),
                  onTap: _deleting ? null : () => _open(archive),
                  trailing: IconButton(
                    tooltip: '删除批阅档案',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _deleting ? null : () => _delete(archive),
                  ),
                ),
              ),
        ],
      );
    },
  );
}

class _PaperArchiveDetail extends ConsumerStatefulWidget {
  final PaperArchiveSummary archive;
  final int examId;
  const _PaperArchiveDetail({required this.archive, required this.examId});

  @override
  ConsumerState<_PaperArchiveDetail> createState() =>
      _PaperArchiveDetailState();
}

class _PaperArchiveDetailState extends ConsumerState<_PaperArchiveDetail> {
  late final Future<List<ReviewedPaperQuestion>> _questions;

  @override
  void initState() {
    super.initState();
    _questions = ref
        .read(paperArchiveProvider)
        .read(widget.examId, widget.archive.id);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _questions,
    builder: (context, snapshot) => StudyScaffold(
      title: '批阅详情',
      maxWidth: StudySpace.readingMax,
      body: snapshot.hasError
          ? const StudyStateView(title: '无法读取这份批阅档案')
          : !snapshot.hasData
          ? const StudyStateView(title: '正在读取作答', loading: true)
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: snapshot.data!.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return StudyHeader(
                    eyebrow: widget.archive.mode.label,
                    title: widget.archive.title,
                    description:
                        '得分 ${formatPaperScore(widget.archive.score)} / ${widget.archive.maxPoints} 分',
                  );
                }
                final item = snapshot.data![index - 1];
                final q = item.question;
                return Card(
                  child: ExpansionTile(
                    title: Text('第 $index 题 · ${q.type}'),
                    subtitle: Text(
                      '${formatPaperScore(item.score)} / ${q.points} 分',
                    ),
                    childrenPadding: const EdgeInsets.all(16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SelectableText(q.stem),
                      PaperQuestionImages(q.images),
                      for (final (i, option) in q.options.indexed)
                        Text('${optionLetters([i])}．$option'),
                      PaperAnswerReview(question: q, response: item.response),
                    ],
                  ),
                );
              },
            ),
    ),
  );
}
