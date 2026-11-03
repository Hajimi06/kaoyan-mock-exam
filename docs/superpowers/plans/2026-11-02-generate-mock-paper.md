# 考研专业课模拟卷生成（里程碑 1）实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 打通「导入大纲→知识点分类 → 导入真题→匹配知识点 → 频率→权重 → 生成一套完整模拟卷」端到端。

**Architecture:** Flutter 单代码库，纯本地。核心逻辑写成纯 Dart 服务（资料解析、知识树构建、题目匹配、权重统计、提示词构建、校验、组卷规划、生成编排），通过抽象接口 `LLMClient`、`GenerationRepository` 与外部解耦，便于用假实现做单元测试。持久化用 drift（SQLite），UI 用 Riverpod。

**Tech Stack:** Flutter + Dart、drift / drift_flutter、flutter_riverpod、http（OpenAI 兼容 API）。

**前置：** 已安装 Flutter 3.47.9 + Dart 3.13.7，已 `git init`，已配置国内镜像环境变量（PUB_HOSTED_URL / FLUTTER_STORAGE_BASE_URL）。运行 `flutter` 需用 `cmd //c "cd /d D:\flutter && bin\flutter.bat ..."` 或直接调用 `/d/flutter/bin/flutter.bat`（不要在 git bash 直接跑 `flutter`，首建工具时会跑错目录）。

**首版范围：** 资料导入用文本（粘贴或 .txt）；Word/PDF 解析、扫描件 OCR 属后续里程碑。题型先单选。

---

## 文件结构

```
D:\408generator\
├── pubspec.yaml
├── lib/
│   ├── main.dart
│   └── src/
│       ├── models/models.dart
│       ├── data/
│       │   ├── database.dart
│       │   └── generation_repository.dart
│       ├── services/
│       │   ├── material_parser.dart
│       │   ├── llm_client.dart
│       │   ├── knowledge_tree_builder.dart
│       │   ├── question_matcher.dart
│       │   ├── weight_calculator.dart
│       │   ├── prompt_builder.dart
│       │   ├── question_validator.dart
│       │   ├── paper_planner.dart
│       │   └── generation_service.dart
│       └── ui/
│           ├── providers.dart
│           └── home_screen.dart
└── test/
    ├── material_parser_test.dart
    ├── knowledge_tree_builder_test.dart
    ├── question_matcher_test.dart
    ├── weight_calculator_test.dart
    ├── prompt_builder_test.dart
    ├── question_validator_test.dart
    ├── paper_planner_test.dart
    └── generation_service_test.dart
```

---

## Task 1: 脚手架 + 依赖

**Files:** Create `pubspec.yaml`（由 flutter create 生成后编辑）

- [ ] **Step 1: 创建项目**（项目名不能数字开头，用 `mock_exam`）

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat create --org com.mockexam --project-name mock_exam ."`
Expected: 生成 `lib/main.dart`、`test/`、`pubspec.yaml`、`.gitignore` 等。

- [ ] **Step 2: 添加依赖**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat pub add flutter_riverpod drift drift_flutter http"`
Expected: pubspec 新增 4 个 dependencies。

- [ ] **Step 3: 添加开发依赖**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat pub add --dev drift_dev build_runner"`
Expected: pubspec 新增 dev_dependencies。

- [ ] **Step 4: 校验依赖**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat pub get"`
Expected: 无报错。

---

## Task 2: 领域模型（纯 Dart）

**Files:** Create `lib/src/models/models.dart`

- [ ] **Step 1: 写领域模型**

```dart
import 'dart:convert';

class ExamConfig {
  final int id;
  final String name;
  final List<String> questionTypes;
  final Map<String, int> distribution; // 模块名 -> 题数；空 = 由权重推导
  final String promptTemplate;
  ExamConfig({
    required this.id,
    required this.name,
    required this.questionTypes,
    required this.distribution,
    required this.promptTemplate,
  });

  factory ExamConfig.fromRow(Map<String, dynamic> row) => ExamConfig(
        id: row['id'] as int,
        name: row['name'] as String,
        questionTypes: (jsonDecode(row['questionTypes'] as String) as List).cast<String>(),
        distribution: (jsonDecode(row['distribution'] as String) as Map)
            .map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
        promptTemplate: row['promptTemplate'] as String,
      );
}

class ModuleInfo {
  final int id;
  final String name;
  final int orderIndex;
  ModuleInfo({required this.id, required this.name, required this.orderIndex});
}

class KnowledgePointInfo {
  final int id;
  final int chapterId;
  final String name;
  final double weight;
  KnowledgePointInfo({required this.id, required this.chapterId, required this.name, required this.weight});
}

class SyllabusItemInfo {
  final int id;
  final int knowledgePointId;
  final String requirement;
  final String content;
  SyllabusItemInfo({
    required this.id,
    required this.knowledgePointId,
    required this.requirement,
    required this.content,
  });
}

class QuestionData {
  final int? id;
  final int moduleId;
  final int? chapterId;
  final int? knowledgePointId;
  final String stem;
  final List<String> options;
  final int answerIndex;
  final String explanation;
  final String source;      // real | generated
  final String difficulty;  // easy | medium | hard
  final bool hasFigure;
  QuestionData({
    this.id,
    required this.moduleId,
    this.chapterId,
    this.knowledgePointId,
    required this.stem,
    required this.options,
    required this.answerIndex,
    required this.explanation,
    required this.source,
    required this.difficulty,
    this.hasFigure = false,
  });
}

class PaperData {
  final int? id;
  final int examId;
  final String title;
  final String status;
  PaperData({this.id, required this.examId, required this.title, required this.status});
}

class GenerationTarget {
  final int moduleId;
  final String moduleName;
  final int knowledgePointId;
  final String knowledgePointName;
  final int count;
  GenerationTarget({
    required this.moduleId,
    required this.moduleName,
    required this.knowledgePointId,
    required this.knowledgePointName,
    required this.count,
  });
}

/// LLM 生成题目的 JSON 模型。
class GeneratedQuestion {
  final String stem;
  final List<String> options;
  final int answerIndex;
  final String explanation;
  final String difficulty;
  GeneratedQuestion({
    required this.stem,
    required this.options,
    required this.answerIndex,
    required this.explanation,
    required this.difficulty,
  });
  factory GeneratedQuestion.fromJson(Map<String, dynamic> j) => GeneratedQuestion(
        stem: j['stem'] as String,
        options: (j['options'] as List).cast<String>(),
        answerIndex: (j['answer'] as num).toInt(),
        explanation: j['explanation'] as String? ?? '',
        difficulty: j['difficulty'] as String? ?? 'medium',
      );
}

/// LLM 生成知识点树的 JSON 模型（大纲 → 知识点分类）。
class KnowledgeTreeData {
  final List<KtModule> modules;
  KnowledgeTreeData(this.modules);
  factory KnowledgeTreeData.fromJson(Map<String, dynamic> j) => KnowledgeTreeData(
        (j['modules'] as List)
            .map((m) => KtModule.fromJson(m as Map<String, dynamic>))
            .toList(),
      );
}

class KtModule {
  final String name;
  final List<KtChapter> chapters;
  KtModule(this.name, this.chapters);
  factory KtModule.fromJson(Map<String, dynamic> j) => KtModule(
        j['name'] as String,
        (j['chapters'] as List).map((c) => KtChapter.fromJson(c as Map<String, dynamic>)).toList(),
      );
}

class KtChapter {
  final String name;
  final List<KtKnowledgePoint> knowledgePoints;
  KtChapter(this.name, this.knowledgePoints);
  factory KtChapter.fromJson(Map<String, dynamic> j) => KtChapter(
        j['name'] as String,
        (j['knowledge_points'] as List)
            .map((k) => KtKnowledgePoint.fromJson(k as Map<String, dynamic>))
            .toList(),
      );
}

class KtKnowledgePoint {
  final String name;
  final List<KtSyllabusItem> syllabus;
  KtKnowledgePoint(this.name, this.syllabus);
  factory KtKnowledgePoint.fromJson(Map<String, dynamic> j) => KtKnowledgePoint(
        j['name'] as String,
        (j['syllabus'] as List)
            .map((s) => KtSyllabusItem.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

class KtSyllabusItem {
  final String requirement;
  final String content;
  KtSyllabusItem(this.requirement, this.content);
  factory KtSyllabusItem.fromJson(Map<String, dynamic> j) => KtSyllabusItem(
        j['requirement'] as String? ?? '了解',
        j['content'] as String,
      );
}
```

