import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../data/generation_repository.dart';
import 'paper_points_screen.dart';
import 'paper_archive_screen.dart';
import '../design_system/design_system.dart';
import 'practice_screen.dart';
import 'providers.dart';
import 'workspace_data.dart';

class GeneratedScreen extends ConsumerStatefulWidget {
  const GeneratedScreen({super.key});
  @override
  ConsumerState<GeneratedScreen> createState() => _GeneratedScreenState();
}

class _GeneratedScreenState extends ConsumerState<GeneratedScreen> {
  List<PaperData> _papers = [];
  List<QuestionData> _questions = [];
  Map<int, List<QuestionData>> _paperQuestions = {};
  bool _loading = true;
  bool _deleting = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(repoProvider);
      final examId = ref.read(currentExamProvider);
      final papers = (await repo.getPapers(examId))
          .where((paper) => paper.status != 'cancelled_empty')
          .toList();
      final questions = await repo.getAllQuestions(examId);
      final paperQuestions = <int, List<QuestionData>>{};
      for (final p in papers) {
        paperQuestions[p.id!] = await repo.getPaperQuestions(p.id!);
      }
      if (!mounted) return;
      setState(() {
        _papers = papers;
        _questions = questions.where((q) => q.source == 'generated').toList();
        _paperQuestions = paperQuestions;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '试卷读取失败，请重试。';
        });
      }
    }
  }

  Future<void> _deletePaper(PaperData paper) async {
    if (_deleting || paper.status == 'generating') return;
    final repo = ref.read(repoProvider);
    if (repo is! DriftGenerationRepository) return;
    final examId = ref.read(currentExamProvider);
    setState(() => _deleting = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => StudyDialog(
          title: const Text('删除试卷？'),
          content: Text('将删除「${paper.title}」。生成题库、学习记录和批阅档案会保留。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
            StudyButton(
              label: '确认删除',
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      );
      if (!mounted ||
          confirmed != true ||
          ref.read(currentExamProvider) != examId) {
        return;
      }
      await repo.deletePaper(examId, paper.id!);
      if (!mounted) return;
      ref.invalidate(workspaceDataProvider);
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('试卷删除失败，请重试')));
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _editPoints(PaperData paper) async {
    final repo = ref.read(repoProvider) as DriftGenerationRepository;
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PaperPointsScreen(
          title: paper.title,
          questions: _paperQuestions[paper.id]!,
          onSave: (points) async {
            await repo.updateAnswerPoints(paper.id!, points);
            if (mounted) await _load();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: StudyScaffold(
      title: '我的试卷',
      actions: [
        TextButton.icon(
          onPressed: () {
            final examId = ref.read(currentExamProvider);
            Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => PaperArchiveScreen(examId: examId),
              ),
            );
          },
          icon: const Icon(Icons.archive_outlined),
          label: const Text('批阅档案'),
        ),
      ],
      tabs: const TabBar(
        tabs: [
          Tab(text: '模拟试卷'),
          Tab(text: '生成题库'),
        ],
      ),
      body: _loading
          ? const StudyStateView(title: '正在读取试卷', loading: true)
          : _error != null
          ? StudyStateView(
              title: _error!,
              action: StudyButton(label: '重新读取', onPressed: _load),
            )
          : TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    StudyHeader(
                      eyebrow: '练习 · ${_papers.length} 份试卷',
                      title: '模拟试卷',
                      description: '打开模拟试卷，逐题作答并查看解析。题量以实际生成结果为准。',
                    ),
                    if (_papers.isEmpty)
                      const StudyStateView(
                        title: '还没有模拟试卷',
                        description: '回到工作台，选择范围并生成第一份试卷。',
                        icon: Icons.description_outlined,
                      ),
                    for (final p in _papers) ...[
                      StudyActionCard(
                        icon: Icons.description_outlined,
                        title: p.title,
                        trailing:
                            p.status == 'generating' ||
                                ref.read(repoProvider)
                                    is! DriftGenerationRepository
                            ? null
                            : IconButton(
                                tooltip: '删除试卷',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: _deleting
                                    ? null
                                    : () => _deletePaper(p),
                              ),
                        description:
                            '${_paperQuestions[p.id]?.length ?? 0} 题 · ${_paperQuestions[p.id]?.fold(0, (sum, question) => sum + question.points) ?? 0} 分 · ${p.createdAt == null ? '创建时间未记录' : p.createdAt!.toLocal().toString().substring(0, 16)}${switch (p.status) {
                              'generating' => ' · 生成未完成',
                              'cancelled' => ' · 已取消生成',
                              _ => '',
                            }}',
                        onTap:
                            _deleting ||
                                (_paperQuestions[p.id]?.isEmpty ?? true) ||
                                p.status == 'generating'
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PracticeScreen(
                                    paperId: p.id!,
                                    title: p.title,
                                  ),
                                ),
                              ),
                      ),
                      if (p.status != 'generating' &&
                          (_paperQuestions[p.id]?.any(
                                (q) => q.type == kQuestionTypeAnswer,
                              ) ??
                              false) &&
                          ref.read(repoProvider) is DriftGenerationRepository)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: _deleting ? null : () => _editPoints(p),
                            child: const Text('设置解答题分值'),
                          ),
                        ),
                    ],
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    StudyHeader(
                      eyebrow: '积累 · ${_questions.length} 道题',
                      title: '生成题库',
                      description: 'AI 生成内容请结合大纲与参考资料核对。',
                    ),
                    if (_questions.isEmpty)
                      const StudyStateView(
                        title: '还没有生成题',
                        description: '生成的模拟题将保存在这里。',
                      ),
                    for (final q in _questions)
                      QuestionCard(
                        question: q,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuestionDetailScreen(question: q),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
    ),
  );
}
