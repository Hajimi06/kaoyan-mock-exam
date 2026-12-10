import '../data/requirement_repository.dart';
import 'requirement_list.dart';
import '../models/models.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/outline_repository.dart';
import '../design_system/design_system.dart';

class OutlineForestView extends StatefulWidget {
  final OutlineRepository repository;
  final int revision;
  final bool editable, expandAll;
  final bool selectRequirements;
  final bool searchable;
  final Set<int>? selected;
  final ValueChanged<Set<int>>? onSelectionChanged;
  final VoidCallback? onChanged;
  final Map<int, int> questionCounts;
  final Map<int, List<SyllabusItemInfo>> syllabus;
  const OutlineForestView({
    super.key,
    required this.repository,
    this.revision = 0,
    this.editable = true,
    this.expandAll = true,
    this.selected,
    this.onSelectionChanged,
    this.onChanged,
    this.questionCounts = const {},
    this.syllabus = const {},
    this.selectRequirements = false,
    this.searchable = false,
  });
  @override
  State<OutlineForestView> createState() => _OutlineForestViewState();
}

class _Command extends Intent {
  final String action;
  const _Command(this.action);
}

class _OutlineForestViewState extends State<OutlineForestView> {
  List<OutlineNode>? _nodes;
  String? _error;
  bool _busy = false;
  final _collapsed = <int>{};
  final _focus = FocusNode();
  final _search = TextEditingController();
  String _query = '';
  int? _selectedNode;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _focus.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant OutlineForestView old) {
    super.didUpdateWidget(old);
    if (old.revision != widget.revision ||
        old.repository.examId != widget.repository.examId) {
      _load();
    }
    if (old.expandAll != widget.expandAll) {
      if (widget.expandAll) {
        _collapsed.clear();
      } else {
        _collapsed.addAll((_nodes ?? []).map((n) => n.id));
      }
    }
  }

  Future<void> _load() async {
    try {
      final nodes = await widget.repository.load();
      if (mounted) {
        setState(() {
          if (_nodes == null && !widget.expandAll) {
            _collapsed.addAll(nodes.map((n) => n.id));
          }
          _nodes = nodes;
          if (!nodes.any((n) => n.id == _selectedNode)) _selectedNode = null;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = '大纲读取失败，请重试');
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      await _load();
      widget.onChanged?.call();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<(OutlineNode, int)> _rows(
    List<OutlineNode> nodes, {
    bool collapsed = true,
  }) {
    final rows = <(OutlineNode, int)>[];
    void walk(int? parent, int depth) {
      for (final node in widget.repository.children(nodes, parent)) {
        rows.add((node, depth));
        if (!collapsed || !_collapsed.contains(node.id)) {
          walk(node.id, depth + 1);
        }
      }
    }

    walk(null, 0);
    return rows;
  }

  String _path(OutlineNode node) {
    final names = [node.name];
    while (node.parentId != null) {
      node = _nodes!.firstWhere((n) => n.id == node.parentId);
      names.insert(0, node.name);
    }
    return names.join(' / ');
  }

  Future<void> _add(OutlineNode? node, {bool sibling = false}) async {
    final result =
        await showDialog<({String name, bool knowledge, double? weight})>(
          context: context,
          builder: (_) => _NodeDialog(
            book: node == null || (sibling && node.book),
            knowledge: node?.knowledge ?? false,
          ),
        );
    if (result == null || !mounted) return;
    await _run(
      () => widget.repository.db.transaction(() async {
        if (node == null || (sibling && node.book)) {
          await widget.repository.addBook(result.name);
          return;
        }
        final parent = sibling ? node.parentId! : node.id;
        final added = await widget.repository.addNode(
          parent,
          result.name,
          knowledge: result.knowledge,
        );
        if (result.knowledge) {
          await RequirementRepository(
            widget.repository.db,
            widget.repository.examId,
          ).add(added.entityId, result.name);
        }
        if (sibling) {
          final siblings = widget.repository.children(_nodes!, parent);
          await widget.repository.move(
            added.id,
            parent,
            index: siblings.indexWhere((n) => n.id == node.id) + 1,
          );
        }
        _collapsed.remove(parent);
      }),
    );
  }

  Future<void> _action(OutlineNode node, String action) async {
    _selectedNode = node.id;
    if (action == 'child' || action == 'sibling') {
      await _add(node, sibling: action == 'sibling');
      return;
    }
    if (action == 'edit') {
      if (node.knowledge) {
        final items = widget.syllabus[node.entityId] ?? <SyllabusItemInfo>[];
        final item = items.firstOrNull;
        final result = await showDialog<RequirementEdit>(
          context: context,
          builder: (_) => RequirementDialog(
            item:
                item ??
                SyllabusItemInfo(
                  id: 0,
                  knowledgePointId: node.entityId,
                  requirement: '未标注',
                  content: node.name,
                ),
          ),
        );
        if (result != null && mounted) {
          await _run(() async {
            final repository = RequirementRepository(
              widget.repository.db,
              widget.repository.examId,
            );
            if (item == null) {
              await repository.add(
                node.entityId,
                result.content,
                requirement: result.requirement,
                weight: result.weight,
              );
            } else {
              await repository.update(
                item.id,
                result.content,
                requirement: result.requirement,
                weight: result.weight,
              );
            }
          });
        }
        return;
      }

      final result =
          await showDialog<({String name, bool knowledge, double? weight})>(
            context: context,
            builder: (_) => _NodeDialog(
              book: node.book,
              knowledge: node.knowledge,
              existing: node,
            ),
          );
      if (result != null && mounted) {
        await _run(
          () => widget.repository.rename(
            node.id,
            result.name,
            weight: result.weight,
          ),
        );
      }
      return;
    }
    if (action == 'move') {
      final excluded = widget.repository.subtree(_nodes!, node.id);
      final target = await showDialog<int>(
        context: context,
        builder: (ctx) => StudyDialog(
          title: const Text('移动到'),
          content: SizedBox(
            width: 480,
            height: math.min(400.0, MediaQuery.sizeOf(ctx).height * .55),
            child: ListView(
              children: [
                for (final entry in _rows(
                  _nodes!,
                  collapsed: false,
                ).where((e) => !excluded.contains(e.$1.id)))
                  ListTile(
                    title: Text(_path(entry.$1)),
                    onTap: () => Navigator.pop(ctx, entry.$1.id),
                  ),
              ],
            ),
          ),
        ),
      );
      if (target != null && mounted) {
        await _run(() => widget.repository.move(node.id, target));
      }
      return;
    }
    if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => StudyDialog(
          title: Text('删除「${node.name}」'),
          content: Text(
            node.book
                ? '将删除整个科目及其全部下级目录、考点、关联题目和作答记录，已有试卷中的这些题目也会移除。此操作不可撤销。'
                : '仅删除当前节点，子节点提升一级。题目和答题记录保留；若删除的是考点，解除该考点标签。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消'),
            ),
            StudyButton(
              label: node.book ? '删除整个科目' : '删除节点',
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      if (confirmed == true && mounted) {
        await _run(
          () => node.book
              ? widget.repository.deleteSubject(node.id)
              : widget.repository.deleteKeepingChildren(node.id),
        );
      }
      return;
    }
    await _run(
      () => switch (action) {
        'promote' => widget.repository.promote(node.id),
        'demote' => widget.repository.demote(node.id),
        'up' => widget.repository.reorder(node.id, -1),
        _ => widget.repository.reorder(node.id, 1),
      },
    );
  }

  Widget _row(OutlineNode node, int depth) {
    final kids = widget.repository.children(_nodes!, node.id);
    final item = node.knowledge
        ? (widget.syllabus[node.entityId] ?? <SyllabusItemInfo>[]).firstOrNull
        : null;
    final ids = widget.repository.subtree(_nodes!, node.id);
    final points = _nodes!
        .where((n) => ids.contains(n.id) && n.knowledge)
        .toList();
    final pointIds = widget.selectRequirements
        ? points
              .expand(
                (n) => widget.syllabus[n.entityId] ?? <SyllabusItemInfo>[],
              )
              .map((s) => s.id)
              .toSet()
        : points.map((n) => n.entityId).toSet();
    final chosen = pointIds.intersection(widget.selected ?? {}).length;
    final count = points.fold<int>(
      0,
      (sum, n) => sum + (widget.questionCounts[n.entityId] ?? 0),
    );
    return Padding(
      padding: EdgeInsets.only(left: math.min(depth * 16.0, 64)),
      child: Row(
        children: [
          if (kids.isNotEmpty && _query.isEmpty)
            IconButton(
              tooltip: _collapsed.contains(node.id) ? '展开' : '收起',
              icon: Icon(
                _collapsed.contains(node.id)
                    ? Icons.chevron_right
                    : Icons.expand_more,
              ),
              onPressed: () => setState(() {
                if (!_collapsed.add(node.id)) _collapsed.remove(node.id);
              }),
            )
          else
            const SizedBox(width: 40),
          if (widget.onSelectionChanged != null)
            Checkbox(
              tristate: true,
              value: chosen == 0
                  ? false
                  : chosen == pointIds.length
                  ? true
                  : null,
              onChanged: pointIds.isEmpty
                  ? null
                  : (_) {
                      final selected = Set<int>.of(widget.selected ?? {});
                      if (chosen == pointIds.length) {
                        selected.removeAll(pointIds);
                      } else {
                        selected.addAll(pointIds);
                      }
                      widget.onSelectionChanged!(selected);
                    },
            ),
          Expanded(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              selected: _selectedNode == node.id,
              title: Text(item?.content ?? node.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_query.isNotEmpty) Text(_path(node)),
                  Text(
                    node.book
                        ? '科目 · ${points.length} 个考点 · 真题 $count 道'
                        : '${node.knowledge ? '考点' : '目录'}${_query.isEmpty ? ' · 第 ${depth + 1} 级' : ''}${node.knowledge ? ' · 真题 ${widget.questionCounts[node.entityId] ?? 0} 道' : ''}',
                  ),
                  if (node.knowledge && item == null) const Text('尚未设置考纲要求'),
                  if (item != null)
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (widget.editable)
                          PopupMenuButton<String>(
                            tooltip: '选择掌握程度',
                            enabled: !_busy,
                            initialValue: item.requirement,
                            onSelected: (value) async {
                              if (value == item.requirement) return;
                              await _run(
                                () => RequirementRepository(
                                  widget.repository.db,
                                  widget.repository.examId,
                                ).updateMastery(item.id, value),
                              );
                            },
                            itemBuilder: (_) => [
                              for (final level in masteryOptions(
                                item.requirement,
                              ))
                                PopupMenuItem(value: level, child: Text(level)),
                            ],
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    item.requirement,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down, size: 20),
                              ],
                            ),
                          )
                        else
                          Text('[${item.requirement}]'),
                        Text(
                          '权重 ${item.weight.toStringAsPrecision(4)}${item.weight == 0 ? ' · 不参与抽取' : ''}',
                        ),
                      ],
                    ),
                ],
              ),
              onTap: widget.editable
                  ? () {
                      setState(() => _selectedNode = node.id);
                      _focus.requestFocus();
                    }
                  : null,
            ),
          ),
          if (widget.editable)
            PopupMenuButton<String>(
              tooltip: '管理大纲节点',
              enabled: !_busy,
              onSelected: (action) => _action(node, action),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'child', child: Text('新增子级')),
                const PopupMenuItem(value: 'sibling', child: Text('新增同级')),
                PopupMenuItem(
                  value: 'edit',
                  child: Text(node.knowledge ? '编辑考点与权重' : '修改名称'),
                ),
                if (!node.book) ...[
                  const PopupMenuItem(value: 'promote', child: Text('提升层级')),
                  const PopupMenuItem(value: 'demote', child: Text('降低层级')),
                  const PopupMenuItem(value: 'move', child: Text('移动到…')),
                ],
                const PopupMenuItem(value: 'up', child: Text('上移')),
                const PopupMenuItem(value: 'down', child: Text('下移')),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    node.book
                        ? '删除科目'
                        : node.knowledge
                        ? '删除考点'
                        : '删除节点 保留子级',
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return StudyStateView(
        title: _error!,
        action: StudyButton(label: '重试', onPressed: _load),
      );
    }
    if (_nodes == null) {
      return const StudyStateView(title: '正在读取大纲森林', loading: true);
    }
    final query = _query.trim().toLowerCase();
    final matches = query.isEmpty
        ? <OutlineNode>[]
        : _nodes!.where((node) {
            if (!node.knowledge) return false;
            return node.name.toLowerCase().contains(query) ||
                (widget.syllabus[node.entityId] ?? <SyllabusItemInfo>[]).any(
                  (item) => item.content.toLowerCase().contains(query),
                );
          }).toList();
    return Shortcuts(
      shortcuts: widget.editable
          ? const <ShortcutActivator, Intent>{
              SingleActivator(
                LogicalKeyboardKey.arrowLeft,
                alt: true,
                shift: true,
              ): _Command(
                'promote',
              ),
              SingleActivator(
                LogicalKeyboardKey.arrowRight,
                alt: true,
                shift: true,
              ): _Command(
                'demote',
              ),
              SingleActivator(
                LogicalKeyboardKey.arrowUp,
                alt: true,
                shift: true,
              ): _Command(
                'up',
              ),
              SingleActivator(
                LogicalKeyboardKey.arrowDown,
                alt: true,
                shift: true,
              ): _Command(
                'down',
              ),
            }
          : const {},
      child: Actions(
        actions: {
          _Command: CallbackAction<_Command>(
            onInvoke: (intent) {
              if (!_busy && _selectedNode != null) {
                _action(
                  _nodes!.firstWhere((n) => n.id == _selectedNode),
                  intent.action,
                );
              }
              return null;
            },
          ),
        },
        child: Focus(
          focusNode: _focus,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.searchable) ...[
                StudyField(
                  controller: _search,
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    labelText: '搜索考点',
                    hintText: '输入考点名称或考纲正文',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: '清空搜索',
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(() {
                              _search.clear();
                              _query = '';
                            }),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (widget.editable) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _add(null),
                    icon: const Icon(Icons.library_add),
                    label: const Text('新增科目'),
                  ),
                ),
                const Text('选中节点后，Alt+Shift+左右调整层级，上下调整顺序。目录与考点均可继续添加子级。'),
              ],
              if (_busy) const LinearProgressIndicator(),
              if (_nodes!.isEmpty)
                const StudyStateView(
                  title: '还没有大纲节点',
                  description: '可以新增科目，手工建立大纲，或导入大纲文本。',
                ),
              if (query.isNotEmpty) ...[
                Text('找到 ${matches.length} 个考点'),
                if (matches.isEmpty)
                  const StudyStateView(
                    title: '没有匹配的考点',
                    description: '请尝试其他关键词，或清空搜索查看完整考纲。',
                  ),
                for (final node in matches) _row(node, 0),
              ] else
                for (final row in _rows(_nodes!)) _row(row.$1, row.$2),
            ],
          ),
        ),
      ),
    );
  }
}

