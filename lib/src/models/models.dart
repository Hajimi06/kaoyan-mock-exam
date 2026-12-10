import 'dart:convert';

const defaultPromptTemplate =
    '你是考研命题专家。请根据以下考纲要求，为「{科目名}」的「{题型}」生成题目。\n考试结构：{组卷结构}\n【本知识点考纲要求】\n{考纲内容}\n【往年真题样例（风格参考，不要照抄）】\n{真题样例}\n【参考资料】\n{参考资料}';

const legacyDefaultPromptTemplate =
    '$defaultPromptTemplate\n'
    '请生成 1 道单选题，严格按 JSON 输出：{"stem":"题干","options":["A","B","C","D"],"answer":0,"explanation":"解析","difficulty":"medium"}，answer 为正确选项下标(0-3)。';

class ApiConfig {
  final String endpoint;
  final String apiKey;
  final String model;
  final bool supportsVision;
  final ImageApiConfig imageConfig;
  const ApiConfig({
    required this.endpoint,
    required this.apiKey,
    required this.model,
    this.supportsVision = false,
    this.imageConfig = const ImageApiConfig(),
  });
  static const empty = ApiConfig(
    endpoint: 'https://api.deepseek.com/v1',
    apiKey: '',
    model: 'deepseek-chat',
  );
}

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
    questionTypes: (jsonDecode(row['questionTypes'] as String) as List)
        .cast<String>(),
    distribution: (jsonDecode(row['distribution'] as String) as Map).map(
      (k, v) => MapEntry(k.toString(), (v as num).toInt()),
    ),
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
  KnowledgePointInfo({
    required this.id,
    required this.chapterId,
    required this.name,
    required this.weight,
  });
}

class ChapterInfo {
  final int id;
  final int moduleId;
  final String name;
  final int orderIndex;
  ChapterInfo({
    required this.id,
    required this.moduleId,
    required this.name,
    required this.orderIndex,
  });
}

/// 固定合并组：把若干知识点合并成一组，每组固定出题数。
class KpGroupInfo {
  final int id;
  final String name;
  final int fixedCount;
  final List<int> knowledgePointIds;
  KpGroupInfo({
    required this.id,
    required this.name,
    required this.fixedCount,
    required this.knowledgePointIds,
  });
}

class SyllabusItemInfo {
  final int id;
  final int knowledgePointId;
  final String requirement;
  final String content;
  final double weight;
  SyllabusItemInfo({
    required this.id,
    required this.knowledgePointId,
    required this.requirement,
    required this.content,
    this.weight = 1,
  });
}

class RequirementInfo extends SyllabusItemInfo {
  final int moduleId, chapterId;
  final int? outlineOrder;
  final String moduleName, knowledgePointName, path;
  RequirementInfo({
    required super.id,
    required super.knowledgePointId,
    required super.requirement,
    required super.content,
    required super.weight,
    required this.moduleId,
    required this.chapterId,
    required this.moduleName,
    required this.knowledgePointName,
    required this.path,
    this.outlineOrder,
  });
}

const kQuestionTypeSingle = '单选';
const kQuestionTypeMultiple = '多选';
const kQuestionTypeBlank = '填空';
const kQuestionTypeAnswer = '解答';
const kQuestionTypes = [
  kQuestionTypeSingle,
  kQuestionTypeMultiple,
  kQuestionTypeBlank,
  kQuestionTypeAnswer,
];

const defaultQuestionPoints = {
  kQuestionTypeSingle: 2,
  kQuestionTypeMultiple: 3,
  kQuestionTypeBlank: 2,
  kQuestionTypeAnswer: 10,
};

bool validQuestionPoints(int? points) =>
    points != null && points >= 1 && points <= 1000;

typedef QuestionExamSource = ({
  String? examCode,
  int? year,
  int? questionNumber,
});

class QuestionData {
  final QuestionExamSource? examSource;
  final int? paperPoints;
  int get points => paperPoints ?? defaultQuestionPoints[type] ?? 2;
  final List<String> knowledgePoints;
  final int? id;
  final int moduleId;
  final int? chapterId;
  final int? knowledgePointId;
  final int? syllabusItemId;
  final String stem;
  final List<String> options;
  final int answerIndex;
  final String explanation;
  final String source; // real | generated
  final String difficulty; // easy | medium | hard
  final String type; // 单选/多选/填空/解答
  final String? answerJson; // 多选=正确下标数组；填空/解答=各空/各小题答案数组
  final List<String> images; // 题目配图的本地路径
  final bool hasFigure;
  QuestionData({
    this.examSource,
    this.paperPoints,
    this.knowledgePoints = const [],
    this.id,
    required this.moduleId,
    this.chapterId,
    this.knowledgePointId,
    this.syllabusItemId,
    required this.stem,
    required this.options,
    required this.answerIndex,
    required this.explanation,
    required this.source,
    required this.difficulty,
    this.type = kQuestionTypeSingle,
    this.answerJson,
    this.images = const [],
    this.hasFigure = false,
  });

