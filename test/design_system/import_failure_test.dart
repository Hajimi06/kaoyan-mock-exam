import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/ui/json_import_preview_screen.dart';

import 'screens_test.dart' show sample;

void main() {
  testWidgets('any import issue blocks saving otherwise valid questions', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: StudyTheme.light,
          home: JsonImportPreviewScreen(
            questions: [sample],
            issues: const ['第 2 题：缺少图片 images/missing.png'],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final button = tester.widget<StudyButton>(
      find.widgetWithText(StudyButton, '无法导入，请修复文件'),
    );
    expect(button.onPressed, isNull);
    expect(find.textContaining('整包未导入'), findsOneWidget);
    expect(find.textContaining('images/missing.png'), findsOneWidget);
  });
}
