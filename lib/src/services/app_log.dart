import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../data/database.dart';

enum AppLogLevel {
  info('信息'),
  warning('警告'),
  error('错误');

  final String label;
  const AppLogLevel(this.label);
}

enum AppLogCategory {
  app('应用'),
  imports('资料导入'),
  generation('组卷'),
  model('模型服务'),
  practice('作答与批阅'),
  settings('设置');

  final String label;
  const AppLogCategory(this.label);
}

enum ModelRequestStage {
  generation('生成'),
  review('审核'),
  revision('修改');

  final String label;
  const ModelRequestStage(this.label);
}

enum AppLogEvent {
  appStarted(AppLogCategory.app, '应用启动'),
  startupFailed(AppLogCategory.app, '启动失败'),
  frameworkError(AppLogCategory.app, '界面运行异常'),
  runtimeError(AppLogCategory.app, '未捕获异常'),
  importRead(AppLogCategory.imports, '题库文件校验'),
  importSaved(AppLogCategory.imports, '真题导入保存'),
  materialRead(AppLogCategory.imports, '参考资料读取'),
  generationStarted(AppLogCategory.generation, '开始组卷'),
  generationFinished(AppLogCategory.generation, '组卷结果'),
  generationCancelled(AppLogCategory.generation, '组卷取消'),
  candidateRejected(AppLogCategory.generation, '候选题未通过校验或审核'),
  modelRequest(AppLogCategory.model, '模型请求'),
  imageModelRequest(AppLogCategory.model, '图片模型请求'),
  practiceRead(AppLogCategory.practice, '读取练习试卷'),
  attemptSaved(AppLogCategory.practice, '作答保存'),
  archiveSaved(AppLogCategory.practice, '批阅档案保存'),
  settingsRead(AppLogCategory.settings, '读取模型设置'),
  settingsSaved(AppLogCategory.settings, '保存模型设置');

  final AppLogCategory category;
  final String label;
  const AppLogEvent(this.category, this.label);
}

class AppLogEntry {
  final DateTime timestamp;
  final AppLogLevel level;
  final AppLogEvent event;
  final Map<String, dynamic> details;

  const AppLogEntry(this.timestamp, this.level, this.event, this.details);

  Map<String, Object> toJson() => {
    'timestamp': timestamp.toUtc().toIso8601String(),
    'level': level.name,
    'category': event.category.name,
    'event': event.name,
    'details': details,
  };
}

class AppLogCleanup {
  final List<int> _ids;
  AppLogCleanup._(Iterable<int> ids) : _ids = List.unmodifiable(ids);
  int get count => _ids.length;
}

class AppLogStore {
  static const retentionDays = 30;
  static const defaultMaxEntries = 5000;
  static final _appFrame = RegExp(
    r'package:mock_exam/([a-zA-Z0-9_/-]+\.dart:\d+:\d+)',
  );
  static final _safeType = RegExp(r'^\w{1,80}$');

  final AppDatabase _db;
  final DateTime Function() _clock;
  final int maxEntries;

  AppLogStore(
    this._db, {
    DateTime Function()? clock,
    this.maxEntries = defaultMaxEntries,
  }) : _clock = clock ?? DateTime.now;

  Future<void> write(
    AppLogEvent event, {
    AppLogLevel level = AppLogLevel.info,
    Object? error,
    StackTrace? stack,
    int? count,
    int? expected,
    int? durationMs,
    int? statusCode,
    ModelRequestStage? modelStage,
    int? inputTokens,
    int? outputTokens,
    int? totalTokens,
  }) async {
    final now = _clock();
    final type = error?.runtimeType.toString();
    final frames = stack == null
        ? const <String>[]
        : _appFrame
              .allMatches(stack.toString())
              .take(8)
              .map((m) => m[1]!)
              .toList();
    final details = {
      if (type != null) 'errorType': _safeType.hasMatch(type) ? type : 'Error',
      if (frames.isNotEmpty) 'frames': frames,
      'count': ?count,
      'expected': ?expected,
      'durationMs': ?durationMs,
      'statusCode': ?statusCode,
      'modelStage': ?modelStage?.name,
      'inputTokens': ?inputTokens,
      'outputTokens': ?outputTokens,
      'totalTokens': ?totalTokens,
    };
    await _db.transaction(() async {
      await _db.customInsert(
        'INSERT INTO app_logs(timestamp_ms,level,event,details_json) VALUES(?,?,?,?)',
        variables: [
          Variable(now.millisecondsSinceEpoch),
          Variable(level.name),
          Variable(event.name),
          Variable(jsonEncode(details)),
        ],
      );
      await _pruneExpired(now);
      await _db.customUpdate(
        'DELETE FROM app_logs WHERE id <= '
        '(SELECT id FROM app_logs ORDER BY id DESC LIMIT 1 OFFSET ?)',
        variables: [Variable(maxEntries)],
      );
    });
  }

