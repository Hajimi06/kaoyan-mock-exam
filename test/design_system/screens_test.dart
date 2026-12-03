import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/ui/providers.dart';
import 'package:mock_exam/src/ui/home_screen.dart';
import 'package:mock_exam/src/ui/config_screen.dart';
import 'package:mock_exam/src/ui/settings_screen.dart';
import 'package:mock_exam/src/ui/knowledge_tree_screen.dart';
import 'package:mock_exam/src/ui/question_bank_screen.dart';
import 'package:mock_exam/src/ui/generated_screen.dart';
import 'package:mock_exam/src/ui/analysis_screen.dart';
import 'package:mock_exam/src/ui/paper_config_screen.dart';
import 'package:mock_exam/src/ui/manual_entry_screen.dart';
import 'package:mock_exam/src/ui/json_import_preview_screen.dart';
import 'package:mock_exam/src/ui/practice_screen.dart';
import 'package:mock_exam/src/ui/workspace_screen.dart';

final sample = QuestionData(
  id: 1,
  moduleId: 1,
  knowledgePointId: 1,
  stem: '已知一棵二叉树的先序序列与中序序列，以下哪一项能正确描述其结构？',
  options: [
    '先序序列的首个结点是根结点',
    '中序序列的首个结点一定是根结点',
    '任意两种遍历序列都能唯一确定二叉树',
    '所有叶子结点都位于同一层',
  ],
  answerIndex: 0,
  explanation: '先序遍历按照根、左子树、右子树的顺序访问结点。',
  source: 'real',
  difficulty: 'medium',
);
final exam = ExamConfig(
  id: 1,
  name: '408 计算机学科专业基础 · 第二轮复习',
  questionTypes: ['单选'],
  distribution: {'数据结构': 40},
  promptTemplate: defaultPromptTemplate,
);

class SelectedExam extends CurrentExamNotifier {
  @override
  int build() => 1;
}

class ScreenRepo implements GenerationRepository {
  @override
  dynamic noSuchMethod(Invocation i) {
    return switch (i.memberName) {
      #getExamConfig => Future.value(exam),
      #getAllExams => Future.value(<ExamConfig>[exam]),
      #getModules => Future.value(<ModuleInfo>[
        ModuleInfo(id: 1, name: '数据结构', orderIndex: 0),
      ]),
      #getChapters => Future.value(<ChapterInfo>[
        ChapterInfo(id: 1, moduleId: 1, name: '树与二叉树', orderIndex: 0),
      ]),
      #getAllKnowledgePoints ||
      #getKnowledgePoints => Future.value(<KnowledgePointInfo>[
        KnowledgePointInfo(id: 1, chapterId: 1, name: '二叉树的遍历与存储结构', weight: 1),
      ]),
      #getQuestionCountsByKnowledgePoint => Future.value(<int, int>{1: 3}),
      #getSyllabusForExam => Future.value(<int, List<SyllabusItemInfo>>{}),
      #getAllQuestions ||
      #getPaperQuestions ||
      #getWrongQuestions => Future.value(<QuestionData>[sample]),
      #getGroups => Future.value(<KpGroupInfo>[]),
      #getPapers => Future.value(<PaperData>[
        PaperData(
          id: 1,
          examId: 1,
          title: '数据结构 · 专项模拟卷',
          status: 'done',
          createdAt: DateTime(2026, 11, 14),
        ),
      ]),
      #getKnowledgePointAccuracy => Future.value(<KpAccuracy>[
        KpAccuracy(
          knowledgePointId: 1,
          knowledgePointName: '二叉树的遍历与存储结构',
          total: 10,
          correct: 4,
        ),
      ]),
      #getApiConfig => Future.value(
        const ApiConfig(
          endpoint: 'https://example.com/v1',
          apiKey: 'test-key',
          model: 'example-model',
        ),
      ),
      _ => super.noSuchMethod(i),
    };
  }
}

Future<void> capturePreview(
  WidgetTester tester,
  GlobalKey boundary,
  String name,
) => tester.runAsync(() async {
  final image =
      await (boundary.currentContext!.findRenderObject()!
              as RenderRepaintBoundary)
          .toImage(pixelRatio: 2);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final dir = Directory('docs/design-system/previews');
  await dir.create(recursive: true);
  await File('${dir.path}/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
  image.dispose();
});
void main() {
  const capture = bool.fromEnvironment('CAPTURE_DESIGN');
  setUpAll(() async {
    if (capture) {
      final font = FontLoader(StudyTypography.latinFamily);
      font.addFont(rootBundle.load('assets/fonts/Inter.ttf'));
      await font.load();
      final chinese = FontLoader('Noto Sans SC');
      chinese.addFont(rootBundle.load('assets/fonts/NotoSansSC.ttf'));
      await chinese.load();
      final icons = FontLoader('MaterialIcons');
      icons.addFont(
        File(
          'D:/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        ).readAsBytes().then((v) => ByteData.sublistView(v)),
      );
      await icons.load();
    }
  });
  final screens = <String, Widget>{
    'home': const HomeScreen(),
    'workspace': const WorkspaceScreen(),
    'configs': const ConfigScreen(),
    'settings': const SettingsScreen(),
    'knowledge': const KnowledgeTreeScreen(),
    'questions': const QuestionBankScreen(),
    'papers': const GeneratedScreen(),
    'analysis': const AnalysisScreen(),
    'generate': const PaperConfigScreen(),
    'entry': const ManualEntryScreen(type: kQuestionTypeSingle, count: 2),
    'import': JsonImportPreviewScreen(questions: [sample]),
    'practice': const PracticeScreen(paperId: 1, title: '专项练习'),
  };
  for (final size in [390.0, 320.0, 1280.0]) {
    final large = size == 320;
    for (final entry in screens.entries) {
      testWidgets(
        '${entry.key} ${size.toInt()}px ${large ? 'large text' : 'normal'}',
        (tester) async {
          await tester.binding.setSurfaceSize(Size(size, 900));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          final boundary = GlobalKey();
          var theme = large ? StudyTheme.dark : StudyTheme.light;

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                repoProvider.overrideWithValue(ScreenRepo()),
                currentExamProvider.overrideWith(SelectedExam.new),
              ],
              child: RepaintBoundary(
                key: boundary,
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: theme,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: TextScaler.linear(large ? 2 : 1)),
                    child: child!,
                  ),
                  home: entry.value,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          if (capture &&
              !large &&
              [
                'home',
                'workspace',
                'generate',
                'questions',
                'practice',
              ].contains(entry.key)) {
            await capturePreview(
              tester,
              boundary,
              '${entry.key}${size == 1280 ? '-desktop' : ''}',
            );
            if (entry.key == 'workspace' && size == 1280) {
              await tester.tap(find.byKey(const ValueKey('nav-papers')));
              await tester.pumpAndSettle();
              await tester.tap(find.text('数据结构 · 专项模拟卷'));
              await tester.pumpAndSettle();
              await capturePreview(
                tester,
                boundary,
                'workspace-practice-desktop',
              );
              await tester.tap(find.byKey(const ValueKey('nav-generate')));
              await tester.pumpAndSettle();
              await capturePreview(
                tester,
                boundary,
                'workspace-generate-desktop',
              );
              expect(tester.takeException(), isNull);
            }
          }
          for (var n = 0; n < 5; n++) {
            final scroll = find.byType(Scrollable).first;
            if (scroll.evaluate().isNotEmpty) {
              await tester.drag(scroll, const Offset(0, -450));
            }
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        },
      );
    }
  }
}