- [ ] **Step 2: 确认编译**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat analyze"`
Expected: 无错误。

---

## Task 3: drift schema + codegen

**Files:** Create `lib/src/data/database.dart`

- [ ] **Step 1: 定义表与数据库**

```dart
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
  Exams, Modules, Chapters, KnowledgePoints, SyllabusItems,
  Questions, Papers, PaperQuestions, MaterialDocs, UserConfigs,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'mock_exam'));
  AppDatabase.forTesting(super.e) : super();

  @override
  int get schemaVersion => 1;
}
```

- [ ] **Step 2: codegen**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat pub run build_runner build --delete-conflicting-outputs"`
Expected: 生成 `database.g.dart`。

- [ ] **Step 3: 确认编译**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat analyze"`
Expected: 无错误。

---

## Task 4: 仓库接口 + drift 实现

**Files:** Create `lib/src/data/generation_repository.dart`

- [ ] **Step 1: 定义接口**

```dart
import '../models/models.dart';

abstract class GenerationRepository {
  Future<ExamConfig> getExamConfig(int examId);
  Future<List<ModuleInfo>> getModules(int examId);
  Future<List<KnowledgePointInfo>> getKnowledgePoints(int moduleId);
  Future<List<KnowledgePointInfo>> getAllKnowledgePoints(int examId);
  Future<List<SyllabusItemInfo>> getSyllabus(int knowledgePointId);
  Future<List<QuestionData>> getRealQuestions(int knowledgePointId, {int limit = 2});
  Future<List<QuestionData>> getQuestionsWithoutKnowledgePoint(int examId);

  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree);
  Future<int> insertQuestion(QuestionData q);
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId);
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId);
  Future<void> updateKnowledgePointWeight(int kpId, double weight);

  Future<int> insertPaper(PaperData p);
  Future<void> insertPaperQuestion(int paperId, int questionId, int orderIndex);
  Future<List<QuestionData>> getPaperQuestions(int paperId);
}
```

- [ ] **Step 2: drift 实现**

```dart
import 'dart:convert';
import 'package:drift/drift.dart';
import '../models/models.dart';
import 'database.dart';

class DriftGenerationRepository implements GenerationRepository {
  final AppDatabase db;
  DriftGenerationRepository(this.db);

  @override
  Future<ExamConfig> getExamConfig(int examId) async {
    final r = await (db.select(db.exams)..where((t) => t.id.equals(examId))).getSingle();
    return ExamConfig.fromRow({
      'id': r.id, 'name': r.name,
      'questionTypes': r.questionTypes, 'distribution': r.distribution,
      'promptTemplate': r.promptTemplate,
    });
  }

  @override
  Future<List<ModuleInfo>> getModules(int examId) async {
    final rows = await (db.select(db.modules)
          ..where((t) => t.examId.equals(examId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();
    return rows.map((r) => ModuleInfo(id: r.id, name: r.name, orderIndex: r.orderIndex)).toList();
  }

  @override
  Future<List<KnowledgePointInfo>> getKnowledgePoints(int moduleId) async {
    final rows = await (db.select(db.knowledgePoints).join([
      innerJoin(db.chapters, db.chapters.id.equalsExp(db.knowledgePoints.chapterId)),
    ])..where(db.chapters.moduleId.equals(moduleId)))
        .get();
    return rows.map((r) {
      final k = r.readTable(db.knowledgePoints);
      return KnowledgePointInfo(id: k.id, chapterId: k.chapterId, name: k.name, weight: k.weight);
    }).toList();
  }

  @override
  Future<List<KnowledgePointInfo>> getAllKnowledgePoints(int examId) async {
    final rows = await (db.select(db.knowledgePoints).join([
      innerJoin(db.chapters, db.chapters.id.equalsExp(db.knowledgePoints.chapterId)),
      innerJoin(db.modules, db.modules.id.equalsExp(db.chapters.moduleId)),
    ])..where(db.modules.examId.equals(examId)))
        .get();
    return rows.map((r) {
      final k = r.readTable(db.knowledgePoints);
      return KnowledgePointInfo(id: k.id, chapterId: k.chapterId, name: k.name, weight: k.weight);
    }).toList();
  }

  @override
  Future<List<SyllabusItemInfo>> getSyllabus(int knowledgePointId) async {
    final rows = await (db.select(db.syllabusItems)
          ..where((t) => t.knowledgePointId.equals(knowledgePointId)))
        .get();
    return rows.map((r) => SyllabusItemInfo(
        id: r.id, knowledgePointId: r.knowledgePointId,
        requirement: r.requirement, content: r.content)).toList();
  }

  @override
  Future<List<QuestionData>> getRealQuestions(int knowledgePointId, {int limit = 2}) async {
    final rows = await (db.select(db.questions)
          ..where((t) => t.knowledgePointId.equals(knowledgePointId) & t.source.equals('real'))
          ..limit(limit))
        .get();
    return rows.map(_toQuestion).toList();
  }

  @override
  Future<List<QuestionData>> getQuestionsWithoutKnowledgePoint(int examId) async {
    final rows = await (db.select(db.questions).join([
      innerJoin(db.modules, db.modules.id.equalsExp(db.questions.moduleId)),
    ])..where(db.questions.knowledgePointId.isNull() & db.modules.examId.equals(examId)))
        .get();
    return rows.map((r) => _toQuestion(r.readTable(db.questions))).toList();
  }

  @override
  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree) async {
    await db.transaction(() async {
      var mOrder = 1;
      for (final m in tree.modules) {
        final moduleId = await db.into(db.modules).insert(
            ModulesCompanion.insert(examId: examId, name: m.name, orderIndex: mOrder++));
        var cOrder = 1;
        for (final c in m.chapters) {
          final chapterId = await db.into(db.chapters).insert(
              ChaptersCompanion.insert(moduleId: moduleId, name: c.name, orderIndex: cOrder++));
          for (final k in c.knowledgePoints) {
            final kpId = await db.into(db.knowledgePoints).insert(
                KnowledgePointsCompanion.insert(chapterId: chapterId, name: k.name, weight: const Value(1.0)));
            for (final s in k.syllabus) {
              await db.into(db.syllabusItems).insert(SyllabusItemsCompanion.insert(
                  knowledgePointId: kpId, requirement: s.requirement, content: s.content));
            }
          }
        }
      }
    });
  }

  @override
  Future<int> insertQuestion(QuestionData q) async {
    return db.into(db.questions).insert(QuestionsCompanion.insert(
      moduleId: q.moduleId,
      chapterId: Value(q.chapterId),
      knowledgePointId: Value(q.knowledgePointId),
      stem: q.stem,
      optionsJson: jsonEncode(q.options),
      answerIndex: q.answerIndex,
      explanation: q.explanation,
      source: q.source,
      difficulty: q.difficulty,
      hasFigure: Value(q.hasFigure),
    ));
  }

  @override
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId) async {
    await (db.update(db.questions)..where((t) => t.id.equals(questionId)))
        .write(QuestionsCompanion(knowledgePointId: Value(kpId)));
  }

  @override
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId) async {
    final rows = await (db.select(db.questions).join([
      innerJoin(db.modules, db.modules.id.equalsExp(db.questions.moduleId)),
    ])..where(db.questions.source.equals('real') & db.modules.examId.equals(examId)))
        .get();
    final map = <int, int>{};
    for (final r in rows) {
      final q = r.readTable(db.questions);
      final kp = q.knowledgePointId;
      if (kp != null) map[kp] = (map[kp] ?? 0) + 1;
    }
    return map;
  }

  @override
  Future<void> updateKnowledgePointWeight(int kpId, double weight) async {
    await (db.update(db.knowledgePoints)..where((t) => t.id.equals(kpId)))
        .write(KnowledgePointsCompanion(weight: Value(weight)));
  }

  @override
  Future<int> insertPaper(PaperData p) async {
    return db.into(db.papers).insert(PapersCompanion.insert(
      examId: p.examId, title: p.title, createdAt: DateTime.now(), status: p.status));
  }

  @override
  Future<void> insertPaperQuestion(int paperId, int questionId, int orderIndex) async {
    await db.into(db.paperQuestions).insert(PaperQuestionsCompanion.insert(
      paperId: paperId, questionId: questionId, orderIndex: orderIndex));
  }

  @override
  Future<List<QuestionData>> getPaperQuestions(int paperId) async {
    final rows = await (db.select(db.paperQuestions).join([
      innerJoin(db.questions, db.questions.id.equalsExp(db.paperQuestions.questionId)),
    ])
          ..where(db.paperQuestions.paperId.equals(paperId))
          ..orderBy([OrderingTerm.asc(db.paperQuestions.orderIndex)]))
        .get();
    return rows.map((r) => _toQuestion(r.readTable(db.questions))).toList();
  }

  QuestionData _toQuestion(dynamic q) => QuestionData(
        id: q.id, moduleId: q.moduleId, chapterId: q.chapterId,
        knowledgePointId: q.knowledgePointId, stem: q.stem,
        options: (jsonDecode(q.optionsJson) as List).cast<String>(),
        answerIndex: q.answerIndex, explanation: q.explanation,
        source: q.source, difficulty: q.difficulty, hasFigure: q.hasFigure,
      );
}
```

