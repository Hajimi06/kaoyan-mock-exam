import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'providers.dart';

class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({super.key});
  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  List<QuestionData>? _wrong;
  List<KpAccuracy>? _accuracy;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(repoProvider);
    final examId = ref.read(currentExamProvider);
    final wrong = await repo.getWrongQuestions();
    final acc = await repo.getKnowledgePointAccuracy(examId);
    setState(() {
      _wrong = wrong;
      _accuracy = acc;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('记录与分析'),
          bottom: const TabBar(tabs: [Tab(text: '错题本'), Tab(text: '薄弱点')]),
        ),
        body: TabBarView(children: [_buildWrong(), _buildAccuracy()]),
      ),
    );
  }

  Widget _buildWrong() {
    final wrong = _wrong;
    if (wrong == null) return const Center(child: CircularProgressIndicator());
    if (wrong.isEmpty) return const Center(child: Text('暂无错题'));
    return ListView.builder(
      itemCount: wrong.length,
      itemBuilder: (_, i) {
        final q = wrong[i];
        return Card(
          child: ListTile(
            title: Text(q.stem),
            subtitle: Text('正确答案：${q.options[q.answerIndex]}'),
          ),
        );
      },
    );
  }

  Widget _buildAccuracy() {
    final acc = _accuracy;
    if (acc == null) return const Center(child: CircularProgressIndicator());
    if (acc.isEmpty) return const Center(child: Text('暂无答题记录'));
    final sorted = [...acc]..sort((a, b) => a.accuracy.compareTo(b.accuracy));
    return ListView.builder(
      itemCount: sorted.length,
      itemBuilder: (_, i) {
        final a = sorted[i];
        final pct = (a.accuracy * 100).round();
        final color = a.accuracy < 0.6 ? Colors.red : Colors.green;
        return ListTile(
          title: Text(a.knowledgePointName),
          subtitle: Text('${a.correct}/${a.total} 题'),
          trailing: Text('$pct%',
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        );
      },
    );
  }
}
