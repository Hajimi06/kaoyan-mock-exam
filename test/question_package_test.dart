import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mock_exam/src/services/question_package.dart';

void main() {
  final question = {
    'type': '单选',
    'stem': '题目',
    'options': ['甲', '乙'],
    'answer': 0,
    'images': ['images/a.png'],
  };
  List<int> bundle({bool image = true, String path = 'images/a.png'}) {
    final a = Archive();
    a.addFile(
      ArchiveFile.string(
        'manifest.json',
        jsonEncode({
          'formatVersion': 1,
          'questions': [question],
        }),
      ),
    );
    if (image) a.addFile(ArchiveFile(path, 3, [1, 2, 3]));
    return ZipEncoder().encode(a);
  }

  test('loads package images and preserves module', () {
    final result = parseQuestionPackage(bundle(), zipped: true, moduleId: 7);
    expect(result.questions.single.moduleId, 7);
    expect(result.images.keys, contains('images/a.png'));
  });
  test('loads a ZIP across the background isolate boundary', () async {
    final result = await parseQuestionPackageInBackground(
      bundle(),
      zipped: true,
      moduleId: -7,
    );
    final question = result.questions.single;
    expect(result.issues, isEmpty);
    expect(result.originalNumbers[question], 1);
    expect(question.moduleId, -7);
    expect(result.images['images/a.png'], [1, 2, 3]);
  });
  test('reports missing image with question number', () {
    final result = parseQuestionPackage(
      bundle(image: false),
      zipped: true,
      moduleId: 7,
    );
    expect(result.issues.single, contains('第 1 题'));
    expect(result.questions, isEmpty);
  });
  test('missing image includes exact path', () {
    final result = parseQuestionPackage(
      bundle(image: false),
      zipped: true,
      moduleId: 7,
    );
    expect(result.issues.single, contains('images/a.png'));
  });
  test(
    'bad shared image identifies original questions and skips each once',
    () {
      final result = parseQuestionPackage(bundle(), zipped: true, moduleId: 7);
      result.rejectImage('images/a.png', '图片损坏');
      expect(result.issues.single, contains('第 1 题'));
      expect(result.issues.single, contains('images/a.png'));
      expect(result.questions, isEmpty);
    },
  );
  test('rejects traversal entries', () {
    expect(
      () => parseQuestionPackage(
        bundle(path: '../evil.png'),
        zipped: true,
        moduleId: 7,
      ),
      throwsFormatException,
    );
  });
  test('rejects future versions', () {
    expect(
      () => parseQuestionPackage(
        utf8.encode('{"formatVersion":2,"questions":[]}'),
        zipped: false,
        moduleId: 1,
      ),
      throwsFormatException,
    );
  });
}