class _NodeDialog extends StatefulWidget {
  final bool book, knowledge;
  final OutlineNode? existing;
  const _NodeDialog({
    required this.book,
    required this.knowledge,
    this.existing,
  });
  @override
  State<_NodeDialog> createState() => _NodeDialogState();
}

class _NodeDialogState extends State<_NodeDialog> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late bool _knowledge = widget.knowledge;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StudyDialog(
    title: Text(
      widget.existing == null ? (widget.book ? '新增科目' : '新增大纲节点') : '编辑大纲节点',
    ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StudyField(
          controller: _name,
          autofocus: true,
          decoration: InputDecoration(
            labelText: !widget.book && _knowledge ? '考纲要求' : '名称',
          ),
        ),
        if (!widget.book && widget.existing == null)
          DropdownButtonFormField<bool>(
            initialValue: _knowledge,
            decoration: const InputDecoration(labelText: '节点用途'),
            items: const [
              DropdownMenuItem(value: false, child: Text('目录标题')),
              DropdownMenuItem(value: true, child: Text('考点（对应一条考纲要求）')),
            ],
            onChanged: (value) => setState(() => _knowledge = value ?? false),
          ),
        if (_error != null) StudyNotice(text: _error!, tone: StudyTone.danger),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('取消'),
      ),
      StudyButton(
        label: '保存',
        onPressed: () {
          if (_name.text.trim().isEmpty) {
            setState(() => _error = '请填写名称');
            return;
          }
          Navigator.pop(context, (
            name: _name.text.trim(),
            knowledge: _knowledge,
            weight: null,
          ));
        },
      ),
    ],
  );
}
