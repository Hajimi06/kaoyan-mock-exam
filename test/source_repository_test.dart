import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/data/source_repository.dart';
import 'package:mock_exam/src/services/question_json.dart';

void main() {
  test('v16 migration retains existing source values and accepts partial rows', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory(setup: (raw) {
      raw.execute('PRAGMA user_version=16');
      raw.execute('CREATE TABLE questions(id INTEGER PRIMARY KEY)');
      raw.execute('INSERT INTO questions VALUES (1), (2)');
      raw.execute(
        'CREATE TABLE question_exam_sources (question_id INTEGER PRIMARY KEY '
        'REFERENCES questions(id) ON DELETE CASCADE, exam_code TEXT NOT NULL, '
        'year INTEGER NOT NULL, question_number INTEGER NOT NULL)',
      );
      raw.execute("INSERT INTO question_exam_sources VALUES (1, '408', 2025, 23)");
    }));
    addTearDown(db.close);
    await db.customStatement('INSERT INTO question_exam_sources(question_id,year) VALUES(2,2024)');
    final rows = await db.customSelect('SELECT * FROM question_exam_sources ORDER BY question_id').get();
    expect(rows.first.read<String>('exam_code'), '408');
    expect(rows.first.read<int>('year'), 2025);
    expect(rows.first.read<int>('question_number'), 23);
    expect(rows.last.readNullable<String>('exam_code'), isNull);
    expect(rows.last.read<int>('year'), 2024);
    expect(rows.last.readNullable<int>('question_number'), isNull);
  });

  test('pasted exam source is saved independently of the import file', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftGenerationRepository(db);
    final sources = SourceRepository(db);
    final exam = await repo.createExam('408 真题');
    const json = '{"questions":[{"type":"单选","stem":"题","options":["甲","乙"],'
        '"answer":0,"examCode":"408","questionNumber":23}]}';
    final question = parseQuestionsJson(json, -exam).single.copyWith(images: []);
    final id = await repo.insertQuestion(question);
    expect(await sources.describe(id), '考试代码：408\n原题号：23');
    final copied = await repo.copyExam(exam, '副本');
    final copiedQuestion = (await repo.getAllQuestions(copied)).single;
    expect(await sources.describe(copiedQuestion.id!), await sources.describe(id));
    await repo.deleteQuestion(id);
    expect(
      await db.customSelect('SELECT question_id FROM question_exam_sources').get(),
      hasLength(1),
    );
  });

  test(
    'v11 migration preserves legacy records and creates source tables',
    () async {
      final executor = NativeDatabase.memory(
        setup: (raw) {
          raw.execute('PRAGMA user_version=11');
          raw.execute('CREATE TABLE paper_questions (id INTEGER PRIMARY KEY)');
        raw.execute('CREATE TABLE modules(id INTEGER PRIMARY KEY, exam_id INTEGER)');
        raw.execute('CREATE TABLE chapters(id INTEGER PRIMARY KEY, module_id INTEGER)');
        raw.execute('CREATE TABLE knowledge_points(id INTEGER PRIMARY KEY, chapter_id INTEGER, name TEXT)');
          raw.execute('CREATE TABLE legacy_record (value TEXT)');
          raw.execute("INSERT INTO legacy_record VALUES ('keep')");
        },
      );
      final db = AppDatabase.forTesting(executor);
      addTearDown(db.close);
      expect(
        (await db.customSelect('SELECT value FROM legacy_record').getSingle())
            .read<String>('value'),
        'keep',
      );
      expect(
        await db.customSelect('SELECT * FROM question_sources').get(),
        isEmpty,
      );
      expect(
        await db.customSelect('SELECT * FROM question_exam_sources').get(),
        isEmpty,
      );
    },
  );

  test(
    'source schema supports source hash uniqueness and image metadata',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.customSelect('SELECT * FROM image_chunks').get();
      await db.customStatement(
        "INSERT INTO source_documents(file_name,file_path,file_hash,file_type) VALUES('a.zip','sources/a','abc','zip')",
      );
      expect(
        (await db.customSelect('SELECT * FROM source_documents').get()).length,
        1,
      );
      await expectLater(
        db.customStatement(
          "INSERT INTO source_documents(file_name,file_path,file_hash,file_type) VALUES('b.zip','sources/b','abc','zip')",
        ),
        throwsA(anything),
      );
    },
  );
}
