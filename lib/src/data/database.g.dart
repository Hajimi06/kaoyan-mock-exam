// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ExamsTable extends Exams with TableInfo<$ExamsTable, Exam> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionTypesMeta = const VerificationMeta(
    'questionTypes',
  );
  @override
  late final GeneratedColumn<String> questionTypes = GeneratedColumn<String>(
    'question_types',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distributionMeta = const VerificationMeta(
    'distribution',
  );
  @override
  late final GeneratedColumn<String> distribution = GeneratedColumn<String>(
    'distribution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promptTemplateMeta = const VerificationMeta(
    'promptTemplate',
  );
  @override
  late final GeneratedColumn<String> promptTemplate = GeneratedColumn<String>(
    'prompt_template',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    questionTypes,
    distribution,
    promptTemplate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exams';
  @override
  VerificationContext validateIntegrity(
    Insertable<Exam> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('question_types')) {
      context.handle(
        _questionTypesMeta,
        questionTypes.isAcceptableOrUnknown(
          data['question_types']!,
          _questionTypesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionTypesMeta);
    }
    if (data.containsKey('distribution')) {
      context.handle(
        _distributionMeta,
        distribution.isAcceptableOrUnknown(
          data['distribution']!,
          _distributionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distributionMeta);
    }
    if (data.containsKey('prompt_template')) {
      context.handle(
        _promptTemplateMeta,
        promptTemplate.isAcceptableOrUnknown(
          data['prompt_template']!,
          _promptTemplateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_promptTemplateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Exam map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Exam(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      questionTypes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_types'],
      )!,
      distribution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}distribution'],
      )!,
      promptTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_template'],
      )!,
    );
  }

  @override
  $ExamsTable createAlias(String alias) {
    return $ExamsTable(attachedDatabase, alias);
  }
}

class Exam extends DataClass implements Insertable<Exam> {
  final int id;
  final String name;
  final String questionTypes;
  final String distribution;
  final String promptTemplate;
  const Exam({
    required this.id,
    required this.name,
    required this.questionTypes,
    required this.distribution,
    required this.promptTemplate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['question_types'] = Variable<String>(questionTypes);
    map['distribution'] = Variable<String>(distribution);
    map['prompt_template'] = Variable<String>(promptTemplate);
    return map;
  }

  ExamsCompanion toCompanion(bool nullToAbsent) {
    return ExamsCompanion(
      id: Value(id),
      name: Value(name),
      questionTypes: Value(questionTypes),
      distribution: Value(distribution),
      promptTemplate: Value(promptTemplate),
    );
  }

  factory Exam.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Exam(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      questionTypes: serializer.fromJson<String>(json['questionTypes']),
      distribution: serializer.fromJson<String>(json['distribution']),
      promptTemplate: serializer.fromJson<String>(json['promptTemplate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'questionTypes': serializer.toJson<String>(questionTypes),
      'distribution': serializer.toJson<String>(distribution),
      'promptTemplate': serializer.toJson<String>(promptTemplate),
    };
  }

  Exam copyWith({
    int? id,
    String? name,
    String? questionTypes,
    String? distribution,
    String? promptTemplate,
  }) => Exam(
    id: id ?? this.id,
    name: name ?? this.name,
    questionTypes: questionTypes ?? this.questionTypes,
    distribution: distribution ?? this.distribution,
    promptTemplate: promptTemplate ?? this.promptTemplate,
  );
  Exam copyWithCompanion(ExamsCompanion data) {
    return Exam(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      questionTypes: data.questionTypes.present
          ? data.questionTypes.value
          : this.questionTypes,
      distribution: data.distribution.present
          ? data.distribution.value
          : this.distribution,
      promptTemplate: data.promptTemplate.present
          ? data.promptTemplate.value
          : this.promptTemplate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Exam(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('questionTypes: $questionTypes, ')
          ..write('distribution: $distribution, ')
          ..write('promptTemplate: $promptTemplate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, questionTypes, distribution, promptTemplate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Exam &&
          other.id == this.id &&
          other.name == this.name &&
          other.questionTypes == this.questionTypes &&
          other.distribution == this.distribution &&
          other.promptTemplate == this.promptTemplate);
}

class ExamsCompanion extends UpdateCompanion<Exam> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> questionTypes;
  final Value<String> distribution;
  final Value<String> promptTemplate;
  const ExamsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.questionTypes = const Value.absent(),
    this.distribution = const Value.absent(),
    this.promptTemplate = const Value.absent(),
  });
  ExamsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String questionTypes,
    required String distribution,
    required String promptTemplate,
  }) : name = Value(name),
       questionTypes = Value(questionTypes),
       distribution = Value(distribution),
       promptTemplate = Value(promptTemplate);
  static Insertable<Exam> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? questionTypes,
    Expression<String>? distribution,
    Expression<String>? promptTemplate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (questionTypes != null) 'question_types': questionTypes,
      if (distribution != null) 'distribution': distribution,
      if (promptTemplate != null) 'prompt_template': promptTemplate,
    });
  }

  ExamsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? questionTypes,
    Value<String>? distribution,
    Value<String>? promptTemplate,
  }) {
    return ExamsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      questionTypes: questionTypes ?? this.questionTypes,
      distribution: distribution ?? this.distribution,
      promptTemplate: promptTemplate ?? this.promptTemplate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (questionTypes.present) {
      map['question_types'] = Variable<String>(questionTypes.value);
    }
    if (distribution.present) {
      map['distribution'] = Variable<String>(distribution.value);
    }
    if (promptTemplate.present) {
      map['prompt_template'] = Variable<String>(promptTemplate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('questionTypes: $questionTypes, ')
          ..write('distribution: $distribution, ')
          ..write('promptTemplate: $promptTemplate')
          ..write(')'))
        .toString();
  }
}

class $ModulesTable extends Modules with TableInfo<$ModulesTable, Module> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<int> examId = GeneratedColumn<int>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, examId, name, orderIndex];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'modules';
  @override
  VerificationContext validateIntegrity(
    Insertable<Module> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Module map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Module(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
    );
  }

  @override
  $ModulesTable createAlias(String alias) {
    return $ModulesTable(attachedDatabase, alias);
  }
}

