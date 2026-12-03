import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/word_material_parser.dart';

List<int> docxFixture(String body, {String prefix = 'w'}) {
  final xml =
      '<$prefix:document xmlns:$prefix="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<$prefix:body>$body</$prefix:body></$prefix:document>';
  final zip = Archive()
    ..addFile(
      ArchiveFile(
        'word/document.xml',
        utf8.encode(xml).length,
        utf8.encode(xml),
      ),
    );
  return ZipEncoder().encode(zip);
}

void main() {
  test('extracts Chinese runs, paragraph boundaries, tabs and line breaks', () {
    final text = parseWordMaterial(
      docxFixture(
        '<w:p><w:r><w:t>链</w:t></w:r><w:r><w:t>表 &amp; 栈</w:t>'
        '<w:tab/><w:t>定义</w:t><w:br/><w:t>下一行</w:t></w:r></w:p><w:p><w:r><w:t>第二段</w:t></w:r></w:p>',
      ),
    );
    expect(text, '链表 & 栈\t定义\n下一行\n\n第二段');
  });
  test('preserves table row and cell order without duplicating paragraphs', () {
    expect(
      parseWordMaterial(
        docxFixture(
          '<w:tbl><w:tr>'
          '<w:tc><w:p><w:r><w:t>栈</w:t></w:r></w:p></w:tc>'
          '<w:tc><w:p><w:r><w:t>后进先出</w:t></w:r></w:p></w:tc>'
          '</w:tr></w:tbl>',
        ),
      ),
      '栈\t后进先出',
    );
  });
  test('uses XML namespaces and omits deleted text and drawing text', () {
    expect(
      parseWordMaterial(
        docxFixture(
          '<x:p><x:del><x:r><x:delText>删掉</x:delText></x:r></x:del>'
          '<x:r><x:t>正文</x:t><x:drawing><x:t>图片文字</x:t></x:drawing></x:r></x:p>',
          prefix: 'x',
        ),
      ),
      '正文',
    );
  });
  test('rejects corrupt archives, non-Word archives and empty documents', () {
    for (final bytes in [
      <int>[1, 2, 3],
      ZipEncoder().encode(Archive()),
      docxFixture('<w:p/>'),
    ]) {
      expect(() => parseWordMaterial(bytes), throwsFormatException);
    }
  });

  test('reads table rows and cells inside Word content controls', () {
    expect(
      parseWordMaterial(
        docxFixture(
          '<w:tbl><w:sdt><w:sdtContent><w:tr>'
          '<w:sdt><w:sdtContent><w:tc><w:p><w:r><w:t>内容控件</w:t></w:r></w:p></w:tc></w:sdtContent></w:sdt>'
          '<w:tc><w:p><w:r><w:t>第二列</w:t></w:r></w:p></w:tc>'
          '</w:tr></w:sdtContent></w:sdt></w:tbl>',
        ),
      ),
      '内容控件\t第二列',
    );
  });
}
