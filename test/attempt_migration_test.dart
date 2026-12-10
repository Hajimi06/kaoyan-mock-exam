import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';

void main() {
  test(
    'version 5 answers survive migration and new JSON answers persist',
    () async {
      final db = AppDatabase.forTesting(
        NativeDatabase.memory(
          setup: (db) {
            db.execute(
              'CREATE TABLE attempts (id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'question_id INTEGER NOT NULL, paper_id INTEGER, user_answer INTEGER NOT NULL, '
              'is_correct INTEGER NOT NULL, time_spent_ms INTEGER NOT NULL, created_at INTEGER NOT NULL)',
            );
            db.execute('INSERT INTO attempts VALUES (1, 1, NULL, 2, 1, 10, 1)');
            db.execute(
              'CREATE TABLE material_docs (id INTEGER PRIMARY KEY, title TEXT NOT NULL, raw_text TEXT NOT NULL, parsed_status TEXT NOT NULL)',
            );
            db.execute(
              'CREATE TABLE user_configs (id INTEGER PRIMARY KEY, api_key TEXT NOT NULL, endpoint TEXT NOT NULL, model TEXT NOT NULL)',
            );
            db.execute(
              'CREATE TABLE knowledge_points (id INTEGER PRIMARY KEY, chapter_id INTEGER NOT NULL, name TEXT NOT NULL, weight REAL NOT NULL)',
            );
            db.execute(
              'CREATE TABLE syllabus_items (id INTEGER PRIMARY KEY, knowledge_point_id INTEGER NOT NULL, requirement TEXT NOT NULL, content TEXT NOT NULL)',
            );
            db.execute(
              'CREATE TABLE questions (id INTEGER PRIMARY KEY, knowledge_point_id INTEGER)',
            );
            db.execute('CREATE TABLE paper_questions (id INTEGER PRIMARY KEY)');
            db.execute('PRAGMA user_version = 5');
          },
        ),
      );
      addTearDown(db.close);
      final old = (await db.select(db.attempts).get()).single;
      expect(old.userAnswer, 2);
      expect(old.userAnswerJson, isNull);
      expect(old.gradingMethod, 'automatic');
      await DriftGenerationRepository(db).insertAttempt(
        AttemptData(
          questionId: 2,
          userAnswer: -1,
          userAnswerJson: '["我的解答"]',
          gradingMethod: 'self',
          isCorrect: true,
          timeSpentMs: 20,
        ),
      );
      final rows = await db.select(db.attempts).get();
      expect(rows.last.userAnswerJson, '["我的解答"]');
      expect(rows.last.gradingMethod, 'self');
    },
  );
}
