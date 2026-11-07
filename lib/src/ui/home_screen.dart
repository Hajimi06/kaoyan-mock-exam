import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/generation_service.dart';
import '../services/knowledge_tree_builder.dart';
import '../services/llm_client.dart';
import '../services/material_parser.dart';
import '../services/question_matcher.dart';
import '../services/weight_calculator.dart';
import 'analysis_screen.dart';
import 'config_screen.dart';
import 'knowledge_tree_screen.dart';
import 'practice_screen.dart';
import 'question_bank_screen.dart';
import 'providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _endpoint = TextEditingController(text: 'https://api.deepseek.com/v1');
  final _key = TextEditingController();
  final _model = TextEditingController(text: 'deepseek-chat');
  final _syllabus = TextEditingController();
  final _questions = TextEditingController();
  final _materials = TextEditingController();
  String _status = '';

  OpenAICompatibleClient _buildLlm() => OpenAICompatibleClient(
      endpoint: _endpoint.text, apiKey: _key.text, model: _model.text);

  Future<void> _import() async {
    setState(() => _status = '导入中…');
    _toast('开始导入…');
    final repo = ref.read(repoProvider);
    final llm = _buildLlm();
    final examId = ref.read(currentExamProvider);

    try {
      // 大纲 → 知识点树（已有则跳过，避免重复建树）
      final hasTree = (await repo.getModules(examId)).isNotEmpty;
      if (hasTree) {
        _toast('当前配置已有知识点树，跳过大纲导入');
      } else if (_syllabus.text.trim().isNotEmpty) {
        await KnowledgeTreeBuilder(llm: llm, repo: repo)
            .build(examId: examId, syllabusText: _syllabus.text);
        setState(() => _status = '知识点树完成，导入真题…');
      }

      // 真题 → 匹配（按题干去重）
      if (_questions.text.trim().isNotEmpty) {
        final existing = (await repo.getAllQuestions(examId)).map((q) => q.stem).toSet();
        final kps = await repo.getAllKnowledgePoints(examId);
        final modules = await repo.getModules(examId);
        final moduleId = modules.isNotEmpty ? modules.first.id : 1;
        final matcher = QuestionMatcher(llm: llm);
        final qs = parseQuestions(_questions.text, moduleId: moduleId);
        var added = 0;
        for (final q in qs) {
          if (existing.contains(q.stem)) continue;
          final qid = await repo.insertQuestion(q);
          if (kps.isNotEmpty) {
            final kpId = await matcher.match(question: q, knowledgePoints: kps);
            await repo.updateQuestionKnowledgePoint(qid, kpId);
          }
          added++;
        }
        _toast('导入真题 $added 道（跳过 ${qs.length - added} 道重复）');
      }

      // 参考资料
      if (_materials.text.trim().isNotEmpty) {
        await repo.insertMaterial('参考资料', _materials.text.trim());
      }

      // 频率 → 权重
      final counts = await repo.getQuestionCountsByKnowledgePoint(examId);
      final weights = computeWeights(counts);
      for (final e in weights.entries) {
        await repo.updateKnowledgePointWeight(e.key, e.value);
      }

      if (mounted) setState(() => _status = '导入完成');
      _toast('导入完成');
    } catch (e) {
      if (mounted) setState(() => _status = '失败：$e');
      _toast('失败：$e');
    }
  }

  Future<void> _generate() async {
    setState(() => _status = '生成中…');
    final repo = ref.read(repoProvider);
    final llm = _buildLlm();
    final examId = ref.read(currentExamProvider);

    try {
      final service = GenerationService(repo: repo, llm: llm);
      final title = '模拟卷 ${DateTime.now().millisecondsSinceEpoch}';
      final paperId = await service.generatePaper(examId: examId, title: title);
      final paperQs = await repo.getPaperQuestions(paperId);
      if (mounted) setState(() => _status = '完成，共 ${paperQs.length} 题');
      _toast('完成，共 ${paperQs.length} 题');
      if (mounted) {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => PracticeScreen(paperId: paperId, title: title),
        ));
      }
    } catch (e) {
      if (mounted) setState(() => _status = '失败：$e');
      _toast('失败：$e');
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final examName = ref.watch(currentExamNameProvider).value ?? '专业课模拟卷生成';
    return Scaffold(
      appBar: AppBar(
        title: Text(examName),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            tooltip: '配置管理',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ConfigScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.account_tree),
            tooltip: '知识体系',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const KnowledgeTreeScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.list),
            tooltip: '题库',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const QuestionBankScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.assessment),
            tooltip: '记录与分析',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AnalysisScreen())),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _endpoint, decoration: const InputDecoration(labelText: 'Endpoint')),
        TextField(controller: _key, decoration: const InputDecoration(labelText: 'API Key'), obscureText: true),
        TextField(controller: _model, decoration: const InputDecoration(labelText: 'Model')),
        const Divider(height: 32),
        TextField(controller: _syllabus, maxLines: 5, decoration: const InputDecoration(labelText: '大纲文本')),
        const SizedBox(height: 8),
        TextField(controller: _questions, maxLines: 8, decoration: const InputDecoration(labelText: '真题文本')),
        const SizedBox(height: 8),
        TextField(controller: _materials, maxLines: 5, decoration: const InputDecoration(labelText: '参考资料（可选）')),
        const SizedBox(height: 16),
        FilledButton(onPressed: _import, child: const Text('导入资料')),
        const SizedBox(height: 8),
        FilledButton(onPressed: _generate, child: const Text('生成模拟卷')),
        const SizedBox(height: 16),
        Text(_status),
      ]),
    );
  }
}
