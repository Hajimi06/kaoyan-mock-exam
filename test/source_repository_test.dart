import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:mock_exam/src/data/database.dart';

void main() {
  test(
    'v11 migration preserves legacy records and creates source tables',
    () async {
      final executor = NativeDatabase.memory(
        setup: (raw) {
          raw.execute('PRAGMA user_version=11');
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
