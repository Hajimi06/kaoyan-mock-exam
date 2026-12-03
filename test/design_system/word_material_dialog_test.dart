import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/services/word_material_import.dart';
import 'package:mock_exam/src/ui/word_material_dialog.dart';
import 'package:mock_exam/src/ui/word_material_provider.dart';
import 'package:mock_exam/src/ui/material_preview_screen.dart';

void main() {
  Future<void> load(
    WidgetTester tester,
    Future<WordMaterial?> Function() picker,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [wordMaterialPickerProvider.overrideWithValue(picker)],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const WordMaterialDialog(examName: '测试配置', legacyCount: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder getImportButton() => find.widgetWithText(FilledButton, '导入');
  testWidgets('cancelled selection keeps import disabled', (tester) async {
    await load(tester, () async => null);
    await tester.tap(find.text('选择 Word 文件'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(getImportButton()).onPressed, isNull);
    expect(find.byType(TextField), findsNothing);
  });
  testWidgets('parse failure explains the error and cannot be imported', (
    tester,
  ) async {
    await load(tester, () async => throw const FormatException('文档中没有正文'));
    await tester.tap(find.text('选择 Word 文件'));
    await tester.pumpAndSettle();
    expect(find.text('文档中没有正文'), findsOneWidget);
    expect(tester.widget<FilledButton>(getImportButton()).onPressed, isNull);
  });
  testWidgets('pending parse prevents duplicate selection and import', (
    tester,
  ) async {
    final pending = Completer<WordMaterial?>();
    var calls = 0;
    await load(tester, () {
      calls++;
      return pending.future;
    });
    await tester.tap(find.text('选择 Word 文件'));
    await tester.pump();
    expect(tester.widget<FilledButton>(getImportButton()).onPressed, isNull);
    await tester.tap(find.text('正在读取与解析…'));
    expect(calls, 1);
    pending.complete(const WordMaterial(fileName: '教材.docx', text: '正文'));
    await tester.pumpAndSettle();
    expect(find.text('教材.docx'), findsOneWidget);
    expect(tester.widget<FilledButton>(getImportButton()).onPressed, isNotNull);
  });

  testWidgets('Word preview fits a phone with large text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          wordMaterialPickerProvider.overrideWithValue(
            () async =>
                WordMaterial(fileName: '计算机教材.docx', text: '正文段落。' * 300),
          ),
        ],
        child: MaterialApp(
          theme: StudyTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const WordMaterialDialog(examName: '408专业课', legacyCount: 2),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('选择 Word 文件'));
    await tester.tap(find.text('选择 Word 文件'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.widget<FilledButton>(getImportButton()).onPressed, isNotNull);
  });

  testWidgets('full pre-import preview returns to the selected file', (
    tester,
  ) async {
    await load(
      tester,
      () async =>
          WordMaterial(fileName: '教材.docx', text: '${'正文。' * 500}\n\n完整预览末尾'),
    );
    await tester.tap(find.text('选择 Word 文件'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('查看完整正文'));
    await tester.tap(find.text('查看完整正文'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('完整预览末尾'),
      250,
      scrollable: find.descendant(of: find.byType(MaterialPreviewScreen), matching: find.byType(Scrollable)).first,
    );
    expect(find.text('完整预览末尾'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('教材.docx'), findsOneWidget);
    expect(tester.widget<FilledButton>(getImportButton()).onPressed, isNotNull);
  });
}
