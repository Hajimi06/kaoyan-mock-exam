import 'dart:convert';

import 'package:drift/drift.dart';

import 'database.dart';

class OutlineNode {
  final int id, entityId, order;
  final int? parentId, compatChapterId;
  final String kind, name;
  final double weight;
  const OutlineNode({
    required this.id,
    required this.entityId,
    required this.order,
    required this.parentId,
    required this.kind,
    required this.name,
    this.compatChapterId,
    this.weight = 1,
  });
  bool get book => kind == 'book';
  bool get knowledge => kind == 'knowledge';
}

class OutlineRepository {
  final AppDatabase db;
  final int examId;
  OutlineRepository(this.db, this.examId);
  Future<List<OutlineNode>> _read() async {
    final rows = await db
        .customSelect(
          'SELECT e.*,CASE e.kind WHEN \'book\' THEN m.name WHEN \'heading\' THEN c.name ELSE k.name END AS name,'
          'COALESCE(k.weight,1.0) AS weight FROM outline_entries e '
          'LEFT JOIN modules m ON e.kind=\'book\' AND e.entity_id=m.id '
          'LEFT JOIN chapters c ON e.kind=\'heading\' AND e.entity_id=c.id '
          'LEFT JOIN knowledge_points k ON e.kind=\'knowledge\' AND e.entity_id=k.id '
          'WHERE e.exam_id=? ORDER BY e.order_index,e.id',
          variables: [Variable(examId)],
        )
        .get();
    return rows
        .where((r) => r.data['name'] != null)
        .map(
          (r) => OutlineNode(
            id: r.read<int>('id'),
            entityId: r.read<int>('entity_id'),
            parentId: r.readNullable<int>('parent_id'),
            kind: r.read<String>('kind'),
            name: r.read<String>('name'),
            order: r.read<int>('order_index'),
            compatChapterId: r.readNullable<int>('compat_chapter_id'),
            weight: r.read<double>('weight'),
          ),
        )
        .toList();
  }

  Future<int> _insert(String kind, int entity, int? parent, int order) =>
      db.customInsert(
        'INSERT INTO outline_entries(exam_id,parent_id,kind,entity_id,order_index) VALUES(?,?,?,?,?)',
        variables: [
          Variable(examId),
          Variable(parent),
          Variable(kind),
          Variable(entity),
          Variable(order),
        ],
      );

  Future<List<OutlineNode>> load() => db.transaction(() async {
    final modules = await (db.select(
      db.modules,
    )..where((m) => m.examId.equals(examId))).get();
    var nodes = await _read();
    for (final m in modules) {
      if (!nodes.any((n) => n.kind == 'book' && n.entityId == m.id)) {
        await _insert('book', m.id, null, m.orderIndex);
      }
    }
    nodes = await _read();
    final roots = {for (final n in nodes.where((n) => n.book)) n.entityId: n};
    final hidden = roots.values
        .map((n) => n.compatChapterId)
        .whereType<int>()
        .toSet();
    final chapters = await (db.select(
      db.chapters,
    )..where((c) => c.moduleId.isIn(roots.keys))).get();
    for (final c in chapters.where((c) => !hidden.contains(c.id))) {
      if (!nodes.any((n) => n.kind == 'heading' && n.entityId == c.id)) {
        await _insert('heading', c.id, roots[c.moduleId]!.id, c.orderIndex);
      }
    }
    nodes = await _read();
    final byChapter = {
      for (final n in nodes.where((n) => n.kind == 'heading')) n.entityId: n.id,
    };
    final chapterModule = {for (final c in chapters) c.id: c.moduleId};
    final points = await (db.select(
      db.knowledgePoints,
    )..where((k) => k.chapterId.isIn(chapterModule.keys))).get();
    for (final k in points) {
      if (!nodes.any((n) => n.kind == 'knowledge' && n.entityId == k.id)) {
        await _insert(
          'knowledge',
          k.id,
          byChapter[k.chapterId] ?? roots[chapterModule[k.chapterId]]!.id,
          k.id,
        );
      }
    }
    nodes = await _read();
    final ids = nodes.map((n) => n.id).toSet();
    for (final n in nodes.where((n) => !n.book && !ids.contains(n.parentId))) {
      final moduleId = n.knowledge
          ? chapterModule[points
                .firstWhere((k) => k.id == n.entityId)
                .chapterId]
          : chapters.firstWhere((c) => c.id == n.entityId).moduleId;
      await db.customUpdate(
        'UPDATE outline_entries SET parent_id=? WHERE id=?',
        variables: [Variable(roots[moduleId]!.id), Variable(n.id)],
      );
    }
    return _read();
  });