- [ ] **Step 3: 确认编译**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat analyze"`
Expected: 无错误。

---

## Task 5: 资料解析器（TDD）

**Files:** Create `lib/src/services/material_parser.dart`、Test `test/material_parser_test.dart`

- [ ] **Step 1: 写失败测试**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/material_parser.dart';

void main() {
  test('解析带题号的单选真题', () {
    const text = '''
1. 在单链表中删除某结点后继的时间复杂度是（　）。
A. O(1)  B. O(n)  C. O(log n)  D. O(n^2)
答案：A
解析：修改 next 指针即可。
''';
    final qs = parseQuestions(text, moduleId: 1);
    expect(qs, hasLength(1));
    expect(qs.first.answerIndex, 0);
    expect(qs.first.options, hasLength(4));
    expect(qs.first.source, 'real');
  });

  test('无题目文本返回空', () {
    expect(parseQuestions('这是大纲说明。', moduleId: 1), isEmpty);
  });
}
```

- [ ] **Step 2: 运行确认失败**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/material_parser_test.dart"`
Expected: FAIL。

- [ ] **Step 3: 实现**

```dart
import '../models/models.dart';

/// 解析文本真题为题目列表。支持「题干 + A/B/C/D 选项 + 答案 + 解析」格式。
/// 模块归属由调用方回填（moduleId），知识点匹配在后续步骤由 LLM 完成。
List<QuestionData> parseQuestions(String text, {required int moduleId}) {
  final result = <QuestionData>[];
  for (final block in text.split(RegExp(r'\n\s*\n'))) {
    final q = _parseBlock(block, moduleId);
    if (q != null) result.add(q);
  }
  return result;
}

QuestionData? _parseBlock(String block, int moduleId) {
  final lines = block.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  if (lines.length < 2) return null;
  final stem = lines.first.replaceFirst(RegExp(r'^\d+[.、]\s*'), '');
  final options = <String>[];
  var answer = '';
  var explanation = '';
  for (final line in lines.skip(1)) {
    if (RegExp(r'^答案[:：]').hasMatch(line)) {
      answer = line.replaceFirst(RegExp(r'^答案[:：]\s*'), '');
    } else if (RegExp(r'^解析[:：]').hasMatch(line)) {
      explanation = line.replaceFirst(RegExp(r'^解析[:：]\s*'), '');
    } else if (RegExp(r'^[A-D][.、．]\s*').hasMatch(line)) {
      options.add(line.replaceFirst(RegExp(r'^[A-D][.、．]\s*'), ''));
    }
  }
  if (stem.isEmpty || options.length != 4 || answer.isEmpty) return null;
  final idx = 'ABCD'.indexOf(answer.trim()[0].toUpperCase());
  if (idx < 0 || idx > 3) return null;
  return QuestionData(
    moduleId: moduleId, stem: stem, options: options, answerIndex: idx,
    explanation: explanation, source: 'real', difficulty: 'medium',
  );
}
```

- [ ] **Step 4: 运行确认通过**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/material_parser_test.dart"`
Expected: PASS。

- [ ] **Step 5: 提交**

```bash
git add lib/src/models/models.dart lib/src/services/material_parser.dart test/material_parser_test.dart
git commit -m "feat: 领域模型 + 文本真题解析器"
```

---

## Task 6: LLM 客户端（抽象 + OpenAI 兼容实现）

**Files:** Create `lib/src/services/llm_client.dart`、Test `test/llm_client_test.dart`

- [ ] **Step 1: 实现**

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class LLMException implements Exception {
  final String message;
  LLMException(this.message);
  @override
  String toString() => 'LLMException: $message';
}

abstract class LLMClient {
  Future<String> generateJson({required String systemPrompt, required String userPrompt});
}