class Module extends DataClass implements Insertable<Module> {
  final int id;
  final int examId;
  final String name;
  final int orderIndex;
  const Module({
    required this.id,
    required this.examId,
    required this.name,
    required this.orderIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exam_id'] = Variable<int>(examId);
    map['name'] = Variable<String>(name);
    map['order_index'] = Variable<int>(orderIndex);
    return map;
  }

  ModulesCompanion toCompanion(bool nullToAbsent) {
    return ModulesCompanion(
      id: Value(id),
      examId: Value(examId),
      name: Value(name),
      orderIndex: Value(orderIndex),
    );
  }

  factory Module.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Module(
      id: serializer.fromJson<int>(json['id']),
      examId: serializer.fromJson<int>(json['examId']),
      name: serializer.fromJson<String>(json['name']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'examId': serializer.toJson<int>(examId),
      'name': serializer.toJson<String>(name),
      'orderIndex': serializer.toJson<int>(orderIndex),
    };
  }

  Module copyWith({int? id, int? examId, String? name, int? orderIndex}) =>
      Module(
        id: id ?? this.id,
        examId: examId ?? this.examId,
        name: name ?? this.name,
        orderIndex: orderIndex ?? this.orderIndex,
      );
  Module copyWithCompanion(ModulesCompanion data) {
    return Module(
      id: data.id.present ? data.id.value : this.id,
      examId: data.examId.present ? data.examId.value : this.examId,
      name: data.name.present ? data.name.value : this.name,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Module(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('name: $name, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, examId, name, orderIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Module &&
          other.id == this.id &&
          other.examId == this.examId &&
          other.name == this.name &&
          other.orderIndex == this.orderIndex);
}

class ModulesCompanion extends UpdateCompanion<Module> {
  final Value<int> id;
  final Value<int> examId;
  final Value<String> name;
  final Value<int> orderIndex;
  const ModulesCompanion({
    this.id = const Value.absent(),
    this.examId = const Value.absent(),
    this.name = const Value.absent(),
    this.orderIndex = const Value.absent(),
  });
  ModulesCompanion.insert({
    this.id = const Value.absent(),
    required int examId,
    required String name,
    required int orderIndex,
  }) : examId = Value(examId),
       name = Value(name),
       orderIndex = Value(orderIndex);
  static Insertable<Module> custom({
    Expression<int>? id,
    Expression<int>? examId,
    Expression<String>? name,
    Expression<int>? orderIndex,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examId != null) 'exam_id': examId,
      if (name != null) 'name': name,
      if (orderIndex != null) 'order_index': orderIndex,
    });
  }

  ModulesCompanion copyWith({
    Value<int>? id,
    Value<int>? examId,
    Value<String>? name,
    Value<int>? orderIndex,
  }) {
    return ModulesCompanion(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      name: name ?? this.name,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<int>(examId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModulesCompanion(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('name: $name, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }
}

class $ChaptersTable extends Chapters with TableInfo<$ChaptersTable, Chapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _moduleIdMeta = const VerificationMeta(
    'moduleId',
  );
  @override
  late final GeneratedColumn<int> moduleId = GeneratedColumn<int>(
    'module_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES modules (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, moduleId, name, orderIndex];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Chapter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('module_id')) {
      context.handle(
        _moduleIdMeta,
        moduleId.isAcceptableOrUnknown(data['module_id']!, _moduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Chapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Chapter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      moduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}module_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }
}

class Chapter extends DataClass implements Insertable<Chapter> {
  final int id;
  final int moduleId;
  final String name;
  final int orderIndex;
  const Chapter({
    required this.id,
    required this.moduleId,
    required this.name,
    required this.orderIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['module_id'] = Variable<int>(moduleId);
    map['name'] = Variable<String>(name);
    map['order_index'] = Variable<int>(orderIndex);
    return map;
  }

  ChaptersCompanion toCompanion(bool nullToAbsent) {
    return ChaptersCompanion(
      id: Value(id),
      moduleId: Value(moduleId),
      name: Value(name),
      orderIndex: Value(orderIndex),
    );
  }

  factory Chapter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Chapter(
      id: serializer.fromJson<int>(json['id']),
      moduleId: serializer.fromJson<int>(json['moduleId']),
      name: serializer.fromJson<String>(json['name']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'moduleId': serializer.toJson<int>(moduleId),
      'name': serializer.toJson<String>(name),
      'orderIndex': serializer.toJson<int>(orderIndex),
    };
  }

  Chapter copyWith({int? id, int? moduleId, String? name, int? orderIndex}) =>
      Chapter(
        id: id ?? this.id,
        moduleId: moduleId ?? this.moduleId,
        name: name ?? this.name,
        orderIndex: orderIndex ?? this.orderIndex,
      );
  Chapter copyWithCompanion(ChaptersCompanion data) {
    return Chapter(
      id: data.id.present ? data.id.value : this.id,
      moduleId: data.moduleId.present ? data.moduleId.value : this.moduleId,
      name: data.name.present ? data.name.value : this.name,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Chapter(')
          ..write('id: $id, ')
          ..write('moduleId: $moduleId, ')
          ..write('name: $name, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, moduleId, name, orderIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Chapter &&
          other.id == this.id &&
          other.moduleId == this.moduleId &&
          other.name == this.name &&
          other.orderIndex == this.orderIndex);
}

class ChaptersCompanion extends UpdateCompanion<Chapter> {
  final Value<int> id;
  final Value<int> moduleId;
  final Value<String> name;
  final Value<int> orderIndex;
  const ChaptersCompanion({
    this.id = const Value.absent(),
    this.moduleId = const Value.absent(),
    this.name = const Value.absent(),
    this.orderIndex = const Value.absent(),
  });
  ChaptersCompanion.insert({
    this.id = const Value.absent(),
    required int moduleId,
    required String name,
    required int orderIndex,
  }) : moduleId = Value(moduleId),
       name = Value(name),
       orderIndex = Value(orderIndex);
  static Insertable<Chapter> custom({
    Expression<int>? id,
    Expression<int>? moduleId,
    Expression<String>? name,
    Expression<int>? orderIndex,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (moduleId != null) 'module_id': moduleId,
      if (name != null) 'name': name,
      if (orderIndex != null) 'order_index': orderIndex,
    });
  }

  ChaptersCompanion copyWith({
    Value<int>? id,
    Value<int>? moduleId,
    Value<String>? name,
    Value<int>? orderIndex,
  }) {
    return ChaptersCompanion(
      id: id ?? this.id,
      moduleId: moduleId ?? this.moduleId,
      name: name ?? this.name,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (moduleId.present) {
      map['module_id'] = Variable<int>(moduleId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('id: $id, ')
          ..write('moduleId: $moduleId, ')
          ..write('name: $name, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }
}

class $KnowledgePointsTable extends KnowledgePoints
    with TableInfo<$KnowledgePointsTable, KnowledgePoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KnowledgePointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chapters (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, chapterId, name, weight];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'knowledge_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<KnowledgePoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KnowledgePoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KnowledgePoint(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
    );
  }

  @override
  $KnowledgePointsTable createAlias(String alias) {
    return $KnowledgePointsTable(attachedDatabase, alias);
  }
}

class KnowledgePoint extends DataClass implements Insertable<KnowledgePoint> {
  final int id;
  final int chapterId;
  final String name;
  final double weight;
  const KnowledgePoint({
    required this.id,
    required this.chapterId,
    required this.name,
    required this.weight,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['chapter_id'] = Variable<int>(chapterId);
    map['name'] = Variable<String>(name);
    map['weight'] = Variable<double>(weight);
    return map;
  }

  KnowledgePointsCompanion toCompanion(bool nullToAbsent) {
    return KnowledgePointsCompanion(
      id: Value(id),
      chapterId: Value(chapterId),
      name: Value(name),
      weight: Value(weight),
    );
  }

  factory KnowledgePoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KnowledgePoint(
      id: serializer.fromJson<int>(json['id']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      name: serializer.fromJson<String>(json['name']),
      weight: serializer.fromJson<double>(json['weight']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'chapterId': serializer.toJson<int>(chapterId),
      'name': serializer.toJson<String>(name),
      'weight': serializer.toJson<double>(weight),
    };
  }

  KnowledgePoint copyWith({
    int? id,
    int? chapterId,
    String? name,
    double? weight,
  }) => KnowledgePoint(
    id: id ?? this.id,
    chapterId: chapterId ?? this.chapterId,
    name: name ?? this.name,
    weight: weight ?? this.weight,
  );
  KnowledgePoint copyWithCompanion(KnowledgePointsCompanion data) {
    return KnowledgePoint(
      id: data.id.present ? data.id.value : this.id,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      name: data.name.present ? data.name.value : this.name,
      weight: data.weight.present ? data.weight.value : this.weight,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KnowledgePoint(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('name: $name, ')
          ..write('weight: $weight')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, chapterId, name, weight);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KnowledgePoint &&
          other.id == this.id &&
          other.chapterId == this.chapterId &&
          other.name == this.name &&
          other.weight == this.weight);
}

class KnowledgePointsCompanion extends UpdateCompanion<KnowledgePoint> {
  final Value<int> id;
  final Value<int> chapterId;
  final Value<String> name;
  final Value<double> weight;
  const KnowledgePointsCompanion({
    this.id = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.name = const Value.absent(),
    this.weight = const Value.absent(),
  });
  KnowledgePointsCompanion.insert({
    this.id = const Value.absent(),
    required int chapterId,
    required String name,
    this.weight = const Value.absent(),
  }) : chapterId = Value(chapterId),
       name = Value(name);
  static Insertable<KnowledgePoint> custom({
    Expression<int>? id,
    Expression<int>? chapterId,
    Expression<String>? name,
    Expression<double>? weight,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chapterId != null) 'chapter_id': chapterId,
      if (name != null) 'name': name,
      if (weight != null) 'weight': weight,
    });
  }

  KnowledgePointsCompanion copyWith({
    Value<int>? id,
    Value<int>? chapterId,
    Value<String>? name,
    Value<double>? weight,
  }) {
    return KnowledgePointsCompanion(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      name: name ?? this.name,
      weight: weight ?? this.weight,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KnowledgePointsCompanion(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('name: $name, ')
          ..write('weight: $weight')
          ..write(')'))
        .toString();
  }
}

class $KpGroupsTable extends KpGroups with TableInfo<$KpGroupsTable, KpGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KpGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<int> examId = GeneratedColumn<int>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fixedCountMeta = const VerificationMeta(
    'fixedCount',
  );
  @override
  late final GeneratedColumn<int> fixedCount = GeneratedColumn<int>(
    'fixed_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examId,
    name,
    fixedCount,
    orderIndex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kp_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<KpGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('fixed_count')) {
      context.handle(
        _fixedCountMeta,
        fixedCount.isAcceptableOrUnknown(data['fixed_count']!, _fixedCountMeta),
      );
    } else if (isInserting) {
      context.missing(_fixedCountMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KpGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KpGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      fixedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fixed_count'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
    );
  }

  @override
  $KpGroupsTable createAlias(String alias) {
    return $KpGroupsTable(attachedDatabase, alias);
  }
}

class KpGroup extends DataClass implements Insertable<KpGroup> {
  final int id;
  final int examId;
  final String name;
  final int fixedCount;
  final int orderIndex;
  const KpGroup({
    required this.id,
    required this.examId,
    required this.name,
    required this.fixedCount,
    required this.orderIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exam_id'] = Variable<int>(examId);
    map['name'] = Variable<String>(name);
    map['fixed_count'] = Variable<int>(fixedCount);
    map['order_index'] = Variable<int>(orderIndex);
    return map;
  }

  KpGroupsCompanion toCompanion(bool nullToAbsent) {
    return KpGroupsCompanion(
      id: Value(id),
      examId: Value(examId),
      name: Value(name),
      fixedCount: Value(fixedCount),
      orderIndex: Value(orderIndex),
    );
  }

  factory KpGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KpGroup(
      id: serializer.fromJson<int>(json['id']),
      examId: serializer.fromJson<int>(json['examId']),
      name: serializer.fromJson<String>(json['name']),
      fixedCount: serializer.fromJson<int>(json['fixedCount']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'examId': serializer.toJson<int>(examId),
      'name': serializer.toJson<String>(name),
      'fixedCount': serializer.toJson<int>(fixedCount),
      'orderIndex': serializer.toJson<int>(orderIndex),
    };
  }

  KpGroup copyWith({
    int? id,
    int? examId,
    String? name,
    int? fixedCount,
    int? orderIndex,
  }) => KpGroup(
    id: id ?? this.id,
    examId: examId ?? this.examId,
    name: name ?? this.name,
    fixedCount: fixedCount ?? this.fixedCount,
    orderIndex: orderIndex ?? this.orderIndex,
  );
  KpGroup copyWithCompanion(KpGroupsCompanion data) {
    return KpGroup(
      id: data.id.present ? data.id.value : this.id,
      examId: data.examId.present ? data.examId.value : this.examId,
      name: data.name.present ? data.name.value : this.name,
      fixedCount: data.fixedCount.present
          ? data.fixedCount.value
          : this.fixedCount,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KpGroup(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('name: $name, ')
          ..write('fixedCount: $fixedCount, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, examId, name, fixedCount, orderIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KpGroup &&
          other.id == this.id &&
          other.examId == this.examId &&
          other.name == this.name &&
          other.fixedCount == this.fixedCount &&
          other.orderIndex == this.orderIndex);
}

class KpGroupsCompanion extends UpdateCompanion<KpGroup> {
  final Value<int> id;
  final Value<int> examId;
  final Value<String> name;
  final Value<int> fixedCount;
  final Value<int> orderIndex;
  const KpGroupsCompanion({
    this.id = const Value.absent(),
    this.examId = const Value.absent(),
    this.name = const Value.absent(),
    this.fixedCount = const Value.absent(),
    this.orderIndex = const Value.absent(),
  });
  KpGroupsCompanion.insert({
    this.id = const Value.absent(),
    required int examId,
    required String name,
    required int fixedCount,
    required int orderIndex,
  }) : examId = Value(examId),
       name = Value(name),
       fixedCount = Value(fixedCount),
       orderIndex = Value(orderIndex);
  static Insertable<KpGroup> custom({
    Expression<int>? id,
    Expression<int>? examId,
    Expression<String>? name,
    Expression<int>? fixedCount,
    Expression<int>? orderIndex,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examId != null) 'exam_id': examId,
      if (name != null) 'name': name,
      if (fixedCount != null) 'fixed_count': fixedCount,
      if (orderIndex != null) 'order_index': orderIndex,
    });
  }

  KpGroupsCompanion copyWith({
    Value<int>? id,
    Value<int>? examId,
    Value<String>? name,
    Value<int>? fixedCount,
    Value<int>? orderIndex,
  }) {
    return KpGroupsCompanion(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      name: name ?? this.name,
      fixedCount: fixedCount ?? this.fixedCount,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<int>(examId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (fixedCount.present) {
      map['fixed_count'] = Variable<int>(fixedCount.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KpGroupsCompanion(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('name: $name, ')
          ..write('fixedCount: $fixedCount, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }
}

class $KpGroupItemsTable extends KpGroupItems
    with TableInfo<$KpGroupItemsTable, KpGroupItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KpGroupItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES kp_groups (id)',
    ),
  );
  static const VerificationMeta _knowledgePointIdMeta = const VerificationMeta(
    'knowledgePointId',
  );
  @override
  late final GeneratedColumn<int> knowledgePointId = GeneratedColumn<int>(
    'knowledge_point_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES knowledge_points (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, groupId, knowledgePointId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kp_group_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<KpGroupItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('knowledge_point_id')) {
      context.handle(
        _knowledgePointIdMeta,
        knowledgePointId.isAcceptableOrUnknown(
          data['knowledge_point_id']!,
          _knowledgePointIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_knowledgePointIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KpGroupItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KpGroupItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      knowledgePointId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}knowledge_point_id'],
      )!,
    );
  }

  @override
  $KpGroupItemsTable createAlias(String alias) {
    return $KpGroupItemsTable(attachedDatabase, alias);
  }
}

class KpGroupItem extends DataClass implements Insertable<KpGroupItem> {
  final int id;
  final int groupId;
  final int knowledgePointId;
  const KpGroupItem({
    required this.id,
    required this.groupId,
    required this.knowledgePointId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<int>(groupId);
    map['knowledge_point_id'] = Variable<int>(knowledgePointId);
    return map;
  }

  KpGroupItemsCompanion toCompanion(bool nullToAbsent) {
    return KpGroupItemsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      knowledgePointId: Value(knowledgePointId),
    );
  }

  factory KpGroupItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KpGroupItem(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int>(json['groupId']),
      knowledgePointId: serializer.fromJson<int>(json['knowledgePointId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int>(groupId),
      'knowledgePointId': serializer.toJson<int>(knowledgePointId),
    };
  }

  KpGroupItem copyWith({int? id, int? groupId, int? knowledgePointId}) =>
      KpGroupItem(
        id: id ?? this.id,
        groupId: groupId ?? this.groupId,
        knowledgePointId: knowledgePointId ?? this.knowledgePointId,
      );
  KpGroupItem copyWithCompanion(KpGroupItemsCompanion data) {
    return KpGroupItem(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      knowledgePointId: data.knowledgePointId.present
          ? data.knowledgePointId.value
          : this.knowledgePointId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KpGroupItem(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('knowledgePointId: $knowledgePointId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, groupId, knowledgePointId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KpGroupItem &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.knowledgePointId == this.knowledgePointId);
}

class KpGroupItemsCompanion extends UpdateCompanion<KpGroupItem> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<int> knowledgePointId;
  const KpGroupItemsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.knowledgePointId = const Value.absent(),
  });
  KpGroupItemsCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    required int knowledgePointId,
  }) : groupId = Value(groupId),
       knowledgePointId = Value(knowledgePointId);
  static Insertable<KpGroupItem> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<int>? knowledgePointId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (knowledgePointId != null) 'knowledge_point_id': knowledgePointId,
    });
  }

  KpGroupItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? groupId,
    Value<int>? knowledgePointId,
  }) {
    return KpGroupItemsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      knowledgePointId: knowledgePointId ?? this.knowledgePointId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (knowledgePointId.present) {
      map['knowledge_point_id'] = Variable<int>(knowledgePointId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KpGroupItemsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('knowledgePointId: $knowledgePointId')
          ..write(')'))
        .toString();
  }
}

class $SyllabusItemsTable extends SyllabusItems
    with TableInfo<$SyllabusItemsTable, SyllabusItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyllabusItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _knowledgePointIdMeta = const VerificationMeta(
    'knowledgePointId',
  );
  @override
  late final GeneratedColumn<int> knowledgePointId = GeneratedColumn<int>(
    'knowledge_point_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES knowledge_points (id)',
    ),
  );
  static const VerificationMeta _requirementMeta = const VerificationMeta(
    'requirement',
  );
  @override
  late final GeneratedColumn<String> requirement = GeneratedColumn<String>(
    'requirement',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    weight,
    id,
    knowledgePointId,
    requirement,
    content,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'syllabus_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyllabusItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('knowledge_point_id')) {
      context.handle(
        _knowledgePointIdMeta,
        knowledgePointId.isAcceptableOrUnknown(
          data['knowledge_point_id']!,
          _knowledgePointIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_knowledgePointIdMeta);
    }
    if (data.containsKey('requirement')) {
      context.handle(
        _requirementMeta,
        requirement.isAcceptableOrUnknown(
          data['requirement']!,
          _requirementMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requirementMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyllabusItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyllabusItem(
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      knowledgePointId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}knowledge_point_id'],
      )!,
      requirement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}requirement'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $SyllabusItemsTable createAlias(String alias) {
    return $SyllabusItemsTable(attachedDatabase, alias);
  }
}

class SyllabusItem extends DataClass implements Insertable<SyllabusItem> {
  final double weight;
  final int id;
  final int knowledgePointId;
  final String requirement;
  final String content;
  const SyllabusItem({
    required this.weight,
    required this.id,
    required this.knowledgePointId,
    required this.requirement,
    required this.content,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['weight'] = Variable<double>(weight);
    map['id'] = Variable<int>(id);
    map['knowledge_point_id'] = Variable<int>(knowledgePointId);
    map['requirement'] = Variable<String>(requirement);
    map['content'] = Variable<String>(content);
    return map;
  }

  SyllabusItemsCompanion toCompanion(bool nullToAbsent) {
    return SyllabusItemsCompanion(
      weight: Value(weight),
      id: Value(id),
      knowledgePointId: Value(knowledgePointId),
      requirement: Value(requirement),
      content: Value(content),
    );
  }

  factory SyllabusItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyllabusItem(
      weight: serializer.fromJson<double>(json['weight']),
      id: serializer.fromJson<int>(json['id']),
      knowledgePointId: serializer.fromJson<int>(json['knowledgePointId']),
      requirement: serializer.fromJson<String>(json['requirement']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weight': serializer.toJson<double>(weight),
      'id': serializer.toJson<int>(id),
      'knowledgePointId': serializer.toJson<int>(knowledgePointId),
      'requirement': serializer.toJson<String>(requirement),
      'content': serializer.toJson<String>(content),
    };
  }

  SyllabusItem copyWith({
    double? weight,
    int? id,
    int? knowledgePointId,
    String? requirement,
    String? content,
  }) => SyllabusItem(
    weight: weight ?? this.weight,
    id: id ?? this.id,
    knowledgePointId: knowledgePointId ?? this.knowledgePointId,
    requirement: requirement ?? this.requirement,
    content: content ?? this.content,
  );
  SyllabusItem copyWithCompanion(SyllabusItemsCompanion data) {
    return SyllabusItem(
      weight: data.weight.present ? data.weight.value : this.weight,
      id: data.id.present ? data.id.value : this.id,
      knowledgePointId: data.knowledgePointId.present
          ? data.knowledgePointId.value
          : this.knowledgePointId,
      requirement: data.requirement.present
          ? data.requirement.value
          : this.requirement,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyllabusItem(')
          ..write('weight: $weight, ')
          ..write('id: $id, ')
          ..write('knowledgePointId: $knowledgePointId, ')
          ..write('requirement: $requirement, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(weight, id, knowledgePointId, requirement, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyllabusItem &&
          other.weight == this.weight &&
          other.id == this.id &&
          other.knowledgePointId == this.knowledgePointId &&
          other.requirement == this.requirement &&
          other.content == this.content);
}

class SyllabusItemsCompanion extends UpdateCompanion<SyllabusItem> {
  final Value<double> weight;
  final Value<int> id;
  final Value<int> knowledgePointId;
  final Value<String> requirement;
  final Value<String> content;
  const SyllabusItemsCompanion({
    this.weight = const Value.absent(),
    this.id = const Value.absent(),
    this.knowledgePointId = const Value.absent(),
    this.requirement = const Value.absent(),
    this.content = const Value.absent(),
  });
  SyllabusItemsCompanion.insert({
    this.weight = const Value.absent(),
    this.id = const Value.absent(),
    required int knowledgePointId,
    required String requirement,
    required String content,
  }) : knowledgePointId = Value(knowledgePointId),
       requirement = Value(requirement),
       content = Value(content);
  static Insertable<SyllabusItem> custom({
    Expression<double>? weight,
    Expression<int>? id,
    Expression<int>? knowledgePointId,
    Expression<String>? requirement,
    Expression<String>? content,
  }) {
    return RawValuesInsertable({
      if (weight != null) 'weight': weight,
      if (id != null) 'id': id,
      if (knowledgePointId != null) 'knowledge_point_id': knowledgePointId,
      if (requirement != null) 'requirement': requirement,
      if (content != null) 'content': content,
    });
  }

  SyllabusItemsCompanion copyWith({
    Value<double>? weight,
    Value<int>? id,
    Value<int>? knowledgePointId,
    Value<String>? requirement,
    Value<String>? content,
  }) {
    return SyllabusItemsCompanion(
      weight: weight ?? this.weight,
      id: id ?? this.id,
      knowledgePointId: knowledgePointId ?? this.knowledgePointId,
      requirement: requirement ?? this.requirement,
      content: content ?? this.content,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (knowledgePointId.present) {
      map['knowledge_point_id'] = Variable<int>(knowledgePointId.value);
    }
    if (requirement.present) {
      map['requirement'] = Variable<String>(requirement.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyllabusItemsCompanion(')
          ..write('weight: $weight, ')
          ..write('id: $id, ')
          ..write('knowledgePointId: $knowledgePointId, ')
          ..write('requirement: $requirement, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }
}

class $QuestionsTable extends Questions
    with TableInfo<$QuestionsTable, Question> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _syllabusItemIdMeta = const VerificationMeta(
    'syllabusItemId',
  );
  @override
  late final GeneratedColumn<int> syllabusItemId = GeneratedColumn<int>(
    'syllabus_item_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES syllabus_items (id)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _moduleIdMeta = const VerificationMeta(
    'moduleId',
  );
  @override
  late final GeneratedColumn<int> moduleId = GeneratedColumn<int>(
    'module_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES modules (id)',
    ),
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
    'chapter_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chapters (id)',
    ),
  );
  static const VerificationMeta _knowledgePointIdMeta = const VerificationMeta(
    'knowledgePointId',
  );
  @override
  late final GeneratedColumn<int> knowledgePointId = GeneratedColumn<int>(
    'knowledge_point_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES knowledge_points (id)',
    ),
  );
  static const VerificationMeta _stemMeta = const VerificationMeta('stem');
  @override
  late final GeneratedColumn<String> stem = GeneratedColumn<String>(
    'stem',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerIndexMeta = const VerificationMeta(
    'answerIndex',
  );
  @override
  late final GeneratedColumn<int> answerIndex = GeneratedColumn<int>(
    'answer_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('单选'),
  );
  static const VerificationMeta _answerJsonMeta = const VerificationMeta(
    'answerJson',
  );
  @override
  late final GeneratedColumn<String> answerJson = GeneratedColumn<String>(
    'answer_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagesJsonMeta = const VerificationMeta(
    'imagesJson',
  );
  @override
  late final GeneratedColumn<String> imagesJson = GeneratedColumn<String>(
    'images_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasFigureMeta = const VerificationMeta(
    'hasFigure',
  );
  @override
  late final GeneratedColumn<bool> hasFigure = GeneratedColumn<bool>(
    'has_figure',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_figure" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    syllabusItemId,
    id,
    moduleId,
    chapterId,
    knowledgePointId,
    stem,
    optionsJson,
    answerIndex,
    explanation,
    source,
    difficulty,
    type,
    answerJson,
    imagesJson,
    hasFigure,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Question> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('syllabus_item_id')) {
      context.handle(
        _syllabusItemIdMeta,
        syllabusItemId.isAcceptableOrUnknown(
          data['syllabus_item_id']!,
          _syllabusItemIdMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('module_id')) {
      context.handle(
        _moduleIdMeta,
        moduleId.isAcceptableOrUnknown(data['module_id']!, _moduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    }
    if (data.containsKey('knowledge_point_id')) {
      context.handle(
        _knowledgePointIdMeta,
        knowledgePointId.isAcceptableOrUnknown(
          data['knowledge_point_id']!,
          _knowledgePointIdMeta,
        ),
      );
    }
    if (data.containsKey('stem')) {
      context.handle(
        _stemMeta,
        stem.isAcceptableOrUnknown(data['stem']!, _stemMeta),
      );
    } else if (isInserting) {
      context.missing(_stemMeta);
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_optionsJsonMeta);
    }
    if (data.containsKey('answer_index')) {
      context.handle(
        _answerIndexMeta,
        answerIndex.isAcceptableOrUnknown(
          data['answer_index']!,
          _answerIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_answerIndexMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('answer_json')) {
      context.handle(
        _answerJsonMeta,
        answerJson.isAcceptableOrUnknown(data['answer_json']!, _answerJsonMeta),
      );
    }
    if (data.containsKey('images_json')) {
      context.handle(
        _imagesJsonMeta,
        imagesJson.isAcceptableOrUnknown(data['images_json']!, _imagesJsonMeta),
      );
    }
    if (data.containsKey('has_figure')) {
      context.handle(
        _hasFigureMeta,
        hasFigure.isAcceptableOrUnknown(data['has_figure']!, _hasFigureMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Question map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Question(
      syllabusItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}syllabus_item_id'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      moduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}module_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_id'],
      ),
      knowledgePointId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}knowledge_point_id'],
      ),
      stem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stem'],
      )!,
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      )!,
      answerIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answer_index'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      answerJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer_json'],
      ),
      imagesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}images_json'],
      ),
      hasFigure: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_figure'],
      )!,
    );
  }

  @override
  $QuestionsTable createAlias(String alias) {
    return $QuestionsTable(attachedDatabase, alias);
  }
}

class Question extends DataClass implements Insertable<Question> {
  final int? syllabusItemId;
  final int id;
  final int moduleId;
  final int? chapterId;
  final int? knowledgePointId;
  final String stem;
  final String optionsJson;
  final int answerIndex;
  final String explanation;
  final String source;
  final String difficulty;
  final String type;
  final String? answerJson;
  final String? imagesJson;
  final bool hasFigure;
  const Question({
    this.syllabusItemId,
    required this.id,
    required this.moduleId,
    this.chapterId,
    this.knowledgePointId,
    required this.stem,
    required this.optionsJson,
    required this.answerIndex,
    required this.explanation,
    required this.source,
    required this.difficulty,
    required this.type,
    this.answerJson,
    this.imagesJson,
    required this.hasFigure,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || syllabusItemId != null) {
      map['syllabus_item_id'] = Variable<int>(syllabusItemId);
    }
    map['id'] = Variable<int>(id);
    map['module_id'] = Variable<int>(moduleId);
    if (!nullToAbsent || chapterId != null) {
      map['chapter_id'] = Variable<int>(chapterId);
    }
    if (!nullToAbsent || knowledgePointId != null) {
      map['knowledge_point_id'] = Variable<int>(knowledgePointId);
    }
    map['stem'] = Variable<String>(stem);
    map['options_json'] = Variable<String>(optionsJson);
    map['answer_index'] = Variable<int>(answerIndex);
    map['explanation'] = Variable<String>(explanation);
    map['source'] = Variable<String>(source);
    map['difficulty'] = Variable<String>(difficulty);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || answerJson != null) {
      map['answer_json'] = Variable<String>(answerJson);
    }
    if (!nullToAbsent || imagesJson != null) {
      map['images_json'] = Variable<String>(imagesJson);
    }
    map['has_figure'] = Variable<bool>(hasFigure);
    return map;
  }

  QuestionsCompanion toCompanion(bool nullToAbsent) {
    return QuestionsCompanion(
      syllabusItemId: syllabusItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(syllabusItemId),
      id: Value(id),
      moduleId: Value(moduleId),
      chapterId: chapterId == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterId),
      knowledgePointId: knowledgePointId == null && nullToAbsent
          ? const Value.absent()
          : Value(knowledgePointId),
      stem: Value(stem),
      optionsJson: Value(optionsJson),
      answerIndex: Value(answerIndex),
      explanation: Value(explanation),
      source: Value(source),
      difficulty: Value(difficulty),
      type: Value(type),
      answerJson: answerJson == null && nullToAbsent
          ? const Value.absent()
          : Value(answerJson),
      imagesJson: imagesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(imagesJson),
      hasFigure: Value(hasFigure),
    );
  }

  factory Question.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Question(
      syllabusItemId: serializer.fromJson<int?>(json['syllabusItemId']),
      id: serializer.fromJson<int>(json['id']),
      moduleId: serializer.fromJson<int>(json['moduleId']),
      chapterId: serializer.fromJson<int?>(json['chapterId']),
      knowledgePointId: serializer.fromJson<int?>(json['knowledgePointId']),
      stem: serializer.fromJson<String>(json['stem']),
      optionsJson: serializer.fromJson<String>(json['optionsJson']),
      answerIndex: serializer.fromJson<int>(json['answerIndex']),
      explanation: serializer.fromJson<String>(json['explanation']),
      source: serializer.fromJson<String>(json['source']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      type: serializer.fromJson<String>(json['type']),
      answerJson: serializer.fromJson<String?>(json['answerJson']),
      imagesJson: serializer.fromJson<String?>(json['imagesJson']),
      hasFigure: serializer.fromJson<bool>(json['hasFigure']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syllabusItemId': serializer.toJson<int?>(syllabusItemId),
      'id': serializer.toJson<int>(id),
      'moduleId': serializer.toJson<int>(moduleId),
      'chapterId': serializer.toJson<int?>(chapterId),
      'knowledgePointId': serializer.toJson<int?>(knowledgePointId),
      'stem': serializer.toJson<String>(stem),
      'optionsJson': serializer.toJson<String>(optionsJson),
      'answerIndex': serializer.toJson<int>(answerIndex),
      'explanation': serializer.toJson<String>(explanation),
      'source': serializer.toJson<String>(source),
      'difficulty': serializer.toJson<String>(difficulty),
      'type': serializer.toJson<String>(type),
      'answerJson': serializer.toJson<String?>(answerJson),
      'imagesJson': serializer.toJson<String?>(imagesJson),
      'hasFigure': serializer.toJson<bool>(hasFigure),
    };
  }

  Question copyWith({
    Value<int?> syllabusItemId = const Value.absent(),
    int? id,
    int? moduleId,
    Value<int?> chapterId = const Value.absent(),
    Value<int?> knowledgePointId = const Value.absent(),
    String? stem,
    String? optionsJson,
    int? answerIndex,
    String? explanation,
    String? source,
    String? difficulty,
    String? type,
    Value<String?> answerJson = const Value.absent(),
    Value<String?> imagesJson = const Value.absent(),
    bool? hasFigure,
  }) => Question(
    syllabusItemId: syllabusItemId.present
        ? syllabusItemId.value
        : this.syllabusItemId,
    id: id ?? this.id,
    moduleId: moduleId ?? this.moduleId,
    chapterId: chapterId.present ? chapterId.value : this.chapterId,
    knowledgePointId: knowledgePointId.present
        ? knowledgePointId.value
        : this.knowledgePointId,
    stem: stem ?? this.stem,
    optionsJson: optionsJson ?? this.optionsJson,
    answerIndex: answerIndex ?? this.answerIndex,
    explanation: explanation ?? this.explanation,
    source: source ?? this.source,
    difficulty: difficulty ?? this.difficulty,
    type: type ?? this.type,
    answerJson: answerJson.present ? answerJson.value : this.answerJson,
    imagesJson: imagesJson.present ? imagesJson.value : this.imagesJson,
    hasFigure: hasFigure ?? this.hasFigure,
  );
  Question copyWithCompanion(QuestionsCompanion data) {
    return Question(
      syllabusItemId: data.syllabusItemId.present
          ? data.syllabusItemId.value
          : this.syllabusItemId,
      id: data.id.present ? data.id.value : this.id,
      moduleId: data.moduleId.present ? data.moduleId.value : this.moduleId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      knowledgePointId: data.knowledgePointId.present
          ? data.knowledgePointId.value
          : this.knowledgePointId,
      stem: data.stem.present ? data.stem.value : this.stem,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
      answerIndex: data.answerIndex.present
          ? data.answerIndex.value
          : this.answerIndex,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      source: data.source.present ? data.source.value : this.source,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      type: data.type.present ? data.type.value : this.type,
      answerJson: data.answerJson.present
          ? data.answerJson.value
          : this.answerJson,
      imagesJson: data.imagesJson.present
          ? data.imagesJson.value
          : this.imagesJson,
      hasFigure: data.hasFigure.present ? data.hasFigure.value : this.hasFigure,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Question(')
          ..write('syllabusItemId: $syllabusItemId, ')
          ..write('id: $id, ')
          ..write('moduleId: $moduleId, ')
          ..write('chapterId: $chapterId, ')
          ..write('knowledgePointId: $knowledgePointId, ')
          ..write('stem: $stem, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('answerIndex: $answerIndex, ')
          ..write('explanation: $explanation, ')
          ..write('source: $source, ')
          ..write('difficulty: $difficulty, ')
          ..write('type: $type, ')
          ..write('answerJson: $answerJson, ')
          ..write('imagesJson: $imagesJson, ')
          ..write('hasFigure: $hasFigure')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    syllabusItemId,
    id,
    moduleId,
    chapterId,
    knowledgePointId,
    stem,
    optionsJson,
    answerIndex,
    explanation,
    source,
    difficulty,
    type,
    answerJson,
    imagesJson,
    hasFigure,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Question &&
          other.syllabusItemId == this.syllabusItemId &&
          other.id == this.id &&
          other.moduleId == this.moduleId &&
          other.chapterId == this.chapterId &&
          other.knowledgePointId == this.knowledgePointId &&
          other.stem == this.stem &&
          other.optionsJson == this.optionsJson &&
          other.answerIndex == this.answerIndex &&
          other.explanation == this.explanation &&
          other.source == this.source &&
          other.difficulty == this.difficulty &&
          other.type == this.type &&
          other.answerJson == this.answerJson &&
          other.imagesJson == this.imagesJson &&
          other.hasFigure == this.hasFigure);
}

class QuestionsCompanion extends UpdateCompanion<Question> {
  final Value<int?> syllabusItemId;
  final Value<int> id;
  final Value<int> moduleId;
  final Value<int?> chapterId;
  final Value<int?> knowledgePointId;
  final Value<String> stem;
  final Value<String> optionsJson;
  final Value<int> answerIndex;
  final Value<String> explanation;
  final Value<String> source;
  final Value<String> difficulty;
  final Value<String> type;
  final Value<String?> answerJson;
  final Value<String?> imagesJson;
  final Value<bool> hasFigure;
  const QuestionsCompanion({
    this.syllabusItemId = const Value.absent(),
    this.id = const Value.absent(),
    this.moduleId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.knowledgePointId = const Value.absent(),
    this.stem = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.answerIndex = const Value.absent(),
    this.explanation = const Value.absent(),
    this.source = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.type = const Value.absent(),
    this.answerJson = const Value.absent(),
    this.imagesJson = const Value.absent(),
    this.hasFigure = const Value.absent(),
  });
  QuestionsCompanion.insert({
    this.syllabusItemId = const Value.absent(),
    this.id = const Value.absent(),
    required int moduleId,
    this.chapterId = const Value.absent(),
    this.knowledgePointId = const Value.absent(),
    required String stem,
    required String optionsJson,
    required int answerIndex,
    required String explanation,
    required String source,
    required String difficulty,
    this.type = const Value.absent(),
    this.answerJson = const Value.absent(),
    this.imagesJson = const Value.absent(),
    this.hasFigure = const Value.absent(),
  }) : moduleId = Value(moduleId),
       stem = Value(stem),
       optionsJson = Value(optionsJson),
       answerIndex = Value(answerIndex),
       explanation = Value(explanation),
       source = Value(source),
       difficulty = Value(difficulty);
  static Insertable<Question> custom({
    Expression<int>? syllabusItemId,
    Expression<int>? id,
    Expression<int>? moduleId,
    Expression<int>? chapterId,
    Expression<int>? knowledgePointId,
    Expression<String>? stem,
    Expression<String>? optionsJson,
    Expression<int>? answerIndex,
    Expression<String>? explanation,
    Expression<String>? source,
    Expression<String>? difficulty,
    Expression<String>? type,
    Expression<String>? answerJson,
    Expression<String>? imagesJson,
    Expression<bool>? hasFigure,
  }) {
    return RawValuesInsertable({
      if (syllabusItemId != null) 'syllabus_item_id': syllabusItemId,
      if (id != null) 'id': id,
      if (moduleId != null) 'module_id': moduleId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (knowledgePointId != null) 'knowledge_point_id': knowledgePointId,
      if (stem != null) 'stem': stem,
      if (optionsJson != null) 'options_json': optionsJson,
      if (answerIndex != null) 'answer_index': answerIndex,
      if (explanation != null) 'explanation': explanation,
      if (source != null) 'source': source,
      if (difficulty != null) 'difficulty': difficulty,
      if (type != null) 'type': type,
      if (answerJson != null) 'answer_json': answerJson,
      if (imagesJson != null) 'images_json': imagesJson,
      if (hasFigure != null) 'has_figure': hasFigure,
    });
  }

  QuestionsCompanion copyWith({
    Value<int?>? syllabusItemId,
    Value<int>? id,
    Value<int>? moduleId,
    Value<int?>? chapterId,
    Value<int?>? knowledgePointId,
    Value<String>? stem,
    Value<String>? optionsJson,
    Value<int>? answerIndex,
    Value<String>? explanation,
    Value<String>? source,
    Value<String>? difficulty,
    Value<String>? type,
    Value<String?>? answerJson,
    Value<String?>? imagesJson,
    Value<bool>? hasFigure,
  }) {
    return QuestionsCompanion(
      syllabusItemId: syllabusItemId ?? this.syllabusItemId,
      id: id ?? this.id,
      moduleId: moduleId ?? this.moduleId,
      chapterId: chapterId ?? this.chapterId,
      knowledgePointId: knowledgePointId ?? this.knowledgePointId,
      stem: stem ?? this.stem,
      optionsJson: optionsJson ?? this.optionsJson,
      answerIndex: answerIndex ?? this.answerIndex,
      explanation: explanation ?? this.explanation,
      source: source ?? this.source,
      difficulty: difficulty ?? this.difficulty,
      type: type ?? this.type,
      answerJson: answerJson ?? this.answerJson,
      imagesJson: imagesJson ?? this.imagesJson,
      hasFigure: hasFigure ?? this.hasFigure,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syllabusItemId.present) {
      map['syllabus_item_id'] = Variable<int>(syllabusItemId.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (moduleId.present) {
      map['module_id'] = Variable<int>(moduleId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (knowledgePointId.present) {
      map['knowledge_point_id'] = Variable<int>(knowledgePointId.value);
    }
    if (stem.present) {
      map['stem'] = Variable<String>(stem.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (answerIndex.present) {
      map['answer_index'] = Variable<int>(answerIndex.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (answerJson.present) {
      map['answer_json'] = Variable<String>(answerJson.value);
    }
    if (imagesJson.present) {
      map['images_json'] = Variable<String>(imagesJson.value);
    }
    if (hasFigure.present) {
      map['has_figure'] = Variable<bool>(hasFigure.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsCompanion(')
          ..write('syllabusItemId: $syllabusItemId, ')
          ..write('id: $id, ')
          ..write('moduleId: $moduleId, ')
          ..write('chapterId: $chapterId, ')
          ..write('knowledgePointId: $knowledgePointId, ')
          ..write('stem: $stem, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('answerIndex: $answerIndex, ')
          ..write('explanation: $explanation, ')
          ..write('source: $source, ')
          ..write('difficulty: $difficulty, ')
          ..write('type: $type, ')
          ..write('answerJson: $answerJson, ')
          ..write('imagesJson: $imagesJson, ')
          ..write('hasFigure: $hasFigure')
          ..write(')'))
        .toString();
  }
}

class $PapersTable extends Papers with TableInfo<$PapersTable, Paper> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PapersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<int> examId = GeneratedColumn<int>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, examId, title, createdAt, status];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'papers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Paper> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Paper map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Paper(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $PapersTable createAlias(String alias) {
    return $PapersTable(attachedDatabase, alias);
  }
}

class Paper extends DataClass implements Insertable<Paper> {
  final int id;
  final int examId;
  final String title;
  final DateTime createdAt;
  final String status;
  const Paper({
    required this.id,
    required this.examId,
    required this.title,
    required this.createdAt,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exam_id'] = Variable<int>(examId);
    map['title'] = Variable<String>(title);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['status'] = Variable<String>(status);
    return map;
  }

  PapersCompanion toCompanion(bool nullToAbsent) {
    return PapersCompanion(
      id: Value(id),
      examId: Value(examId),
      title: Value(title),
      createdAt: Value(createdAt),
      status: Value(status),
    );
  }

  factory Paper.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Paper(
      id: serializer.fromJson<int>(json['id']),
      examId: serializer.fromJson<int>(json['examId']),
      title: serializer.fromJson<String>(json['title']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'examId': serializer.toJson<int>(examId),
      'title': serializer.toJson<String>(title),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'status': serializer.toJson<String>(status),
    };
  }

  Paper copyWith({
    int? id,
    int? examId,
    String? title,
    DateTime? createdAt,
    String? status,
  }) => Paper(
    id: id ?? this.id,
    examId: examId ?? this.examId,
    title: title ?? this.title,
    createdAt: createdAt ?? this.createdAt,
    status: status ?? this.status,
  );
  Paper copyWithCompanion(PapersCompanion data) {
    return Paper(
      id: data.id.present ? data.id.value : this.id,
      examId: data.examId.present ? data.examId.value : this.examId,
      title: data.title.present ? data.title.value : this.title,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Paper(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, examId, title, createdAt, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Paper &&
          other.id == this.id &&
          other.examId == this.examId &&
          other.title == this.title &&
          other.createdAt == this.createdAt &&
          other.status == this.status);
}

class PapersCompanion extends UpdateCompanion<Paper> {
  final Value<int> id;
  final Value<int> examId;
  final Value<String> title;
  final Value<DateTime> createdAt;
  final Value<String> status;
  const PapersCompanion({
    this.id = const Value.absent(),
    this.examId = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
  });
  PapersCompanion.insert({
    this.id = const Value.absent(),
    required int examId,
    required String title,
    required DateTime createdAt,
    required String status,
  }) : examId = Value(examId),
       title = Value(title),
       createdAt = Value(createdAt),
       status = Value(status);
  static Insertable<Paper> custom({
    Expression<int>? id,
    Expression<int>? examId,
    Expression<String>? title,
    Expression<DateTime>? createdAt,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examId != null) 'exam_id': examId,
      if (title != null) 'title': title,
      if (createdAt != null) 'created_at': createdAt,
      if (status != null) 'status': status,
    });
  }

  PapersCompanion copyWith({
    Value<int>? id,
    Value<int>? examId,
    Value<String>? title,
    Value<DateTime>? createdAt,
    Value<String>? status,
  }) {
    return PapersCompanion(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<int>(examId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PapersCompanion(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $PaperQuestionsTable extends PaperQuestions
    with TableInfo<$PaperQuestionsTable, PaperQuestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaperQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _paperIdMeta = const VerificationMeta(
    'paperId',
  );
  @override
  late final GeneratedColumn<int> paperId = GeneratedColumn<int>(
    'paper_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES papers (id)',
    ),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES questions (id)',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
    'points',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    paperId,
    questionId,
    orderIndex,
    points,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paper_questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaperQuestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('paper_id')) {
      context.handle(
        _paperIdMeta,
        paperId.isAcceptableOrUnknown(data['paper_id']!, _paperIdMeta),
      );
    } else if (isInserting) {
      context.missing(_paperIdMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaperQuestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaperQuestion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      paperId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paper_id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_id'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}points'],
      ),
    );
  }

  @override
  $PaperQuestionsTable createAlias(String alias) {
    return $PaperQuestionsTable(attachedDatabase, alias);
  }
}

class PaperQuestion extends DataClass implements Insertable<PaperQuestion> {
  final int id;
  final int paperId;
  final int questionId;
  final int orderIndex;
  final int? points;
  const PaperQuestion({
    required this.id,
    required this.paperId,
    required this.questionId,
    required this.orderIndex,
    this.points,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['paper_id'] = Variable<int>(paperId);
    map['question_id'] = Variable<int>(questionId);
    map['order_index'] = Variable<int>(orderIndex);
    if (!nullToAbsent || points != null) {
      map['points'] = Variable<int>(points);
    }
    return map;
  }

  PaperQuestionsCompanion toCompanion(bool nullToAbsent) {
    return PaperQuestionsCompanion(
      id: Value(id),
      paperId: Value(paperId),
      questionId: Value(questionId),
      orderIndex: Value(orderIndex),
      points: points == null && nullToAbsent
          ? const Value.absent()
          : Value(points),
    );
  }

  factory PaperQuestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaperQuestion(
      id: serializer.fromJson<int>(json['id']),
      paperId: serializer.fromJson<int>(json['paperId']),
      questionId: serializer.fromJson<int>(json['questionId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      points: serializer.fromJson<int?>(json['points']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'paperId': serializer.toJson<int>(paperId),
      'questionId': serializer.toJson<int>(questionId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'points': serializer.toJson<int?>(points),
    };
  }

  PaperQuestion copyWith({
    int? id,
    int? paperId,
    int? questionId,
    int? orderIndex,
    Value<int?> points = const Value.absent(),
  }) => PaperQuestion(
    id: id ?? this.id,
    paperId: paperId ?? this.paperId,
    questionId: questionId ?? this.questionId,
    orderIndex: orderIndex ?? this.orderIndex,
    points: points.present ? points.value : this.points,
  );
  PaperQuestion copyWithCompanion(PaperQuestionsCompanion data) {
    return PaperQuestion(
      id: data.id.present ? data.id.value : this.id,
      paperId: data.paperId.present ? data.paperId.value : this.paperId,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      points: data.points.present ? data.points.value : this.points,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaperQuestion(')
          ..write('id: $id, ')
          ..write('paperId: $paperId, ')
          ..write('questionId: $questionId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('points: $points')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, paperId, questionId, orderIndex, points);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaperQuestion &&
          other.id == this.id &&
          other.paperId == this.paperId &&
          other.questionId == this.questionId &&
          other.orderIndex == this.orderIndex &&
          other.points == this.points);
}

class PaperQuestionsCompanion extends UpdateCompanion<PaperQuestion> {
  final Value<int> id;
  final Value<int> paperId;
  final Value<int> questionId;
  final Value<int> orderIndex;
  final Value<int?> points;
  const PaperQuestionsCompanion({
    this.id = const Value.absent(),
    this.paperId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.points = const Value.absent(),
  });
  PaperQuestionsCompanion.insert({
    this.id = const Value.absent(),
    required int paperId,
    required int questionId,
    required int orderIndex,
    this.points = const Value.absent(),
  }) : paperId = Value(paperId),
       questionId = Value(questionId),
       orderIndex = Value(orderIndex);
  static Insertable<PaperQuestion> custom({
    Expression<int>? id,
    Expression<int>? paperId,
    Expression<int>? questionId,
    Expression<int>? orderIndex,
    Expression<int>? points,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (paperId != null) 'paper_id': paperId,
      if (questionId != null) 'question_id': questionId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (points != null) 'points': points,
    });
  }

  PaperQuestionsCompanion copyWith({
    Value<int>? id,
    Value<int>? paperId,
    Value<int>? questionId,
    Value<int>? orderIndex,
    Value<int?>? points,
  }) {
    return PaperQuestionsCompanion(
      id: id ?? this.id,
      paperId: paperId ?? this.paperId,
      questionId: questionId ?? this.questionId,
      orderIndex: orderIndex ?? this.orderIndex,
      points: points ?? this.points,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (paperId.present) {
      map['paper_id'] = Variable<int>(paperId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaperQuestionsCompanion(')
          ..write('id: $id, ')
          ..write('paperId: $paperId, ')
          ..write('questionId: $questionId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('points: $points')
          ..write(')'))
        .toString();
  }
}

class $AttemptsTable extends Attempts with TableInfo<$AttemptsTable, Attempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES questions (id)',
    ),
  );
  static const VerificationMeta _paperIdMeta = const VerificationMeta(
    'paperId',
  );
  @override
  late final GeneratedColumn<int> paperId = GeneratedColumn<int>(
    'paper_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES papers (id)',
    ),
  );
  static const VerificationMeta _userAnswerMeta = const VerificationMeta(
    'userAnswer',
  );
  @override
  late final GeneratedColumn<int> userAnswer = GeneratedColumn<int>(
    'user_answer',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userAnswerJsonMeta = const VerificationMeta(
    'userAnswerJson',
  );
  @override
  late final GeneratedColumn<String> userAnswerJson = GeneratedColumn<String>(
    'user_answer_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradingMethodMeta = const VerificationMeta(
    'gradingMethod',
  );
  @override
  late final GeneratedColumn<String> gradingMethod = GeneratedColumn<String>(
    'grading_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('automatic'),
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _timeSpentMsMeta = const VerificationMeta(
    'timeSpentMs',
  );
  @override
  late final GeneratedColumn<int> timeSpentMs = GeneratedColumn<int>(
    'time_spent_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    questionId,
    paperId,
    userAnswer,
    userAnswerJson,
    gradingMethod,
    isCorrect,
    timeSpentMs,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('paper_id')) {
      context.handle(
        _paperIdMeta,
        paperId.isAcceptableOrUnknown(data['paper_id']!, _paperIdMeta),
      );
    }
    if (data.containsKey('user_answer')) {
      context.handle(
        _userAnswerMeta,
        userAnswer.isAcceptableOrUnknown(data['user_answer']!, _userAnswerMeta),
      );
    } else if (isInserting) {
      context.missing(_userAnswerMeta);
    }
    if (data.containsKey('user_answer_json')) {
      context.handle(
        _userAnswerJsonMeta,
        userAnswerJson.isAcceptableOrUnknown(
          data['user_answer_json']!,
          _userAnswerJsonMeta,
        ),
      );
    }
    if (data.containsKey('grading_method')) {
      context.handle(
        _gradingMethodMeta,
        gradingMethod.isAcceptableOrUnknown(
          data['grading_method']!,
          _gradingMethodMeta,
        ),
      );
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('time_spent_ms')) {
      context.handle(
        _timeSpentMsMeta,
        timeSpentMs.isAcceptableOrUnknown(
          data['time_spent_ms']!,
          _timeSpentMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeSpentMsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_id'],
      )!,
      paperId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paper_id'],
      ),
      userAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_answer'],
      )!,
      userAnswerJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_answer_json'],
      ),
      gradingMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grading_method'],
      )!,
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
      timeSpentMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_spent_ms'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AttemptsTable createAlias(String alias) {
    return $AttemptsTable(attachedDatabase, alias);
  }
}

class Attempt extends DataClass implements Insertable<Attempt> {
  final int id;
  final int questionId;
  final int? paperId;
  final int userAnswer;
  final String? userAnswerJson;
  final String gradingMethod;
  final bool isCorrect;
  final int timeSpentMs;
  final DateTime createdAt;
  const Attempt({
    required this.id,
    required this.questionId,
    this.paperId,
    required this.userAnswer,
    this.userAnswerJson,
    required this.gradingMethod,
    required this.isCorrect,
    required this.timeSpentMs,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['question_id'] = Variable<int>(questionId);
    if (!nullToAbsent || paperId != null) {
      map['paper_id'] = Variable<int>(paperId);
    }
    map['user_answer'] = Variable<int>(userAnswer);
    if (!nullToAbsent || userAnswerJson != null) {
      map['user_answer_json'] = Variable<String>(userAnswerJson);
    }
    map['grading_method'] = Variable<String>(gradingMethod);
    map['is_correct'] = Variable<bool>(isCorrect);
    map['time_spent_ms'] = Variable<int>(timeSpentMs);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AttemptsCompanion toCompanion(bool nullToAbsent) {
    return AttemptsCompanion(
      id: Value(id),
      questionId: Value(questionId),
      paperId: paperId == null && nullToAbsent
          ? const Value.absent()
          : Value(paperId),
      userAnswer: Value(userAnswer),
      userAnswerJson: userAnswerJson == null && nullToAbsent
          ? const Value.absent()
          : Value(userAnswerJson),
      gradingMethod: Value(gradingMethod),
      isCorrect: Value(isCorrect),
      timeSpentMs: Value(timeSpentMs),
      createdAt: Value(createdAt),
    );
  }

  factory Attempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attempt(
      id: serializer.fromJson<int>(json['id']),
      questionId: serializer.fromJson<int>(json['questionId']),
      paperId: serializer.fromJson<int?>(json['paperId']),
      userAnswer: serializer.fromJson<int>(json['userAnswer']),
      userAnswerJson: serializer.fromJson<String?>(json['userAnswerJson']),
      gradingMethod: serializer.fromJson<String>(json['gradingMethod']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      timeSpentMs: serializer.fromJson<int>(json['timeSpentMs']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'questionId': serializer.toJson<int>(questionId),
      'paperId': serializer.toJson<int?>(paperId),
      'userAnswer': serializer.toJson<int>(userAnswer),
      'userAnswerJson': serializer.toJson<String?>(userAnswerJson),
      'gradingMethod': serializer.toJson<String>(gradingMethod),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'timeSpentMs': serializer.toJson<int>(timeSpentMs),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Attempt copyWith({
    int? id,
    int? questionId,
    Value<int?> paperId = const Value.absent(),
    int? userAnswer,
    Value<String?> userAnswerJson = const Value.absent(),
    String? gradingMethod,
    bool? isCorrect,
    int? timeSpentMs,
    DateTime? createdAt,
  }) => Attempt(
    id: id ?? this.id,
    questionId: questionId ?? this.questionId,
    paperId: paperId.present ? paperId.value : this.paperId,
    userAnswer: userAnswer ?? this.userAnswer,
    userAnswerJson: userAnswerJson.present
        ? userAnswerJson.value
        : this.userAnswerJson,
    gradingMethod: gradingMethod ?? this.gradingMethod,
    isCorrect: isCorrect ?? this.isCorrect,
    timeSpentMs: timeSpentMs ?? this.timeSpentMs,
    createdAt: createdAt ?? this.createdAt,
  );
  Attempt copyWithCompanion(AttemptsCompanion data) {
    return Attempt(
      id: data.id.present ? data.id.value : this.id,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      paperId: data.paperId.present ? data.paperId.value : this.paperId,
      userAnswer: data.userAnswer.present
          ? data.userAnswer.value
          : this.userAnswer,
      userAnswerJson: data.userAnswerJson.present
          ? data.userAnswerJson.value
          : this.userAnswerJson,
      gradingMethod: data.gradingMethod.present
          ? data.gradingMethod.value
          : this.gradingMethod,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      timeSpentMs: data.timeSpentMs.present
          ? data.timeSpentMs.value
          : this.timeSpentMs,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attempt(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('paperId: $paperId, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('userAnswerJson: $userAnswerJson, ')
          ..write('gradingMethod: $gradingMethod, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('timeSpentMs: $timeSpentMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    questionId,
    paperId,
    userAnswer,
    userAnswerJson,
    gradingMethod,
    isCorrect,
    timeSpentMs,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attempt &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.paperId == this.paperId &&
          other.userAnswer == this.userAnswer &&
          other.userAnswerJson == this.userAnswerJson &&
          other.gradingMethod == this.gradingMethod &&
          other.isCorrect == this.isCorrect &&
          other.timeSpentMs == this.timeSpentMs &&
          other.createdAt == this.createdAt);
}

class AttemptsCompanion extends UpdateCompanion<Attempt> {
  final Value<int> id;
  final Value<int> questionId;
  final Value<int?> paperId;
  final Value<int> userAnswer;
  final Value<String?> userAnswerJson;
  final Value<String> gradingMethod;
  final Value<bool> isCorrect;
  final Value<int> timeSpentMs;
  final Value<DateTime> createdAt;
  const AttemptsCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.paperId = const Value.absent(),
    this.userAnswer = const Value.absent(),
    this.userAnswerJson = const Value.absent(),
    this.gradingMethod = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.timeSpentMs = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AttemptsCompanion.insert({
    this.id = const Value.absent(),
    required int questionId,
    this.paperId = const Value.absent(),
    required int userAnswer,
    this.userAnswerJson = const Value.absent(),
    this.gradingMethod = const Value.absent(),
    required bool isCorrect,
    required int timeSpentMs,
    required DateTime createdAt,
  }) : questionId = Value(questionId),
       userAnswer = Value(userAnswer),
       isCorrect = Value(isCorrect),
       timeSpentMs = Value(timeSpentMs),
       createdAt = Value(createdAt);
  static Insertable<Attempt> custom({
    Expression<int>? id,
    Expression<int>? questionId,
    Expression<int>? paperId,
    Expression<int>? userAnswer,
    Expression<String>? userAnswerJson,
    Expression<String>? gradingMethod,
    Expression<bool>? isCorrect,
    Expression<int>? timeSpentMs,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (paperId != null) 'paper_id': paperId,
      if (userAnswer != null) 'user_answer': userAnswer,
      if (userAnswerJson != null) 'user_answer_json': userAnswerJson,
      if (gradingMethod != null) 'grading_method': gradingMethod,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (timeSpentMs != null) 'time_spent_ms': timeSpentMs,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AttemptsCompanion copyWith({
    Value<int>? id,
    Value<int>? questionId,
    Value<int?>? paperId,
    Value<int>? userAnswer,
    Value<String?>? userAnswerJson,
    Value<String>? gradingMethod,
    Value<bool>? isCorrect,
    Value<int>? timeSpentMs,
    Value<DateTime>? createdAt,
  }) {
    return AttemptsCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      paperId: paperId ?? this.paperId,
      userAnswer: userAnswer ?? this.userAnswer,
      userAnswerJson: userAnswerJson ?? this.userAnswerJson,
      gradingMethod: gradingMethod ?? this.gradingMethod,
      isCorrect: isCorrect ?? this.isCorrect,
      timeSpentMs: timeSpentMs ?? this.timeSpentMs,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (paperId.present) {
      map['paper_id'] = Variable<int>(paperId.value);
    }
    if (userAnswer.present) {
      map['user_answer'] = Variable<int>(userAnswer.value);
    }
    if (userAnswerJson.present) {
      map['user_answer_json'] = Variable<String>(userAnswerJson.value);
    }
    if (gradingMethod.present) {
      map['grading_method'] = Variable<String>(gradingMethod.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (timeSpentMs.present) {
      map['time_spent_ms'] = Variable<int>(timeSpentMs.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttemptsCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('paperId: $paperId, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('userAnswerJson: $userAnswerJson, ')
          ..write('gradingMethod: $gradingMethod, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('timeSpentMs: $timeSpentMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MaterialDocsTable extends MaterialDocs
    with TableInfo<$MaterialDocsTable, MaterialDoc> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaterialDocsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<int> examId = GeneratedColumn<int>(
    'exam_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams (id)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parsedStatusMeta = const VerificationMeta(
    'parsedStatus',
  );
  @override
  late final GeneratedColumn<String> parsedStatus = GeneratedColumn<String>(
    'parsed_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    examId,
    id,
    title,
    rawText,
    parsedStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'material_docs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaterialDoc> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    } else if (isInserting) {
      context.missing(_rawTextMeta);
    }
    if (data.containsKey('parsed_status')) {
      context.handle(
        _parsedStatusMeta,
        parsedStatus.isAcceptableOrUnknown(
          data['parsed_status']!,
          _parsedStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parsedStatusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaterialDoc map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaterialDoc(
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_id'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      )!,
      parsedStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parsed_status'],
      )!,
    );
  }

  @override
  $MaterialDocsTable createAlias(String alias) {
    return $MaterialDocsTable(attachedDatabase, alias);
  }
}

class MaterialDoc extends DataClass implements Insertable<MaterialDoc> {
  final int? examId;
  final int id;
  final String title;
  final String rawText;
  final String parsedStatus;
  const MaterialDoc({
    this.examId,
    required this.id,
    required this.title,
    required this.rawText,
    required this.parsedStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || examId != null) {
      map['exam_id'] = Variable<int>(examId);
    }
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['raw_text'] = Variable<String>(rawText);
    map['parsed_status'] = Variable<String>(parsedStatus);
    return map;
  }

  MaterialDocsCompanion toCompanion(bool nullToAbsent) {
    return MaterialDocsCompanion(
      examId: examId == null && nullToAbsent
          ? const Value.absent()
          : Value(examId),
      id: Value(id),
      title: Value(title),
      rawText: Value(rawText),
      parsedStatus: Value(parsedStatus),
    );
  }

  factory MaterialDoc.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaterialDoc(
      examId: serializer.fromJson<int?>(json['examId']),
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      rawText: serializer.fromJson<String>(json['rawText']),
      parsedStatus: serializer.fromJson<String>(json['parsedStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'examId': serializer.toJson<int?>(examId),
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'rawText': serializer.toJson<String>(rawText),
      'parsedStatus': serializer.toJson<String>(parsedStatus),
    };
  }

  MaterialDoc copyWith({
    Value<int?> examId = const Value.absent(),
    int? id,
    String? title,
    String? rawText,
    String? parsedStatus,
  }) => MaterialDoc(
    examId: examId.present ? examId.value : this.examId,
    id: id ?? this.id,
    title: title ?? this.title,
    rawText: rawText ?? this.rawText,
    parsedStatus: parsedStatus ?? this.parsedStatus,
  );
  MaterialDoc copyWithCompanion(MaterialDocsCompanion data) {
    return MaterialDoc(
      examId: data.examId.present ? data.examId.value : this.examId,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      parsedStatus: data.parsedStatus.present
          ? data.parsedStatus.value
          : this.parsedStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaterialDoc(')
          ..write('examId: $examId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('rawText: $rawText, ')
          ..write('parsedStatus: $parsedStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(examId, id, title, rawText, parsedStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaterialDoc &&
          other.examId == this.examId &&
          other.id == this.id &&
          other.title == this.title &&
          other.rawText == this.rawText &&
          other.parsedStatus == this.parsedStatus);
}

class MaterialDocsCompanion extends UpdateCompanion<MaterialDoc> {
  final Value<int?> examId;
  final Value<int> id;
  final Value<String> title;
  final Value<String> rawText;
  final Value<String> parsedStatus;
  const MaterialDocsCompanion({
    this.examId = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.rawText = const Value.absent(),
    this.parsedStatus = const Value.absent(),
  });
  MaterialDocsCompanion.insert({
    this.examId = const Value.absent(),
    this.id = const Value.absent(),
    required String title,
    required String rawText,
    required String parsedStatus,
  }) : title = Value(title),
       rawText = Value(rawText),
       parsedStatus = Value(parsedStatus);
  static Insertable<MaterialDoc> custom({
    Expression<int>? examId,
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? rawText,
    Expression<String>? parsedStatus,
  }) {
    return RawValuesInsertable({
      if (examId != null) 'exam_id': examId,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (rawText != null) 'raw_text': rawText,
      if (parsedStatus != null) 'parsed_status': parsedStatus,
    });
  }

  MaterialDocsCompanion copyWith({
    Value<int?>? examId,
    Value<int>? id,
    Value<String>? title,
    Value<String>? rawText,
    Value<String>? parsedStatus,
  }) {
    return MaterialDocsCompanion(
      examId: examId ?? this.examId,
      id: id ?? this.id,
      title: title ?? this.title,
      rawText: rawText ?? this.rawText,
      parsedStatus: parsedStatus ?? this.parsedStatus,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (examId.present) {
      map['exam_id'] = Variable<int>(examId.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (parsedStatus.present) {
      map['parsed_status'] = Variable<String>(parsedStatus.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaterialDocsCompanion(')
          ..write('examId: $examId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('rawText: $rawText, ')
          ..write('parsedStatus: $parsedStatus')
          ..write(')'))
        .toString();
  }
}

class $UserConfigsTable extends UserConfigs
    with TableInfo<$UserConfigsTable, UserConfig> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserConfigsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _supportsVisionMeta = const VerificationMeta(
    'supportsVision',
  );
  @override
  late final GeneratedColumn<bool> supportsVision = GeneratedColumn<bool>(
    'supports_vision',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supports_vision" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _imageConfigJsonMeta = const VerificationMeta(
    'imageConfigJson',
  );
  @override
  late final GeneratedColumn<String> imageConfigJson = GeneratedColumn<String>(
    'image_config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _apiKeyMeta = const VerificationMeta('apiKey');
  @override
  late final GeneratedColumn<String> apiKey = GeneratedColumn<String>(
    'api_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endpointMeta = const VerificationMeta(
    'endpoint',
  );
  @override
  late final GeneratedColumn<String> endpoint = GeneratedColumn<String>(
    'endpoint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    supportsVision,
    imageConfigJson,
    id,
    apiKey,
    endpoint,
    model,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_configs';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserConfig> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('supports_vision')) {
      context.handle(
        _supportsVisionMeta,
        supportsVision.isAcceptableOrUnknown(
          data['supports_vision']!,
          _supportsVisionMeta,
        ),
      );
    }
    if (data.containsKey('image_config_json')) {
      context.handle(
        _imageConfigJsonMeta,
        imageConfigJson.isAcceptableOrUnknown(
          data['image_config_json']!,
          _imageConfigJsonMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('api_key')) {
      context.handle(
        _apiKeyMeta,
        apiKey.isAcceptableOrUnknown(data['api_key']!, _apiKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_apiKeyMeta);
    }
    if (data.containsKey('endpoint')) {
      context.handle(
        _endpointMeta,
        endpoint.isAcceptableOrUnknown(data['endpoint']!, _endpointMeta),
      );
    } else if (isInserting) {
      context.missing(_endpointMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserConfig map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserConfig(
      supportsVision: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supports_vision'],
      )!,
      imageConfigJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_config_json'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      apiKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}api_key'],
      )!,
      endpoint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}endpoint'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
    );
  }

  @override
  $UserConfigsTable createAlias(String alias) {
    return $UserConfigsTable(attachedDatabase, alias);
  }
}

class UserConfig extends DataClass implements Insertable<UserConfig> {
  final bool supportsVision;
  final String imageConfigJson;
  final int id;
  final String apiKey;
  final String endpoint;
  final String model;
  const UserConfig({
    required this.supportsVision,
    required this.imageConfigJson,
    required this.id,
    required this.apiKey,
    required this.endpoint,
    required this.model,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['supports_vision'] = Variable<bool>(supportsVision);
    map['image_config_json'] = Variable<String>(imageConfigJson);
    map['id'] = Variable<int>(id);
    map['api_key'] = Variable<String>(apiKey);
    map['endpoint'] = Variable<String>(endpoint);
    map['model'] = Variable<String>(model);
    return map;
  }

  UserConfigsCompanion toCompanion(bool nullToAbsent) {
    return UserConfigsCompanion(
      supportsVision: Value(supportsVision),
      imageConfigJson: Value(imageConfigJson),
      id: Value(id),
      apiKey: Value(apiKey),
      endpoint: Value(endpoint),
      model: Value(model),
    );
  }

  factory UserConfig.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserConfig(
      supportsVision: serializer.fromJson<bool>(json['supportsVision']),
      imageConfigJson: serializer.fromJson<String>(json['imageConfigJson']),
      id: serializer.fromJson<int>(json['id']),
      apiKey: serializer.fromJson<String>(json['apiKey']),
      endpoint: serializer.fromJson<String>(json['endpoint']),
      model: serializer.fromJson<String>(json['model']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'supportsVision': serializer.toJson<bool>(supportsVision),
      'imageConfigJson': serializer.toJson<String>(imageConfigJson),
      'id': serializer.toJson<int>(id),
      'apiKey': serializer.toJson<String>(apiKey),
      'endpoint': serializer.toJson<String>(endpoint),
      'model': serializer.toJson<String>(model),
    };
  }

  UserConfig copyWith({
    bool? supportsVision,
    String? imageConfigJson,
    int? id,
    String? apiKey,
    String? endpoint,
    String? model,
  }) => UserConfig(
    supportsVision: supportsVision ?? this.supportsVision,
    imageConfigJson: imageConfigJson ?? this.imageConfigJson,
    id: id ?? this.id,
    apiKey: apiKey ?? this.apiKey,
    endpoint: endpoint ?? this.endpoint,
    model: model ?? this.model,
  );
  UserConfig copyWithCompanion(UserConfigsCompanion data) {
    return UserConfig(
      supportsVision: data.supportsVision.present
          ? data.supportsVision.value
          : this.supportsVision,
      imageConfigJson: data.imageConfigJson.present
          ? data.imageConfigJson.value
          : this.imageConfigJson,
      id: data.id.present ? data.id.value : this.id,
      apiKey: data.apiKey.present ? data.apiKey.value : this.apiKey,
      endpoint: data.endpoint.present ? data.endpoint.value : this.endpoint,
      model: data.model.present ? data.model.value : this.model,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserConfig(')
          ..write('supportsVision: $supportsVision, ')
          ..write('imageConfigJson: $imageConfigJson, ')
          ..write('id: $id, ')
          ..write('apiKey: $apiKey, ')
          ..write('endpoint: $endpoint, ')
          ..write('model: $model')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(supportsVision, imageConfigJson, id, apiKey, endpoint, model);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserConfig &&
          other.supportsVision == this.supportsVision &&
          other.imageConfigJson == this.imageConfigJson &&
          other.id == this.id &&
          other.apiKey == this.apiKey &&
          other.endpoint == this.endpoint &&
          other.model == this.model);
}

class UserConfigsCompanion extends UpdateCompanion<UserConfig> {
  final Value<bool> supportsVision;
  final Value<String> imageConfigJson;
  final Value<int> id;
  final Value<String> apiKey;
  final Value<String> endpoint;
  final Value<String> model;
  const UserConfigsCompanion({
    this.supportsVision = const Value.absent(),
    this.imageConfigJson = const Value.absent(),
    this.id = const Value.absent(),
    this.apiKey = const Value.absent(),
    this.endpoint = const Value.absent(),
    this.model = const Value.absent(),
  });
  UserConfigsCompanion.insert({
    this.supportsVision = const Value.absent(),
    this.imageConfigJson = const Value.absent(),
    this.id = const Value.absent(),
    required String apiKey,
    required String endpoint,
    required String model,
  }) : apiKey = Value(apiKey),
       endpoint = Value(endpoint),
       model = Value(model);
  static Insertable<UserConfig> custom({
    Expression<bool>? supportsVision,
    Expression<String>? imageConfigJson,
    Expression<int>? id,
    Expression<String>? apiKey,
    Expression<String>? endpoint,
    Expression<String>? model,
  }) {
    return RawValuesInsertable({
      if (supportsVision != null) 'supports_vision': supportsVision,
      if (imageConfigJson != null) 'image_config_json': imageConfigJson,
      if (id != null) 'id': id,
      if (apiKey != null) 'api_key': apiKey,
      if (endpoint != null) 'endpoint': endpoint,
      if (model != null) 'model': model,
    });
  }

  UserConfigsCompanion copyWith({
    Value<bool>? supportsVision,
    Value<String>? imageConfigJson,
    Value<int>? id,
    Value<String>? apiKey,
    Value<String>? endpoint,
    Value<String>? model,
  }) {
    return UserConfigsCompanion(
      supportsVision: supportsVision ?? this.supportsVision,
      imageConfigJson: imageConfigJson ?? this.imageConfigJson,
      id: id ?? this.id,
      apiKey: apiKey ?? this.apiKey,
      endpoint: endpoint ?? this.endpoint,
      model: model ?? this.model,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (supportsVision.present) {
      map['supports_vision'] = Variable<bool>(supportsVision.value);
    }
    if (imageConfigJson.present) {
      map['image_config_json'] = Variable<String>(imageConfigJson.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (apiKey.present) {
      map['api_key'] = Variable<String>(apiKey.value);
    }
    if (endpoint.present) {
      map['endpoint'] = Variable<String>(endpoint.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserConfigsCompanion(')
          ..write('supportsVision: $supportsVision, ')
          ..write('imageConfigJson: $imageConfigJson, ')
          ..write('id: $id, ')
          ..write('apiKey: $apiKey, ')
          ..write('endpoint: $endpoint, ')
          ..write('model: $model')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ExamsTable exams = $ExamsTable(this);
  late final $ModulesTable modules = $ModulesTable(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $KnowledgePointsTable knowledgePoints = $KnowledgePointsTable(
    this,
  );
  late final $KpGroupsTable kpGroups = $KpGroupsTable(this);
  late final $KpGroupItemsTable kpGroupItems = $KpGroupItemsTable(this);
  late final $SyllabusItemsTable syllabusItems = $SyllabusItemsTable(this);
  late final $QuestionsTable questions = $QuestionsTable(this);
  late final $PapersTable papers = $PapersTable(this);
  late final $PaperQuestionsTable paperQuestions = $PaperQuestionsTable(this);
  late final $AttemptsTable attempts = $AttemptsTable(this);
  late final $MaterialDocsTable materialDocs = $MaterialDocsTable(this);
  late final $UserConfigsTable userConfigs = $UserConfigsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    exams,
    modules,
    chapters,
    knowledgePoints,
    kpGroups,
    kpGroupItems,
    syllabusItems,
    questions,
    papers,
    paperQuestions,
    attempts,
    materialDocs,
    userConfigs,
  ];
}

typedef $$ExamsTableCreateCompanionBuilder = ExamsCompanion Function({
  Value<int> id,
  required String name,
  required String questionTypes,
  required String distribution,
  required String promptTemplate,
});
typedef $$ExamsTableUpdateCompanionBuilder = ExamsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> questionTypes,
  Value<String> distribution,
  Value<String> promptTemplate,
});

final class $$ExamsTableReferences
    extends BaseReferences<_$AppDatabase, $ExamsTable, Exam> {
  $$ExamsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ModulesTable, List<Module>> _modulesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.modules,
    aliasName: 'exams__id__modules__exam_id',
  );

  $$ModulesTableProcessedTableManager get modulesRefs {
    final manager = $$ModulesTableTableManager(
      $_db,
      $_db.modules,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_modulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$KpGroupsTable, List<KpGroup>> _kpGroupsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.kpGroups,
    aliasName: 'exams__id__kp_groups__exam_id',
  );

  $$KpGroupsTableProcessedTableManager get kpGroupsRefs {
    final manager = $$KpGroupsTableTableManager(
      $_db,
      $_db.kpGroups,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_kpGroupsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PapersTable, List<Paper>> _papersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.papers,
    aliasName: 'exams__id__papers__exam_id',
  );

  $$PapersTableProcessedTableManager get papersRefs {
    final manager = $$PapersTableTableManager(
      $_db,
      $_db.papers,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_papersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MaterialDocsTable, List<MaterialDoc>>
  _materialDocsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.materialDocs,
    aliasName: 'exams__id__material_docs__exam_id',
  );

  $$MaterialDocsTableProcessedTableManager get materialDocsRefs {
    final manager = $$MaterialDocsTableTableManager(
      $_db,
      $_db.materialDocs,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_materialDocsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExamsTableFilterComposer extends Composer<_$AppDatabase, $ExamsTable> {
  $$ExamsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionTypes => $composableBuilder(
    column: $table.questionTypes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get distribution => $composableBuilder(
    column: $table.distribution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promptTemplate => $composableBuilder(
    column: $table.promptTemplate,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> modulesRefs(
    Expression<bool> Function($$ModulesTableFilterComposer f) f,
  ) {
    final $$ModulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.modules,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModulesTableFilterComposer(
            $db: $db,
            $table: $db.modules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> kpGroupsRefs(
    Expression<bool> Function($$KpGroupsTableFilterComposer f) f,
  ) {
    final $$KpGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kpGroups,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KpGroupsTableFilterComposer(
            $db: $db,
            $table: $db.kpGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> papersRefs(
    Expression<bool> Function($$PapersTableFilterComposer f) f,
  ) {
    final $$PapersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableFilterComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> materialDocsRefs(
    Expression<bool> Function($$MaterialDocsTableFilterComposer f) f,
  ) {
    final $$MaterialDocsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.materialDocs,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaterialDocsTableFilterComposer(
            $db: $db,
            $table: $db.materialDocs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExamsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamsTable> {
  $$ExamsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionTypes => $composableBuilder(
    column: $table.questionTypes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get distribution => $composableBuilder(
    column: $table.distribution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptTemplate => $composableBuilder(
    column: $table.promptTemplate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamsTable> {
  $$ExamsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get questionTypes => $composableBuilder(
    column: $table.questionTypes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get distribution => $composableBuilder(
    column: $table.distribution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get promptTemplate => $composableBuilder(
    column: $table.promptTemplate,
    builder: (column) => column,
  );

  Expression<T> modulesRefs<T extends Object>(
    Expression<T> Function($$ModulesTableAnnotationComposer a) f,
  ) {
    final $$ModulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.modules,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModulesTableAnnotationComposer(
            $db: $db,
            $table: $db.modules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> kpGroupsRefs<T extends Object>(
    Expression<T> Function($$KpGroupsTableAnnotationComposer a) f,
  ) {
    final $$KpGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kpGroups,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KpGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.kpGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> papersRefs<T extends Object>(
    Expression<T> Function($$PapersTableAnnotationComposer a) f,
  ) {
    final $$PapersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableAnnotationComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> materialDocsRefs<T extends Object>(
    Expression<T> Function($$MaterialDocsTableAnnotationComposer a) f,
  ) {
    final $$MaterialDocsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.materialDocs,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaterialDocsTableAnnotationComposer(
            $db: $db,
            $table: $db.materialDocs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExamsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamsTable,
          Exam,
          $$ExamsTableFilterComposer,
          $$ExamsTableOrderingComposer,
          $$ExamsTableAnnotationComposer,
          $$ExamsTableCreateCompanionBuilder,
          $$ExamsTableUpdateCompanionBuilder,
          (Exam, $$ExamsTableReferences),
          Exam,
          PrefetchHooks Function({
            bool modulesRefs,
            bool kpGroupsRefs,
            bool papersRefs,
            bool materialDocsRefs,
          })
        > {
  $$ExamsTableTableManager(_$AppDatabase db, $ExamsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> questionTypes = const Value.absent(),
                Value<String> distribution = const Value.absent(),
                Value<String> promptTemplate = const Value.absent(),
              }) => ExamsCompanion(
                id: id,
                name: name,
                questionTypes: questionTypes,
                distribution: distribution,
                promptTemplate: promptTemplate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String questionTypes,
                required String distribution,
                required String promptTemplate,
              }) => ExamsCompanion.insert(
                id: id,
                name: name,
                questionTypes: questionTypes,
                distribution: distribution,
                promptTemplate: promptTemplate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamsTable, Exam>(table),
                  $$ExamsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                modulesRefs = false,
                kpGroupsRefs = false,
                papersRefs = false,
                materialDocsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (modulesRefs) db.modules,
                    if (kpGroupsRefs) db.kpGroups,
                    if (papersRefs) db.papers,
                    if (materialDocsRefs) db.materialDocs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (modulesRefs)
                        await $_getPrefetchedDataByColumns<
                          Exam,
                          $ExamsTable,
                          Module,
                          $ModulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableReferences
                              ._modulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableReferences(db, table, p0).modulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                      if (kpGroupsRefs)
                        await $_getPrefetchedDataByColumns<
                          Exam,
                          $ExamsTable,
                          KpGroup,
                          $KpGroupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableReferences
                              ._kpGroupsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableReferences(
                                db,
                                table,
                                p0,
                              ).kpGroupsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                      if (papersRefs)
                        await $_getPrefetchedDataByColumns<
                          Exam,
                          $ExamsTable,
                          Paper,
                          $PapersTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableReferences
                              ._papersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableReferences(db, table, p0).papersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                      if (materialDocsRefs)
                        await $_getPrefetchedDataByColumns<
                          Exam,
                          $ExamsTable,
                          MaterialDoc,
                          $MaterialDocsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableReferences
                              ._materialDocsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableReferences(
                                db,
                                table,
                                p0,
                              ).materialDocsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExamsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamsTable,
      Exam,
      $$ExamsTableFilterComposer,
      $$ExamsTableOrderingComposer,
      $$ExamsTableAnnotationComposer,
      $$ExamsTableCreateCompanionBuilder,
      $$ExamsTableUpdateCompanionBuilder,
      (Exam, $$ExamsTableReferences),
      Exam,
      PrefetchHooks Function({
        bool modulesRefs,
        bool kpGroupsRefs,
        bool papersRefs,
        bool materialDocsRefs,
      })
    >;
typedef $$ModulesTableCreateCompanionBuilder = ModulesCompanion Function({
  Value<int> id,
  required int examId,
  required String name,
  required int orderIndex,
});
typedef $$ModulesTableUpdateCompanionBuilder = ModulesCompanion Function({
  Value<int> id,
  Value<int> examId,
  Value<String> name,
  Value<int> orderIndex,
});

final class $$ModulesTableReferences
    extends BaseReferences<_$AppDatabase, $ModulesTable, Module> {
  $$ModulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExamsTable _examIdTable(_$AppDatabase db) =>
      db.exams.createAlias('modules__exam_id__exams__id');

  $$ExamsTableProcessedTableManager get examId {
    final $_column = $_itemColumn<int>('exam_id')!;

    final manager = $$ExamsTableTableManager(
      $_db,
      $_db.exams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ChaptersTable, List<Chapter>> _chaptersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.chapters,
    aliasName: 'modules__id__chapters__module_id',
  );

  $$ChaptersTableProcessedTableManager get chaptersRefs {
    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.moduleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_chaptersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$QuestionsTable, List<Question>>
  _questionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.questions,
    aliasName: 'modules__id__questions__module_id',
  );

  $$QuestionsTableProcessedTableManager get questionsRefs {
    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.moduleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_questionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ModulesTableFilterComposer
    extends Composer<_$AppDatabase, $ModulesTable> {
  $$ModulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamsTableFilterComposer get examId {
    final $$ExamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableFilterComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> chaptersRefs(
    Expression<bool> Function($$ChaptersTableFilterComposer f) f,
  ) {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.moduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> questionsRefs(
    Expression<bool> Function($$QuestionsTableFilterComposer f) f,
  ) {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.moduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ModulesTableOrderingComposer
    extends Composer<_$AppDatabase, $ModulesTable> {
  $$ModulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamsTableOrderingComposer get examId {
    final $$ExamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableOrderingComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ModulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModulesTable> {
  $$ModulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  $$ExamsTableAnnotationComposer get examId {
    final $$ExamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableAnnotationComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> chaptersRefs<T extends Object>(
    Expression<T> Function($$ChaptersTableAnnotationComposer a) f,
  ) {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.moduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> questionsRefs<T extends Object>(
    Expression<T> Function($$QuestionsTableAnnotationComposer a) f,
  ) {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.moduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ModulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ModulesTable,
          Module,
          $$ModulesTableFilterComposer,
          $$ModulesTableOrderingComposer,
          $$ModulesTableAnnotationComposer,
          $$ModulesTableCreateCompanionBuilder,
          $$ModulesTableUpdateCompanionBuilder,
          (Module, $$ModulesTableReferences),
          Module,
          PrefetchHooks Function({
            bool examId,
            bool chaptersRefs,
            bool questionsRefs,
          })
        > {
  $$ModulesTableTableManager(_$AppDatabase db, $ModulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> examId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
              }) => ModulesCompanion(
                id: id,
                examId: examId,
                name: name,
                orderIndex: orderIndex,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int examId,
                required String name,
                required int orderIndex,
              }) => ModulesCompanion.insert(
                id: id,
                examId: examId,
                name: name,
                orderIndex: orderIndex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ModulesTable, Module>(table),
                  $$ModulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({examId = false, chaptersRefs = false, questionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (chaptersRefs) db.chapters,
                    if (questionsRefs) db.questions,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (examId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.examId,
                            referencedTable: $$ModulesTableReferences
                                ._examIdTable(db),
                            referencedColumn: $$ModulesTableReferences
                                ._examIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (chaptersRefs)
                        await $_getPrefetchedDataByColumns<
                          Module,
                          $ModulesTable,
                          Chapter,
                          $ChaptersTable
                        >(
                          currentTable: table,
                          referencedTable: $$ModulesTableReferences
                              ._chaptersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ModulesTableReferences(
                                db,
                                table,
                                p0,
                              ).chaptersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'module_id',
                          typedResults: items,
                        ),
                      if (questionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Module,
                          $ModulesTable,
                          Question,
                          $QuestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ModulesTableReferences
                              ._questionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ModulesTableReferences(
                                db,
                                table,
                                p0,
                              ).questionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'module_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ModulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ModulesTable,
      Module,
      $$ModulesTableFilterComposer,
      $$ModulesTableOrderingComposer,
      $$ModulesTableAnnotationComposer,
      $$ModulesTableCreateCompanionBuilder,
      $$ModulesTableUpdateCompanionBuilder,
      (Module, $$ModulesTableReferences),
      Module,
      PrefetchHooks Function({
        bool examId,
        bool chaptersRefs,
        bool questionsRefs,
      })
    >;
typedef $$ChaptersTableCreateCompanionBuilder = ChaptersCompanion Function({
  Value<int> id,
  required int moduleId,
  required String name,
  required int orderIndex,
});
typedef $$ChaptersTableUpdateCompanionBuilder = ChaptersCompanion Function({
  Value<int> id,
  Value<int> moduleId,
  Value<String> name,
  Value<int> orderIndex,
});

final class $$ChaptersTableReferences
    extends BaseReferences<_$AppDatabase, $ChaptersTable, Chapter> {
  $$ChaptersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ModulesTable _moduleIdTable(_$AppDatabase db) =>
      db.modules.createAlias('chapters__module_id__modules__id');

  $$ModulesTableProcessedTableManager get moduleId {
    final $_column = $_itemColumn<int>('module_id')!;

    final manager = $$ModulesTableTableManager(
      $_db,
      $_db.modules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_moduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$KnowledgePointsTable, List<KnowledgePoint>>
  _knowledgePointsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.knowledgePoints,
    aliasName: 'chapters__id__knowledge_points__chapter_id',
  );

  $$KnowledgePointsTableProcessedTableManager get knowledgePointsRefs {
    final manager = $$KnowledgePointsTableTableManager(
      $_db,
      $_db.knowledgePoints,
    ).filter((f) => f.chapterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _knowledgePointsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$QuestionsTable, List<Question>>
  _questionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.questions,
    aliasName: 'chapters__id__questions__chapter_id',
  );

  $$QuestionsTableProcessedTableManager get questionsRefs {
    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.chapterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_questionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  $$ModulesTableFilterComposer get moduleId {
    final $$ModulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moduleId,
      referencedTable: $db.modules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModulesTableFilterComposer(
            $db: $db,
            $table: $db.modules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> knowledgePointsRefs(
    Expression<bool> Function($$KnowledgePointsTableFilterComposer f) f,
  ) {
    final $$KnowledgePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.knowledgePoints,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KnowledgePointsTableFilterComposer(
            $db: $db,
            $table: $db.knowledgePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> questionsRefs(
    Expression<bool> Function($$QuestionsTableFilterComposer f) f,
  ) {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  $$ModulesTableOrderingComposer get moduleId {
    final $$ModulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moduleId,
      referencedTable: $db.modules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModulesTableOrderingComposer(
            $db: $db,
            $table: $db.modules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  $$ModulesTableAnnotationComposer get moduleId {
    final $$ModulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moduleId,
      referencedTable: $db.modules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModulesTableAnnotationComposer(
            $db: $db,
            $table: $db.modules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> knowledgePointsRefs<T extends Object>(
    Expression<T> Function($$KnowledgePointsTableAnnotationComposer a) f,
  ) {
    final $$KnowledgePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.knowledgePoints,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KnowledgePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.knowledgePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> questionsRefs<T extends Object>(
    Expression<T> Function($$QuestionsTableAnnotationComposer a) f,
  ) {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChaptersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChaptersTable,
          Chapter,
          $$ChaptersTableFilterComposer,
          $$ChaptersTableOrderingComposer,
          $$ChaptersTableAnnotationComposer,
          $$ChaptersTableCreateCompanionBuilder,
          $$ChaptersTableUpdateCompanionBuilder,
          (Chapter, $$ChaptersTableReferences),
          Chapter,
          PrefetchHooks Function({
            bool moduleId,
            bool knowledgePointsRefs,
            bool questionsRefs,
          })
        > {
  $$ChaptersTableTableManager(_$AppDatabase db, $ChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> moduleId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
              }) => ChaptersCompanion(
                id: id,
                moduleId: moduleId,
                name: name,
                orderIndex: orderIndex,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int moduleId,
                required String name,
                required int orderIndex,
              }) => ChaptersCompanion.insert(
                id: id,
                moduleId: moduleId,
                name: name,
                orderIndex: orderIndex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChaptersTable, Chapter>(table),
                  $$ChaptersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                moduleId = false,
                knowledgePointsRefs = false,
                questionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (knowledgePointsRefs) db.knowledgePoints,
                    if (questionsRefs) db.questions,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (moduleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.moduleId,
                            referencedTable: $$ChaptersTableReferences
                                ._moduleIdTable(db),
                            referencedColumn: $$ChaptersTableReferences
                                ._moduleIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (knowledgePointsRefs)
                        await $_getPrefetchedDataByColumns<
                          Chapter,
                          $ChaptersTable,
                          KnowledgePoint,
                          $KnowledgePointsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChaptersTableReferences
                              ._knowledgePointsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChaptersTableReferences(
                                db,
                                table,
                                p0,
                              ).knowledgePointsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'chapter_id',
                          typedResults: items,
                        ),
                      if (questionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Chapter,
                          $ChaptersTable,
                          Question,
                          $QuestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChaptersTableReferences
                              ._questionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChaptersTableReferences(
                                db,
                                table,
                                p0,
                              ).questionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'chapter_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChaptersTable,
      Chapter,
      $$ChaptersTableFilterComposer,
      $$ChaptersTableOrderingComposer,
      $$ChaptersTableAnnotationComposer,
      $$ChaptersTableCreateCompanionBuilder,
      $$ChaptersTableUpdateCompanionBuilder,
      (Chapter, $$ChaptersTableReferences),
      Chapter,
      PrefetchHooks Function({
        bool moduleId,
        bool knowledgePointsRefs,
        bool questionsRefs,
      })
    >;
typedef $$KnowledgePointsTableCreateCompanionBuilder =
    KnowledgePointsCompanion Function({
      Value<int> id,
      required int chapterId,
      required String name,
      Value<double> weight,
    });
typedef $$KnowledgePointsTableUpdateCompanionBuilder =
    KnowledgePointsCompanion Function({
      Value<int> id,
      Value<int> chapterId,
      Value<String> name,
      Value<double> weight,
    });

final class $$KnowledgePointsTableReferences
    extends
        BaseReferences<_$AppDatabase, $KnowledgePointsTable, KnowledgePoint> {
  $$KnowledgePointsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChaptersTable _chapterIdTable(_$AppDatabase db) =>
      db.chapters.createAlias('knowledge_points__chapter_id__chapters__id');

  $$ChaptersTableProcessedTableManager get chapterId {
    final $_column = $_itemColumn<int>('chapter_id')!;

    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chapterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$KpGroupItemsTable, List<KpGroupItem>>
  _kpGroupItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.kpGroupItems,
    aliasName: 'knowledge_points__id__kp_group_items__knowledge_point_id',
  );

  $$KpGroupItemsTableProcessedTableManager get kpGroupItemsRefs {
    final manager = $$KpGroupItemsTableTableManager(
      $_db,
      $_db.kpGroupItems,
    ).filter((f) => f.knowledgePointId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_kpGroupItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SyllabusItemsTable, List<SyllabusItem>>
  _syllabusItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.syllabusItems,
    aliasName: 'knowledge_points__id__syllabus_items__knowledge_point_id',
  );

  $$SyllabusItemsTableProcessedTableManager get syllabusItemsRefs {
    final manager = $$SyllabusItemsTableTableManager(
      $_db,
      $_db.syllabusItems,
    ).filter((f) => f.knowledgePointId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_syllabusItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$QuestionsTable, List<Question>>
  _questionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.questions,
    aliasName: 'knowledge_points__id__questions__knowledge_point_id',
  );

  $$QuestionsTableProcessedTableManager get questionsRefs {
    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.knowledgePointId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_questionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$KnowledgePointsTableFilterComposer
    extends Composer<_$AppDatabase, $KnowledgePointsTable> {
  $$KnowledgePointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  $$ChaptersTableFilterComposer get chapterId {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> kpGroupItemsRefs(
    Expression<bool> Function($$KpGroupItemsTableFilterComposer f) f,
  ) {
    final $$KpGroupItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kpGroupItems,
      getReferencedColumn: (t) => t.knowledgePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KpGroupItemsTableFilterComposer(
            $db: $db,
            $table: $db.kpGroupItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> syllabusItemsRefs(
    Expression<bool> Function($$SyllabusItemsTableFilterComposer f) f,
  ) {
    final $$SyllabusItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syllabusItems,
      getReferencedColumn: (t) => t.knowledgePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyllabusItemsTableFilterComposer(
            $db: $db,
            $table: $db.syllabusItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> questionsRefs(
    Expression<bool> Function($$QuestionsTableFilterComposer f) f,
  ) {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.knowledgePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KnowledgePointsTableOrderingComposer
    extends Composer<_$AppDatabase, $KnowledgePointsTable> {
  $$KnowledgePointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChaptersTableOrderingComposer get chapterId {
    final $$ChaptersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableOrderingComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KnowledgePointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KnowledgePointsTable> {
  $$KnowledgePointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  $$ChaptersTableAnnotationComposer get chapterId {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> kpGroupItemsRefs<T extends Object>(
    Expression<T> Function($$KpGroupItemsTableAnnotationComposer a) f,
  ) {
    final $$KpGroupItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kpGroupItems,
      getReferencedColumn: (t) => t.knowledgePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KpGroupItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.kpGroupItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> syllabusItemsRefs<T extends Object>(
    Expression<T> Function($$SyllabusItemsTableAnnotationComposer a) f,
  ) {
    final $$SyllabusItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syllabusItems,
      getReferencedColumn: (t) => t.knowledgePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyllabusItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.syllabusItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> questionsRefs<T extends Object>(
    Expression<T> Function($$QuestionsTableAnnotationComposer a) f,
  ) {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.knowledgePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KnowledgePointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KnowledgePointsTable,
          KnowledgePoint,
          $$KnowledgePointsTableFilterComposer,
          $$KnowledgePointsTableOrderingComposer,
          $$KnowledgePointsTableAnnotationComposer,
          $$KnowledgePointsTableCreateCompanionBuilder,
          $$KnowledgePointsTableUpdateCompanionBuilder,
          (KnowledgePoint, $$KnowledgePointsTableReferences),
          KnowledgePoint,
          PrefetchHooks Function({
            bool chapterId,
            bool kpGroupItemsRefs,
            bool syllabusItemsRefs,
            bool questionsRefs,
          })
        > {
  $$KnowledgePointsTableTableManager(
    _$AppDatabase db,
    $KnowledgePointsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KnowledgePointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KnowledgePointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KnowledgePointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> chapterId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> weight = const Value.absent(),
              }) => KnowledgePointsCompanion(
                id: id,
                chapterId: chapterId,
                name: name,
                weight: weight,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int chapterId,
                required String name,
                Value<double> weight = const Value.absent(),
              }) => KnowledgePointsCompanion.insert(
                id: id,
                chapterId: chapterId,
                name: name,
                weight: weight,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KnowledgePointsTable, KnowledgePoint>(table),
                  $$KnowledgePointsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                chapterId = false,
                kpGroupItemsRefs = false,
                syllabusItemsRefs = false,
                questionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (kpGroupItemsRefs) db.kpGroupItems,
                    if (syllabusItemsRefs) db.syllabusItems,
                    if (questionsRefs) db.questions,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (chapterId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.chapterId,
                            referencedTable: $$KnowledgePointsTableReferences
                                ._chapterIdTable(db),
                            referencedColumn: $$KnowledgePointsTableReferences
                                ._chapterIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (kpGroupItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          KnowledgePoint,
                          $KnowledgePointsTable,
                          KpGroupItem,
                          $KpGroupItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$KnowledgePointsTableReferences
                              ._kpGroupItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$KnowledgePointsTableReferences(
                                db,
                                table,
                                p0,
                              ).kpGroupItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'knowledge_point_id',
                          typedResults: items,
                        ),
                      if (syllabusItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          KnowledgePoint,
                          $KnowledgePointsTable,
                          SyllabusItem,
                          $SyllabusItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$KnowledgePointsTableReferences
                              ._syllabusItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$KnowledgePointsTableReferences(
                                db,
                                table,
                                p0,
                              ).syllabusItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'knowledge_point_id',
                          typedResults: items,
                        ),
                      if (questionsRefs)
                        await $_getPrefetchedDataByColumns<
                          KnowledgePoint,
                          $KnowledgePointsTable,
                          Question,
                          $QuestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$KnowledgePointsTableReferences
                              ._questionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$KnowledgePointsTableReferences(
                                db,
                                table,
                                p0,
                              ).questionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'knowledge_point_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$KnowledgePointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KnowledgePointsTable,
      KnowledgePoint,
      $$KnowledgePointsTableFilterComposer,
      $$KnowledgePointsTableOrderingComposer,
      $$KnowledgePointsTableAnnotationComposer,
      $$KnowledgePointsTableCreateCompanionBuilder,
      $$KnowledgePointsTableUpdateCompanionBuilder,
      (KnowledgePoint, $$KnowledgePointsTableReferences),
      KnowledgePoint,
      PrefetchHooks Function({
        bool chapterId,
        bool kpGroupItemsRefs,
        bool syllabusItemsRefs,
        bool questionsRefs,
      })
    >;
typedef $$KpGroupsTableCreateCompanionBuilder = KpGroupsCompanion Function({
  Value<int> id,
  required int examId,
  required String name,
  required int fixedCount,
  required int orderIndex,
});
typedef $$KpGroupsTableUpdateCompanionBuilder = KpGroupsCompanion Function({
  Value<int> id,
  Value<int> examId,
  Value<String> name,
  Value<int> fixedCount,
  Value<int> orderIndex,
});

final class $$KpGroupsTableReferences
    extends BaseReferences<_$AppDatabase, $KpGroupsTable, KpGroup> {
  $$KpGroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExamsTable _examIdTable(_$AppDatabase db) =>
      db.exams.createAlias('kp_groups__exam_id__exams__id');

  $$ExamsTableProcessedTableManager get examId {
    final $_column = $_itemColumn<int>('exam_id')!;

    final manager = $$ExamsTableTableManager(
      $_db,
      $_db.exams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$KpGroupItemsTable, List<KpGroupItem>>
  _kpGroupItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.kpGroupItems,
    aliasName: 'kp_groups__id__kp_group_items__group_id',
  );

  $$KpGroupItemsTableProcessedTableManager get kpGroupItemsRefs {
    final manager = $$KpGroupItemsTableTableManager(
      $_db,
      $_db.kpGroupItems,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_kpGroupItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$KpGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $KpGroupsTable> {
  $$KpGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fixedCount => $composableBuilder(
    column: $table.fixedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamsTableFilterComposer get examId {
    final $$ExamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableFilterComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> kpGroupItemsRefs(
    Expression<bool> Function($$KpGroupItemsTableFilterComposer f) f,
  ) {
    final $$KpGroupItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kpGroupItems,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KpGroupItemsTableFilterComposer(
            $db: $db,
            $table: $db.kpGroupItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KpGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $KpGroupsTable> {
  $$KpGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixedCount => $composableBuilder(
    column: $table.fixedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamsTableOrderingComposer get examId {
    final $$ExamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableOrderingComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KpGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KpGroupsTable> {
  $$KpGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get fixedCount => $composableBuilder(
    column: $table.fixedCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  $$ExamsTableAnnotationComposer get examId {
    final $$ExamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableAnnotationComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> kpGroupItemsRefs<T extends Object>(
    Expression<T> Function($$KpGroupItemsTableAnnotationComposer a) f,
  ) {
    final $$KpGroupItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kpGroupItems,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KpGroupItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.kpGroupItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KpGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KpGroupsTable,
          KpGroup,
          $$KpGroupsTableFilterComposer,
          $$KpGroupsTableOrderingComposer,
          $$KpGroupsTableAnnotationComposer,
          $$KpGroupsTableCreateCompanionBuilder,
          $$KpGroupsTableUpdateCompanionBuilder,
          (KpGroup, $$KpGroupsTableReferences),
          KpGroup,
          PrefetchHooks Function({bool examId, bool kpGroupItemsRefs})
        > {
  $$KpGroupsTableTableManager(_$AppDatabase db, $KpGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KpGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KpGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KpGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> examId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> fixedCount = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
              }) => KpGroupsCompanion(
                id: id,
                examId: examId,
                name: name,
                fixedCount: fixedCount,
                orderIndex: orderIndex,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int examId,
                required String name,
                required int fixedCount,
                required int orderIndex,
              }) => KpGroupsCompanion.insert(
                id: id,
                examId: examId,
                name: name,
                fixedCount: fixedCount,
                orderIndex: orderIndex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KpGroupsTable, KpGroup>(table),
                  $$KpGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({examId = false, kpGroupItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (kpGroupItemsRefs) db.kpGroupItems],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (examId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examId,
                        referencedTable: $$KpGroupsTableReferences._examIdTable(
                          db,
                        ),
                        referencedColumn: $$KpGroupsTableReferences
                            ._examIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (kpGroupItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      KpGroup,
                      $KpGroupsTable,
                      KpGroupItem,
                      $KpGroupItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$KpGroupsTableReferences
                          ._kpGroupItemsRefsTable(db),
                      managerFromTypedResult: (p0) => $$KpGroupsTableReferences(
                        db,
                        table,
                        p0,
                      ).kpGroupItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'group_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$KpGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KpGroupsTable,
      KpGroup,
      $$KpGroupsTableFilterComposer,
      $$KpGroupsTableOrderingComposer,
      $$KpGroupsTableAnnotationComposer,
      $$KpGroupsTableCreateCompanionBuilder,
      $$KpGroupsTableUpdateCompanionBuilder,
      (KpGroup, $$KpGroupsTableReferences),
      KpGroup,
      PrefetchHooks Function({bool examId, bool kpGroupItemsRefs})
    >;
typedef $$KpGroupItemsTableCreateCompanionBuilder =
    KpGroupItemsCompanion Function({
      Value<int> id,
      required int groupId,
      required int knowledgePointId,
    });
typedef $$KpGroupItemsTableUpdateCompanionBuilder =
    KpGroupItemsCompanion Function({
      Value<int> id,
      Value<int> groupId,
      Value<int> knowledgePointId,
    });

final class $$KpGroupItemsTableReferences
    extends BaseReferences<_$AppDatabase, $KpGroupItemsTable, KpGroupItem> {
  $$KpGroupItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $KpGroupsTable _groupIdTable(_$AppDatabase db) =>
      db.kpGroups.createAlias('kp_group_items__group_id__kp_groups__id');

  $$KpGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$KpGroupsTableTableManager(
      $_db,
      $_db.kpGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $KnowledgePointsTable _knowledgePointIdTable(_$AppDatabase db) => db
      .knowledgePoints
      .createAlias('kp_group_items__knowledge_point_id__knowledge_points__id');

  $$KnowledgePointsTableProcessedTableManager get knowledgePointId {
    final $_column = $_itemColumn<int>('knowledge_point_id')!;

    final manager = $$KnowledgePointsTableTableManager(
      $_db,
      $_db.knowledgePoints,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_knowledgePointIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$KpGroupItemsTableFilterComposer
    extends Composer<_$AppDatabase, $KpGroupItemsTable> {
  $$KpGroupItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  $$KpGroupsTableFilterComposer get groupId {
    final $$KpGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.kpGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KpGroupsTableFilterComposer(
            $db: $db,
            $table: $db.kpGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KnowledgePointsTableFilterComposer get knowledgePointId {
    final $$KnowledgePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.knowledgePointId,
      referencedTable: $db.knowledgePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KnowledgePointsTableFilterComposer(
            $db: $db,
            $table: $db.knowledgePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KpGroupItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $KpGroupItemsTable> {
  $$KpGroupItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  $$KpGroupsTableOrderingComposer get groupId {
    final $$KpGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.kpGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KpGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.kpGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KnowledgePointsTableOrderingComposer get knowledgePointId {
    final $$KnowledgePointsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.knowledgePointId,
      referencedTable: $db.knowledgePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KnowledgePointsTableOrderingComposer(
            $db: $db,
            $table: $db.knowledgePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KpGroupItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KpGroupItemsTable> {
  $$KpGroupItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  $$KpGroupsTableAnnotationComposer get groupId {
    final $$KpGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.kpGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KpGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.kpGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KnowledgePointsTableAnnotationComposer get knowledgePointId {
    final $$KnowledgePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.knowledgePointId,
      referencedTable: $db.knowledgePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KnowledgePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.knowledgePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KpGroupItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KpGroupItemsTable,
          KpGroupItem,
          $$KpGroupItemsTableFilterComposer,
          $$KpGroupItemsTableOrderingComposer,
          $$KpGroupItemsTableAnnotationComposer,
          $$KpGroupItemsTableCreateCompanionBuilder,
          $$KpGroupItemsTableUpdateCompanionBuilder,
          (KpGroupItem, $$KpGroupItemsTableReferences),
          KpGroupItem,
          PrefetchHooks Function({bool groupId, bool knowledgePointId})
        > {
  $$KpGroupItemsTableTableManager(_$AppDatabase db, $KpGroupItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KpGroupItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KpGroupItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KpGroupItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<int> knowledgePointId = const Value.absent(),
              }) => KpGroupItemsCompanion(
                id: id,
                groupId: groupId,
                knowledgePointId: knowledgePointId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int groupId,
                required int knowledgePointId,
              }) => KpGroupItemsCompanion.insert(
                id: id,
                groupId: groupId,
                knowledgePointId: knowledgePointId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KpGroupItemsTable, KpGroupItem>(table),
                  $$KpGroupItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({groupId = false, knowledgePointId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (groupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.groupId,
                        referencedTable: $$KpGroupItemsTableReferences
                            ._groupIdTable(db),
                        referencedColumn: $$KpGroupItemsTableReferences
                            ._groupIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (knowledgePointId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.knowledgePointId,
                        referencedTable: $$KpGroupItemsTableReferences
                            ._knowledgePointIdTable(db),
                        referencedColumn: $$KpGroupItemsTableReferences
                            ._knowledgePointIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$KpGroupItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KpGroupItemsTable,
      KpGroupItem,
      $$KpGroupItemsTableFilterComposer,
      $$KpGroupItemsTableOrderingComposer,
      $$KpGroupItemsTableAnnotationComposer,
      $$KpGroupItemsTableCreateCompanionBuilder,
      $$KpGroupItemsTableUpdateCompanionBuilder,
      (KpGroupItem, $$KpGroupItemsTableReferences),
      KpGroupItem,
      PrefetchHooks Function({bool groupId, bool knowledgePointId})
    >;
typedef $$SyllabusItemsTableCreateCompanionBuilder =
    SyllabusItemsCompanion Function({
      Value<double> weight,
      Value<int> id,
      required int knowledgePointId,
      required String requirement,
      required String content,
    });
typedef $$SyllabusItemsTableUpdateCompanionBuilder =
    SyllabusItemsCompanion Function({
      Value<double> weight,
      Value<int> id,
      Value<int> knowledgePointId,
      Value<String> requirement,
      Value<String> content,
    });

final class $$SyllabusItemsTableReferences
    extends BaseReferences<_$AppDatabase, $SyllabusItemsTable, SyllabusItem> {
  $$SyllabusItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $KnowledgePointsTable _knowledgePointIdTable(_$AppDatabase db) => db
      .knowledgePoints
      .createAlias('syllabus_items__knowledge_point_id__knowledge_points__id');

  $$KnowledgePointsTableProcessedTableManager get knowledgePointId {
    final $_column = $_itemColumn<int>('knowledge_point_id')!;

    final manager = $$KnowledgePointsTableTableManager(
      $_db,
      $_db.knowledgePoints,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_knowledgePointIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$QuestionsTable, List<Question>>
  _questionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.questions,
    aliasName: 'syllabus_items__id__questions__syllabus_item_id',
  );

  $$QuestionsTableProcessedTableManager get questionsRefs {
    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.syllabusItemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_questionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SyllabusItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SyllabusItemsTable> {
  $$SyllabusItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requirement => $composableBuilder(
    column: $table.requirement,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  $$KnowledgePointsTableFilterComposer get knowledgePointId {
    final $$KnowledgePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.knowledgePointId,
      referencedTable: $db.knowledgePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KnowledgePointsTableFilterComposer(
            $db: $db,
            $table: $db.knowledgePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> questionsRefs(
    Expression<bool> Function($$QuestionsTableFilterComposer f) f,
  ) {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.syllabusItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SyllabusItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyllabusItemsTable> {
  $$SyllabusItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requirement => $composableBuilder(
    column: $table.requirement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  $$KnowledgePointsTableOrderingComposer get knowledgePointId {
    final $$KnowledgePointsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.knowledgePointId,
      referencedTable: $db.knowledgePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KnowledgePointsTableOrderingComposer(
            $db: $db,
            $table: $db.knowledgePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyllabusItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyllabusItemsTable> {
  $$SyllabusItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get requirement => $composableBuilder(
    column: $table.requirement,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  $$KnowledgePointsTableAnnotationComposer get knowledgePointId {
    final $$KnowledgePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.knowledgePointId,
      referencedTable: $db.knowledgePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KnowledgePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.knowledgePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> questionsRefs<T extends Object>(
    Expression<T> Function($$QuestionsTableAnnotationComposer a) f,
  ) {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.syllabusItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SyllabusItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyllabusItemsTable,
          SyllabusItem,
          $$SyllabusItemsTableFilterComposer,
          $$SyllabusItemsTableOrderingComposer,
          $$SyllabusItemsTableAnnotationComposer,
          $$SyllabusItemsTableCreateCompanionBuilder,
          $$SyllabusItemsTableUpdateCompanionBuilder,
          (SyllabusItem, $$SyllabusItemsTableReferences),
          SyllabusItem,
          PrefetchHooks Function({bool knowledgePointId, bool questionsRefs})
        > {
  $$SyllabusItemsTableTableManager(_$AppDatabase db, $SyllabusItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyllabusItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyllabusItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyllabusItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<double> weight = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> knowledgePointId = const Value.absent(),
                Value<String> requirement = const Value.absent(),
                Value<String> content = const Value.absent(),
              }) => SyllabusItemsCompanion(
                weight: weight,
                id: id,
                knowledgePointId: knowledgePointId,
                requirement: requirement,
                content: content,
              ),
          createCompanionCallback:
              ({
                Value<double> weight = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int knowledgePointId,
                required String requirement,
                required String content,
              }) => SyllabusItemsCompanion.insert(
                weight: weight,
                id: id,
                knowledgePointId: knowledgePointId,
                requirement: requirement,
                content: content,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyllabusItemsTable, SyllabusItem>(table),
                  $$SyllabusItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({knowledgePointId = false, questionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (questionsRefs) db.questions],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (knowledgePointId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.knowledgePointId,
                            referencedTable: $$SyllabusItemsTableReferences
                                ._knowledgePointIdTable(db),
                            referencedColumn: $$SyllabusItemsTableReferences
                                ._knowledgePointIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (questionsRefs)
                        await $_getPrefetchedDataByColumns<
                          SyllabusItem,
                          $SyllabusItemsTable,
                          Question,
                          $QuestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SyllabusItemsTableReferences
                              ._questionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SyllabusItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).questionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'syllabus_item_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SyllabusItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyllabusItemsTable,
      SyllabusItem,
      $$SyllabusItemsTableFilterComposer,
      $$SyllabusItemsTableOrderingComposer,
      $$SyllabusItemsTableAnnotationComposer,
      $$SyllabusItemsTableCreateCompanionBuilder,
      $$SyllabusItemsTableUpdateCompanionBuilder,
      (SyllabusItem, $$SyllabusItemsTableReferences),
      SyllabusItem,
      PrefetchHooks Function({bool knowledgePointId, bool questionsRefs})
    >;
typedef $$QuestionsTableCreateCompanionBuilder = QuestionsCompanion Function({
  Value<int?> syllabusItemId,
  Value<int> id,
  required int moduleId,
  Value<int?> chapterId,
  Value<int?> knowledgePointId,
  required String stem,
  required String optionsJson,
  required int answerIndex,
  required String explanation,
  required String source,
  required String difficulty,
  Value<String> type,
  Value<String?> answerJson,
  Value<String?> imagesJson,
  Value<bool> hasFigure,
});
typedef $$QuestionsTableUpdateCompanionBuilder = QuestionsCompanion Function({
  Value<int?> syllabusItemId,
  Value<int> id,
  Value<int> moduleId,
  Value<int?> chapterId,
  Value<int?> knowledgePointId,
  Value<String> stem,
  Value<String> optionsJson,
  Value<int> answerIndex,
  Value<String> explanation,
  Value<String> source,
  Value<String> difficulty,
  Value<String> type,
  Value<String?> answerJson,
  Value<String?> imagesJson,
  Value<bool> hasFigure,
});

final class $$QuestionsTableReferences
    extends BaseReferences<_$AppDatabase, $QuestionsTable, Question> {
  $$QuestionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SyllabusItemsTable _syllabusItemIdTable(_$AppDatabase db) => db
      .syllabusItems
      .createAlias('questions__syllabus_item_id__syllabus_items__id');

  $$SyllabusItemsTableProcessedTableManager? get syllabusItemId {
    final $_column = $_itemColumn<int>('syllabus_item_id');
    if ($_column == null) return null;
    final manager = $$SyllabusItemsTableTableManager(
      $_db,
      $_db.syllabusItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_syllabusItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ModulesTable _moduleIdTable(_$AppDatabase db) =>
      db.modules.createAlias('questions__module_id__modules__id');

  $$ModulesTableProcessedTableManager get moduleId {
    final $_column = $_itemColumn<int>('module_id')!;

    final manager = $$ModulesTableTableManager(
      $_db,
      $_db.modules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_moduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ChaptersTable _chapterIdTable(_$AppDatabase db) =>
      db.chapters.createAlias('questions__chapter_id__chapters__id');

  $$ChaptersTableProcessedTableManager? get chapterId {
    final $_column = $_itemColumn<int>('chapter_id');
    if ($_column == null) return null;
    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chapterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $KnowledgePointsTable _knowledgePointIdTable(_$AppDatabase db) => db
      .knowledgePoints
      .createAlias('questions__knowledge_point_id__knowledge_points__id');

  $$KnowledgePointsTableProcessedTableManager? get knowledgePointId {
    final $_column = $_itemColumn<int>('knowledge_point_id');
    if ($_column == null) return null;
    final manager = $$KnowledgePointsTableTableManager(
      $_db,
      $_db.knowledgePoints,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_knowledgePointIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PaperQuestionsTable, List<PaperQuestion>>
  _paperQuestionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.paperQuestions,
    aliasName: 'questions__id__paper_questions__question_id',
  );

  $$PaperQuestionsTableProcessedTableManager get paperQuestionsRefs {
    final manager = $$PaperQuestionsTableTableManager(
      $_db,
      $_db.paperQuestions,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paperQuestionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttemptsTable, List<Attempt>> _attemptsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.attempts,
    aliasName: 'questions__id__attempts__question_id',
  );

  $$AttemptsTableProcessedTableManager get attemptsRefs {
    final manager = $$AttemptsTableTableManager(
      $_db,
      $_db.attempts,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_attemptsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$QuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answerIndex => $composableBuilder(
    column: $table.answerIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answerJson => $composableBuilder(
    column: $table.answerJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagesJson => $composableBuilder(
    column: $table.imagesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasFigure => $composableBuilder(
    column: $table.hasFigure,
    builder: (column) => ColumnFilters(column),
  );

  $$SyllabusItemsTableFilterComposer get syllabusItemId {
    final $$SyllabusItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.syllabusItemId,
      referencedTable: $db.syllabusItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyllabusItemsTableFilterComposer(
            $db: $db,
            $table: $db.syllabusItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ModulesTableFilterComposer get moduleId {
    final $$ModulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moduleId,
      referencedTable: $db.modules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModulesTableFilterComposer(
            $db: $db,
            $table: $db.modules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChaptersTableFilterComposer get chapterId {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KnowledgePointsTableFilterComposer get knowledgePointId {
    final $$KnowledgePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.knowledgePointId,
      referencedTable: $db.knowledgePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KnowledgePointsTableFilterComposer(
            $db: $db,
            $table: $db.knowledgePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paperQuestionsRefs(
    Expression<bool> Function($$PaperQuestionsTableFilterComposer f) f,
  ) {
    final $$PaperQuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paperQuestions,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaperQuestionsTableFilterComposer(
            $db: $db,
            $table: $db.paperQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attemptsRefs(
    Expression<bool> Function($$AttemptsTableFilterComposer f) f,
  ) {
    final $$AttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attempts,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttemptsTableFilterComposer(
            $db: $db,
            $table: $db.attempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answerIndex => $composableBuilder(
    column: $table.answerIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answerJson => $composableBuilder(
    column: $table.answerJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagesJson => $composableBuilder(
    column: $table.imagesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasFigure => $composableBuilder(
    column: $table.hasFigure,
    builder: (column) => ColumnOrderings(column),
  );

  $$SyllabusItemsTableOrderingComposer get syllabusItemId {
    final $$SyllabusItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.syllabusItemId,
      referencedTable: $db.syllabusItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyllabusItemsTableOrderingComposer(
            $db: $db,
            $table: $db.syllabusItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ModulesTableOrderingComposer get moduleId {
    final $$ModulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moduleId,
      referencedTable: $db.modules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModulesTableOrderingComposer(
            $db: $db,
            $table: $db.modules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChaptersTableOrderingComposer get chapterId {
    final $$ChaptersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableOrderingComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KnowledgePointsTableOrderingComposer get knowledgePointId {
    final $$KnowledgePointsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.knowledgePointId,
      referencedTable: $db.knowledgePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KnowledgePointsTableOrderingComposer(
            $db: $db,
            $table: $db.knowledgePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get stem =>
      $composableBuilder(column: $table.stem, builder: (column) => column);

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get answerIndex => $composableBuilder(
    column: $table.answerIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get answerJson => $composableBuilder(
    column: $table.answerJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagesJson => $composableBuilder(
    column: $table.imagesJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasFigure =>
      $composableBuilder(column: $table.hasFigure, builder: (column) => column);

  $$SyllabusItemsTableAnnotationComposer get syllabusItemId {
    final $$SyllabusItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.syllabusItemId,
      referencedTable: $db.syllabusItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyllabusItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.syllabusItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ModulesTableAnnotationComposer get moduleId {
    final $$ModulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moduleId,
      referencedTable: $db.modules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModulesTableAnnotationComposer(
            $db: $db,
            $table: $db.modules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChaptersTableAnnotationComposer get chapterId {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KnowledgePointsTableAnnotationComposer get knowledgePointId {
    final $$KnowledgePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.knowledgePointId,
      referencedTable: $db.knowledgePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KnowledgePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.knowledgePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> paperQuestionsRefs<T extends Object>(
    Expression<T> Function($$PaperQuestionsTableAnnotationComposer a) f,
  ) {
    final $$PaperQuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paperQuestions,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaperQuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.paperQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attemptsRefs<T extends Object>(
    Expression<T> Function($$AttemptsTableAnnotationComposer a) f,
  ) {
    final $$AttemptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attempts,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttemptsTableAnnotationComposer(
            $db: $db,
            $table: $db.attempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionsTable,
          Question,
          $$QuestionsTableFilterComposer,
          $$QuestionsTableOrderingComposer,
          $$QuestionsTableAnnotationComposer,
          $$QuestionsTableCreateCompanionBuilder,
          $$QuestionsTableUpdateCompanionBuilder,
          (Question, $$QuestionsTableReferences),
          Question,
          PrefetchHooks Function({
            bool syllabusItemId,
            bool moduleId,
            bool chapterId,
            bool knowledgePointId,
            bool paperQuestionsRefs,
            bool attemptsRefs,
          })
        > {
  $$QuestionsTableTableManager(_$AppDatabase db, $QuestionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int?> syllabusItemId = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> moduleId = const Value.absent(),
                Value<int?> chapterId = const Value.absent(),
                Value<int?> knowledgePointId = const Value.absent(),
                Value<String> stem = const Value.absent(),
                Value<String> optionsJson = const Value.absent(),
                Value<int> answerIndex = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> answerJson = const Value.absent(),
                Value<String?> imagesJson = const Value.absent(),
                Value<bool> hasFigure = const Value.absent(),
              }) => QuestionsCompanion(
                syllabusItemId: syllabusItemId,
                id: id,
                moduleId: moduleId,
                chapterId: chapterId,
                knowledgePointId: knowledgePointId,
                stem: stem,
                optionsJson: optionsJson,
                answerIndex: answerIndex,
                explanation: explanation,
                source: source,
                difficulty: difficulty,
                type: type,
                answerJson: answerJson,
                imagesJson: imagesJson,
                hasFigure: hasFigure,
              ),
          createCompanionCallback:
              ({
                Value<int?> syllabusItemId = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int moduleId,
                Value<int?> chapterId = const Value.absent(),
                Value<int?> knowledgePointId = const Value.absent(),
                required String stem,
                required String optionsJson,
                required int answerIndex,
                required String explanation,
                required String source,
                required String difficulty,
                Value<String> type = const Value.absent(),
                Value<String?> answerJson = const Value.absent(),
                Value<String?> imagesJson = const Value.absent(),
                Value<bool> hasFigure = const Value.absent(),
              }) => QuestionsCompanion.insert(
                syllabusItemId: syllabusItemId,
                id: id,
                moduleId: moduleId,
                chapterId: chapterId,
                knowledgePointId: knowledgePointId,
                stem: stem,
                optionsJson: optionsJson,
                answerIndex: answerIndex,
                explanation: explanation,
                source: source,
                difficulty: difficulty,
                type: type,
                answerJson: answerJson,
                imagesJson: imagesJson,
                hasFigure: hasFigure,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestionsTable, Question>(table),
                  $$QuestionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                syllabusItemId = false,
                moduleId = false,
                chapterId = false,
                knowledgePointId = false,
                paperQuestionsRefs = false,
                attemptsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (paperQuestionsRefs) db.paperQuestions,
                    if (attemptsRefs) db.attempts,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (syllabusItemId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.syllabusItemId,
                            referencedTable: $$QuestionsTableReferences
                                ._syllabusItemIdTable(db),
                            referencedColumn: $$QuestionsTableReferences
                                ._syllabusItemIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (moduleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.moduleId,
                            referencedTable: $$QuestionsTableReferences
                                ._moduleIdTable(db),
                            referencedColumn: $$QuestionsTableReferences
                                ._moduleIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (chapterId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.chapterId,
                            referencedTable: $$QuestionsTableReferences
                                ._chapterIdTable(db),
                            referencedColumn: $$QuestionsTableReferences
                                ._chapterIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (knowledgePointId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.knowledgePointId,
                            referencedTable: $$QuestionsTableReferences
                                ._knowledgePointIdTable(db),
                            referencedColumn: $$QuestionsTableReferences
                                ._knowledgePointIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (paperQuestionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Question,
                          $QuestionsTable,
                          PaperQuestion,
                          $PaperQuestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsTableReferences
                              ._paperQuestionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsTableReferences(
                                db,
                                table,
                                p0,
                              ).paperQuestionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'question_id',
                          typedResults: items,
                        ),
                      if (attemptsRefs)
                        await $_getPrefetchedDataByColumns<
                          Question,
                          $QuestionsTable,
                          Attempt,
                          $AttemptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsTableReferences
                              ._attemptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsTableReferences(
                                db,
                                table,
                                p0,
                              ).attemptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'question_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$QuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionsTable,
      Question,
      $$QuestionsTableFilterComposer,
      $$QuestionsTableOrderingComposer,
      $$QuestionsTableAnnotationComposer,
      $$QuestionsTableCreateCompanionBuilder,
      $$QuestionsTableUpdateCompanionBuilder,
      (Question, $$QuestionsTableReferences),
      Question,
      PrefetchHooks Function({
        bool syllabusItemId,
        bool moduleId,
        bool chapterId,
        bool knowledgePointId,
        bool paperQuestionsRefs,
        bool attemptsRefs,
      })
    >;
typedef $$PapersTableCreateCompanionBuilder = PapersCompanion Function({
  Value<int> id,
  required int examId,
  required String title,
  required DateTime createdAt,
  required String status,
});
typedef $$PapersTableUpdateCompanionBuilder = PapersCompanion Function({
  Value<int> id,
  Value<int> examId,
  Value<String> title,
  Value<DateTime> createdAt,
  Value<String> status,
});

final class $$PapersTableReferences
    extends BaseReferences<_$AppDatabase, $PapersTable, Paper> {
  $$PapersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExamsTable _examIdTable(_$AppDatabase db) =>
      db.exams.createAlias('papers__exam_id__exams__id');

  $$ExamsTableProcessedTableManager get examId {
    final $_column = $_itemColumn<int>('exam_id')!;

    final manager = $$ExamsTableTableManager(
      $_db,
      $_db.exams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PaperQuestionsTable, List<PaperQuestion>>
  _paperQuestionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.paperQuestions,
    aliasName: 'papers__id__paper_questions__paper_id',
  );

  $$PaperQuestionsTableProcessedTableManager get paperQuestionsRefs {
    final manager = $$PaperQuestionsTableTableManager(
      $_db,
      $_db.paperQuestions,
    ).filter((f) => f.paperId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paperQuestionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttemptsTable, List<Attempt>> _attemptsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.attempts,
    aliasName: 'papers__id__attempts__paper_id',
  );

  $$AttemptsTableProcessedTableManager get attemptsRefs {
    final manager = $$AttemptsTableTableManager(
      $_db,
      $_db.attempts,
    ).filter((f) => f.paperId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_attemptsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PapersTableFilterComposer
    extends Composer<_$AppDatabase, $PapersTable> {
  $$PapersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamsTableFilterComposer get examId {
    final $$ExamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableFilterComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paperQuestionsRefs(
    Expression<bool> Function($$PaperQuestionsTableFilterComposer f) f,
  ) {
    final $$PaperQuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paperQuestions,
      getReferencedColumn: (t) => t.paperId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaperQuestionsTableFilterComposer(
            $db: $db,
            $table: $db.paperQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attemptsRefs(
    Expression<bool> Function($$AttemptsTableFilterComposer f) f,
  ) {
    final $$AttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attempts,
      getReferencedColumn: (t) => t.paperId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttemptsTableFilterComposer(
            $db: $db,
            $table: $db.attempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PapersTableOrderingComposer
    extends Composer<_$AppDatabase, $PapersTable> {
  $$PapersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamsTableOrderingComposer get examId {
    final $$ExamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableOrderingComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PapersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PapersTable> {
  $$PapersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  $$ExamsTableAnnotationComposer get examId {
    final $$ExamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableAnnotationComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> paperQuestionsRefs<T extends Object>(
    Expression<T> Function($$PaperQuestionsTableAnnotationComposer a) f,
  ) {
    final $$PaperQuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paperQuestions,
      getReferencedColumn: (t) => t.paperId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaperQuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.paperQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attemptsRefs<T extends Object>(
    Expression<T> Function($$AttemptsTableAnnotationComposer a) f,
  ) {
    final $$AttemptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attempts,
      getReferencedColumn: (t) => t.paperId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttemptsTableAnnotationComposer(
            $db: $db,
            $table: $db.attempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PapersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PapersTable,
          Paper,
          $$PapersTableFilterComposer,
          $$PapersTableOrderingComposer,
          $$PapersTableAnnotationComposer,
          $$PapersTableCreateCompanionBuilder,
          $$PapersTableUpdateCompanionBuilder,
          (Paper, $$PapersTableReferences),
          Paper,
          PrefetchHooks Function({
            bool examId,
            bool paperQuestionsRefs,
            bool attemptsRefs,
          })
        > {
  $$PapersTableTableManager(_$AppDatabase db, $PapersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PapersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PapersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PapersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> examId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => PapersCompanion(
                id: id,
                examId: examId,
                title: title,
                createdAt: createdAt,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int examId,
                required String title,
                required DateTime createdAt,
                required String status,
              }) => PapersCompanion.insert(
                id: id,
                examId: examId,
                title: title,
                createdAt: createdAt,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PapersTable, Paper>(table),
                  $$PapersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                examId = false,
                paperQuestionsRefs = false,
                attemptsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (paperQuestionsRefs) db.paperQuestions,
                    if (attemptsRefs) db.attempts,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (examId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.examId,
                            referencedTable: $$PapersTableReferences
                                ._examIdTable(db),
                            referencedColumn: $$PapersTableReferences
                                ._examIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (paperQuestionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Paper,
                          $PapersTable,
                          PaperQuestion,
                          $PaperQuestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PapersTableReferences
                              ._paperQuestionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PapersTableReferences(
                                db,
                                table,
                                p0,
                              ).paperQuestionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'paper_id',
                          typedResults: items,
                        ),
                      if (attemptsRefs)
                        await $_getPrefetchedDataByColumns<
                          Paper,
                          $PapersTable,
                          Attempt,
                          $AttemptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PapersTableReferences
                              ._attemptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PapersTableReferences(
                                db,
                                table,
                                p0,
                              ).attemptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'paper_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PapersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PapersTable,
      Paper,
      $$PapersTableFilterComposer,
      $$PapersTableOrderingComposer,
      $$PapersTableAnnotationComposer,
      $$PapersTableCreateCompanionBuilder,
      $$PapersTableUpdateCompanionBuilder,
      (Paper, $$PapersTableReferences),
      Paper,
      PrefetchHooks Function({
        bool examId,
        bool paperQuestionsRefs,
        bool attemptsRefs,
      })
    >;
typedef $$PaperQuestionsTableCreateCompanionBuilder =
    PaperQuestionsCompanion Function({
      Value<int> id,
      required int paperId,
      required int questionId,
      required int orderIndex,
      Value<int?> points,
    });
typedef $$PaperQuestionsTableUpdateCompanionBuilder =
    PaperQuestionsCompanion Function({
      Value<int> id,
      Value<int> paperId,
      Value<int> questionId,
      Value<int> orderIndex,
      Value<int?> points,
    });

final class $$PaperQuestionsTableReferences
    extends BaseReferences<_$AppDatabase, $PaperQuestionsTable, PaperQuestion> {
  $$PaperQuestionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PapersTable _paperIdTable(_$AppDatabase db) =>
      db.papers.createAlias('paper_questions__paper_id__papers__id');

  $$PapersTableProcessedTableManager get paperId {
    final $_column = $_itemColumn<int>('paper_id')!;

    final manager = $$PapersTableTableManager(
      $_db,
      $_db.papers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paperIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $QuestionsTable _questionIdTable(_$AppDatabase db) =>
      db.questions.createAlias('paper_questions__question_id__questions__id');

  $$QuestionsTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<int>('question_id')!;

    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaperQuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $PaperQuestionsTable> {
  $$PaperQuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  $$PapersTableFilterComposer get paperId {
    final $$PapersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableFilterComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsTableFilterComposer get questionId {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaperQuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaperQuestionsTable> {
  $$PaperQuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  $$PapersTableOrderingComposer get paperId {
    final $$PapersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableOrderingComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsTableOrderingComposer get questionId {
    final $$QuestionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableOrderingComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaperQuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaperQuestionsTable> {
  $$PaperQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  $$PapersTableAnnotationComposer get paperId {
    final $$PapersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableAnnotationComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsTableAnnotationComposer get questionId {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaperQuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaperQuestionsTable,
          PaperQuestion,
          $$PaperQuestionsTableFilterComposer,
          $$PaperQuestionsTableOrderingComposer,
          $$PaperQuestionsTableAnnotationComposer,
          $$PaperQuestionsTableCreateCompanionBuilder,
          $$PaperQuestionsTableUpdateCompanionBuilder,
          (PaperQuestion, $$PaperQuestionsTableReferences),
          PaperQuestion,
          PrefetchHooks Function({bool paperId, bool questionId})
        > {
  $$PaperQuestionsTableTableManager(
    _$AppDatabase db,
    $PaperQuestionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaperQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaperQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaperQuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> paperId = const Value.absent(),
                Value<int> questionId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<int?> points = const Value.absent(),
              }) => PaperQuestionsCompanion(
                id: id,
                paperId: paperId,
                questionId: questionId,
                orderIndex: orderIndex,
                points: points,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int paperId,
                required int questionId,
                required int orderIndex,
                Value<int?> points = const Value.absent(),
              }) => PaperQuestionsCompanion.insert(
                id: id,
                paperId: paperId,
                questionId: questionId,
                orderIndex: orderIndex,
                points: points,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaperQuestionsTable, PaperQuestion>(table),
                  $$PaperQuestionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({paperId = false, questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (paperId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.paperId,
                        referencedTable: $$PaperQuestionsTableReferences
                            ._paperIdTable(db),
                        referencedColumn: $$PaperQuestionsTableReferences
                            ._paperIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (questionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.questionId,
                        referencedTable: $$PaperQuestionsTableReferences
                            ._questionIdTable(db),
                        referencedColumn: $$PaperQuestionsTableReferences
                            ._questionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PaperQuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaperQuestionsTable,
      PaperQuestion,
      $$PaperQuestionsTableFilterComposer,
      $$PaperQuestionsTableOrderingComposer,
      $$PaperQuestionsTableAnnotationComposer,
      $$PaperQuestionsTableCreateCompanionBuilder,
      $$PaperQuestionsTableUpdateCompanionBuilder,
      (PaperQuestion, $$PaperQuestionsTableReferences),
      PaperQuestion,
      PrefetchHooks Function({bool paperId, bool questionId})
    >;
typedef $$AttemptsTableCreateCompanionBuilder = AttemptsCompanion Function({
  Value<int> id,
  required int questionId,
  Value<int?> paperId,
  required int userAnswer,
  Value<String?> userAnswerJson,
  Value<String> gradingMethod,
  required bool isCorrect,
  required int timeSpentMs,
  required DateTime createdAt,
});
typedef $$AttemptsTableUpdateCompanionBuilder = AttemptsCompanion Function({
  Value<int> id,
  Value<int> questionId,
  Value<int?> paperId,
  Value<int> userAnswer,
  Value<String?> userAnswerJson,
  Value<String> gradingMethod,
  Value<bool> isCorrect,
  Value<int> timeSpentMs,
  Value<DateTime> createdAt,
});

final class $$AttemptsTableReferences
    extends BaseReferences<_$AppDatabase, $AttemptsTable, Attempt> {
  $$AttemptsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $QuestionsTable _questionIdTable(_$AppDatabase db) =>
      db.questions.createAlias('attempts__question_id__questions__id');

  $$QuestionsTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<int>('question_id')!;

    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PapersTable _paperIdTable(_$AppDatabase db) =>
      db.papers.createAlias('attempts__paper_id__papers__id');

  $$PapersTableProcessedTableManager? get paperId {
    final $_column = $_itemColumn<int>('paper_id');
    if ($_column == null) return null;
    final manager = $$PapersTableTableManager(
      $_db,
      $_db.papers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paperIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAnswerJson => $composableBuilder(
    column: $table.userAnswerJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradingMethod => $composableBuilder(
    column: $table.gradingMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeSpentMs => $composableBuilder(
    column: $table.timeSpentMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$QuestionsTableFilterComposer get questionId {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PapersTableFilterComposer get paperId {
    final $$PapersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableFilterComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAnswerJson => $composableBuilder(
    column: $table.userAnswerJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradingMethod => $composableBuilder(
    column: $table.gradingMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeSpentMs => $composableBuilder(
    column: $table.timeSpentMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuestionsTableOrderingComposer get questionId {
    final $$QuestionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableOrderingComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PapersTableOrderingComposer get paperId {
    final $$PapersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableOrderingComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userAnswerJson => $composableBuilder(
    column: $table.userAnswerJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gradingMethod => $composableBuilder(
    column: $table.gradingMethod,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<int> get timeSpentMs => $composableBuilder(
    column: $table.timeSpentMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$QuestionsTableAnnotationComposer get questionId {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PapersTableAnnotationComposer get paperId {
    final $$PapersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableAnnotationComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttemptsTable,
          Attempt,
          $$AttemptsTableFilterComposer,
          $$AttemptsTableOrderingComposer,
          $$AttemptsTableAnnotationComposer,
          $$AttemptsTableCreateCompanionBuilder,
          $$AttemptsTableUpdateCompanionBuilder,
          (Attempt, $$AttemptsTableReferences),
          Attempt,
          PrefetchHooks Function({bool questionId, bool paperId})
        > {
  $$AttemptsTableTableManager(_$AppDatabase db, $AttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> questionId = const Value.absent(),
                Value<int?> paperId = const Value.absent(),
                Value<int> userAnswer = const Value.absent(),
                Value<String?> userAnswerJson = const Value.absent(),
                Value<String> gradingMethod = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<int> timeSpentMs = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AttemptsCompanion(
                id: id,
                questionId: questionId,
                paperId: paperId,
                userAnswer: userAnswer,
                userAnswerJson: userAnswerJson,
                gradingMethod: gradingMethod,
                isCorrect: isCorrect,
                timeSpentMs: timeSpentMs,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int questionId,
                Value<int?> paperId = const Value.absent(),
                required int userAnswer,
                Value<String?> userAnswerJson = const Value.absent(),
                Value<String> gradingMethod = const Value.absent(),
                required bool isCorrect,
                required int timeSpentMs,
                required DateTime createdAt,
              }) => AttemptsCompanion.insert(
                id: id,
                questionId: questionId,
                paperId: paperId,
                userAnswer: userAnswer,
                userAnswerJson: userAnswerJson,
                gradingMethod: gradingMethod,
                isCorrect: isCorrect,
                timeSpentMs: timeSpentMs,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttemptsTable, Attempt>(table),
                  $$AttemptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionId = false, paperId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (questionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.questionId,
                        referencedTable: $$AttemptsTableReferences
                            ._questionIdTable(db),
                        referencedColumn: $$AttemptsTableReferences
                            ._questionIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (paperId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.paperId,
                        referencedTable: $$AttemptsTableReferences
                            ._paperIdTable(db),
                        referencedColumn: $$AttemptsTableReferences
                            ._paperIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttemptsTable,
      Attempt,
      $$AttemptsTableFilterComposer,
      $$AttemptsTableOrderingComposer,
      $$AttemptsTableAnnotationComposer,
      $$AttemptsTableCreateCompanionBuilder,
      $$AttemptsTableUpdateCompanionBuilder,
      (Attempt, $$AttemptsTableReferences),
      Attempt,
      PrefetchHooks Function({bool questionId, bool paperId})
    >;
typedef $$MaterialDocsTableCreateCompanionBuilder =
    MaterialDocsCompanion Function({
      Value<int?> examId,
      Value<int> id,
      required String title,
      required String rawText,
      required String parsedStatus,
    });
typedef $$MaterialDocsTableUpdateCompanionBuilder =
    MaterialDocsCompanion Function({
      Value<int?> examId,
      Value<int> id,
      Value<String> title,
      Value<String> rawText,
      Value<String> parsedStatus,
    });

final class $$MaterialDocsTableReferences
    extends BaseReferences<_$AppDatabase, $MaterialDocsTable, MaterialDoc> {
  $$MaterialDocsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExamsTable _examIdTable(_$AppDatabase db) =>
      db.exams.createAlias('material_docs__exam_id__exams__id');

  $$ExamsTableProcessedTableManager? get examId {
    final $_column = $_itemColumn<int>('exam_id');
    if ($_column == null) return null;
    final manager = $$ExamsTableTableManager(
      $_db,
      $_db.exams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MaterialDocsTableFilterComposer
    extends Composer<_$AppDatabase, $MaterialDocsTable> {
  $$MaterialDocsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parsedStatus => $composableBuilder(
    column: $table.parsedStatus,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamsTableFilterComposer get examId {
    final $$ExamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableFilterComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaterialDocsTableOrderingComposer
    extends Composer<_$AppDatabase, $MaterialDocsTable> {
  $$MaterialDocsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parsedStatus => $composableBuilder(
    column: $table.parsedStatus,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamsTableOrderingComposer get examId {
    final $$ExamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableOrderingComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaterialDocsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaterialDocsTable> {
  $$MaterialDocsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<String> get parsedStatus => $composableBuilder(
    column: $table.parsedStatus,
    builder: (column) => column,
  );

  $$ExamsTableAnnotationComposer get examId {
    final $$ExamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableAnnotationComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaterialDocsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaterialDocsTable,
          MaterialDoc,
          $$MaterialDocsTableFilterComposer,
          $$MaterialDocsTableOrderingComposer,
          $$MaterialDocsTableAnnotationComposer,
          $$MaterialDocsTableCreateCompanionBuilder,
          $$MaterialDocsTableUpdateCompanionBuilder,
          (MaterialDoc, $$MaterialDocsTableReferences),
          MaterialDoc,
          PrefetchHooks Function({bool examId})
        > {
  $$MaterialDocsTableTableManager(_$AppDatabase db, $MaterialDocsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaterialDocsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaterialDocsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaterialDocsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int?> examId = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> rawText = const Value.absent(),
                Value<String> parsedStatus = const Value.absent(),
              }) => MaterialDocsCompanion(
                examId: examId,
                id: id,
                title: title,
                rawText: rawText,
                parsedStatus: parsedStatus,
              ),
          createCompanionCallback:
              ({
                Value<int?> examId = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String title,
                required String rawText,
                required String parsedStatus,
              }) => MaterialDocsCompanion.insert(
                examId: examId,
                id: id,
                title: title,
                rawText: rawText,
                parsedStatus: parsedStatus,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MaterialDocsTable, MaterialDoc>(table),
                  $$MaterialDocsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({examId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (examId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examId,
                        referencedTable: $$MaterialDocsTableReferences
                            ._examIdTable(db),
                        referencedColumn: $$MaterialDocsTableReferences
                            ._examIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MaterialDocsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaterialDocsTable,
      MaterialDoc,
      $$MaterialDocsTableFilterComposer,
      $$MaterialDocsTableOrderingComposer,
      $$MaterialDocsTableAnnotationComposer,
      $$MaterialDocsTableCreateCompanionBuilder,
      $$MaterialDocsTableUpdateCompanionBuilder,
      (MaterialDoc, $$MaterialDocsTableReferences),
      MaterialDoc,
      PrefetchHooks Function({bool examId})
    >;
typedef $$UserConfigsTableCreateCompanionBuilder =
    UserConfigsCompanion Function({
      Value<bool> supportsVision,
      Value<String> imageConfigJson,
      Value<int> id,
      required String apiKey,
      required String endpoint,
      required String model,
    });
typedef $$UserConfigsTableUpdateCompanionBuilder =
    UserConfigsCompanion Function({
      Value<bool> supportsVision,
      Value<String> imageConfigJson,
      Value<int> id,
      Value<String> apiKey,
      Value<String> endpoint,
      Value<String> model,
    });

class $$UserConfigsTableFilterComposer
    extends Composer<_$AppDatabase, $UserConfigsTable> {
  $$UserConfigsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get supportsVision => $composableBuilder(
    column: $table.supportsVision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageConfigJson => $composableBuilder(
    column: $table.imageConfigJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apiKey => $composableBuilder(
    column: $table.apiKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endpoint => $composableBuilder(
    column: $table.endpoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserConfigsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserConfigsTable> {
  $$UserConfigsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get supportsVision => $composableBuilder(
    column: $table.supportsVision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageConfigJson => $composableBuilder(
    column: $table.imageConfigJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apiKey => $composableBuilder(
    column: $table.apiKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endpoint => $composableBuilder(
    column: $table.endpoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserConfigsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserConfigsTable> {
  $$UserConfigsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get supportsVision => $composableBuilder(
    column: $table.supportsVision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageConfigJson => $composableBuilder(
    column: $table.imageConfigJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get apiKey =>
      $composableBuilder(column: $table.apiKey, builder: (column) => column);

  GeneratedColumn<String> get endpoint =>
      $composableBuilder(column: $table.endpoint, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);
}

class $$UserConfigsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserConfigsTable,
          UserConfig,
          $$UserConfigsTableFilterComposer,
          $$UserConfigsTableOrderingComposer,
          $$UserConfigsTableAnnotationComposer,
          $$UserConfigsTableCreateCompanionBuilder,
          $$UserConfigsTableUpdateCompanionBuilder,
          (
            UserConfig,
            BaseReferences<_$AppDatabase, $UserConfigsTable, UserConfig>,
          ),
          UserConfig,
          PrefetchHooks Function()
        > {
  $$UserConfigsTableTableManager(_$AppDatabase db, $UserConfigsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserConfigsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserConfigsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserConfigsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> supportsVision = const Value.absent(),
                Value<String> imageConfigJson = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> apiKey = const Value.absent(),
                Value<String> endpoint = const Value.absent(),
                Value<String> model = const Value.absent(),
              }) => UserConfigsCompanion(
                supportsVision: supportsVision,
                imageConfigJson: imageConfigJson,
                id: id,
                apiKey: apiKey,
                endpoint: endpoint,
                model: model,
              ),
          createCompanionCallback:
              ({
                Value<bool> supportsVision = const Value.absent(),
                Value<String> imageConfigJson = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String apiKey,
                required String endpoint,
                required String model,
              }) => UserConfigsCompanion.insert(
                supportsVision: supportsVision,
                imageConfigJson: imageConfigJson,
                id: id,
                apiKey: apiKey,
                endpoint: endpoint,
                model: model,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserConfigsTable, UserConfig>(table),
                  BaseReferences<_$AppDatabase, $UserConfigsTable, UserConfig>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserConfigsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserConfigsTable,
      UserConfig,
      $$UserConfigsTableFilterComposer,
      $$UserConfigsTableOrderingComposer,
      $$UserConfigsTableAnnotationComposer,
      $$UserConfigsTableCreateCompanionBuilder,
      $$UserConfigsTableUpdateCompanionBuilder,
      (
        UserConfig,
        BaseReferences<_$AppDatabase, $UserConfigsTable, UserConfig>,
      ),
      UserConfig,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ExamsTableTableManager get exams =>
      $$ExamsTableTableManager(_db, _db.exams);
  $$ModulesTableTableManager get modules =>
      $$ModulesTableTableManager(_db, _db.modules);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$KnowledgePointsTableTableManager get knowledgePoints =>
      $$KnowledgePointsTableTableManager(_db, _db.knowledgePoints);
  $$KpGroupsTableTableManager get kpGroups =>
      $$KpGroupsTableTableManager(_db, _db.kpGroups);
  $$KpGroupItemsTableTableManager get kpGroupItems =>
      $$KpGroupItemsTableTableManager(_db, _db.kpGroupItems);
  $$SyllabusItemsTableTableManager get syllabusItems =>
      $$SyllabusItemsTableTableManager(_db, _db.syllabusItems);
  $$QuestionsTableTableManager get questions =>
      $$QuestionsTableTableManager(_db, _db.questions);
  $$PapersTableTableManager get papers =>
      $$PapersTableTableManager(_db, _db.papers);
  $$PaperQuestionsTableTableManager get paperQuestions =>
      $$PaperQuestionsTableTableManager(_db, _db.paperQuestions);
  $$AttemptsTableTableManager get attempts =>
      $$AttemptsTableTableManager(_db, _db.attempts);
  $$MaterialDocsTableTableManager get materialDocs =>
      $$MaterialDocsTableTableManager(_db, _db.materialDocs);
  $$UserConfigsTableTableManager get userConfigs =>
      $$UserConfigsTableTableManager(_db, _db.userConfigs);
}