  OutlineNode _node(List<OutlineNode> all, int id) => all.firstWhere(
    (n) => n.id == id,
    orElse: () => throw StateError('节点不存在或不属于当前配置'),
  );
  List<OutlineNode> children(List<OutlineNode> all, int? parent) =>
      all.where((n) => n.parentId == parent).toList()..sort(
        (a, b) => a.order == b.order
            ? a.id.compareTo(b.id)
            : a.order.compareTo(b.order),
      );
  OutlineNode root(List<OutlineNode> all, OutlineNode node) {
    final visited = <int>{};
    while (!node.book) {
      if (!visited.add(node.id) || node.parentId == null) {
        throw StateError('大纲结构无效');
      }
      node = _node(all, node.parentId!);
    }
    return node;
  }

  Set<int> subtree(List<OutlineNode> all, int id) {
    final result = <int>{};
    final pending = [id];
    while (pending.isNotEmpty) {
      final current = pending.removeLast();
      if (result.add(current)) {
        pending.addAll(children(all, current).map((n) => n.id));
      }
    }
    return result;
  }

  Future<void> _orders(List<OutlineNode> nodes) async {
    for (var i = 0; i < nodes.length; i++) {
      await db.customUpdate(
        'UPDATE outline_entries SET order_index=? WHERE id=?',
        variables: [Variable(i), Variable(nodes[i].id)],
      );
    }
  }

  Future<int> _compatRoot(OutlineNode book) async {
    if (book.compatChapterId != null) return book.compatChapterId!;
    final id = await db
        .into(db.chapters)
        .insert(
          ChaptersCompanion.insert(
            moduleId: book.entityId,
            name: '根目录考点',
            orderIndex: 0,
          ),
        );
    await db.customUpdate(
      'UPDATE outline_entries SET compat_chapter_id=? WHERE id=?',
      variables: [Variable(id), Variable(book.id)],
    );
    return id;
  }

  Future<void> _sync(List<OutlineNode> all) async {
    for (final n in all.where((n) => n.book)) {
      await (db.update(db.modules)..where((m) => m.id.equals(n.entityId)))
          .write(ModulesCompanion(orderIndex: Value(n.order)));
    }
    for (final n in all.where((n) => !n.book)) {
      final book = root(all, n);
      if (!n.knowledge) {
        await (db.update(
          db.chapters,
        )..where((c) => c.id.equals(n.entityId))).write(
          ChaptersCompanion(
            moduleId: Value(book.entityId),
            orderIndex: Value(n.order),
          ),
        );
        await (db.update(db.questions)..where(
              (q) =>
                  q.chapterId.equals(n.entityId) & q.knowledgePointId.isNull(),
            ))
            .write(QuestionsCompanion(moduleId: Value(book.entityId)));
      } else {
        var ancestor = _node(all, n.parentId!);
        while (!ancestor.book && ancestor.kind != 'heading') {
          ancestor = _node(all, ancestor.parentId!);
        }
        final chapter = ancestor.book
            ? await _compatRoot(
                (await _read()).firstWhere((r) => r.id == book.id),
              )
            : ancestor.entityId;
        await (db.update(db.knowledgePoints)
              ..where((k) => k.id.equals(n.entityId)))
            .write(KnowledgePointsCompanion(chapterId: Value(chapter)));
        await (db.update(
          db.questions,
        )..where((q) => q.knowledgePointId.equals(n.entityId))).write(
          QuestionsCompanion(
            moduleId: Value(book.entityId),
            chapterId: Value(chapter),
          ),
        );
      }
    }
  }