class OpenAICompatibleClient implements LLMClient {
  final http.Client _http;
  final String endpoint;
  final String apiKey;
  final String model;
  OpenAICompatibleClient({
    required this.endpoint,
    required this.apiKey,
    required this.model,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  @override
  Future<String> generateJson({required String systemPrompt, required String userPrompt}) async {
    final resp = await _http.post(
      Uri.parse('$endpoint/chat/completions'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $apiKey'},
      body: jsonEncode({
        'model': model,
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userPrompt},
        ],
        'response_format': {'type': 'json_object'},
        'temperature': 0.7,
      }),
    );
    if (resp.statusCode != 200) throw LLMException('API ${resp.statusCode}: ${resp.body}');
    final body = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    final choices = body['choices'] as List;
    if (choices.isEmpty) throw LLMException('无 choices');
    return (choices.first as Map<String, dynamic>)['message']['content'] as String;
  }
}
```

- [ ] **Step 2: 写测试（mock HTTP）**

```dart
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mock_exam/src/services/llm_client.dart';

void main() {
  test('解析 OpenAI 兼容响应', () async {
    final mock = MockClient((req) async {
      expect(req.headers['Authorization'], 'Bearer k');
      return http.Response(
        jsonEncode({'choices': [{'message': {'content': '{"a":1}'}}]}), 200,
        headers: {'content-type': 'application/json; charset=utf-8'});
    });
    final c = OpenAICompatibleClient(endpoint: 'https://e/v1', apiKey: 'k', model: 'm', httpClient: mock);
    expect(await c.generateJson(systemPrompt: 's', userPrompt: 'u'), '{"a":1}');
  });

  test('非 200 抛异常', () async {
    final mock = MockClient((req) async => http.Response('err', 401));
    final c = OpenAICompatibleClient(endpoint: 'https://e/v1', apiKey: 'k', model: 'm', httpClient: mock);
    expect(() => c.generateJson(systemPrompt: 's', userPrompt: 'u'), throwsA(isA<LLMException>()));
  });
}
```

- [ ] **Step 3: 运行确认通过**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/llm_client_test.dart"`
Expected: PASS。

- [ ] **Step 4: 提交**

```bash
git add lib/src/services/llm_client.dart test/llm_client_test.dart
git commit -m "feat: OpenAI 兼容 LLM 客户端（BYOK）"
```

---

## Task 7: 知识树构建服务（大纲 → 知识点分类，LLM，TDD）

**Files:** Create `lib/src/services/knowledge_tree_builder.dart`、Test `test/knowledge_tree_builder_test.dart`

- [ ] **Step 1: 写失败测试（用假 LLM + 假仓库）**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/knowledge_tree_builder.dart';
import 'package:mock_exam/src/services/llm_client.dart';

class _FakeLLM implements LLMClient {
  final String response;
  _FakeLLM(this.response);
  String? lastPrompt;
  @override
  Future<String> generateJson({required String systemPrompt, required String userPrompt}) async {
    lastPrompt = userPrompt;
    return response;
  }
}

class _FakeRepo implements GenerationRepository {
  KnowledgeTreeData? savedTree;
  @override
  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree) async { savedTree = tree; }
  // 其余方法占位
  @override
  Future<ExamConfig> getExamConfig(int examId) async => throw UnimplementedError();
  @override
  Future<List<ModuleInfo>> getModules(int examId) async => [];
  @override
  Future<List<KnowledgePointInfo>> getKnowledgePoints(int moduleId) async => [];
  @override
  Future<List<KnowledgePointInfo>> getAllKnowledgePoints(int examId) async => [];
  @override
  Future<List<SyllabusItemInfo>> getSyllabus(int knowledgePointId) async => [];
  @override
  Future<List<QuestionData>> getRealQuestions(int knowledgePointId, {int limit = 2}) async => [];
  @override
  Future<List<QuestionData>> getQuestionsWithoutKnowledgePoint(int examId) async => [];
  @override
  Future<int> insertQuestion(QuestionData q) async => 0;
  @override
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId) async {}
  @override
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId) async => {};
  @override
  Future<void> updateKnowledgePointWeight(int kpId, double weight) async {}
  @override
  Future<int> insertPaper(PaperData p) async => 0;
  @override
  Future<void> insertPaperQuestion(int paperId, int questionId, int orderIndex) async {}
  @override
  Future<List<QuestionData>> getPaperQuestions(int paperId) async => [];
}

void main() {
  test('大纲文本 -> 知识点树入库', () async {
    final llm = _FakeLLM('{"modules":[{"name":"数据结构","chapters":[{"name":"线性表","knowledge_points":[{"name":"顺序表","syllabus":[{"requirement":"掌握","content":"定义与操作"}]}]}]}]}');
    final repo = _FakeRepo();
    final builder = KnowledgeTreeBuilder(llm: llm, repo: repo);

    await builder.build(examId: 1, syllabusText: '数据结构考试大纲...');

    expect(llm.lastPrompt, contains('数据结构考试大纲'));
    expect(repo.savedTree, isNotNull);
    expect(repo.savedTree!.modules.single.chapters.single.knowledgePoints.single.name, '顺序表');
  });

  test('LLM 返回非法 JSON 抛异常', () async {
    final llm = _FakeLLM('not json');
    final repo = _FakeRepo();
    final builder = KnowledgeTreeBuilder(llm: llm, repo: repo);
    expect(() => builder.build(examId: 1, syllabusText: 'x'), throwsA(isA<FormatException>()));
  });
}
```

- [ ] **Step 2: 运行确认失败**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/knowledge_tree_builder_test.dart"`
Expected: FAIL。

- [ ] **Step 3: 实现**

```dart
import 'dart:convert';
import '../data/generation_repository.dart';
import '../models/models.dart';
import 'llm_client.dart';

class KnowledgeTreeBuilder {
  final LLMClient llm;
  final GenerationRepository repo;
  KnowledgeTreeBuilder({required this.llm, required this.repo});

  static const _systemPrompt = '你是考研专业课命题专家。请根据考试大纲，把知识点组织成「模块→章节→知识点」的分类树，并附每个知识点的考纲要求。只输出 JSON，不要输出其他文字。JSON 结构：{"modules":[{"name":"模块名","chapters":[{"name":"章节名","knowledge_points":[{"name":"知识点名","syllabus":[{"requirement":"掌握|理解|了解","content":"要求内容"}]}]}]}]}';

  Future<void> build({required int examId, required String syllabusText}) async {
    final raw = await llm.generateJson(
      systemPrompt: _systemPrompt,
      userPrompt: '以下是考试大纲内容，请据此生成知识点分类树：\n\n$syllabusText',
    );
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final tree = KnowledgeTreeData.fromJson(json);
    await repo.insertKnowledgeTree(examId, tree);
  }
}
```

- [ ] **Step 4: 运行确认通过**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/knowledge_tree_builder_test.dart"`
Expected: PASS。

- [ ] **Step 5: 提交**

```bash
git add lib/src/services/knowledge_tree_builder.dart test/knowledge_tree_builder_test.dart
git commit -m "feat: 知识树构建服务（大纲 -> 知识点分类）"
```

---

## Task 8: 题目匹配服务（真题 → 知识点，LLM，TDD）

**Files:** Create `lib/src/services/question_matcher.dart`、Test `test/question_matcher_test.dart`

- [ ] **Step 1: 写失败测试**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/question_matcher.dart';