  Future<int> _pruneExpired(DateTime now) => _db.customUpdate(
    'DELETE FROM app_logs WHERE timestamp_ms < ?',
    variables: [
      Variable(
        now
            .subtract(const Duration(days: retentionDays))
            .millisecondsSinceEpoch,
      ),
    ],
  );

  Future<List<AppLogEntry>> read({
    AppLogLevel? level,
    AppLogCategory? category,
    int limit = 200,
  }) async {
    await _pruneExpired(_clock());
    final events = AppLogEvent.values
        .where((event) => event.category == category)
        .toList();
    final where = [
      if (level != null) 'level=?',
      if (category != null)
        'event IN (${List.filled(events.length, '?').join(',')})',
    ];
    final rows = await _db
        .customSelect(
          'SELECT timestamp_ms,level,event,details_json FROM app_logs '
          '${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')} '}ORDER BY id DESC LIMIT ?',
          variables: [
            if (level != null) Variable(level.name),
            if (category != null)
              for (final event in events) Variable(event.name),
            Variable(limit),
          ],
        )
        .get();
    return [
      for (final row in rows)
        AppLogEntry(
          DateTime.fromMillisecondsSinceEpoch(
            row.read<int>('timestamp_ms'),
            isUtc: true,
          ),
          AppLogLevel.values.byName(row.read<String>('level')),
          AppLogEvent.values.byName(row.read<String>('event')),
          jsonDecode(row.read<String>('details_json')) as Map<String, dynamic>,
        ),
    ];
  }

  Future<int> count() async {
    final row = await _db
        .customSelect('SELECT COUNT(*) AS n FROM app_logs')
        .getSingle();
    return row.read<int>('n');
  }

  Future<AppLogCleanup> previewCleanup({
    int? oldest,
    int? olderThanDays,
  }) async {
    if (oldest != null && oldest < 1 ||
        olderThanDays != null && olderThanDays < 1) {
      throw ArgumentError('清理数量或保留天数必须为正数');
    }
    final now = _clock();
    await _pruneExpired(now);
    final rows = await _db
        .customSelect(
          'SELECT id FROM app_logs '
          '${olderThanDays == null ? '' : 'WHERE timestamp_ms < ? '}'
          'ORDER BY id ASC${oldest == null ? '' : ' LIMIT ?'}',
          variables: [
            if (olderThanDays != null)
              Variable(
                now
                    .subtract(Duration(days: olderThanDays))
                    .millisecondsSinceEpoch,
              ),
            if (oldest != null) Variable(oldest),
          ],
        )
        .get();
    return AppLogCleanup._(rows.map((row) => row.read<int>('id')));
  }

  Future<int> delete(AppLogCleanup cleanup) => _db.transaction(() async {
    var deleted = 0;
    for (var offset = 0; offset < cleanup.count; offset += 400) {
      final ids = cleanup._ids.sublist(
        offset,
        min(offset + 400, cleanup.count),
      );
      deleted += await _db.customUpdate(
        'DELETE FROM app_logs WHERE id IN (${List.filled(ids.length, '?').join(',')})',
        variables: [for (final id in ids) Variable(id)],
      );
    }
    return deleted;
  });
}

abstract final class AppLog {
  static AppLogStore? store;

  static void record(
    AppLogEvent event, {
    AppLogLevel level = AppLogLevel.info,
    Object? error,
    StackTrace? stack,
    int? count,
    int? expected,
    int? durationMs,
    int? statusCode,
    ModelRequestStage? modelStage,
    int? inputTokens,
    int? outputTokens,
    int? totalTokens,
  }) {
    final target = store;
    if (target == null) return;
    unawaited(
      target
          .write(
            event,
            level: level,
            error: error,
            stack: stack,
            count: count,
            expected: expected,
            durationMs: durationMs,
            statusCode: statusCode,
            modelStage: modelStage,
            inputTokens: inputTokens,
            outputTokens: outputTokens,
            totalTokens: totalTokens,
          )
          .catchError((Object _) {}),
    );
  }
}