  Future<OutlineNode> addBook(String name) => db.transaction(() async {
    final all = await load();
    name = name.trim();
    if (name.isEmpty || all.any((n) => n.book && n.name == name)) {
      throw StateError('科目名称不能为空或与其他科目重复');
    }
    final entity = await db
        .into(db.modules)
        .insert(
          ModulesCompanion.insert(
            examId: examId,
            name: name,
            orderIndex: children(all, null).length,
          ),
        );
    final id = await _insert('book', entity, null, children(all, null).length);
    return _node(await _read(), id);
  });
  Future<OutlineNode> addNode(
    int parent,
    String name, {
    required bool knowledge,
  }) => db.transaction(() async {
    final all = await load();
    final p = _node(all, parent);
    name = name.trim();
    if (name.isEmpty) throw StateError('名称不能为空');
    final book = root(all, p);
    final int entity;
    if (knowledge) {
      var ancestor = p;
      while (!ancestor.book && ancestor.kind != 'heading') {
        ancestor = _node(all, ancestor.parentId!);
      }
      final chapter = ancestor.book
          ? await _compatRoot(book)
          : ancestor.entityId;
      entity = await db
          .into(db.knowledgePoints)
          .insert(
            KnowledgePointsCompanion.insert(chapterId: chapter, name: name),
          );
    } else {
      entity = await db
          .into(db.chapters)
          .insert(
            ChaptersCompanion.insert(
              moduleId: book.entityId,
              name: name,
              orderIndex: children(all, parent).length,
            ),
          );
    }
    final id = await _insert(
      knowledge ? 'knowledge' : 'heading',
      entity,
      parent,
      children(all, parent).length,
    );
    return _node(await _read(), id);
  });
  Future<void> move(
    int id,
    int parent, {
    int? index,
  }) => db.transaction(() async {
    final all = await load();
    final node = _node(all, id);
    _node(all, parent);
    if (node.book || subtree(all, id).contains(parent)) {
      throw StateError('不能移动科目根节点或将节点放到自身子树中');
    }
    final siblings = children(all, parent).where((n) => n.id != id).toList();
    siblings.insert((index ?? siblings.length).clamp(0, siblings.length), node);
    await db.customUpdate(
      'UPDATE outline_entries SET parent_id=? WHERE id=?',
      variables: [Variable(parent), Variable(id)],
    );
    await _orders(siblings);
    await _sync(await _read());
  });
  Future<void> promote(int id) async {
    final all = await load();
    final node = _node(all, id);
    final parent = _node(all, node.parentId ?? -1);
    if (parent.book) throw StateError('节点已经位于科目内最高层级');
    final siblings = children(all, parent.parentId);
    await move(
      id,
      parent.parentId!,
      index: siblings.indexWhere((n) => n.id == parent.id) + 1,
    );
  }

  Future<void> demote(int id) async {
    final all = await load();
    final node = _node(all, id);
    final siblings = children(all, node.parentId);
    final index = siblings.indexWhere((n) => n.id == id);
    if (node.book || index < 1) throw StateError('只有存在前一个同级节点时才能降低层级');
    await move(id, siblings[index - 1].id);
  }

