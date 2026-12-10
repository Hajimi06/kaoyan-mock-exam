import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

class Exams extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get questionTypes => text()(); // JSON 数组
  TextColumn get distribution => text()(); // JSON 对象，可为 {}
  TextColumn get promptTemplate => text()();
}

class Modules extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get examId => integer().references(Exams, #id)();
  TextColumn get name => text()();
  IntColumn get orderIndex => integer()();
}

class Chapters extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get moduleId => integer().references(Modules, #id)();
  TextColumn get name => text()();
  IntColumn get orderIndex => integer()();
}

class KnowledgePoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get chapterId => integer().references(Chapters, #id)();
  TextColumn get name => text()();
  RealColumn get weight => real().withDefault(const Constant(1.0))();
}

class KpGroups extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get examId => integer().references(Exams, #id)();
  TextColumn get name => text()();
  IntColumn get fixedCount => integer()();
  IntColumn get orderIndex => integer()();
}

class KpGroupItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get groupId => integer().references(KpGroups, #id)();
  IntColumn get knowledgePointId =>
      integer().references(KnowledgePoints, #id)();
}

class SyllabusItems extends Table {
  RealColumn get weight => real().withDefault(const Constant(1.0))();
  IntColumn get id => integer().autoIncrement()();
  IntColumn get knowledgePointId =>
      integer().references(KnowledgePoints, #id)();
  TextColumn get requirement => text()();
  TextColumn get content => text()();
}

class Questions extends Table {
  IntColumn get syllabusItemId =>
      integer().nullable().references(SyllabusItems, #id)();
  IntColumn get id => integer().autoIncrement()();
  IntColumn get moduleId => integer().references(Modules, #id)();
  IntColumn get chapterId => integer().nullable().references(Chapters, #id)();
  IntColumn get knowledgePointId =>
      integer().nullable().references(KnowledgePoints, #id)();
  TextColumn get stem => text()();
  TextColumn get optionsJson => text()();
  IntColumn get answerIndex => integer()();
  TextColumn get explanation => text()();
  TextColumn get source => text()();
  TextColumn get difficulty => text()();
  TextColumn get type =>
      text().withDefault(const Constant('单选'))(); // 单选/多选/填空/解答
  TextColumn get answerJson =>
      text().nullable()(); // 多选=正确下标数组；填空/解答=各空/各小题答案数组
  TextColumn get imagesJson => text().nullable()(); // 题目配图的本地路径数组
  BoolColumn get hasFigure => boolean().withDefault(const Constant(false))();
}

class Papers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get examId => integer().references(Exams, #id)();
  TextColumn get title => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get status => text()();
}

class PaperQuestions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get paperId => integer().references(Papers, #id)();
  IntColumn get questionId => integer().references(Questions, #id)();
  IntColumn get orderIndex => integer()();
  IntColumn get points => integer().nullable()();
}

class Attempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get questionId => integer().references(Questions, #id)();
  IntColumn get paperId => integer().nullable().references(Papers, #id)();
  IntColumn get userAnswer => integer()();
  TextColumn get userAnswerJson => text().nullable()();
  TextColumn get gradingMethod =>
      text().withDefault(const Constant('automatic'))();
  BoolColumn get isCorrect => boolean()();
  IntColumn get timeSpentMs => integer()();
  DateTimeColumn get createdAt => dateTime()();
}

class MaterialDocs extends Table {
  IntColumn get examId => integer().nullable().references(Exams, #id)();
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get rawText => text()();
  TextColumn get parsedStatus => text()();
}

class UserConfigs extends Table {
  BoolColumn get supportsVision =>
      boolean().withDefault(const Constant(false))();
  TextColumn get imageConfigJson => text().withDefault(const Constant('{}'))();
  IntColumn get id => integer().autoIncrement()();
  TextColumn get apiKey => text()();
  TextColumn get endpoint => text()();
  TextColumn get model => text()();
}

@DriftDatabase(
  tables: [
    Exams,
    Modules,
    Chapters,
    KnowledgePoints,
    KpGroups,
    KpGroupItems,
    SyllabusItems,
    Questions,
    Papers,
    PaperQuestions,
    Attempts,
    MaterialDocs,
    UserConfigs,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'mock_exam'));
  AppDatabase.forTesting(super.e) : super();

  @override
  int get schemaVersion => 18;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createSources();
      await _knowledgeLinks();
      await _createOutline();
      await _requirementIndex();
      await _createPaperArchives();
      await _createQuestionExamSources();
      await _createAppLogs();
    },
    onUpgrade: (m, from, to) async {
      if (from < 12) await _createSources();
      // 增量迁移：只建新增的表，绝不动已有数据。
      if (from < 10) {
        await m.addColumn(syllabusItems, syllabusItems.weight);
        await m.addColumn(questions, questions.syllabusItemId);
        await customStatement(
          "INSERT INTO syllabus_items(knowledge_point_id,requirement,content,weight) SELECT k.id,'未标注',k.name,MAX(0,k.weight) FROM knowledge_points k WHERE NOT EXISTS(SELECT 1 FROM syllabus_items s WHERE s.knowledge_point_id=k.id)",
        );
        await customStatement(
          'UPDATE syllabus_items SET weight=(SELECT MAX(0,k.weight) FROM knowledge_points k WHERE k.id=syllabus_items.knowledge_point_id)/(SELECT COUNT(*) FROM syllabus_items s WHERE s.knowledge_point_id=syllabus_items.knowledge_point_id)',
        );
        await customStatement(
          'UPDATE questions SET syllabus_item_id=(SELECT MIN(s.id) FROM syllabus_items s WHERE s.knowledge_point_id=questions.knowledge_point_id) WHERE knowledge_point_id IS NOT NULL AND (SELECT COUNT(*) FROM syllabus_items s WHERE s.knowledge_point_id=questions.knowledge_point_id)=1',
        );
      }

      if (from < 9) await _createOutline();
      if (from < 8) {
        await m.addColumn(userConfigs, userConfigs.supportsVision);
        await m.addColumn(userConfigs, userConfigs.imageConfigJson);
      }
      if (from < 3) {
        await m.createTable(kpGroups);
        await m.createTable(kpGroupItems);
      }
      if (from < 4) {
        await m.addColumn(questions, questions.type);
        await m.addColumn(questions, questions.answerJson);
      }
      if (from < 7) {
        await m.addColumn(materialDocs, materialDocs.examId);
      }
      if (from < 6) {
        await m.addColumn(attempts, attempts.userAnswerJson);
        await m.addColumn(attempts, attempts.gradingMethod);
      }
      if (from < 5) {
        await m.addColumn(questions, questions.imagesJson);
      }
      if (from < 11) {
        await _oneRequirementPerPoint();
        await _requirementIndex();
      }
      if (from < 13) await _knowledgeLinks();
      if (from < 14) await m.addColumn(paperQuestions, paperQuestions.points);
      if (from < 15) await _createPaperArchives();
      if (from < 16) {
        await _createQuestionExamSources();
      } else if (from == 16) {
        await transaction(() async {
          await customStatement(
            'ALTER TABLE question_exam_sources RENAME TO question_exam_sources_v16',
          );
          await _createQuestionExamSources();
          await customStatement(
            'INSERT INTO question_exam_sources(question_id, exam_code, year, question_number) '
            'SELECT question_id, exam_code, year, question_number FROM question_exam_sources_v16',
          );
          await customStatement('DROP TABLE question_exam_sources_v16');
        });
      }
      if (from < 18) await _createAppLogs();
    },
  );
  Future<void> _createAppLogs() => customStatement(
    'CREATE TABLE IF NOT EXISTS app_logs ('
    'id INTEGER PRIMARY KEY AUTOINCREMENT, timestamp_ms INTEGER NOT NULL, '
    'level TEXT NOT NULL, event TEXT NOT NULL, details_json TEXT NOT NULL)',
  );
  Future<void> _createQuestionExamSources() => customStatement(
    'CREATE TABLE IF NOT EXISTS question_exam_sources ('
    'question_id INTEGER PRIMARY KEY REFERENCES questions(id) ON DELETE CASCADE, '
    'exam_code TEXT, year INTEGER, question_number INTEGER)',
  );
  Future<void> _createPaperArchives() async {
    await customStatement(
      'CREATE TABLE IF NOT EXISTS paper_archives ('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, exam_id INTEGER NOT NULL REFERENCES exams(id) ON DELETE CASCADE, '
      'title TEXT NOT NULL, mode TEXT NOT NULL, created_at INTEGER NOT NULL, '
      'score INTEGER NOT NULL, max_points INTEGER NOT NULL, questions_json TEXT NOT NULL)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS paper_archive_exam ON paper_archives(exam_id, id DESC)',
    );
  }
  Future<void> _knowledgeLinks() async {
    await customStatement(
      'CREATE TABLE IF NOT EXISTS question_knowledge_points(question_id INTEGER NOT NULL REFERENCES questions(id) ON DELETE CASCADE, knowledge_point_id INTEGER NOT NULL REFERENCES knowledge_points(id) ON DELETE CASCADE, PRIMARY KEY(question_id,knowledge_point_id))',
    );
    for (final operation in ['INSERT', 'UPDATE']) {
      final exclusion = operation == 'UPDATE' ? ' AND k.id != OLD.id' : '';
      await customStatement(
        "CREATE TRIGGER IF NOT EXISTS knowledge_unique_${operation.toLowerCase()} BEFORE $operation ON knowledge_points BEGIN SELECT RAISE(ABORT, '同一配置内知识点名称不能重复') WHERE EXISTS(SELECT 1 FROM knowledge_points k JOIN chapters c ON c.id=k.chapter_id JOIN modules m ON m.id=c.module_id WHERE trim(k.name)=trim(NEW.name) AND m.exam_id=(SELECT m2.exam_id FROM chapters c2 JOIN modules m2 ON m2.id=c2.module_id WHERE c2.id=NEW.chapter_id)$exclusion); END",
      );
    }
  }

  Future<void> _createSources() async {
    await customStatement(
      'CREATE TABLE IF NOT EXISTS source_documents (id INTEGER PRIMARY KEY AUTOINCREMENT, file_name TEXT NOT NULL, file_path TEXT NOT NULL, file_hash TEXT NOT NULL UNIQUE, file_type TEXT NOT NULL)',
    );
    await customStatement(
      'CREATE TABLE IF NOT EXISTS question_sources (question_id INTEGER PRIMARY KEY REFERENCES questions(id) ON DELETE CASCADE, source_doc_id INTEGER NOT NULL REFERENCES source_documents(id), original_number INTEGER, page_index INTEGER, region_json TEXT)',
    );
    await customStatement(
      'CREATE TABLE IF NOT EXISTS image_chunks (id INTEGER PRIMARY KEY AUTOINCREMENT, question_id INTEGER NOT NULL REFERENCES questions(id) ON DELETE CASCADE, path TEXT NOT NULL, description TEXT NOT NULL DEFAULT "", page_index INTEGER, region_json TEXT, knowledge_point_id INTEGER)',
    );
  }

  Future<void> _requirementIndex() => customStatement(
    'CREATE UNIQUE INDEX IF NOT EXISTS syllabus_items_one_per_point ON syllabus_items(knowledge_point_id)',
  );
  Future<void> _oneRequirementPerPoint() async {
    final points = await select(knowledgePoints).get();
    for (final point in points) {
      var items =
          await (select(syllabusItems)
                ..where((s) => s.knowledgePointId.equals(point.id))
                ..orderBy([(s) => OrderingTerm.asc(s.id)]))
              .get();
      if (items.isEmpty) {
        await into(syllabusItems).insert(
          SyllabusItemsCompanion.insert(
            knowledgePointId: point.id,
            requirement: '未标注',
            content: point.name,
            weight: Value(
              point.weight.isFinite && point.weight >= 0 ? point.weight : 1,
            ),
          ),
        );
        items = await (select(
          syllabusItems,
        )..where((s) => s.knowledgePointId.equals(point.id))).get();
      }
      final placements = await customSelect(
        "SELECT * FROM outline_entries WHERE kind='knowledge' AND entity_id=?",
        variables: [Variable(point.id)],
      ).get();
      final placement = placements.firstOrNull;
      if (items.length > 1) {
        await (update(questions)..where(
              (q) =>
                  q.knowledgePointId.equals(point.id) &
                  q.syllabusItemId.isNull(),
            ))
            .write(const QuestionsCompanion(knowledgePointId: Value(null)));
        if (placement != null) {
          await customUpdate(
            'UPDATE outline_entries SET order_index=order_index+? WHERE exam_id=? AND parent_id IS ? AND order_index>?',
            variables: [
              Variable(items.length - 1),
              Variable(placement.read<int>('exam_id')),
              Variable(placement.readNullable<int>('parent_id')),
              Variable(placement.read<int>('order_index')),
            ],
          );
        }
      }
      final memberships = await (select(
        kpGroupItems,
      )..where((g) => g.knowledgePointId.equals(point.id))).get();
      for (var i = 0; i < items.length; i++) {
        final item = items[i];
        final int kpId;
        if (i == 0) {
          kpId = point.id;
          await (update(knowledgePoints)..where((k) => k.id.equals(kpId)))
              .write(KnowledgePointsCompanion(name: Value(item.content)));
        } else {
          kpId = await into(knowledgePoints).insert(
            KnowledgePointsCompanion.insert(
              chapterId: point.chapterId,
              name: item.content,
            ),
          );
          await (update(syllabusItems)..where((s) => s.id.equals(item.id)))
              .write(SyllabusItemsCompanion(knowledgePointId: Value(kpId)));
          for (final group in memberships) {
            await into(kpGroupItems).insert(
              KpGroupItemsCompanion.insert(
                groupId: group.groupId,
                knowledgePointId: kpId,
              ),
            );
          }
          if (placement != null) {
            await customInsert(
              "INSERT INTO outline_entries(exam_id,parent_id,kind,entity_id,order_index) VALUES(?,?,'knowledge',?,?)",
              variables: [
                Variable(placement.read<int>('exam_id')),
                Variable(placement.readNullable<int>('parent_id')),
                Variable(kpId),
                Variable(placement.read<int>('order_index') + i),
              ],
            );
          }
        }
        await (update(questions)
              ..where((q) => q.syllabusItemId.equals(item.id)))
            .write(QuestionsCompanion(knowledgePointId: Value(kpId)));
      }
      if (items.length == 1) {
        await (update(questions)..where(
              (q) =>
                  q.knowledgePointId.equals(point.id) &
                  q.syllabusItemId.isNull(),
            ))
            .write(QuestionsCompanion(syllabusItemId: Value(items.single.id)));
      }
    }
  }

  Future<void> _createOutline() => customStatement(
    'CREATE TABLE outline_entries ('
    'id INTEGER PRIMARY KEY AUTOINCREMENT, exam_id INTEGER NOT NULL REFERENCES exams(id), '
    'parent_id INTEGER REFERENCES outline_entries(id), kind TEXT NOT NULL, entity_id INTEGER NOT NULL, '
    'order_index INTEGER NOT NULL, compat_chapter_id INTEGER, UNIQUE(kind, entity_id))',
  );
}
