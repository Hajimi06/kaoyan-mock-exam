import 'dart:convert';

import 'package:archive/archive.dart';

import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';

import 'database.dart';

class SourceRepository {
  final AppDatabase db;
  SourceRepository(this.db);
  Future<int> preserve(String path, String name) async {
    final bytes = await File(path).readAsBytes();
    final hash = sha256.convert(bytes).toString();
    final existing = await db
        .customSelect(
          'SELECT id FROM source_documents WHERE file_hash=?',
          variables: [Variable(hash)],
        )
        .getSingleOrNull();
    if (existing != null) return existing.read<int>('id');
    final support = await getApplicationSupportDirectory();
    final directory = await Directory('${support.path}/sources')
        .create(recursive: true);
    final target = File('${directory.path}/$hash');
    if (!await target.exists()) await target.writeAsBytes(bytes, flush: true);
    return db.customInsert(
      'INSERT INTO source_documents(file_name,file_path,file_hash,file_type) VALUES(?,?,?,?)',
      variables: [
        Variable(name),
        Variable(target.path),
        Variable(hash),
        Variable(name.split('.').last.toLowerCase()),
      ],
    );
  }

  Future<void> link(
    int questionId,
    int documentId,
    int number,
    List<String> images,
  ) async {
    await db.customInsert(
      'INSERT INTO question_sources(question_id,source_doc_id,original_number) VALUES(?,?,?)',
      variables: [Variable(questionId), Variable(documentId), Variable(number)],
    );
    for (final image in images) {
      await db.customInsert(
        'INSERT INTO image_chunks(question_id,path) VALUES(?,?)',
        variables: [Variable(questionId), Variable(image)],
      );
    }
  }

  Future<String> originalText(int questionId) async {
    final row = await db
        .customSelect(
          'SELECT d.file_path,d.file_type FROM question_sources s JOIN source_documents d ON d.id=s.source_doc_id WHERE s.question_id=?',
          variables: [Variable(questionId)],
        )
        .getSingleOrNull();
    if (row == null) return '没有可查看的来源原件';
    final bytes = await File(row.read<String>('file_path')).readAsBytes();
    if (row.read<String>('file_type') == 'zip') {
      final manifest = ZipDecoder()
          .decodeBytes(bytes)
          .findFile('manifest.json');
      if (manifest == null) return '原件缺少manifest.json';
      return utf8.decode(manifest.content);
    }
    return utf8.decode(bytes);
  }

  Future<String> describe(int questionId) async {
    final row = await db
        .customSelect(
          'SELECT d.*,s.original_number,s.page_index FROM question_sources s JOIN source_documents d ON d.id=s.source_doc_id WHERE s.question_id=?',
          variables: [Variable(questionId)],
        )
        .getSingleOrNull();
    if (row == null) return '该题暂无来源记录（手工录入或历史数据）';
    final exists = await File(row.read<String>('file_path')).exists();
    return '来源：${row.read<String>('file_name')}\n原题号：${row.readNullable<int>('original_number') ?? "未记录"}\nSHA-256：${row.read<String>('file_hash')}\n原件：${exists ? "已保存在应用内" : "文件缺失"}';
  }
}
