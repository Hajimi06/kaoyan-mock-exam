import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

class Exams extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get questionTypes => text()();   // JSON 数组
  TextColumn get distribution => text()();    // JSON 对象，可为 {}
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
  IntColumn get knowledgePointId => integer().references(KnowledgePoints, #id)();
}

class SyllabusItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get knowledgePointId => integer().references(KnowledgePoints, #id)();
  TextColumn get requirement => text()();
  TextColumn get content => text()();
}

class Questions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get moduleId => integer().references(Modules, #id)();
  IntColumn get chapterId => integer().nullable().references(Chapters, #id)();
  IntColumn get knowledgePointId => integer().nullable().references(KnowledgePoints, #id)();
  TextColumn get stem => text()();
  TextColumn get optionsJson => text()();
  IntColumn get answerIndex => integer()();
  TextColumn get explanation => text()();
  TextColumn get source => text()();
  TextColumn get difficulty => text()();
  TextColumn get type => text().withDefault(const Constant('单选'))(); // 单选/多选/填空/解答
  TextColumn get answerJson => text().nullable()(); // 多选=正确下标数组；填空/解答=各空/各小题答案数组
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
}

class Attempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get questionId => integer().references(Questions, #id)();
  IntColumn get paperId => integer().nullable().references(Papers, #id)();
  IntColumn get userAnswer => integer()();
  BoolColumn get isCorrect => boolean()();
  IntColumn get timeSpentMs => integer()();
  DateTimeColumn get createdAt => dateTime()();
}

class MaterialDocs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get rawText => text()();
  TextColumn get parsedStatus => text()();
}

class UserConfigs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get apiKey => text()();
  TextColumn get endpoint => text()();
  TextColumn get model => text()();
}

@DriftDatabase(tables: [
  Exams, Modules, Chapters, KnowledgePoints, KpGroups, KpGroupItems, SyllabusItems,
  Questions, Papers, PaperQuestions, Attempts, MaterialDocs, UserConfigs,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'mock_exam'));
  AppDatabase.forTesting(super.e) : super();

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // 增量迁移：只建新增的表，绝不动已有数据。
          if (from < 3) {
            await m.createTable(kpGroups);
            await m.createTable(kpGroupItems);
          }
          if (from < 4) {
            await m.addColumn(questions, questions.type);
            await m.addColumn(questions, questions.answerJson);
          }
          if (from < 5) {
            await m.addColumn(questions, questions.imagesJson);
          }
        },
      );
}