void main() {
  test('把题目匹配到最相关的知识点', () async {
    final kps = [
      KnowledgePointInfo(id: 1, chapterId: 1, name: '顺序表', weight: 1.0),
      KnowledgePointInfo(id: 2, chapterId: 1, name: '栈', weight: 1.0),
    ];
    final q = QuestionData(
      moduleId: 1, stem: '在顺序表中删除第 i 个元素的时间复杂度是？',
      options: ['O(1)', 'O(n)', 'O(log n)', 'O(n^2)'], answerIndex: 1,
      explanation: '', source: 'real', difficulty: 'medium',
    );
    final matcher = QuestionMatcher(
      llm: _FakeLLM('{"knowledge_point_id":1}'),
    );
    final kpId = await matcher.match(question: q, knowledgePoints: kps);
    expect(kpId, 1);
  });
}

class _FakeLLM {
  final String response;
  _FakeLLM(this.response);
  Future<String> generateJson({required String systemPrompt, required String userPrompt}) async => response;
}
```

> 注：上面用内联假 LLM 便于断言；真实接口签名见 Task 6 的 `LLMClient`。为保持类型一致，请把 `_FakeLLM` 改为 `implements LLMClient` 并补 `generateJson`。见 Step 3 的测试修正。

- [ ] **Step 2: 运行确认失败**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/question_matcher_test.dart"`
Expected: FAIL。

- [ ] **Step 3: 实现 + 修正测试**

实现 `question_matcher.dart`：

```dart
import 'dart:convert';
import '../models/models.dart';
import 'llm_client.dart';

class QuestionMatcher {
  final LLMClient llm;
  QuestionMatcher({required this.llm});

  static const _systemPrompt = '你是考研命题专家。请把给定真题匹配到最相关的知识点。只输出 JSON：{"knowledge_point_id": 数字ID}。';

  Future<int> match({required QuestionData question, required List<KnowledgePointInfo> knowledgePoints}) async {
    final kpList = knowledgePoints
        .map((k) => '${k.id}. ${k.name}')
        .join('\n');
    final raw = await llm.generateJson(
      systemPrompt: _systemPrompt,
      userPrompt: '知识点列表：\n$kpList\n\n题目：\n${question.stem}\n选项：${question.options.join('；')}\n答案：${question.options[question.answerIndex]}',
    );
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final id = (json['knowledge_point_id'] as num).toInt();
    if (!knowledgePoints.any((k) => k.id == id)) {
      throw FormatException('匹配到的知识点 id 不在列表内: $id');
    }
    return id;
  }
}
```

修正测试 `test/question_matcher_test.dart`（把 `_FakeLLM` 改为实现 `LLMClient`）：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/llm_client.dart';
import 'package:mock_exam/src/services/question_matcher.dart';

class _FakeLLM implements LLMClient {
  final String response;
  _FakeLLM(this.response);
  String? lastUserPrompt;
  @override
  Future<String> generateJson({required String systemPrompt, required String userPrompt}) async {
    lastUserPrompt = userPrompt;
    return response;
  }
}

void main() {
  test('把题目匹配到最相关的知识点', () async {
    final kps = [
      KnowledgePointInfo(id: 1, chapterId: 1, name: '顺序表', weight: 1.0),
      KnowledgePointInfo(id: 2, chapterId: 1, name: '栈', weight: 1.0),
    ];
    final q = QuestionData(
      moduleId: 1, stem: '在顺序表中删除第 i 个元素的时间复杂度是？',
      options: ['O(1)', 'O(n)', 'O(log n)', 'O(n^2)'], answerIndex: 1,
      explanation: '', source: 'real', difficulty: 'medium',
    );
    final matcher = QuestionMatcher(llm: _FakeLLM('{"knowledge_point_id":1}'));
    expect(await matcher.match(question: q, knowledgePoints: kps), 1);
  });

  test('匹配到不存在的 id 抛异常', () async {
    final kps = [KnowledgePointInfo(id: 1, chapterId: 1, name: 'a', weight: 1.0)];
    final q = QuestionData(
      moduleId: 1, stem: 's', options: ['a', 'b', 'c', 'd'], answerIndex: 0,
      explanation: '', source: 'real', difficulty: 'medium');
    final matcher = QuestionMatcher(llm: _FakeLLM('{"knowledge_point_id":99}'));
    expect(() => matcher.match(question: q, knowledgePoints: kps), throwsA(isA<FormatException>()));
  });
}
```

- [ ] **Step 4: 运行确认通过**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/question_matcher_test.dart"`
Expected: PASS。

- [ ] **Step 5: 提交**

```bash
git add lib/src/services/question_matcher.dart test/question_matcher_test.dart
git commit -m "feat: 题目匹配服务（真题 -> 知识点）"
```

---

## Task 9: 权重统计服务（频率 → 权重，TDD）

**Files:** Create `lib/src/services/weight_calculator.dart`、Test `test/weight_calculator_test.dart`

- [ ] **Step 1: 写失败测试**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/weight_calculator.dart';

void main() {
  test('按出现次数归一化为权重', () {
    final counts = {1: 5, 2: 3, 3: 2};
    final weights = computeWeights(counts);
    expect(weights[1], closeTo(0.5, 1e-9));
    expect(weights[2], closeTo(0.3, 1e-9));
    expect(weights[3], closeTo(0.2, 1e-9));
  });

  test('空输入返回空', () {
    expect(computeWeights({}), isEmpty);
  });

  test('全零计数返回均等权重', () {
    final weights = computeWeights({1: 0, 2: 0});
    expect(weights[1], closeTo(0.5, 1e-9));
    expect(weights[2], closeTo(0.5, 1e-9));
  });
}
```

- [ ] **Step 2: 运行确认失败**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/weight_calculator_test.dart"`
Expected: FAIL。

- [ ] **Step 3: 实现**

```dart
/// 把「知识点 -> 真题出现次数」归一化为权重（和为 1）。
Map<int, double> computeWeights(Map<int, int> counts) {
  if (counts.isEmpty) return {};
  final total = counts.values.fold<int>(0, (a, b) => a + b);
  if (total == 0) {
    final each = 1.0 / counts.length;
    return counts.map((k, _) => MapEntry(k, each));
  }
  return counts.map((k, v) => MapEntry(k, v / total));
}
```

- [ ] **Step 4: 运行确认通过**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/weight_calculator_test.dart"`
Expected: PASS。

- [ ] **Step 5: 提交**

```bash
git add lib/src/services/weight_calculator.dart test/weight_calculator_test.dart
git commit -m "feat: 权重统计服务（频率 -> 权重）"
```

---

## Task 10: 提示词构建 + 题目校验（TDD）

**Files:** Create `lib/src/services/prompt_builder.dart`、`lib/src/services/question_validator.dart`、Test `test/prompt_builder_test.dart`、`test/question_validator_test.dart`

- [ ] **Step 1: 写失败测试**

```dart
// prompt_builder_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/prompt_builder.dart';

void main() {
  test('槽位替换', () {
    const t = '{科目名}-{题型}-{组卷结构}-{考纲内容}-{真题样例}';
    final r = buildPrompt(template: t, subjectName: '数据结构', questionType: '单选',
        structure: '共11题', syllabus: '掌握线性表', examples: '样例1');
    expect(r, '数据结构-单选-共11题-掌握线性表-样例1');
  });
  test('空样例占位', () {
    final r = buildPrompt(template: '样例[{真题样例}]', subjectName: 'a', questionType: 'b',
        structure: '', syllabus: '', examples: '');
    expect(r, contains('暂无真题样例'));
  });
}
```