  QuestionData copyWith({
    List<String>? images,
    List<String>? knowledgePoints,
  }) => QuestionData(
    examSource: examSource,
    paperPoints: paperPoints,
    knowledgePoints: knowledgePoints ?? this.knowledgePoints,
    id: id,
    moduleId: moduleId,
    chapterId: chapterId,
    knowledgePointId: knowledgePointId,
    syllabusItemId: syllabusItemId,
    stem: stem,
    options: options,
    answerIndex: answerIndex,
    explanation: explanation,
    source: source,
    difficulty: difficulty,
    type: type,
    answerJson: answerJson,
    images: images ?? this.images,
    hasFigure: hasFigure,
  );
}

class PaperData {
  final int? id;
  final int examId;
  final String title;
  final String status;
  final DateTime? createdAt;
  PaperData({
    this.id,
    required this.examId,
    required this.title,
    required this.status,
    this.createdAt,
  });
}

class AttemptData {
  final int? id;
  final int questionId;
  final int? paperId;
  final int userAnswer; // 单选下标；其他题型使用 userAnswerJson
  final String? userAnswerJson;
  final String gradingMethod;
  final bool isCorrect;
  final int timeSpentMs;
  AttemptData({
    this.id,
    required this.questionId,
    this.paperId,
    required this.userAnswer,
    this.userAnswerJson,
    this.gradingMethod = 'automatic',
    required this.isCorrect,
    required this.timeSpentMs,
  });
}

class KpAccuracy {
  final int knowledgePointId;
  final String knowledgePointName;
  final int total;
  final int correct;
  KpAccuracy({
    required this.knowledgePointId,
    required this.knowledgePointName,
    required this.total,
    required this.correct,
  });
  double get accuracy => total == 0 ? 0 : correct / total;
}

class GenerationTarget {
  final int moduleId;
  final String moduleName;
  final int knowledgePointId;
  final String knowledgePointName;
  final int count;
  final SyllabusItemInfo? syllabusItem;
  final String path;
  final int? chapterId;
  GenerationTarget({
    required this.moduleId,
    required this.moduleName,
    required this.knowledgePointId,
    required this.knowledgePointName,
    required this.count,
    this.syllabusItem,
    this.path = '',
    this.chapterId,
  });
}

/// LLM 生成题目的 JSON 模型。
class GeneratedQuestion {
  final String stem;
  final List<String> options;
  final int answerIndex;
  final String explanation;
  final String difficulty;
  final String type;
  final String? answerJson;
  final Map<String, dynamic>? figure;
  GeneratedQuestion({
    required this.stem,
    required this.options,
    required this.answerIndex,
    required this.explanation,
    required this.difficulty,
    this.type = kQuestionTypeSingle,
    this.answerJson,
    this.figure,
  });
  factory GeneratedQuestion.fromJson(Map<String, dynamic> j) {
    final type = j['type'] as String? ?? kQuestionTypeSingle;
    return GeneratedQuestion(
      stem: j['stem'] as String,
      options: (j['options'] as List? ?? []).cast<String>(),
      answerIndex: type == kQuestionTypeSingle ? j['answer'] as int : -1,
      explanation: j['explanation'] as String? ?? '',
      difficulty: j['difficulty'] as String? ?? 'medium',
      type: type,
      figure: j['figure'] as Map<String, dynamic>?,
      answerJson: type == kQuestionTypeSingle
          ? null
          : jsonEncode(
              type == kQuestionTypeMultiple ? j['answer'] : j['answers'],
            ),
    );
  }
  Map<String, dynamic> toJson() => {
    'type': type,
    'stem': stem,
    'options': options,
    if (type == kQuestionTypeSingle) 'answer': answerIndex,
    if (type == kQuestionTypeMultiple) 'answer': jsonDecode(answerJson!),
    if (type == kQuestionTypeBlank || type == kQuestionTypeAnswer)
      'answers': jsonDecode(answerJson!),
    'explanation': explanation,
    'difficulty': difficulty,
    if (figure != null) 'figure': figure,
  };
}

/// LLM 生成知识点树的 JSON 模型（大纲 → 知识点分类）。
class KnowledgeTreeData {
  final List<KtModule> modules;
  KnowledgeTreeData(this.modules);
  factory KnowledgeTreeData.fromJson(Map<String, dynamic> j) =>
      KnowledgeTreeData(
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
    (j['chapters'] as List)
        .map((c) => KtChapter.fromJson(c as Map<String, dynamic>))
        .toList(),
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

class MaterialDocInfo {
  final int id;
  final String title;
  final String rawText;
  const MaterialDocInfo({
    required this.id,
    required this.title,
    required this.rawText,
  });
}

class ImageApiConfig {
  final String endpoint, apiKey, model;
  const ImageApiConfig({this.endpoint = '', this.apiKey = '', this.model = ''});
  bool get isConfigured =>
      endpoint.isNotEmpty && apiKey.isNotEmpty && model.isNotEmpty;
  Map<String, String> toJson() => {
    'endpoint': endpoint,
    'apiKey': apiKey,
    'model': model,
  };
  factory ImageApiConfig.fromJson(Map<String, dynamic> j) => ImageApiConfig(
    endpoint: j['endpoint'] as String? ?? '',
    apiKey: j['apiKey'] as String? ?? '',
    model: j['model'] as String? ?? '',
  );
}
