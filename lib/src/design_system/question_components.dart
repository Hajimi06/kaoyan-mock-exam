import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/image_store.dart';
import 'components.dart';
import 'layout.dart';
import 'tokens.dart';

String questionAnswerLabel(QuestionData question) {
  if (question.type == kQuestionTypeSingle) {
    final i = question.answerIndex;
    return i >= 0 && i < question.options.length
        ? '${String.fromCharCode(65 + i)}. ${question.options[i]}'
        : '答案待核对';
  }
  try {
    final answers = jsonDecode(question.answerJson ?? '[]') as List;
    if (question.type == kQuestionTypeMultiple) {
      return answers
          .map(
            (i) => i is int && i >= 0 && i < question.options.length
                ? String.fromCharCode(65 + i)
                : '待核对',
          )
          .join('、');
    }
    return answers.map((a) => a.toString()).join('；');
  } catch (_) {
    return '答案待核对';
  }
}

String difficultyLabel(String difficulty) => switch (difficulty) {
  'easy' => '基础',
  'hard' => '进阶',
  'medium' => '标准',
  _ => difficulty,
};

class QuestionCard extends StatelessWidget {
  final QuestionData question;
  final VoidCallback? onTap, onDelete;
  final String? answer;
  const QuestionCard({
    super.key,
    required this.question,
    this.onTap,
    this.onDelete,
    this.answer,
  });
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      StudyStatus(
                        label: question.source == 'real' ? '真题' : 'AI 生成',
                        tone: question.source == 'real'
                            ? StudyTone.neutral
                            : StudyTone.info,
                      ),
                      StudyStatus(label: question.type),
                      StudyStatus(label: difficultyLabel(question.difficulty)),
                    ],
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    tooltip: '删除题目',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(question.stem, maxLines: 3, overflow: TextOverflow.ellipsis),
            if (answer != null) ...[
              const SizedBox(height: 12),
              Text(
                '正确答案：$answer',
                style: TextStyle(color: StudyColors.of(context).success),
              ),
            ],
            if (onTap != null) ...[
              const SizedBox(height: 12),
              Text(
                '查看题目与解析',
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class QuestionContent extends StatelessWidget {
  final QuestionData question;
  const QuestionContent({super.key, required this.question});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          StudyStatus(label: question.type),
          StudyStatus(label: question.source == 'real' ? '真题' : 'AI 生成'),
          StudyStatus(label: difficultyLabel(question.difficulty)),
        ],
      ),
      const SizedBox(height: 24),
      SelectableText(
        question.stem,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      for (final path in question.images) ...[
        const SizedBox(height: 16),
        Image.file(
          File(ImageStore.resolve(path)),
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const StudyNotice(
            text: '图片无法读取，请核对原资料。',
            tone: StudyTone.warning,
          ),
        ),
      ],
      const SizedBox(height: 24),
      for (var i = 0; i < question.options.length; i++)
        StudyPanel(
          child: Text('${String.fromCharCode(65 + i)}. ${question.options[i]}'),
        ),
      StudySection(
        title: '参考答案',
        child: SelectableText(questionAnswerLabel(question)),
      ),
      StudySection(
        title: '解析',
        child: SelectableText(
          question.explanation.isEmpty
              ? '暂无解析，请结合原资料核对。'
              : question.explanation,
        ),
      ),
    ],
  );
}

class QuestionDetailScreen extends StatelessWidget {
  final QuestionData question;
  const QuestionDetailScreen({super.key, required this.question});
  @override
  Widget build(BuildContext context) => StudyPage(
    title: '题目详情',
    children: [QuestionContent(question: question)],
  );
}