  Future<void> reorder(int id, int delta) => db.transaction(() async {
    final all = await load();
    final node = _node(all, id);
    final siblings = children(all, node.parentId);
    final i = siblings.indexWhere((n) => n.id == id), j = i + delta;
    if (j < 0 || j >= siblings.length) return;
    final other = siblings[j];
    siblings[j] = node;
    siblings[i] = other;
    await _orders(siblings);
    await _sync(await _read());
  });
  Future<void> rename(int id, String name, {double? weight}) => db.transaction(
    () async {
      final all = await load();
      final node = _node(all, id);
      name = name.trim();
      if (name.isEmpty) throw StateError('名称不能为空');
      if (node.book) {
        if (all.any((n) => n.book && n.id != id && n.name == name)) {
          throw StateError('同配置科目名称不能重复');
        }
        await (db.update(db.modules)..where((m) => m.id.equals(node.entityId)))
            .write(ModulesCompanion(name: Value(name)));
        final exam = await (db.select(
          db.exams,
        )..where((e) => e.id.equals(examId))).getSingle();
        final distribution =
            jsonDecode(exam.distribution) as Map<String, dynamic>;
        if (distribution.containsKey(node.name)) {
          distribution[name] = distribution.remove(node.name);
          await (db.update(db.exams)..where((e) => e.id.equals(examId))).write(
            ExamsCompanion(distribution: Value(jsonEncode(distribution))),
          );
        }
      } else if (node.knowledge) {
        await (db.update(db.syllabusItems)
              ..where((s) => s.knowledgePointId.equals(node.entityId)))
            .write(SyllabusItemsCompanion(content: Value(name)));
        if (weight != null && (!weight.isFinite || weight < 0)) {
          throw StateError('权重必须为非负有限数');
        }
        await (db.update(
          db.knowledgePoints,
        )..where((k) => k.id.equals(node.entityId))).write(
          KnowledgePointsCompanion(
            name: Value(name),
            weight: weight == null ? const Value.absent() : Value(weight),
          ),
        );
      } else {
        await (db.update(db.chapters)..where((c) => c.id.equals(node.entityId)))
            .write(ChaptersCompanion(name: Value(name)));
      }
    },
  );
  Future<void> copyFrom(
    int sourceId,
    Map<int, int> modules,
    Map<int, int> chapters,
    Map<int, int> points,
  ) => db.transaction(() async {
    final source = await OutlineRepository(db, sourceId).load();
    final mapped = <int, int>{};
    final pending = source.toList();
    while (pending.isNotEmpty) {
      final ready = pending
          .where((n) => n.parentId == null || mapped.containsKey(n.parentId))
          .toList();
      if (ready.isEmpty) throw StateError('大纲结构存在循环');
      for (final n in ready) {
        final entity = (n.book
            ? modules
            : n.knowledge
            ? points
            : chapters)[n.entityId]!;
        final id = await _insert(
          n.kind,
          entity,
          n.parentId == null ? null : mapped[n.parentId],
          n.order,
        );
        mapped[n.id] = id;
        if (n.compatChapterId != null) {
          await db.customUpdate(
            'UPDATE outline_entries SET compat_chapter_id=? WHERE id=?',
            variables: [Variable(chapters[n.compatChapterId]), Variable(id)],
          );
        }
        pending.remove(n);
      }
    }
  });
  Future<void> deleteSubject(int id) => db.transaction(() async {
    final all = await load();
    final subject = _node(all, id);
    if (!subject.book) throw StateError('只能使用此操作删除科目');
    final questions = await (db.select(
      db.questions,
    )..where((q) => q.moduleId.equals(subject.entityId))).get();
    final questionIds = questions.map((q) => q.id).toList();
    await (db.delete(
      db.attempts,
    )..where((a) => a.questionId.isIn(questionIds))).go();
    await (db.delete(
      db.paperQuestions,
    )..where((q) => q.questionId.isIn(questionIds))).go();
    await (db.delete(
      db.questions,
    )..where((q) => q.moduleId.equals(subject.entityId))).go();
    final chapters = await (db.select(
      db.chapters,
    )..where((c) => c.moduleId.equals(subject.entityId))).get();
    final chapterIds = chapters.map((c) => c.id).toList();
    final points = await (db.select(
      db.knowledgePoints,
    )..where((k) => k.chapterId.isIn(chapterIds))).get();
    final pointIds = points.map((k) => k.id).toList();
    final groupItems = await (db.select(
      db.kpGroupItems,
    )..where((i) => i.knowledgePointId.isIn(pointIds))).get();
    await (db.delete(
      db.kpGroupItems,
    )..where((i) => i.knowledgePointId.isIn(pointIds))).go();
    for (final groupId in groupItems.map((i) => i.groupId).toSet()) {
      final remaining = await (db.select(
        db.kpGroupItems,
      )..where((i) => i.groupId.equals(groupId))).get();
      if (remaining.isEmpty) {
        await (db.delete(db.kpGroups)..where((g) => g.id.equals(groupId))).go();
      }
    }
    await (db.delete(
      db.syllabusItems,
    )..where((s) => s.knowledgePointId.isIn(pointIds))).go();
    await (db.delete(
      db.knowledgePoints,
    )..where((k) => k.id.isIn(pointIds))).go();
    await (db.delete(db.chapters)..where((c) => c.id.isIn(chapterIds))).go();
    final branch = subtree(all, id);
    // Remove leaves first to respect the self-referencing parent constraint.
    final pending = branch.toSet();
    while (pending.isNotEmpty) {
      final leaves = pending
          .where(
            (entry) =>
                !all.any((n) => n.parentId == entry && pending.contains(n.id)),
          )
          .toList();
      if (leaves.isEmpty) throw StateError('大纲结构存在循环');
      for (final entry in leaves) {
        await db.customUpdate(
          'DELETE FROM outline_entries WHERE id=?',
          variables: [Variable(entry)],
        );
        pending.remove(entry);
      }
    }
    await (db.delete(
      db.modules,
    )..where((m) => m.id.equals(subject.entityId))).go();
    final exam = await (db.select(
      db.exams,
    )..where((e) => e.id.equals(examId))).getSingle();
    final distribution = jsonDecode(exam.distribution) as Map<String, dynamic>;
    distribution.remove(subject.name);
    await (db.update(db.exams)..where((e) => e.id.equals(examId))).write(
      ExamsCompanion(distribution: Value(jsonEncode(distribution))),
    );
  });
  Future<void> deleteKeepingChildren(int id) => db.transaction(() async {
    final all = await load();
    final node = _node(all, id);
    final own = children(all, id);
    if (node.book) {
      final questions = await (db.select(
        db.questions,
      )..where((q) => q.moduleId.equals(node.entityId))).get();
      if (own.isNotEmpty || questions.isNotEmpty) {
        throw StateError('科目中仍有节点或题目，请先移动内容');
      }
      if (node.compatChapterId != null) {
        await (db.delete(
          db.chapters,
        )..where((c) => c.id.equals(node.compatChapterId!))).go();
      }
      await db.customUpdate(
        'DELETE FROM outline_entries WHERE id=?',
        variables: [Variable(id)],
      );
      await (db.delete(
        db.modules,
      )..where((m) => m.id.equals(node.entityId))).go();
      return;
    }
    final siblings = children(all, node.parentId);
    final index = siblings.indexWhere((n) => n.id == id);
    siblings.replaceRange(index, index + 1, own);
    for (final child in own) {
      await db.customUpdate(
        'UPDATE outline_entries SET parent_id=? WHERE id=?',
        variables: [Variable(node.parentId), Variable(child.id)],
      );
    }
    await db.customUpdate(
      'DELETE FROM outline_entries WHERE id=?',
      variables: [Variable(id)],
    );
    await _orders(siblings);
    await _sync(await _read());
    if (node.knowledge) {
      await (db.update(db.questions)
            ..where((q) => q.knowledgePointId.equals(node.entityId)))
          .write(const QuestionsCompanion(syllabusItemId: Value(null)));
      await (db.delete(
        db.kpGroupItems,
      )..where((g) => g.knowledgePointId.equals(node.entityId))).go();
      await (db.delete(
        db.syllabusItems,
      )..where((s) => s.knowledgePointId.equals(node.entityId))).go();
      await (db.update(db.questions)
            ..where((q) => q.knowledgePointId.equals(node.entityId)))
          .write(const QuestionsCompanion(knowledgePointId: Value(null)));
      await (db.delete(
        db.knowledgePoints,
      )..where((k) => k.id.equals(node.entityId))).go();
    } else {
      final book = root(all, node);
      final chapter = await _compatRoot(
        (await _read()).firstWhere((n) => n.id == book.id),
      );
      await (db.update(db.questions)
            ..where((q) => q.chapterId.equals(node.entityId)))
          .write(QuestionsCompanion(chapterId: Value(chapter)));
      await (db.delete(
        db.chapters,
      )..where((c) => c.id.equals(node.entityId))).go();
    }
  });
}
