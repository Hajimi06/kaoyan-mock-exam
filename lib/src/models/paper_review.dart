import 'dart:convert';

import 'models.dart';

enum PaperMode {
  exam('套卷模式'),
  drill('刷题模式');

  final String label;
  const PaperMode(this.label);
}

bool isWrittenQuestion(QuestionData q) =>
    q.type == kQuestionTypeBlank || q.type == kQuestionTypeAnswer;

Set<int> correctOptions(QuestionData q) => q.type == kQuestionTypeMultiple
    ? (jsonDecode(q.answerJson!) as List).cast<int>().toSet()
    : {q.answerIndex};

String optionLetters(Iterable<int> indices) => (indices.toList()..sort())
    .map((i) => String.fromCharCode(65 + i))
    .join('、');

String referenceAnswer(QuestionData q) => isWrittenQuestion(q)
    ? (jsonDecode(q.answerJson!) as List).join('；')
    : optionLetters(correctOptions(q));

int? parsePaperScore(String input, int maxPoints) {
  final text = input.trim();
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) return null;
  final parts = text.split('.');
  final whole = int.tryParse(parts.first);
  if (whole == null || whole > maxPoints) return null;
  final score =
      whole * 100 +
      (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
  return score <= maxPoints * 100 ? score : null;
}

String formatPaperScore(int score) {
  final fraction = score % 100;
  return fraction == 0
      ? '${score ~/ 100}'
      : '${score ~/ 100}.${fraction.toString().padLeft(2, '0').replaceFirst(RegExp(r'0$'), '')}';
}

class PaperResponse {
  final String written;
  final Set<int> selected;
  final int timeMs;

  const PaperResponse({
    this.written = '',
    this.selected = const {},
    this.timeMs = 0,
  });

  bool hasAnswer(QuestionData q) =>
      isWrittenQuestion(q) ? written.trim().isNotEmpty : selected.isNotEmpty;

  int automaticScore(QuestionData q) {
    final correct = correctOptions(q);
    return selected.length == correct.length && selected.containsAll(correct)
        ? q.points * 100
        : 0;
  }
}

class ReviewedPaperQuestion {
  final QuestionData question;
  final PaperResponse response;
  final int score;

  const ReviewedPaperQuestion(this.question, this.response, this.score);

  AttemptData attempt(int paperId) => AttemptData(
    questionId: question.id!,
    paperId: paperId,
    userAnswer: question.type == kQuestionTypeSingle
        ? response.selected.single
        : -1,
    userAnswerJson: isWrittenQuestion(question)
        ? jsonEncode([response.written])
        : question.type == kQuestionTypeMultiple
        ? jsonEncode(response.selected.toList()..sort())
        : null,
    gradingMethod: isWrittenQuestion(question) ? 'self' : 'automatic',
    isCorrect: score == question.points * 100,
    timeSpentMs: response.timeMs,
  );

  Map<String, Object?> toJson() => {
    'stem': question.stem,
    'options': question.options,
    'type': question.type,
    'answerIndex': question.answerIndex,
    'answerJson': question.answerJson,
    'explanation': question.explanation,
    'images': question.images,
    'points': question.points,
    'selected': response.selected.toList()..sort(),
    'written': response.written,
    'score': score,
  };

  factory ReviewedPaperQuestion.fromJson(Map<String, dynamic> json) =>
      ReviewedPaperQuestion(
        QuestionData(
          moduleId: 0,
          stem: json['stem'] as String,
          options: (json['options'] as List).cast<String>(),
          type: json['type'] as String,
          answerIndex: json['answerIndex'] as int,
          answerJson: json['answerJson'] as String?,
          explanation: json['explanation'] as String,
          images: (json['images'] as List).cast<String>(),
          paperPoints: json['points'] as int,
          source: '',
          difficulty: '',
        ),
        PaperResponse(
          written: json['written'] as String,
          selected: (json['selected'] as List).cast<int>().toSet(),
        ),
        json['score'] as int,
      );
}

class PaperArchiveSummary {
  final int id;
  final String title;
  final PaperMode mode;
  final DateTime createdAt;
  final int score, maxPoints;

  const PaperArchiveSummary({
    required this.id,
    required this.title,
    required this.mode,
    required this.createdAt,
    required this.score,
    required this.maxPoints,
  });
}
