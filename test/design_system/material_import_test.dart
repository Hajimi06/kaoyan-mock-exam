import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/ui/knowledge_tree_screen.dart';
import 'package:mock_exam/src/ui/providers.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/ui/word_material_provider.dart';
import 'package:mock_exam/src/ui/material_preview_screen.dart';
import 'package:mock_exam/src/services/word_material_import.dart';

import 'screens_test.dart' show ScreenRepo, SelectedExam;

class MaterialRepo extends ScreenRepo {
  @override
  Future<List<MaterialDocInfo>> getMaterials(int examId) async => [
    MaterialDocInfo(
      id: 1,
      title: '已导入教材.docx',
      rawText: '${'前段文字。' * 250}\n\n全文末尾标记',
    ),
  ];
  int? importedExam;
  int? claimedExam;
  String? importedText;
  String? importedTitle;
  @override
  Future<int> getUnassignedMaterialCount() async => 2;
  @override
  Future<int> insertMaterial(int examId, String title, String rawText) async {
    importedExam = examId;
    importedTitle = title;
    importedText = rawText;
    return 1;
  }

  @override
  Future<void> assignUnassignedMaterials(int examId) async {
    claimedExam = examId;
  }
}

void main() {
  for (final claim in [false, true]) {
    testWidgets(
      claim
          ? 'legacy claim uses current config'
          : 'material import uses current config',
      (tester) async {
        final repo = MaterialRepo();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              repoProvider.overrideWithValue(repo),
              wordMaterialPickerProvider.overrideWithValue(
                () async =>
                    const WordMaterial(fileName: '教材.docx', text: '教材文本'),
              ),
              currentExamProvider.overrideWith(SelectedExam.new),
            ],
            child: MaterialApp(
              theme: StudyTheme.light,
              home: const KnowledgeTreeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('参考资料'));
        await tester.pumpAndSettle();
        expect(find.textContaining('2 份旧资料'), findsOneWidget);
        if (claim) {
          await tester.ensureVisible(find.text('将全部未归属资料归入当前配置'));
          await tester.tap(find.text('将全部未归属资料归入当前配置'));
        } else {
          expect(find.byType(TextField), findsNothing);
          await tester.tap(find.text('选择 Word 文件'));
          await tester.pumpAndSettle();
          expect(find.text('教材.docx'), findsOneWidget);
          await tester.tap(find.text('导入'));
        }
        await tester.pumpAndSettle();
        expect(claim ? repo.claimedExam : repo.importedExam, 1);
        expect(claim ? repo.importedExam : repo.claimedExam, isNull);
        if (!claim) {
          expect(repo.importedText, '教材文本');
          expect(repo.importedTitle, '教材.docx');
        }
      },
    );
  }

  testWidgets('imported material can be reopened and read beyond the excerpt', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repoProvider.overrideWithValue(MaterialRepo()),
          currentExamProvider.overrideWith(SelectedExam.new),
        ],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const KnowledgeTreeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('参考资料'));
    await tester.pumpAndSettle();
    expect(find.text('已导入教材.docx'), findsOneWidget);
    await tester.ensureVisible(find.text('查看正文'));
    await tester.tap(find.text('查看正文'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('全文末尾标记'),
      300,
      scrollable: find.descendant(of: find.byType(MaterialPreviewScreen), matching: find.byType(Scrollable)).first,
    );
    expect(find.text('全文末尾标记'), findsOneWidget);
  });
}
