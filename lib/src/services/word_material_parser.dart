import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

const _wordNamespaces = {
  'http://schemas.openxmlformats.org/wordprocessingml/2006/main',
  'http://purl.oclc.org/ooxml/wordprocessingml/main',
};

bool _word(XmlElement node, String name) =>
    node.name.local == name && _wordNamespaces.contains(node.namespaceUri);

String parseWordMaterial(List<int> bytes) {
  try {
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    final file = archive.findFile('word/document.xml');
    if (file == null || !file.isFile) {
      throw const FormatException('文件不是有效的 DOCX 文档');
    }
    if (file.size > 20 * 1024 * 1024) {
      throw const FormatException('Word 正文过大，请拆分文档后导入');
    }
    final document = XmlDocument.parse(utf8.decode(file.content));
    final bodies = document.descendants.whereType<XmlElement>().where(
      (e) => _word(e, 'body'),
    );
    if (bodies.length != 1) throw const FormatException('找不到 Word 正文');
    final text = _blocks(bodies.single).join('\n\n').trim();
    if (text.isEmpty) {
      throw const FormatException('文档中没有可提取的正文文字，请确认不是纯图片文档');
    }
    return text;
  } on FormatException {
    rethrow;
  } catch (_) {
    throw const FormatException('Word 解析失败，请检查文件是否损坏或加密，并另存为 DOCX 后重试');
  }
}

List<String> _blocks(XmlElement parent) {
  final result = <String>[];
  for (final node in parent.childElements) {
    if (_word(node, 'del') || _word(node, 'drawing') || _word(node, 'object')) {
      continue;
    }
    final String text;
    if (_word(node, 'p')) {
      text = _paragraph(node).trim();
    } else if (_word(node, 'tbl')) {
      text = _tableParts(node, 'tr')
          .map(
            (row) => _tableParts(
              row,
              'tc',
            ).map((cell) => _blocks(cell).join('\n')).join('\t'),
          )
          .join('\n')
          .trim();
    } else {
      result.addAll(_blocks(node));
      continue;
    }
    if (text.isNotEmpty) result.add(text);
  }
  return result;
}

String _paragraph(XmlElement parent) {
  final result = StringBuffer();
  for (final node in parent.childElements) {
    if (_word(node, 'del') || _word(node, 'drawing') || _word(node, 'object')) {
      continue;
    }
    if (_word(node, 't')) {
      result.write(node.innerText);
    } else if (_word(node, 'tab')) {
      result.write('\t');
    } else if (_word(node, 'br') || _word(node, 'cr')) {
      result.write('\n');
    } else {
      result.write(_paragraph(node));
    }
  }
  return result.toString();
}

Iterable<XmlElement> _tableParts(XmlElement parent, String name) sync* {
  for (final child in parent.childElements) {
    if (_word(child, name)) {
      yield child;
    } else if ([
      'sdt',
      'sdtContent',
      'customXml',
      'ins',
      'moveTo',
    ].any((wrapper) => _word(child, wrapper))) {
      yield* _tableParts(child, name);
    }
  }
}