```dart
// question_validator_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/question_validator.dart';

void main() {
  test('合法题目通过', () {
    final j = {'stem': '题干', 'options': ['A', 'B', 'C', 'D'], 'answer': 0, 'explanation': 'x', 'difficulty': 'medium'};
    expect(validateGeneratedQuestion(j), isNull);
  });
  test('选项不足 4 个', () {
    expect(validateGeneratedQuestion({'stem': 's', 'options': ['A', 'B'], 'answer': 0}), contains('options'));
  });
  test('答案越界', () {
    expect(validateGeneratedQuestion({'stem': 's', 'options': ['A', 'B', 'C', 'D'], 'answer': 9}), contains('answer'));
  });
}
```

- [ ] **Step 2: 运行确认失败**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/prompt_builder_test.dart test/question_validator_test.dart"`
Expected: FAIL。

- [ ] **Step 3: 实现**

```dart
// prompt_builder.dart
String buildPrompt({
  required String template,
  required String subjectName,
  required String questionType,
  required String structure,
  required String syllabus,
  required String examples,
}) {
  return template
      .replaceAll('{科目名}', subjectName)
      .replaceAll('{题型}', questionType)
      .replaceAll('{组卷结构}', structure)
      .replaceAll('{考纲内容}', syllabus.isEmpty ? '（无）' : syllabus)
      .replaceAll('{真题样例}', examples.isEmpty ? '（暂无真题样例，请按考纲命题）' : examples);
}
```

```dart
// question_validator.dart
String? validateGeneratedQuestion(Map<String, dynamic> json) {
  final stem = json['stem'];
  if (stem is! String || stem.trim().isEmpty) return 'stem 缺失或为空';
  final options = json['options'];
  if (options is! List || options.length != 4) return 'options 必须是 4 项';
  if (options.any((o) => o is! String || o.trim().isEmpty)) return 'options 含空项';
  final answer = json['answer'];
  if (answer is! num || answer < 0 || answer > 3) return 'answer 必须是 0-3';
  final difficulty = json['difficulty'];
  if (difficulty != null && !['easy', 'medium', 'hard'].contains(difficulty)) return 'difficulty 非法';
  return null;
}
```

- [ ] **Step 4: 运行确认通过**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/prompt_builder_test.dart test/question_validator_test.dart"`
Expected: PASS。

- [ ] **Step 5: 提交**

```bash
git add lib/src/services/prompt_builder.dart lib/src/services/question_validator.dart test/prompt_builder_test.dart test/question_validator_test.dart
git commit -m "feat: 提示词构建 + 生成题 JSON 校验"
```

---

## Task 11: 组卷规划 + 生成编排（TDD）

**Files:** Create `lib/src/services/paper_planner.dart`、`lib/src/services/generation_service.dart`、Test `test/paper_planner_test.dart`、`test/generation_service_test.dart`

- [ ] **Step 1: 组卷规划——写失败测试**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/paper_planner.dart';

void main() {
  test('固定结构：模块内按权重分配', () {
    final modules = [ModuleInfo(id: 1, name: 'A', orderIndex: 1)];
    final kps = {
      1: [
        KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 0.8),
        KnowledgePointInfo(id: 2, chapterId: 1, name: 'k2', weight: 0.2),
      ]
    };
    final targets = planTargets(modules: modules, kpsByModule: kps,
        distribution: {'A': 10}, totalQuestions: 0);
    expect(targets.fold<int>(0, (s, t) => s + t.count), 10);
    expect(targets.firstWhere((t) => t.knowledgePointId == 1).count, 8);
  });

  test('无结构：按权重全局分配', () {
    final modules = [ModuleInfo(id: 1, name: 'A', orderIndex: 1), ModuleInfo(id: 2, name: 'B', orderIndex: 2)];
    final kps = {
      1: [KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 0.5)],
      2: [KnowledgePointInfo(id: 2, chapterId: 2, name: 'k2', weight: 0.5)],
    };
    final targets = planTargets(modules: modules, kpsByModule: kps, distribution: {}, totalQuestions: 10);
    expect(targets.fold<int>(0, (s, t) => s + t.count), 10);
  });
}
```

- [ ] **Step 2: 运行确认失败**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/paper_planner_test.dart"`
Expected: FAIL。

- [ ] **Step 3: 实现规划器**

```dart
import '../models/models.dart';

/// 生成组卷目标列表。
/// - distribution 非空：固定结构，模块内按权重分配各知识点题数。
/// - distribution 为空：用 totalQuestions 按权重全局分配。
List<GenerationTarget> planTargets({
  required List<ModuleInfo> modules,
  required Map<int, List<KnowledgePointInfo>> kpsByModule,
  required Map<String, int> distribution,
  required int totalQuestions,
}) {
  final targets = <GenerationTarget>[];
  if (distribution.isNotEmpty) {
    for (final m in modules) {
      final want = distribution[m.name] ?? 0;
      final kps = kpsByModule[m.id] ?? [];
      if (kps.isEmpty || want <= 0) continue;
      targets.addAll(_allocate(m, kps, want));
    }
  } else if (totalQuestions > 0) {
    final all = <(ModuleInfo, KnowledgePointInfo)>[];
    for (final m in modules) {
      for (final k in kpsByModule[m.id] ?? []) {
        all.add((m, k));
      }
    }
    if (all.isEmpty) return targets;
    final byWeight = all.map((e) => (e.$1, e.$2, e.$2.weight)).toList();
    final totalWeight = byWeight.fold<double>(0, (s, e) => s + e.$3);
    final each = totalWeight == 0 ? 1.0 / byWeight.length : 0.0;
    var remaining = totalQuestions;
    for (var i = 0; i < byWeight.length; i++) {
      final (m, k, w) = byWeight[i];
      final isLast = i == byWeight.length - 1;
      final count = isLast
          ? remaining
          : (totalWeight == 0
              ? (totalQuestions ~/ byWeight.length)
              : (totalQuestions * w / totalWeight).round());
      remaining -= count;
      if (count > 0) {
        targets.add(GenerationTarget(
            moduleId: m.id, moduleName: m.name,
            knowledgePointId: k.id, knowledgePointName: k.name, count: count));
      }
    }
  }
  return targets;
}

List<GenerationTarget> _allocate(ModuleInfo m, List<KnowledgePointInfo> kps, int n) {
  final totalWeight = kps.fold<double>(0, (s, k) => s + k.weight);
  final out = <GenerationTarget>[];
  var remaining = n;
  for (var i = 0; i < kps.length; i++) {
    final k = kps[i];
    final isLast = i == kps.length - 1;
    final count = isLast
        ? remaining
        : (totalWeight == 0 ? (n ~/ kps.length) : (n * k.weight / totalWeight).round());
    remaining -= count;
    if (count > 0) {
      out.add(GenerationTarget(
          moduleId: m.id, moduleName: m.name,
          knowledgePointId: k.id, knowledgePointName: k.name, count: count));
    }
  }
  return out;
}
```

- [ ] **Step 4: 运行确认通过**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/paper_planner_test.dart"`
Expected: PASS。

- [ ] **Step 5: 生成编排——写失败测试**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/services/generation_service.dart';
import 'package:mock_exam/src/services/llm_client.dart';

