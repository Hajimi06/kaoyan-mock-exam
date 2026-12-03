import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';

import 'word_material_parser.dart';

class WordMaterial {
  final String fileName;
  final String text;
  const WordMaterial({required this.fileName, required this.text});
}

Future<WordMaterial?> pickWordMaterial() async {
  final file = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(
        label: 'Word 文档 (.docx)',
        extensions: ['docx'],
        uniformTypeIdentifiers: [
          'org.openxmlformats.wordprocessingml.document',
        ],
        mimeTypes: [
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        ],
      ),
    ],
  );
  if (file == null) return null;
  if (!file.name.toLowerCase().endsWith('.docx')) {
    throw const FormatException('请选择 DOCX 文件；旧版 DOC 请先在 Word 中另存为 DOCX');
  }
  if (await file.length() > 30 * 1024 * 1024) {
    throw const FormatException('文件超过 30 MB，请拆分文档后导入');
  }
  final text = await compute(parseWordMaterial, await file.readAsBytes());
  return WordMaterial(fileName: file.name, text: text);
}
