import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';

void main() {
  test('delete only the selected material in its own exam', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftGenerationRepository(db);
    final a = await repo.createExam('A');
    final b = await repo.createExam('B');
    final id = await repo.insertMaterial(a, '教材', '旧版');
    await repo.insertMaterial(a, '教材', '新版');
    await repo.insertMaterial(b, '教材', '其他配置');
    await expectLater(repo.deleteMaterial(b, id), throwsStateError);
    expect(await repo.getAllMaterialTexts(a), ['旧版', '新版']);
    await repo.deleteMaterial(a, id);
    expect(await repo.getAllMaterialTexts(a), ['新版']);
    expect(await repo.getAllMaterialTexts(b), ['其他配置']);
    expect(await repo.getMaterials(a), hasLength(1));
  });

  test(
    'materials are isolated, copied and deleted with their config',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftGenerationRepository(db);
      final a = await repo.createExam('A');
      final b = await repo.createExam('B');
      await repo.insertMaterial(a, 'A资料', 'A文本');
      await repo.insertMaterial(b, 'B资料', 'B文本');
      expect(await repo.getAllMaterialTexts(a), ['A文本']);
      expect(await repo.getAllMaterialTexts(b), ['B文本']);
      expect((await repo.getMaterials(b)).map((m) => m.title), ['B资料']);
      final copy = await repo.copyExam(a, 'A副本');
      expect(await repo.getAllMaterialTexts(copy), ['A文本']);
      await repo.insertMaterial(copy, '新增', '副本新文本');
      expect(await repo.getAllMaterialTexts(a), ['A文本']);
      await repo.deleteExam(a);
      expect(await repo.getAllMaterialTexts(a), isEmpty);
      expect(await repo.getAllMaterialTexts(b), ['B文本']);
      expect(await repo.getAllMaterialTexts(copy), ['A文本', '副本新文本']);
    },
  );

  test('v6 legacy materials stay unassigned until explicitly claimed', () async {
    final db = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (db) {
          db.execute(
            'CREATE TABLE material_docs (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'title TEXT NOT NULL, raw_text TEXT NOT NULL, parsed_status TEXT NOT NULL)',
          );
          db.execute(
            "INSERT INTO material_docs VALUES (1, '旧资料', '旧文本', 'raw')",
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
          db.execute('PRAGMA user_version = 6');
        },
      ),
    );
    addTearDown(db.close);
    final repo = DriftGenerationRepository(db);
    expect(await repo.getAllMaterialTexts(1), isEmpty);
    expect(await repo.getUnassignedMaterialCount(), 1);
    expect(await repo.getMaterials(1), isEmpty);
    // The migration preserves the original text without guessing ownership.
    expect((await db.select(db.materialDocs).get()).single.rawText, '旧文本');
  });

  test(
    'claim moves only unassigned materials and cannot leak to another config',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftGenerationRepository(db);
      final a = await repo.createExam('A');
      final b = await repo.createExam('B');
      await db
          .into(db.materialDocs)
          .insert(
            MaterialDocsCompanion.insert(
              title: '旧',
              rawText: '旧文本',
              parsedStatus: 'raw',
              examId: const Value(null),
            ),
          );
      await repo.insertMaterial(b, 'B', 'B文本');
      await repo.assignUnassignedMaterials(a);
      await repo.assignUnassignedMaterials(b);
      expect(await repo.getAllMaterialTexts(a), ['旧文本']);
      expect(await repo.getAllMaterialTexts(b), ['B文本']);
      expect(await repo.getUnassignedMaterialCount(), 0);
    },
  );
}