class _FakeRepo implements GenerationRepository {
  final ExamConfig exam;
  final Map<int, List<ModuleInfo>> modules;
  final Map<int, List<KnowledgePointInfo>> kps;
  final Map<int, List<SyllabusItemInfo>> syllabus;
  _FakeRepo({required this.exam, required this.modules, required this.kps, required this.syllabus});
  final savedQuestions = <QuestionData>[];
  final paperQuestions = <(int, int, int)>[];
  int? paperId;

  @override
  Future<ExamConfig> getExamConfig(int examId) async => exam;
  @override
  Future<List<ModuleInfo>> getModules(int examId) async => modules[examId] ?? [];
  @override
  Future<List<KnowledgePointInfo>> getKnowledgePoints(int moduleId) async => kps[moduleId] ?? [];
  @override
  Future<List<KnowledgePointInfo>> getAllKnowledgePoints(int examId) async => [];
  @override
  Future<List<SyllabusItemInfo>> getSyllabus(int knowledgePointId) async => syllabus[knowledgePointId] ?? [];
  @override
  Future<List<QuestionData>> getRealQuestions(int knowledgePointId, {int limit = 2}) async => [];
  @override
  Future<List<QuestionData>> getQuestionsWithoutKnowledgePoint(int examId) async => [];
  @override
  Future<void> insertKnowledgeTree(int examId, KnowledgeTreeData tree) async {}
  @override
  Future<int> insertQuestion(QuestionData q) async { savedQuestions.add(q); return savedQuestions.length; }
  @override
  Future<void> updateQuestionKnowledgePoint(int questionId, int kpId) async {}
  @override
  Future<Map<int, int>> getQuestionCountsByKnowledgePoint(int examId) async => {};
  @override
  Future<void> updateKnowledgePointWeight(int kpId, double weight) async {}
  @override
  Future<int> insertPaper(PaperData p) async { paperId = 1; return 1; }
  @override
  Future<void> insertPaperQuestion(int paperId, int questionId, int orderIndex) async =>
      paperQuestions.add((paperId, questionId, orderIndex));
  @override
  Future<List<QuestionData>> getPaperQuestions(int paperId) async => [];
}

class _FakeLLM implements LLMClient {
  int calls = 0;
  @override
  Future<String> generateJson({required String systemPrompt, required String userPrompt}) async {
    calls++;
    return '{"stem":"题$calls","options":["1","2","3","4"],"answer":0,"explanation":"解析","difficulty":"medium"}';
  }
}

void main() {
  test('生成一套试卷：题数正确且已保存', () async {
    final repo = _FakeRepo(
      exam: ExamConfig(id: 1, name: '408', questionTypes: ['单选'],
          distribution: {'A': 2}, promptTemplate: '{科目名}-{题型}-{组卷结构}-{考纲内容}-{真题样例}'),
      modules: {1: [ModuleInfo(id: 1, name: 'A', orderIndex: 1)]},
      kps: {1: [KnowledgePointInfo(id: 1, chapterId: 1, name: 'k1', weight: 1.0),
                 KnowledgePointInfo(id: 2, chapterId: 1, name: 'k2', weight: 1.0)]},
      syllabus: {1: [SyllabusItemInfo(id: 1, knowledgePointId: 1, requirement: '掌握', content: 'c1')]},
    );
    final llm = _FakeLLM();
    final service = GenerationService(repo: repo, llm: llm);

    final id = await service.generatePaper(examId: 1, title: '模拟卷1');

    expect(id, 1);
    expect(repo.savedQuestions.length, 2);
    expect(repo.paperQuestions.length, 2);
  });
}
```

- [ ] **Step 6: 运行确认失败**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/generation_service_test.dart"`
Expected: FAIL。

- [ ] **Step 7: 实现编排服务**

```dart
import 'dart:convert';
import '../data/generation_repository.dart';
import '../models/models.dart';
import 'llm_client.dart';
import 'paper_planner.dart';
import 'prompt_builder.dart';
import 'question_validator.dart';

class GenerationService {
  final GenerationRepository repo;
  final LLMClient llm;
  GenerationService({required this.repo, required this.llm});

  /// 生成一套完整模拟卷，返回 paperId。单题失败重试/丢弃，保证组卷完成。
  Future<int> generatePaper({required int examId, required String title}) async {
    final exam = await repo.getExamConfig(examId);
    final modules = await repo.getModules(examId);
    final kpsByModule = <int, List<KnowledgePointInfo>>{};
    for (final m in modules) {
      kpsByModule[m.id] = await repo.getKnowledgePoints(m.id);
    }
    final targets = planTargets(
      modules: modules,
      kpsByModule: kpsByModule,
      distribution: exam.distribution,
      totalQuestions: exam.distribution.isEmpty ? 40 : 0,
    );

    final paperId = await repo.insertPaper(
        PaperData(examId: examId, title: title, status: 'generating'));

    var order = 1;
    for (final target in targets) {
      final syllabus = await repo.getSyllabus(target.knowledgePointId);
      final examples = await repo.getRealQuestions(target.knowledgePointId, limit: 2);
      final syllabusText = syllabus.map((s) => '[${s.requirement}] ${s.content}').join('\n');
      final examplesText = examples.map((q) =>
          '题干：${q.stem}\n选项：${q.options.join('；')}\n答案：${q.options[q.answerIndex]}\n解析：${q.explanation}').join('\n\n');
      final prompt = buildPrompt(
        template: exam.promptTemplate,
        subjectName: target.moduleName,
        questionType: exam.questionTypes.join('、'),
        structure: exam.distribution.entries.map((e) => '${e.key}:${e.value}题').join('，'),
        syllabus: syllabusText,
        examples: examplesText,
      );

      for (var i = 0; i < target.count; i++) {
        final q = await _generateOne(
            moduleId: target.moduleId, knowledgePointId: target.knowledgePointId, prompt: prompt);
        if (q != null) {
          final qid = await repo.insertQuestion(q);
          await repo.insertPaperQuestion(paperId, qid, order++);
        }
      }
    }
    return paperId;
  }

  Future<QuestionData?> _generateOne({
    required int moduleId,
    required int knowledgePointId,
    required String prompt,
  }) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final raw = await llm.generateJson(
            systemPrompt: '你是考研命题专家，只输出 JSON。', userPrompt: prompt);
        final json = jsonDecode(raw) as Map<String, dynamic>;
        if (validateGeneratedQuestion(json) != null) continue;
        final g = GeneratedQuestion.fromJson(json);
        return QuestionData(
          moduleId: moduleId, knowledgePointId: knowledgePointId,
          stem: g.stem, options: g.options, answerIndex: g.answerIndex,
          explanation: g.explanation, source: 'generated', difficulty: g.difficulty,
        );
      } catch (_) {
        continue;
      }
    }
    return null;
  }
}
```

- [ ] **Step 8: 运行确认通过**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test test/paper_planner_test.dart test/generation_service_test.dart"`
Expected: PASS。

- [ ] **Step 9: 提交**

```bash
git add lib/src/services/paper_planner.dart lib/src/services/generation_service.dart test/paper_planner_test.dart test/generation_service_test.dart
git commit -m "feat: 组卷规划与生成编排（端到端生成试卷）"
```

---

## Task 12: 最小 UI（配置 + 导入 + 生成 + 展示）

