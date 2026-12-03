import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../design_system/design_system.dart';
import 'providers.dart';

class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({super.key});
  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  List<QuestionData>? _wrong;
  List<KpAccuracy>? _accuracy;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(repoProvider),
          examId = ref.read(currentExamProvider);
      final wrong = await repo.getWrongQuestions();
      final current = (await repo.getAllQuestions(examId))
          .map((q) => q.id)
          .toSet();
      final accuracy = await repo.getKnowledgePointAccuracy(examId);
      if (!mounted) return;
      setState(() {
        _wrong = wrong.where((q) => current.contains(q.id)).toList();
        _accuracy = accuracy;
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = '记录读取失败，请重试。');
    }
  }

  void _view(QuestionData q) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => QuestionDetailScreen(question: q)),
  );
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: StudyScaffold(
      title: '学习复盘',
      tabs: const TabBar(
        tabs: [
          Tab(text: '错题回顾'),
          Tab(text: '知识点记录'),
        ],
      ),
      body: _error != null
          ? StudyStateView(
              title: _error!,
              action: StudyButton(label: '重新读取', onPressed: _load),
            )
          : _wrong == null
          ? const StudyStateView(title: '正在整理练习记录', loading: true)
          : TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    StudyHeader(
                      eyebrow: '回顾 · ${_wrong!.length} 道错题',
                      title: '错题回顾',
                      description: '回看题目与解析，梳理出错的原因。这里展示当前配置下的错题。',
                    ),
                    if (_wrong!.isEmpty)
                      const StudyStateView(
                        title: '暂无错题',
                        description: '完成练习后，在这里回顾需要巩固的题目。',
                        icon: Icons.task_alt,
                      ),
                    for (final q in _wrong!)
                      QuestionCard(
                        question: q,
                        answer: questionAnswerLabel(q),
                        onTap: () => _view(q),
                      ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const StudyHeader(
                      eyebrow: '发现 · 复习重点',
                      title: '知识点记录',
                      description: '正确率按作答次数计算。样本较少时，数据仅作复习参考。',
                    ),
                    if (_accuracy!.isEmpty)
                      const StudyStateView(
                        title: '还没有作答记录',
                        description: '完成一份试卷后，在这里查看知识点表现。',
                      ),
                    for (final a in ([
                      ..._accuracy!,
                    ]..sort((a, b) => a.accuracy.compareTo(b.accuracy))))
                      AccuracyRow(
                        name: a.knowledgePointName,
                        correct: a.correct,
                        total: a.total,
                      ),
                  ],
                ),
              ],
            ),
    ),
  );
}
