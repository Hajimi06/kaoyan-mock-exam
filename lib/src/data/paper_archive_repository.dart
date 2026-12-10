import 'dart:convert';

import 'package:drift/drift.dart';

import '../models/paper_review.dart';
import 'database.dart';
import 'generation_repository.dart';

class PaperArchiveRepository {
  final AppDatabase db;
  const PaperArchiveRepository(this.db);

  Future<void> save({
    required int paperId,
    required String title,
    required PaperMode mode,
    required List<ReviewedPaperQuestion> questions,
  }) => db.transaction(() async {
    if (questions.isEmpty ||
        questions.any(
          (item) =>
              !item.response.hasAnswer(item.question) ||
              item.score < 0 ||
              item.score > item.question.points * 100,
        )) {
      throw ArgumentError('批阅未完成或分值无效');
    }
    final paper = await (db.select(
      db.papers,
    )..where((row) => row.id.equals(paperId))).getSingle();
    await db.customInsert(
      'INSERT INTO paper_archives(exam_id,title,mode,created_at,score,max_points,questions_json) '
      'VALUES(?,?,?,?,?,?,?)',
      variables: [
        Variable(paper.examId),
        Variable(title),
        Variable(mode.name),
        Variable(DateTime.now().millisecondsSinceEpoch),
        Variable(questions.fold<int>(0, (sum, item) => sum + item.score)),
        Variable(
          questions.fold<int>(0, (sum, item) => sum + item.question.points),
        ),
        Variable(
          jsonEncode(questions.map((question) => question.toJson()).toList()),
        ),
      ],
    );
    final repo = DriftGenerationRepository(db);
    final attempts = mode == PaperMode.exam ? questions : [questions.last];
    for (final item in attempts) {
      await repo.insertAttempt(item.attempt(paperId));
    }
  });

  Future<List<PaperArchiveSummary>> list(int examId) async {
    final rows = await db
        .customSelect(
          'SELECT id,title,mode,created_at,score,max_points FROM paper_archives '
          'WHERE exam_id=? ORDER BY id DESC',
          variables: [Variable(examId)],
        )
        .get();
    return [
      for (final row in rows)
        PaperArchiveSummary(
          id: row.read<int>('id'),
          title: row.read<String>('title'),
          mode: PaperMode.values.byName(row.read<String>('mode')),
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row.read<int>('created_at'),
          ),
          score: row.read<int>('score'),
          maxPoints: row.read<int>('max_points'),
        ),
    ];
  }

  Future<List<ReviewedPaperQuestion>> read(int examId, int id) async {
    final row = await db
        .customSelect(
          'SELECT questions_json FROM paper_archives WHERE exam_id=? AND id=?',
          variables: [Variable(examId), Variable(id)],
        )
        .getSingle();
    final questions = jsonDecode(row.read<String>('questions_json')) as List;
    return [
      for (final item in questions)
        ReviewedPaperQuestion.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<void> delete(int examId, int id) async {
    await db.customUpdate(
      'DELETE FROM paper_archives WHERE exam_id=? AND id=?',
      variables: [Variable(examId), Variable(id)],
    );
  }
}