**Files:** Create `lib/src/ui/providers.dart`、`lib/src/ui/home_screen.dart`、Modify `lib/main.dart`

- [ ] **Step 1: providers**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database.dart';
import '../data/generation_repository.dart';
import '../services/generation_service.dart';
import '../services/llm_client.dart';

class ApiConfig {
  final String endpoint;
  final String apiKey;
  final String model;
  const ApiConfig({required this.endpoint, required this.apiKey, required this.model});
}

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase());
final repoProvider = Provider<GenerationRepository>(
    (ref) => DriftGenerationRepository(ref.watch(databaseProvider)));
final apiConfigProvider = StateProvider<ApiConfig>((ref) => const ApiConfig(
    endpoint: 'https://api.deepseek.com/v1', apiKey: '', model: 'deepseek-chat'));
final llmProvider = Provider<LLMClient>((ref) {
  final c = ref.watch(apiConfigProvider);
  return OpenAICompatibleClient(endpoint: c.endpoint, apiKey: c.apiKey, model: c.model);
});
final generationServiceProvider = Provider((ref) =>
    GenerationService(repo: ref.watch(repoProvider), llm: ref.watch(llmProvider)));
```

- [ ] **Step 2: home_screen（输入 API Key/大纲/真题，一键生成）**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/generation_repository.dart';
import '../models/models.dart';
import '../services/knowledge_tree_builder.dart';
import '../services/material_parser.dart';
import '../services/question_matcher.dart';
import '../services/weight_calculator.dart';
import 'providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _endpoint = TextEditingController(text: 'https://api.deepseek.com/v1');
  final _key = TextEditingController();
  final _model = TextEditingController(text: 'deepseek-chat');
  final _syllabus = TextEditingController();
  final _questions = TextEditingController();
  String _status = '';

  Future<void> _run() async {
    setState(() => _status = '开始…');
    ref.read(apiConfigProvider.notifier).state = ApiConfig(
        endpoint: _endpoint.text, apiKey: _key.text, model: _model.text);
    final repo = ref.read(repoProvider);
    final llm = ref.read(llmProvider);

    // 1. 大纲 -> 知识点树
    await KnowledgeTreeBuilder(llm: llm, repo: repo).build(examId: 1, syllabusText: _syllabus.text);
    setState(() => _status = '知识点分类完成，匹配真题…');

    // 2. 真题 -> 匹配知识点
    final kps = await repo.getAllKnowledgePoints(1);
    final matcher = QuestionMatcher(llm: llm);
    final qs = parseQuestions(_questions.text, moduleId: 1);
    for (final q in qs) {
      final qid = await repo.insertQuestion(q);
      final kpId = await matcher.match(question: q, knowledgePoints: kps);
      await repo.updateQuestionKnowledgePoint(qid, kpId);
    }
    setState(() => _status = '匹配完成，计算权重…');

    // 3. 频率 -> 权重
    final counts = await repo.getQuestionCountsByKnowledgePoint(1);
    final weights = computeWeights(counts);
    for (final e in weights.entries) {
      await repo.updateKnowledgePointWeight(e.key, e.value);
    }
    setState(() => _status = '权重完成，生成模拟卷…');

    // 4. 生成
    final paperId = await ref.read(generationServiceProvider)
        .generatePaper(examId: 1, title: '模拟卷 ${DateTime.now().millisecondsSinceEpoch}');
    final paperQs = await repo.getPaperQuestions(paperId);
    setState(() => _status = '完成，共 ${paperQs.length} 题');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('专业课模拟卷生成')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _endpoint, decoration: const InputDecoration(labelText: 'Endpoint')),
        TextField(controller: _key, decoration: const InputDecoration(labelText: 'API Key'), obscureText: true),
        TextField(controller: _model, decoration: const InputDecoration(labelText: 'Model')),
        const Divider(height: 32),
        TextField(controller: _syllabus, maxLines: 5, decoration: const InputDecoration(labelText: '大纲文本')),
        const SizedBox(height: 8),
        TextField(controller: _questions, maxLines: 8, decoration: const InputDecoration(labelText: '真题文本')),
        const SizedBox(height: 16),
        FilledButton(onPressed: _run, child: const Text('生成模拟卷')),
        const SizedBox(height: 16),
        Text(_status),
      ]),
    );
  }
}
```

> 说明：本里程碑用 `examId: 1` 占位，需先插入一条 `Exam` 记录（含 promptTemplate）。最简单做法：在 `main.dart` 首次启动时插入一条 408 示例考试（含 promptTemplate 与空 distribution，让权重推导题量）。见 Step 4。

- [ ] **Step 3: main.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/data/database.dart';
import 'src/ui/home_screen.dart';
import 'src/ui/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  await seedDefaultExam(db);
  runApp(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '专业课模拟卷',
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      home: const HomeScreen(),
    );
  }
}
```

- [ ] **Step 4: 插入默认 Exam 记录（启动时等待完成，避免竞态）**

在 `providers.dart` 里加公开初始化函数（不在 Provider 内 fire-and-forget）：

```dart
Future<void> seedDefaultExam(AppDatabase db) async {
  final count = await db.exams.count().getSingle();
  if (count > 0) return;
  await db.into(db.exams).insert(ExamsCompanion.insert(
    name: '408计算机学科专业基础',
    questionTypes: '["单选"]',
    distribution: '{}', // 空 = 由权重推导题量
    promptTemplate: '你是考研命题专家。请根据以下考纲要求，为「{科目名}」的「{题型}」生成题目。\n考试结构：{组卷结构}\n【本知识点考纲要求】\n{考纲内容}\n【往年真题样例（风格参考，不要照抄）】\n{真题样例}\n请生成 1 道单选题，严格按 JSON 输出：{"stem":"题干","options":["A","B","C","D"],"answer":0,"explanation":"解析","difficulty":"medium"}，answer 为正确选项下标(0-3)。',
  ));
}
```

（`ExamsCompanion` 来自 drift 生成的 `database.g.dart`，已由 database.dart 引入。）

- [ ] **Step 5: 确认编译 + 冒烟**

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat analyze"`
Expected: 无错误。

Run: `cmd //c "cd /d D:\408generator && D:\flutter\bin\flutter.bat test"`
Expected: 全部测试通过。

- [ ] **Step 6: 提交**

```bash
git add lib/ test/ pubspec.yaml
git commit -m "feat: 最小 UI（导入大纲/真题 -> 生成模拟卷）"
```

---

## 里程碑 1 完成标准

- `flutter test` 全绿。
- 运行 App：填 API Key → 粘贴大纲与真题 → 点「生成模拟卷」→ 得到一套按权重分布的单选题。
- 生成失败时（API 报错/JSON 非法）能重试、跳过，组卷流程不崩。

## 后续里程碑（本计划不含）

- 里程碑 2：知识点分类/匹配的**用户可改**界面（查看、编辑、重匹配）
- 里程碑 3：刷题（套题模式 + 自动判分 + `Attempt`）
- 里程碑 4：记录与分析（错题本 / 薄弱点 / 趋势 / 定向补强）
- 里程碑 5：Word/PDF 解析 + 多专业课配置界面
- 暂缓项：API Key 安全存储（flutter_secure_storage）、生成中断续生成、PDF 切图存图 + 视觉大模型描述
