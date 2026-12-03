import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';

void main() {
  test(
    'unclassified file import needs no syllabus and stays in selected exam',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final examId = await db
          .into(db.exams)
          .insert(
            ExamsCompanion.insert(
              name: '考试',
              questionTypes: '[]',
              distribution: '{}',
              promptTemplate: '',
            ),
          );
      final repo = DriftGenerationRepository(db);
      for (final stem in ['甲', '乙']) {
        await repo.insertQuestion(
          QuestionData(
            moduleId: -examId,
            stem: stem,
            options: ['a', 'b'],
            answerIndex: 0,
            explanation: '',
            source: 'real',
            difficulty: 'medium',
          ),
        );
      }
      final modules = await repo.getModules(examId);
      expect(modules.single.name, '待分类');
      expect((await repo.getAllQuestions(examId)).length, 2);
    },
  );
}
