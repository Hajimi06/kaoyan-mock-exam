import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/services/app_log.dart';
import 'package:mock_exam/src/ui/app_log_screen.dart';

void main() {
  testWidgets('模型日志汇总当前显示范围内的实际用量', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final log = AppLogStore(db);
    await log.write(
      AppLogEvent.modelRequest,
      modelStage: ModelRequestStage.revision,
    );
    await log.write(
      AppLogEvent.modelRequest,
      modelStage: ModelRequestStage.generation,
      totalTokens: 12,
    );
    await log.write(
      AppLogEvent.modelRequest,
      modelStage: ModelRequestStage.review,
      inputTokens: 6,
      outputTokens: 2,
      totalTokens: 8,
    );
    await tester.pumpWidget(MaterialApp(home: AppLogScreen(store: log)));
    await tester.pumpAndSettle();
    expect(find.textContaining('20 tokens'), findsOneWidget);
    expect(find.text('生成 12 · 审核 8'), findsOneWidget);

    await tester.tap(find.text('信息 · 模型请求').first);
    await tester.pumpAndSettle();
    expect(find.text('输入 6 tokens'), findsOneWidget);
    expect(find.text('输出 2 tokens'), findsOneWidget);
  });

  testWidgets('quantitative cleanup displays the count before deleting', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final log = AppLogStore(db);
    await log.write(AppLogEvent.appStarted);
    await log.write(AppLogEvent.importRead);
    await tester.pumpWidget(MaterialApp(home: AppLogScreen(store: log)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('清理日志'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1');
    await tester.tap(find.text('预览清理'));
    await tester.pumpAndSettle();
    expect(find.textContaining('将删除 1 条'), findsOneWidget);
    expect(await log.count(), 2);
    await tester.tap(find.text('确认删除'));
    await tester.pumpAndSettle();
    expect((await log.read()).single.event, AppLogEvent.importRead);
  });

  test(
    'automatically prunes old entries and keeps the newest quantity',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      var now = DateTime.utc(2026, 10, 1);
      final log = AppLogStore(db, clock: () => now, maxEntries: 2);
      await log.write(AppLogEvent.appStarted);
      now = DateTime.utc(2026, 11, 1);
      await log.write(AppLogEvent.importRead);
      expect((await log.read()).single.event, AppLogEvent.importRead);
      await log.write(AppLogEvent.generationFinished);
      await log.write(AppLogEvent.archiveSaved);
      expect((await log.read()).map((row) => row.event), [
        AppLogEvent.archiveSaved,
        AppLogEvent.generationFinished,
      ]);
      now = DateTime.utc(2026, 12, 2);
      expect(await log.read(), isEmpty);
    },
  );

  test(
    'clears only the oldest confirmed entries and keeps newer writes',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final log = AppLogStore(db);
      await log.write(AppLogEvent.appStarted);
      await log.write(AppLogEvent.importRead);
      await log.write(AppLogEvent.archiveSaved);
      final preview = await log.previewCleanup(oldest: 2);
      await log.write(AppLogEvent.generationFinished);
      expect(await log.delete(preview), 2);
      expect(await log.delete(preview), 0);
      expect((await log.read()).map((row) => row.event), [
        AppLogEvent.generationFinished,
        AppLogEvent.archiveSaved,
      ]);
    },
  );

  test(
    'logs only safe exception details and applies level filtering',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final log = AppLogStore(db);
      await log.write(AppLogEvent.appStarted);
      await log.write(
        AppLogEvent.modelRequest,
        level: AppLogLevel.error,
        error: StateError(
          'API Key secret; C:/private/test.json; response body',
        ),
        stack: StackTrace.fromString(
          '#0 run (package:mock_exam/src/request.dart:12:3)\n'
          '#1 leak (file:///C:/private/test.dart:1:2)',
        ),
        statusCode: 401,
      );
      final row = (await log.read(level: AppLogLevel.error)).single;
      final encoded = row.toJson().toString();
      expect(encoded, contains('StateError'));
      expect(encoded, contains('src/request.dart:12:3'));
      expect(encoded, contains('401'));
      for (final secret in ['secret', 'private', 'response body']) {
        expect(encoded, isNot(contains(secret)));
      }
    },
  );
}
