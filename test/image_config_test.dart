import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';

void main() {
  test(
    'v7 migration keeps text settings and persists independent image settings',
    () async {
      final db = AppDatabase.forTesting(
        NativeDatabase.memory(
          setup: (db) {
            db.execute(
              'CREATE TABLE user_configs (id INTEGER PRIMARY KEY, api_key TEXT NOT NULL, endpoint TEXT NOT NULL, model TEXT NOT NULL)',
            );
            db.execute(
              "INSERT INTO user_configs VALUES (1,'old-key','https://e/v1','text')",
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
            db.execute('PRAGMA user_version = 7');
          },
        ),
      );
      addTearDown(db.close);
      final repo = DriftGenerationRepository(db);
      final old = await repo.getApiConfig();
      expect(old.apiKey, 'old-key');
      expect(old.supportsVision, false);
      expect(old.imageConfig.isConfigured, false);
      await repo.saveApiConfig(
        const ApiConfig(
          endpoint: 'https://v/v1',
          apiKey: 'vkey',
          model: 'vision',
          supportsVision: true,
          imageConfig: ImageApiConfig(
            endpoint: 'https://i/v1',
            apiKey: 'ikey',
            model: 'image',
          ),
        ),
      );
      final config = await repo.getApiConfig();
      expect(config.supportsVision, true);
      expect(config.imageConfig.apiKey, 'ikey');
      expect(config.imageConfig.model, 'image');
    },
  );
}
