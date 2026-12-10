import 'dart:io';

import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../models/paper_review.dart';
import '../models/models.dart';
import '../services/image_store.dart';

class PaperQuestionImages extends StatelessWidget {
  final List<String> images;
  const PaperQuestionImages(this.images, {super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final path in images)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Image.file(
            File(ImageStore.resolve(path)),
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const StudyNotice(text: '题目图片无法读取'),
          ),
        ),
    ],
  );
}

class PaperAnswerReview extends StatelessWidget {
  final QuestionData question;
  final PaperResponse response;

  const PaperAnswerReview({
    super.key,
    required this.question,
    required this.response,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      StudySection(
        title: '我的作答',
        child: StudyPanel(
          child: SelectableText(
            isWrittenQuestion(question)
                ? response.written
                : optionLetters(response.selected),
          ),
        ),
      ),
      StudySection(
        title: '参考答案',
        child: StudyPanel(child: SelectableText(referenceAnswer(question))),
      ),
      if (question.explanation.isNotEmpty)
        StudySection(
          title: '解析',
          child: StudyPanel(child: SelectableText(question.explanation)),
        ),
    ],
  );
}
