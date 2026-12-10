import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart' show compute;

import '../models/models.dart';
import 'question_json.dart';

class QuestionPackage {
  final List<QuestionData> questions;
  final Map<String, Uint8List> images;
  final List<String> issues;
  final Map<QuestionData, int> originalNumbers;
  QuestionPackage(
    this.questions,
    this.images,
    this.issues,
    this.originalNumbers,
  );

  void rejectImage(String path, String reason) {
    final affected = questions.where((q) => q.images.contains(path)).toList();
    for (final q in affected) {
      issues.add('第 ${originalNumbers[q]} 题：$reason：$path；请修复后重新导入整包');
      questions.remove(q);
    }
  }
}

Future<QuestionPackage> parseQuestionPackageInBackground(
  List<int> bytes, {
  required bool zipped,
  required int moduleId,
  Map<String, int> subjects = const {},
}) => compute(
  _parseQuestionPackageRequest,
  (bytes: bytes, zipped: zipped, moduleId: moduleId, subjects: subjects),
);

QuestionPackage _parseQuestionPackageRequest(
  ({List<int> bytes, bool zipped, int moduleId, Map<String, int> subjects}) request,
) => parseQuestionPackage(
  request.bytes,
  zipped: request.zipped,
  moduleId: request.moduleId,
  subjects: request.subjects,
);

QuestionPackage parseQuestionPackage(
  List<int> bytes, {
  required bool zipped,
  required int moduleId,
  Map<String, int> subjects = const {},
}) {
  if (bytes.length > 50 * 1024 * 1024) {
    throw const FormatException('题库文件不能超过50MB');
  }
  final images = <String, Uint8List>{};
  String text;
  if (zipped) {
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    var total = 0;
    final names = <String>{};
    for (final file in archive) {
      final path = file.name;
      if (path.startsWith('/') ||
          path.contains('\\') ||
          path.contains(':') ||
          path.split('/').contains('..') ||
          !names.add(path)) {
        throw const FormatException('题库包含非法或重复路径');
      }
      total += file.size;
      if (archive.length > 1000 ||
          total > 100 * 1024 * 1024 ||
          file.size > 20 * 1024 * 1024) {
        throw const FormatException('题库包解压内容过大');
      }
    }
    final manifest = archive.findFile('manifest.json');
    if (manifest == null || !manifest.isFile) {
      throw const FormatException('题库包根目录缺少manifest.json');
    }
    text = utf8.decode(manifest.content);
    for (final file in archive) {
      if (file.isFile &&
          RegExp(
            r'^images/.+\.(png|jpg|jpeg|webp)$',
            caseSensitive: false,
          ).hasMatch(file.name)) {
        images[file.name] = Uint8List.fromList(file.content);
      }
    }
  } else {
    text = utf8.decode(bytes);
  }
  final root = jsonDecode(text);
  if (root is! Map ||
      (root['formatVersion'] != null && root['formatVersion'] != 1)) {
    throw const FormatException('不支持的题库格式版本');
  }
  final entries = root['questions'];
  if (entries is! List || entries.length > 2000) {
    throw const FormatException('questions需为数组且最多2000题');
  }
  final questions = <QuestionData>[];
  final originalNumbers = <QuestionData, int>{};
  final issues = <String>[];
  for (var i = 0; i < entries.length; i++) {
    try {
      final q = parseQuestionsJson(
        jsonEncode({
          'questions': [entries[i]],
        }),
        moduleId,
        subjects: subjects,
      ).single;
      final missing = q.images.where((p) => !images.containsKey(p)).toList();
      if (missing.isNotEmpty) {
        throw FormatException(
          '缺少图片或格式不支持：${missing.join('、')}。请检查ZIP内images目录和文件名（支持PNG/JPEG/WebP）',
        );
      }
      questions.add(q);
      originalNumbers[q] = i + 1;
    } catch (e) {
      issues.add('第 ${i + 1} 题：$e');
    }
  }
  return QuestionPackage(questions, images, issues, originalNumbers);
}
