import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../design_system/design_system.dart';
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
  Map<int, int> _counts = {};
  bool _loading = true;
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
      final papers = await repo.getPapers(examId);
      final questions = await repo.getAllQuestions(examId);
      final counts = <int, int>{};
      for (final p in papers) {
        counts[p.id!] = (await repo.getPaperQuestions(p.id!)).length;
      }
      if (!mounted) return;
      setState(() {
        _papers = papers;
        _questions = questions.where((q) => q.source == 'generated').toList();
        _counts = counts;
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

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: StudyScaffold(
      title: '我的试卷',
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
                    for (final p in _papers)
                      StudyActionCard(
                        icon: Icons.description_outlined,
                        title: p.title,
                        description:
                            '${_counts[p.id] ?? 0} 题 · ${p.createdAt == null ? '创建时间未记录' : p.createdAt!.toLocal().toString().substring(0, 16)}${p.status == 'generating' ? ' · 生成未完成' : ''}',
                        onTap:
                            (_counts[p.id] ?? 0) == 0 ||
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
