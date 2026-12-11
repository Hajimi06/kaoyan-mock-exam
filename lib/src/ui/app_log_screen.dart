import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design_system/design_system.dart';
import '../services/app_log.dart';

enum _CleanupMode {
  oldest('删除最早的 N 条'),
  olderThan('删除 N 天以前的日志'),
  all('删除全部日志');

  final String label;
  const _CleanupMode(this.label);
}

class AppLogScreen extends StatefulWidget {
  final AppLogStore store;
  const AppLogScreen({super.key, required this.store});

  @override
  State<AppLogScreen> createState() => _AppLogScreenState();
}

class _AppLogScreenState extends State<AppLogScreen> {
  AppLogLevel? _level;
  AppLogCategory? _category;
  bool _cleaning = false;
  int _limit = 200;
  late Future<({List<AppLogEntry> entries, int total})> _data = _load();

  Future<({List<AppLogEntry> entries, int total})> _load() async {
    final entries = await widget.store.read(
      level: _level,
      category: _category,
      limit: _limit + 1,
    );
    return (entries: entries, total: await widget.store.count());
  }

  void _refresh() => setState(() => _data = _load());

  void _notice(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _copy(List<AppLogEntry> rows) async {
    try {
      await Clipboard.setData(
        ClipboardData(
          text: rows.map((row) => jsonEncode(row.toJson())).join('\n'),
        ),
      );
      _notice('已复制 ${rows.length} 条诊断日志');
    } catch (_) {
      _notice('复制日志失败');
    }
  }

  Future<void> _cleanup() async {
    if (_cleaning) return;
    setState(() => _cleaning = true);
    try {
      final choice = await showDialog<({_CleanupMode mode, int count})>(
        context: context,
        builder: (_) => const _CleanupDialog(),
      );
      if (!mounted || choice == null) return;
      final preview = await widget.store.previewCleanup(
        oldest: choice.mode == _CleanupMode.oldest ? choice.count : null,
        olderThanDays: choice.mode == _CleanupMode.olderThan
            ? choice.count
            : null,
      );
      if (!mounted) return;
      if (preview.count == 0) {
        _notice('没有符合条件的日志');
        return;
      }
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => StudyDialog(
          title: const Text('确认清理应用日志'),
          content: Text('将删除 ${preview.count} 条应用日志。删除后无法恢复。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消'),
            ),
            StudyButton(
              label: '确认删除',
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      final deleted = await widget.store.delete(preview);
      if (mounted) _refresh();
      _notice('已删除 $deleted 条日志');
    } catch (_) {
      _notice('清理失败，请重试');
    } finally {
      if (mounted) setState(() => _cleaning = false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _data,
    builder: (context, snapshot) {
      final all = snapshot.data?.entries ?? const <AppLogEntry>[];
      final rows = all.take(_limit).toList();
      final hasMore = all.length > _limit;
      final tokensByStage = <String?, int>{};
      for (final row in rows) {
        if (row.event != AppLogEvent.modelRequest) continue;
        if (row.details['totalTokens'] case final int total) {
          final stage = row.details['modelStage'] as String?;
          tokensByStage.update(
            stage,
            (count) => count + total,
            ifAbsent: () => total,
          );
        }
      }
      return StudyScaffold(
        title: '应用日志',
        actions: [
          IconButton(
            tooltip: '刷新日志',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
          TextButton(
            onPressed: _cleaning ? null : _cleanup,
            child: const Text('清理日志'),
          ),
        ],
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: rows.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              return StudyPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('自动保留最近 30 天内的最新 5,000 条日志。'),
                    if (snapshot.hasData)
                      Text(
                        '共 ${snapshot.data!.total} 条 · 当前显示 ${rows.length} 条',
                      ),
                    if (tokensByStage.isNotEmpty)
                      Text(
                        '当前显示日志的已知用量 · '
                        '${tokensByStage.values.fold<int>(0, (sum, count) => sum + count)} tokens',
                      ),
                    if (tokensByStage.keys.any((stage) => stage != null))
                      Text(
                        [
                          for (final stage in ModelRequestStage.values)
                            if (tokensByStage[stage.name] case final int tokens)
                              '${stage.label} $tokens',
                          if (tokensByStage[null] case final int tokens)
                            '其他 $tokens',
                        ].join(' · '),
                      ),
                    Wrap(
                      spacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        DropdownButton<AppLogLevel>(
                          value: _level,
                          hint: const Text('全部级别'),
                          items: [
                            const DropdownMenuItem(child: Text('全部级别')),
                            for (final level in AppLogLevel.values)
                              DropdownMenuItem(
                                value: level,
                                child: Text(level.label),
                              ),
                          ],
                          onChanged: (level) => setState(() {
                            _level = level;
                            _limit = 200;
                            _data = _load();
                          }),
                        ),
                        DropdownButton<AppLogCategory>(
                          value: _category,
                          hint: const Text('全部类别'),
                          items: [
                            const DropdownMenuItem(child: Text('全部类别')),
                            for (final category in AppLogCategory.values)
                              DropdownMenuItem(
                                value: category,
                                child: Text(category.label),
                              ),
                          ],
                          onChanged: (category) => setState(() {
                            _category = category;
                            _limit = 200;
                            _data = _load();
                          }),
                        ),
                        TextButton(
                          onPressed:
                              rows.isEmpty ||
                                  snapshot.connectionState !=
                                      ConnectionState.done
                              ? null
                              : () => _copy(rows),
                          child: const Text('复制当前日志'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }
            if (index == rows.length + 1) {
              if (snapshot.hasError) {
                return const StudyStateView(title: '日志读取失败');
              }
              if (snapshot.connectionState != ConnectionState.done) {
                return const StudyStateView(title: '正在读取日志', loading: true);
              }
              if (rows.isEmpty) {
                return const StudyStateView(title: '没有符合条件的日志');
              }
              if (hasMore) {
                return TextButton(
                  onPressed: () => setState(() {
                    _limit += 200;
                    _data = _load();
                  }),
                  child: const Text('加载更早的日志'),
                );
              }
              return const SizedBox.shrink();
            }
            final row = rows[index - 1];
            final time = row.timestamp.toLocal().toString().substring(0, 19);
            final details = row.details;
            return Card(
              child: ExpansionTile(
                title: Text('${row.level.label} · ${row.event.label}'),
                subtitle: Text('$time · ${row.event.category.label}'),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (details['count'] case final int count) Text('数量 $count'),
                  if (details['expected'] case final int expected)
                    Text('目标数量 $expected'),
                  if (details['durationMs'] case final int ms)
                    Text('耗时 $ms 毫秒'),
                  if (details['statusCode'] case final int code)
                    Text('HTTP $code'),
                  for (final stage in ModelRequestStage.values)
                    if (details['modelStage'] == stage.name)
                      Text('组卷阶段 ${stage.label}'),
                  if (details['inputTokens'] case final int tokens)
                    Text('输入 $tokens tokens'),
                  if (details['outputTokens'] case final int tokens)
                    Text('输出 $tokens tokens'),
                  if (details['totalTokens'] case final int tokens)
                    Text('合计 $tokens tokens'),
                  if (details['errorType'] case final String type)
                    Text('异常类型 $type'),
                  if (details['frames'] case final List frames)
                    SelectableText(frames.join('\n')),
                  if (details.isEmpty) const Text('无附加信息'),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

class _CleanupDialog extends StatefulWidget {
  const _CleanupDialog();

  @override
  State<_CleanupDialog> createState() => _CleanupDialogState();
}

class _CleanupDialogState extends State<_CleanupDialog> {
  final _quantity = TextEditingController(text: '100');
  _CleanupMode _mode = _CleanupMode.oldest;
  String? _error;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StudyDialog(
    title: const Text('清理应用日志'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DropdownButtonFormField<_CleanupMode>(
          initialValue: _mode,
          isExpanded: true,
          decoration: const InputDecoration(labelText: '清理方式'),
          items: [
            for (final mode in _CleanupMode.values)
              DropdownMenuItem(value: mode, child: Text(mode.label)),
          ],
          onChanged: (mode) => setState(() {
            _mode = mode!;
            _quantity.text = _mode == _CleanupMode.olderThan ? '7' : '100';
            _error = null;
          }),
        ),
        if (_mode != _CleanupMode.all)
          StudyField(
            controller: _quantity,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: _mode == _CleanupMode.oldest ? '条数' : '天数',
              errorText: _error,
            ),
          ),
        const Text('清理范围为全部日志，包含当前筛选未显示的条目。'),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('取消'),
      ),
      StudyButton(
        label: '预览清理',
        onPressed: () {
          final count = _mode == _CleanupMode.all
              ? 0
              : int.tryParse(_quantity.text.trim());
          if (_mode != _CleanupMode.all &&
              (count == null || count < 1 || count > 5000)) {
            setState(() => _error = '请输入 1–5000 的整数');
            return;
          }
          Navigator.pop(context, (mode: _mode, count: count!));
        },
      ),
    ],
  );
}
