// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $FolderRowsTable extends FolderRows
    with TableInfo<$FolderRowsTable, FolderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FolderRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    id,
    name,
    colorIndex,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<FolderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FolderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FolderRow(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $FolderRowsTable createAlias(String alias) {
    return $FolderRowsTable(attachedDatabase, alias);
  }
}

class FolderRow extends DataClass implements Insertable<FolderRow> {
  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  final String workspaceId;
  final String id;
  final String name;
  final int colorIndex;

  /// Thứ tự thêm (hiển thị theo thứ tự tạo).
  final int position;
  const FolderRow({
    required this.workspaceId,
    required this.id,
    required this.name,
    required this.colorIndex,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color_index'] = Variable<int>(colorIndex);
    map['position'] = Variable<int>(position);
    return map;
  }

  FolderRowsCompanion toCompanion(bool nullToAbsent) {
    return FolderRowsCompanion(
      workspaceId: Value(workspaceId),
      id: Value(id),
      name: Value(name),
      colorIndex: Value(colorIndex),
      position: Value(position),
    );
  }

  factory FolderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FolderRow(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'position': serializer.toJson<int>(position),
    };
  }

  FolderRow copyWith({
    String? workspaceId,
    String? id,
    String? name,
    int? colorIndex,
    int? position,
  }) => FolderRow(
    workspaceId: workspaceId ?? this.workspaceId,
    id: id ?? this.id,
    name: name ?? this.name,
    colorIndex: colorIndex ?? this.colorIndex,
    position: position ?? this.position,
  );
  FolderRow copyWithCompanion(FolderRowsCompanion data) {
    return FolderRow(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FolderRow(')
          ..write('workspaceId: $workspaceId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workspaceId, id, name, colorIndex, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FolderRow &&
          other.workspaceId == this.workspaceId &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorIndex == this.colorIndex &&
          other.position == this.position);
}

class FolderRowsCompanion extends UpdateCompanion<FolderRow> {
  final Value<String> workspaceId;
  final Value<String> id;
  final Value<String> name;
  final Value<int> colorIndex;
  final Value<int> position;
  final Value<int> rowid;
  const FolderRowsCompanion({
    this.workspaceId = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FolderRowsCompanion.insert({
    required String workspaceId,
    required String id,
    required String name,
    this.colorIndex = const Value.absent(),
    required int position,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       id = Value(id),
       name = Value(name),
       position = Value(position);
  static Insertable<FolderRow> custom({
    Expression<String>? workspaceId,
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? colorIndex,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorIndex != null) 'color_index': colorIndex,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FolderRowsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? id,
    Value<String>? name,
    Value<int>? colorIndex,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return FolderRowsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      id: id ?? this.id,
      name: name ?? this.name,
      colorIndex: colorIndex ?? this.colorIndex,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FolderRowsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagRowsTable extends TagRows with TableInfo<$TagRowsTable, TagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    id,
    name,
    colorIndex,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {workspaceId, name},
  ];
  @override
  TagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagRow(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $TagRowsTable createAlias(String alias) {
    return $TagRowsTable(attachedDatabase, alias);
  }
}

class TagRow extends DataClass implements Insertable<TagRow> {
  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  final String workspaceId;
  final String id;
  final String name;
  final int colorIndex;
  final int position;
  const TagRow({
    required this.workspaceId,
    required this.id,
    required this.name,
    required this.colorIndex,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color_index'] = Variable<int>(colorIndex);
    map['position'] = Variable<int>(position);
    return map;
  }

  TagRowsCompanion toCompanion(bool nullToAbsent) {
    return TagRowsCompanion(
      workspaceId: Value(workspaceId),
      id: Value(id),
      name: Value(name),
      colorIndex: Value(colorIndex),
      position: Value(position),
    );
  }

  factory TagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagRow(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'position': serializer.toJson<int>(position),
    };
  }

  TagRow copyWith({
    String? workspaceId,
    String? id,
    String? name,
    int? colorIndex,
    int? position,
  }) => TagRow(
    workspaceId: workspaceId ?? this.workspaceId,
    id: id ?? this.id,
    name: name ?? this.name,
    colorIndex: colorIndex ?? this.colorIndex,
    position: position ?? this.position,
  );
  TagRow copyWithCompanion(TagRowsCompanion data) {
    return TagRow(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagRow(')
          ..write('workspaceId: $workspaceId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workspaceId, id, name, colorIndex, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagRow &&
          other.workspaceId == this.workspaceId &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorIndex == this.colorIndex &&
          other.position == this.position);
}

class TagRowsCompanion extends UpdateCompanion<TagRow> {
  final Value<String> workspaceId;
  final Value<String> id;
  final Value<String> name;
  final Value<int> colorIndex;
  final Value<int> position;
  final Value<int> rowid;
  const TagRowsCompanion({
    this.workspaceId = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagRowsCompanion.insert({
    required String workspaceId,
    required String id,
    required String name,
    this.colorIndex = const Value.absent(),
    required int position,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       id = Value(id),
       name = Value(name),
       position = Value(position);
  static Insertable<TagRow> custom({
    Expression<String>? workspaceId,
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? colorIndex,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorIndex != null) 'color_index': colorIndex,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagRowsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? id,
    Value<String>? name,
    Value<int>? colorIndex,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return TagRowsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      id: id ?? this.id,
      name: name ?? this.name,
      colorIndex: colorIndex ?? this.colorIndex,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagRowsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteRowsTable extends NoteRows with TableInfo<$NoteRowsTable, NoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES folders (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedByMeta = const VerificationMeta(
    'deletedBy',
  );
  @override
  late final GeneratedColumn<String> deletedBy = GeneratedColumn<String>(
    'deleted_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    id,
    title,
    folderId,
    pinned,
    colorIndex,
    icon,
    authorId,
    revision,
    updatedAt,
    deletedAt,
    deletedBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('deleted_by')) {
      context.handle(
        _deletedByMeta,
        deletedBy.isAcceptableOrUnknown(data['deleted_by']!, _deletedByMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteRow(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      deletedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_by'],
      )!,
    );
  }

  @override
  $NoteRowsTable createAlias(String alias) {
    return $NoteRowsTable(attachedDatabase, alias);
  }
}

class NoteRow extends DataClass implements Insertable<NoteRow> {
  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  final String workspaceId;
  final String id;
  final String title;
  final String? folderId;
  final bool pinned;
  final int colorIndex;

  /// v10: biểu tượng ghi chú (tên trong AppIcon); rỗng = mặc định.
  final String icon;
  final String authorId;
  final int revision;
  final DateTime updatedAt;

  /// Có giá trị = ghi chú trong thùng rác (xóa mềm).
  final DateTime? deletedAt;
  final String deletedBy;
  const NoteRow({
    required this.workspaceId,
    required this.id,
    required this.title,
    this.folderId,
    required this.pinned,
    required this.colorIndex,
    required this.icon,
    required this.authorId,
    required this.revision,
    required this.updatedAt,
    this.deletedAt,
    required this.deletedBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    map['pinned'] = Variable<bool>(pinned);
    map['color_index'] = Variable<int>(colorIndex);
    map['icon'] = Variable<String>(icon);
    map['author_id'] = Variable<String>(authorId);
    map['revision'] = Variable<int>(revision);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['deleted_by'] = Variable<String>(deletedBy);
    return map;
  }

  NoteRowsCompanion toCompanion(bool nullToAbsent) {
    return NoteRowsCompanion(
      workspaceId: Value(workspaceId),
      id: Value(id),
      title: Value(title),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      pinned: Value(pinned),
      colorIndex: Value(colorIndex),
      icon: Value(icon),
      authorId: Value(authorId),
      revision: Value(revision),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      deletedBy: Value(deletedBy),
    );
  }

  factory NoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteRow(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      folderId: serializer.fromJson<String?>(json['folderId']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      icon: serializer.fromJson<String>(json['icon']),
      authorId: serializer.fromJson<String>(json['authorId']),
      revision: serializer.fromJson<int>(json['revision']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      deletedBy: serializer.fromJson<String>(json['deletedBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'folderId': serializer.toJson<String?>(folderId),
      'pinned': serializer.toJson<bool>(pinned),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'icon': serializer.toJson<String>(icon),
      'authorId': serializer.toJson<String>(authorId),
      'revision': serializer.toJson<int>(revision),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'deletedBy': serializer.toJson<String>(deletedBy),
    };
  }

  NoteRow copyWith({
    String? workspaceId,
    String? id,
    String? title,
    Value<String?> folderId = const Value.absent(),
    bool? pinned,
    int? colorIndex,
    String? icon,
    String? authorId,
    int? revision,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? deletedBy,
  }) => NoteRow(
    workspaceId: workspaceId ?? this.workspaceId,
    id: id ?? this.id,
    title: title ?? this.title,
    folderId: folderId.present ? folderId.value : this.folderId,
    pinned: pinned ?? this.pinned,
    colorIndex: colorIndex ?? this.colorIndex,
    icon: icon ?? this.icon,
    authorId: authorId ?? this.authorId,
    revision: revision ?? this.revision,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    deletedBy: deletedBy ?? this.deletedBy,
  );
  NoteRow copyWithCompanion(NoteRowsCompanion data) {
    return NoteRow(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      icon: data.icon.present ? data.icon.value : this.icon,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      revision: data.revision.present ? data.revision.value : this.revision,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      deletedBy: data.deletedBy.present ? data.deletedBy.value : this.deletedBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteRow(')
          ..write('workspaceId: $workspaceId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('folderId: $folderId, ')
          ..write('pinned: $pinned, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('icon: $icon, ')
          ..write('authorId: $authorId, ')
          ..write('revision: $revision, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deletedBy: $deletedBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    id,
    title,
    folderId,
    pinned,
    colorIndex,
    icon,
    authorId,
    revision,
    updatedAt,
    deletedAt,
    deletedBy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteRow &&
          other.workspaceId == this.workspaceId &&
          other.id == this.id &&
          other.title == this.title &&
          other.folderId == this.folderId &&
          other.pinned == this.pinned &&
          other.colorIndex == this.colorIndex &&
          other.icon == this.icon &&
          other.authorId == this.authorId &&
          other.revision == this.revision &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.deletedBy == this.deletedBy);
}

class NoteRowsCompanion extends UpdateCompanion<NoteRow> {
  final Value<String> workspaceId;
  final Value<String> id;
  final Value<String> title;
  final Value<String?> folderId;
  final Value<bool> pinned;
  final Value<int> colorIndex;
  final Value<String> icon;
  final Value<String> authorId;
  final Value<int> revision;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> deletedBy;
  final Value<int> rowid;
  const NoteRowsCompanion({
    this.workspaceId = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.folderId = const Value.absent(),
    this.pinned = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.icon = const Value.absent(),
    this.authorId = const Value.absent(),
    this.revision = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.deletedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteRowsCompanion.insert({
    required String workspaceId,
    required String id,
    required String title,
    this.folderId = const Value.absent(),
    this.pinned = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.icon = const Value.absent(),
    this.authorId = const Value.absent(),
    this.revision = const Value.absent(),
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.deletedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       id = Value(id),
       title = Value(title),
       updatedAt = Value(updatedAt);
  static Insertable<NoteRow> custom({
    Expression<String>? workspaceId,
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? folderId,
    Expression<bool>? pinned,
    Expression<int>? colorIndex,
    Expression<String>? icon,
    Expression<String>? authorId,
    Expression<int>? revision,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? deletedBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (folderId != null) 'folder_id': folderId,
      if (pinned != null) 'pinned': pinned,
      if (colorIndex != null) 'color_index': colorIndex,
      if (icon != null) 'icon': icon,
      if (authorId != null) 'author_id': authorId,
      if (revision != null) 'revision': revision,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (deletedBy != null) 'deleted_by': deletedBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteRowsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? id,
    Value<String>? title,
    Value<String?>? folderId,
    Value<bool>? pinned,
    Value<int>? colorIndex,
    Value<String>? icon,
    Value<String>? authorId,
    Value<int>? revision,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? deletedBy,
    Value<int>? rowid,
  }) {
    return NoteRowsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      id: id ?? this.id,
      title: title ?? this.title,
      folderId: folderId ?? this.folderId,
      pinned: pinned ?? this.pinned,
      colorIndex: colorIndex ?? this.colorIndex,
      icon: icon ?? this.icon,
      authorId: authorId ?? this.authorId,
      revision: revision ?? this.revision,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deletedBy: deletedBy ?? this.deletedBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (deletedBy.present) {
      map['deleted_by'] = Variable<String>(deletedBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteRowsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('folderId: $folderId, ')
          ..write('pinned: $pinned, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('icon: $icon, ')
          ..write('authorId: $authorId, ')
          ..write('revision: $revision, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deletedBy: $deletedBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteBlockRowsTable extends NoteBlockRows
    with TableInfo<$NoteBlockRowsTable, NoteBlockRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteBlockRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockIdMeta = const VerificationMeta(
    'blockId',
  );
  @override
  late final GeneratedColumn<String> blockId = GeneratedColumn<String>(
    'block_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<int> kind = GeneratedColumn<int>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _highlightMeta = const VerificationMeta(
    'highlight',
  );
  @override
  late final GeneratedColumn<int> highlight = GeneratedColumn<int>(
    'highlight',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _spansMeta = const VerificationMeta('spans');
  @override
  late final GeneratedColumn<String> spans = GeneratedColumn<String>(
    'spans',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    noteId,
    position,
    blockId,
    kind,
    body,
    done,
    highlight,
    spans,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_blocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteBlockRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('block_id')) {
      context.handle(
        _blockIdMeta,
        blockId.isAcceptableOrUnknown(data['block_id']!, _blockIdMeta),
      );
    } else if (isInserting) {
      context.missing(_blockIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('highlight')) {
      context.handle(
        _highlightMeta,
        highlight.isAcceptableOrUnknown(data['highlight']!, _highlightMeta),
      );
    }
    if (data.containsKey('spans')) {
      context.handle(
        _spansMeta,
        spans.isAcceptableOrUnknown(data['spans']!, _spansMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId, blockId};
  @override
  NoteBlockRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteBlockRow(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      blockId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}block_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kind'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      highlight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}highlight'],
      )!,
      spans: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spans'],
      )!,
    );
  }

  @override
  $NoteBlockRowsTable createAlias(String alias) {
    return $NoteBlockRowsTable(attachedDatabase, alias);
  }
}

class NoteBlockRow extends DataClass implements Insertable<NoteBlockRow> {
  final String noteId;
  final int position;
  final String blockId;
  final int kind;
  final String body;
  final bool done;

  /// Màu tô sáng cả khối (0 = không). Khối bảng lưu ô dạng JSON ở [body].
  final int highlight;

  /// Định dạng chữ trong dòng (đậm/nghiêng/gạch chân) dạng JSON `[[bắt đầu, kết thúc, cờ], ...]` (xem `encodeSpans`); rỗng = không có.
  final String spans;
  const NoteBlockRow({
    required this.noteId,
    required this.position,
    required this.blockId,
    required this.kind,
    required this.body,
    required this.done,
    required this.highlight,
    required this.spans,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<String>(noteId);
    map['position'] = Variable<int>(position);
    map['block_id'] = Variable<String>(blockId);
    map['kind'] = Variable<int>(kind);
    map['body'] = Variable<String>(body);
    map['done'] = Variable<bool>(done);
    map['highlight'] = Variable<int>(highlight);
    map['spans'] = Variable<String>(spans);
    return map;
  }

  NoteBlockRowsCompanion toCompanion(bool nullToAbsent) {
    return NoteBlockRowsCompanion(
      noteId: Value(noteId),
      position: Value(position),
      blockId: Value(blockId),
      kind: Value(kind),
      body: Value(body),
      done: Value(done),
      highlight: Value(highlight),
      spans: Value(spans),
    );
  }

  factory NoteBlockRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteBlockRow(
      noteId: serializer.fromJson<String>(json['noteId']),
      position: serializer.fromJson<int>(json['position']),
      blockId: serializer.fromJson<String>(json['blockId']),
      kind: serializer.fromJson<int>(json['kind']),
      body: serializer.fromJson<String>(json['body']),
      done: serializer.fromJson<bool>(json['done']),
      highlight: serializer.fromJson<int>(json['highlight']),
      spans: serializer.fromJson<String>(json['spans']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<String>(noteId),
      'position': serializer.toJson<int>(position),
      'blockId': serializer.toJson<String>(blockId),
      'kind': serializer.toJson<int>(kind),
      'body': serializer.toJson<String>(body),
      'done': serializer.toJson<bool>(done),
      'highlight': serializer.toJson<int>(highlight),
      'spans': serializer.toJson<String>(spans),
    };
  }

  NoteBlockRow copyWith({
    String? noteId,
    int? position,
    String? blockId,
    int? kind,
    String? body,
    bool? done,
    int? highlight,
    String? spans,
  }) => NoteBlockRow(
    noteId: noteId ?? this.noteId,
    position: position ?? this.position,
    blockId: blockId ?? this.blockId,
    kind: kind ?? this.kind,
    body: body ?? this.body,
    done: done ?? this.done,
    highlight: highlight ?? this.highlight,
    spans: spans ?? this.spans,
  );
  NoteBlockRow copyWithCompanion(NoteBlockRowsCompanion data) {
    return NoteBlockRow(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      position: data.position.present ? data.position.value : this.position,
      blockId: data.blockId.present ? data.blockId.value : this.blockId,
      kind: data.kind.present ? data.kind.value : this.kind,
      body: data.body.present ? data.body.value : this.body,
      done: data.done.present ? data.done.value : this.done,
      highlight: data.highlight.present ? data.highlight.value : this.highlight,
      spans: data.spans.present ? data.spans.value : this.spans,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteBlockRow(')
          ..write('noteId: $noteId, ')
          ..write('position: $position, ')
          ..write('blockId: $blockId, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('done: $done, ')
          ..write('highlight: $highlight, ')
          ..write('spans: $spans')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    noteId,
    position,
    blockId,
    kind,
    body,
    done,
    highlight,
    spans,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteBlockRow &&
          other.noteId == this.noteId &&
          other.position == this.position &&
          other.blockId == this.blockId &&
          other.kind == this.kind &&
          other.body == this.body &&
          other.done == this.done &&
          other.highlight == this.highlight &&
          other.spans == this.spans);
}

class NoteBlockRowsCompanion extends UpdateCompanion<NoteBlockRow> {
  final Value<String> noteId;
  final Value<int> position;
  final Value<String> blockId;
  final Value<int> kind;
  final Value<String> body;
  final Value<bool> done;
  final Value<int> highlight;
  final Value<String> spans;
  final Value<int> rowid;
  const NoteBlockRowsCompanion({
    this.noteId = const Value.absent(),
    this.position = const Value.absent(),
    this.blockId = const Value.absent(),
    this.kind = const Value.absent(),
    this.body = const Value.absent(),
    this.done = const Value.absent(),
    this.highlight = const Value.absent(),
    this.spans = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteBlockRowsCompanion.insert({
    required String noteId,
    required int position,
    required String blockId,
    required int kind,
    this.body = const Value.absent(),
    this.done = const Value.absent(),
    this.highlight = const Value.absent(),
    this.spans = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       position = Value(position),
       blockId = Value(blockId),
       kind = Value(kind);
  static Insertable<NoteBlockRow> custom({
    Expression<String>? noteId,
    Expression<int>? position,
    Expression<String>? blockId,
    Expression<int>? kind,
    Expression<String>? body,
    Expression<bool>? done,
    Expression<int>? highlight,
    Expression<String>? spans,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (position != null) 'position': position,
      if (blockId != null) 'block_id': blockId,
      if (kind != null) 'kind': kind,
      if (body != null) 'body': body,
      if (done != null) 'done': done,
      if (highlight != null) 'highlight': highlight,
      if (spans != null) 'spans': spans,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteBlockRowsCompanion copyWith({
    Value<String>? noteId,
    Value<int>? position,
    Value<String>? blockId,
    Value<int>? kind,
    Value<String>? body,
    Value<bool>? done,
    Value<int>? highlight,
    Value<String>? spans,
    Value<int>? rowid,
  }) {
    return NoteBlockRowsCompanion(
      noteId: noteId ?? this.noteId,
      position: position ?? this.position,
      blockId: blockId ?? this.blockId,
      kind: kind ?? this.kind,
      body: body ?? this.body,
      done: done ?? this.done,
      highlight: highlight ?? this.highlight,
      spans: spans ?? this.spans,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (blockId.present) {
      map['block_id'] = Variable<String>(blockId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(kind.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (highlight.present) {
      map['highlight'] = Variable<int>(highlight.value);
    }
    if (spans.present) {
      map['spans'] = Variable<String>(spans.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteBlockRowsCompanion(')
          ..write('noteId: $noteId, ')
          ..write('position: $position, ')
          ..write('blockId: $blockId, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('done: $done, ')
          ..write('highlight: $highlight, ')
          ..write('spans: $spans, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteTagRowsTable extends NoteTagRows
    with TableInfo<$NoteTagRowsTable, NoteTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteTagRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [noteId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteTagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId, tagId};
  @override
  NoteTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteTagRow(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $NoteTagRowsTable createAlias(String alias) {
    return $NoteTagRowsTable(attachedDatabase, alias);
  }
}

class NoteTagRow extends DataClass implements Insertable<NoteTagRow> {
  final String noteId;
  final String tagId;
  const NoteTagRow({required this.noteId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<String>(noteId);
    map['tag_id'] = Variable<String>(tagId);
    return map;
  }

  NoteTagRowsCompanion toCompanion(bool nullToAbsent) {
    return NoteTagRowsCompanion(noteId: Value(noteId), tagId: Value(tagId));
  }

  factory NoteTagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteTagRow(
      noteId: serializer.fromJson<String>(json['noteId']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<String>(noteId),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  NoteTagRow copyWith({String? noteId, String? tagId}) =>
      NoteTagRow(noteId: noteId ?? this.noteId, tagId: tagId ?? this.tagId);
  NoteTagRow copyWithCompanion(NoteTagRowsCompanion data) {
    return NoteTagRow(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteTagRow(')
          ..write('noteId: $noteId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(noteId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteTagRow &&
          other.noteId == this.noteId &&
          other.tagId == this.tagId);
}

class NoteTagRowsCompanion extends UpdateCompanion<NoteTagRow> {
  final Value<String> noteId;
  final Value<String> tagId;
  final Value<int> rowid;
  const NoteTagRowsCompanion({
    this.noteId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteTagRowsCompanion.insert({
    required String noteId,
    required String tagId,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       tagId = Value(tagId);
  static Insertable<NoteTagRow> custom({
    Expression<String>? noteId,
    Expression<String>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteTagRowsCompanion copyWith({
    Value<String>? noteId,
    Value<String>? tagId,
    Value<int>? rowid,
  }) {
    return NoteTagRowsCompanion(
      noteId: noteId ?? this.noteId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteTagRowsCompanion(')
          ..write('noteId: $noteId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TemplateRowsTable extends TemplateRows
    with TableInfo<$TemplateRowsTable, TemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemplateRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _blocksJsonMeta = const VerificationMeta(
    'blocksJson',
  );
  @override
  late final GeneratedColumn<String> blocksJson = GeneratedColumn<String>(
    'blocks_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    id,
    name,
    description,
    icon,
    colorIndex,
    createdBy,
    blocksJson,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<TemplateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('blocks_json')) {
      context.handle(
        _blocksJsonMeta,
        blocksJson.isAcceptableOrUnknown(data['blocks_json']!, _blocksJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_blocksJsonMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TemplateRow(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      blocksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blocks_json'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $TemplateRowsTable createAlias(String alias) {
    return $TemplateRowsTable(attachedDatabase, alias);
  }
}

class TemplateRow extends DataClass implements Insertable<TemplateRow> {
  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  final String workspaceId;
  final String id;
  final String name;
  final String description;
  final String icon;
  final int colorIndex;
  final String createdBy;
  final String blocksJson;
  final int position;
  const TemplateRow({
    required this.workspaceId,
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.colorIndex,
    required this.createdBy,
    required this.blocksJson,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['icon'] = Variable<String>(icon);
    map['color_index'] = Variable<int>(colorIndex);
    map['created_by'] = Variable<String>(createdBy);
    map['blocks_json'] = Variable<String>(blocksJson);
    map['position'] = Variable<int>(position);
    return map;
  }

  TemplateRowsCompanion toCompanion(bool nullToAbsent) {
    return TemplateRowsCompanion(
      workspaceId: Value(workspaceId),
      id: Value(id),
      name: Value(name),
      description: Value(description),
      icon: Value(icon),
      colorIndex: Value(colorIndex),
      createdBy: Value(createdBy),
      blocksJson: Value(blocksJson),
      position: Value(position),
    );
  }

  factory TemplateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TemplateRow(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      icon: serializer.fromJson<String>(json['icon']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      blocksJson: serializer.fromJson<String>(json['blocksJson']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'icon': serializer.toJson<String>(icon),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'createdBy': serializer.toJson<String>(createdBy),
      'blocksJson': serializer.toJson<String>(blocksJson),
      'position': serializer.toJson<int>(position),
    };
  }

  TemplateRow copyWith({
    String? workspaceId,
    String? id,
    String? name,
    String? description,
    String? icon,
    int? colorIndex,
    String? createdBy,
    String? blocksJson,
    int? position,
  }) => TemplateRow(
    workspaceId: workspaceId ?? this.workspaceId,
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    icon: icon ?? this.icon,
    colorIndex: colorIndex ?? this.colorIndex,
    createdBy: createdBy ?? this.createdBy,
    blocksJson: blocksJson ?? this.blocksJson,
    position: position ?? this.position,
  );
  TemplateRow copyWithCompanion(TemplateRowsCompanion data) {
    return TemplateRow(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      icon: data.icon.present ? data.icon.value : this.icon,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      blocksJson: data.blocksJson.present
          ? data.blocksJson.value
          : this.blocksJson,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TemplateRow(')
          ..write('workspaceId: $workspaceId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('icon: $icon, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('createdBy: $createdBy, ')
          ..write('blocksJson: $blocksJson, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    id,
    name,
    description,
    icon,
    colorIndex,
    createdBy,
    blocksJson,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TemplateRow &&
          other.workspaceId == this.workspaceId &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.icon == this.icon &&
          other.colorIndex == this.colorIndex &&
          other.createdBy == this.createdBy &&
          other.blocksJson == this.blocksJson &&
          other.position == this.position);
}

class TemplateRowsCompanion extends UpdateCompanion<TemplateRow> {
  final Value<String> workspaceId;
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> icon;
  final Value<int> colorIndex;
  final Value<String> createdBy;
  final Value<String> blocksJson;
  final Value<int> position;
  final Value<int> rowid;
  const TemplateRowsCompanion({
    this.workspaceId = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.icon = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.blocksJson = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TemplateRowsCompanion.insert({
    required String workspaceId,
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.icon = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.createdBy = const Value.absent(),
    required String blocksJson,
    required int position,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       id = Value(id),
       name = Value(name),
       blocksJson = Value(blocksJson),
       position = Value(position);
  static Insertable<TemplateRow> custom({
    Expression<String>? workspaceId,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? icon,
    Expression<int>? colorIndex,
    Expression<String>? createdBy,
    Expression<String>? blocksJson,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (icon != null) 'icon': icon,
      if (colorIndex != null) 'color_index': colorIndex,
      if (createdBy != null) 'created_by': createdBy,
      if (blocksJson != null) 'blocks_json': blocksJson,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TemplateRowsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String>? icon,
    Value<int>? colorIndex,
    Value<String>? createdBy,
    Value<String>? blocksJson,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return TemplateRowsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      colorIndex: colorIndex ?? this.colorIndex,
      createdBy: createdBy ?? this.createdBy,
      blocksJson: blocksJson ?? this.blocksJson,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (blocksJson.present) {
      map['blocks_json'] = Variable<String>(blocksJson.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TemplateRowsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('icon: $icon, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('createdBy: $createdBy, ')
          ..write('blocksJson: $blocksJson, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventRowsTable extends EventRows
    with TableInfo<$EventRowsTable, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _allDayMeta = const VerificationMeta('allDay');
  @override
  late final GeneratedColumn<bool> allDay = GeneratedColumn<bool>(
    'all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("all_day" IN (0, 1))',
    ),
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startUtcMeta = const VerificationMeta(
    'startUtc',
  );
  @override
  late final GeneratedColumn<DateTime> startUtc = GeneratedColumn<DateTime>(
    'start_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endUtcMeta = const VerificationMeta('endUtc');
  @override
  late final GeneratedColumn<DateTime> endUtc = GeneratedColumn<DateTime>(
    'end_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tzMeta = const VerificationMeta('tz');
  @override
  late final GeneratedColumn<String> tz = GeneratedColumn<String>(
    'tz',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rruleMeta = const VerificationMeta('rrule');
  @override
  late final GeneratedColumn<String> rrule = GeneratedColumn<String>(
    'rrule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exdatesMeta = const VerificationMeta(
    'exdates',
  );
  @override
  late final GeneratedColumn<String> exdates = GeneratedColumn<String>(
    'exdates',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _attendeesMeta = const VerificationMeta(
    'attendees',
  );
  @override
  late final GeneratedColumn<String> attendees = GeneratedColumn<String>(
    'attendees',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindersMeta = const VerificationMeta(
    'reminders',
  );
  @override
  late final GeneratedColumn<String> reminders = GeneratedColumn<String>(
    'reminders',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    id,
    title,
    colorIndex,
    noteId,
    revision,
    allDay,
    startDate,
    endDate,
    startUtc,
    endUtc,
    tz,
    rrule,
    exdates,
    location,
    attendees,
    reminders,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('all_day')) {
      context.handle(
        _allDayMeta,
        allDay.isAcceptableOrUnknown(data['all_day']!, _allDayMeta),
      );
    } else if (isInserting) {
      context.missing(_allDayMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('start_utc')) {
      context.handle(
        _startUtcMeta,
        startUtc.isAcceptableOrUnknown(data['start_utc']!, _startUtcMeta),
      );
    }
    if (data.containsKey('end_utc')) {
      context.handle(
        _endUtcMeta,
        endUtc.isAcceptableOrUnknown(data['end_utc']!, _endUtcMeta),
      );
    }
    if (data.containsKey('tz')) {
      context.handle(_tzMeta, tz.isAcceptableOrUnknown(data['tz']!, _tzMeta));
    }
    if (data.containsKey('rrule')) {
      context.handle(
        _rruleMeta,
        rrule.isAcceptableOrUnknown(data['rrule']!, _rruleMeta),
      );
    }
    if (data.containsKey('exdates')) {
      context.handle(
        _exdatesMeta,
        exdates.isAcceptableOrUnknown(data['exdates']!, _exdatesMeta),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('attendees')) {
      context.handle(
        _attendeesMeta,
        attendees.isAcceptableOrUnknown(data['attendees']!, _attendeesMeta),
      );
    }
    if (data.containsKey('reminders')) {
      context.handle(
        _remindersMeta,
        reminders.isAcceptableOrUnknown(data['reminders']!, _remindersMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      allDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}all_day'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      ),
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      startUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_utc'],
      ),
      endUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_utc'],
      ),
      tz: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tz'],
      ),
      rrule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rrule'],
      ),
      exdates: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exdates'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      attendees: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attendees'],
      ),
      reminders: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminders'],
      ),
    );
  }

  @override
  $EventRowsTable createAlias(String alias) {
    return $EventRowsTable(attachedDatabase, alias);
  }
}

class EventRow extends DataClass implements Insertable<EventRow> {
  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  final String workspaceId;
  final String id;
  final String title;
  final int colorIndex;
  final String noteId;
  final int revision;
  final bool allDay;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? startUtc;
  final DateTime? endUtc;
  final String? tz;

  /// v2: sự kiện lặp (RFC 5545) cho B1/B2. NULL = không lặp.
  final String? rrule;
  final String? exdates;

  /// v4: địa điểm/liên kết họp và mã thành viên được mời (JSON mảng chuỗi; NULL = không có).
  final String location;
  final String? attendees;

  /// v5: nhắc trước N phút (JSON mảng số nguyên; NULL = không nhắc).
  final String? reminders;
  const EventRow({
    required this.workspaceId,
    required this.id,
    required this.title,
    required this.colorIndex,
    required this.noteId,
    required this.revision,
    required this.allDay,
    this.startDate,
    this.endDate,
    this.startUtc,
    this.endUtc,
    this.tz,
    this.rrule,
    this.exdates,
    required this.location,
    this.attendees,
    this.reminders,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['color_index'] = Variable<int>(colorIndex);
    map['note_id'] = Variable<String>(noteId);
    map['revision'] = Variable<int>(revision);
    map['all_day'] = Variable<bool>(allDay);
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<DateTime>(startDate);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    if (!nullToAbsent || startUtc != null) {
      map['start_utc'] = Variable<DateTime>(startUtc);
    }
    if (!nullToAbsent || endUtc != null) {
      map['end_utc'] = Variable<DateTime>(endUtc);
    }
    if (!nullToAbsent || tz != null) {
      map['tz'] = Variable<String>(tz);
    }
    if (!nullToAbsent || rrule != null) {
      map['rrule'] = Variable<String>(rrule);
    }
    if (!nullToAbsent || exdates != null) {
      map['exdates'] = Variable<String>(exdates);
    }
    map['location'] = Variable<String>(location);
    if (!nullToAbsent || attendees != null) {
      map['attendees'] = Variable<String>(attendees);
    }
    if (!nullToAbsent || reminders != null) {
      map['reminders'] = Variable<String>(reminders);
    }
    return map;
  }

  EventRowsCompanion toCompanion(bool nullToAbsent) {
    return EventRowsCompanion(
      workspaceId: Value(workspaceId),
      id: Value(id),
      title: Value(title),
      colorIndex: Value(colorIndex),
      noteId: Value(noteId),
      revision: Value(revision),
      allDay: Value(allDay),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      startUtc: startUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(startUtc),
      endUtc: endUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(endUtc),
      tz: tz == null && nullToAbsent ? const Value.absent() : Value(tz),
      rrule: rrule == null && nullToAbsent
          ? const Value.absent()
          : Value(rrule),
      exdates: exdates == null && nullToAbsent
          ? const Value.absent()
          : Value(exdates),
      location: Value(location),
      attendees: attendees == null && nullToAbsent
          ? const Value.absent()
          : Value(attendees),
      reminders: reminders == null && nullToAbsent
          ? const Value.absent()
          : Value(reminders),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      noteId: serializer.fromJson<String>(json['noteId']),
      revision: serializer.fromJson<int>(json['revision']),
      allDay: serializer.fromJson<bool>(json['allDay']),
      startDate: serializer.fromJson<DateTime?>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      startUtc: serializer.fromJson<DateTime?>(json['startUtc']),
      endUtc: serializer.fromJson<DateTime?>(json['endUtc']),
      tz: serializer.fromJson<String?>(json['tz']),
      rrule: serializer.fromJson<String?>(json['rrule']),
      exdates: serializer.fromJson<String?>(json['exdates']),
      location: serializer.fromJson<String>(json['location']),
      attendees: serializer.fromJson<String?>(json['attendees']),
      reminders: serializer.fromJson<String?>(json['reminders']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'noteId': serializer.toJson<String>(noteId),
      'revision': serializer.toJson<int>(revision),
      'allDay': serializer.toJson<bool>(allDay),
      'startDate': serializer.toJson<DateTime?>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'startUtc': serializer.toJson<DateTime?>(startUtc),
      'endUtc': serializer.toJson<DateTime?>(endUtc),
      'tz': serializer.toJson<String?>(tz),
      'rrule': serializer.toJson<String?>(rrule),
      'exdates': serializer.toJson<String?>(exdates),
      'location': serializer.toJson<String>(location),
      'attendees': serializer.toJson<String?>(attendees),
      'reminders': serializer.toJson<String?>(reminders),
    };
  }

  EventRow copyWith({
    String? workspaceId,
    String? id,
    String? title,
    int? colorIndex,
    String? noteId,
    int? revision,
    bool? allDay,
    Value<DateTime?> startDate = const Value.absent(),
    Value<DateTime?> endDate = const Value.absent(),
    Value<DateTime?> startUtc = const Value.absent(),
    Value<DateTime?> endUtc = const Value.absent(),
    Value<String?> tz = const Value.absent(),
    Value<String?> rrule = const Value.absent(),
    Value<String?> exdates = const Value.absent(),
    String? location,
    Value<String?> attendees = const Value.absent(),
    Value<String?> reminders = const Value.absent(),
  }) => EventRow(
    workspaceId: workspaceId ?? this.workspaceId,
    id: id ?? this.id,
    title: title ?? this.title,
    colorIndex: colorIndex ?? this.colorIndex,
    noteId: noteId ?? this.noteId,
    revision: revision ?? this.revision,
    allDay: allDay ?? this.allDay,
    startDate: startDate.present ? startDate.value : this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    startUtc: startUtc.present ? startUtc.value : this.startUtc,
    endUtc: endUtc.present ? endUtc.value : this.endUtc,
    tz: tz.present ? tz.value : this.tz,
    rrule: rrule.present ? rrule.value : this.rrule,
    exdates: exdates.present ? exdates.value : this.exdates,
    location: location ?? this.location,
    attendees: attendees.present ? attendees.value : this.attendees,
    reminders: reminders.present ? reminders.value : this.reminders,
  );
  EventRow copyWithCompanion(EventRowsCompanion data) {
    return EventRow(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      revision: data.revision.present ? data.revision.value : this.revision,
      allDay: data.allDay.present ? data.allDay.value : this.allDay,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      startUtc: data.startUtc.present ? data.startUtc.value : this.startUtc,
      endUtc: data.endUtc.present ? data.endUtc.value : this.endUtc,
      tz: data.tz.present ? data.tz.value : this.tz,
      rrule: data.rrule.present ? data.rrule.value : this.rrule,
      exdates: data.exdates.present ? data.exdates.value : this.exdates,
      location: data.location.present ? data.location.value : this.location,
      attendees: data.attendees.present ? data.attendees.value : this.attendees,
      reminders: data.reminders.present ? data.reminders.value : this.reminders,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('workspaceId: $workspaceId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('noteId: $noteId, ')
          ..write('revision: $revision, ')
          ..write('allDay: $allDay, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('startUtc: $startUtc, ')
          ..write('endUtc: $endUtc, ')
          ..write('tz: $tz, ')
          ..write('rrule: $rrule, ')
          ..write('exdates: $exdates, ')
          ..write('location: $location, ')
          ..write('attendees: $attendees, ')
          ..write('reminders: $reminders')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    id,
    title,
    colorIndex,
    noteId,
    revision,
    allDay,
    startDate,
    endDate,
    startUtc,
    endUtc,
    tz,
    rrule,
    exdates,
    location,
    attendees,
    reminders,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.workspaceId == this.workspaceId &&
          other.id == this.id &&
          other.title == this.title &&
          other.colorIndex == this.colorIndex &&
          other.noteId == this.noteId &&
          other.revision == this.revision &&
          other.allDay == this.allDay &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.startUtc == this.startUtc &&
          other.endUtc == this.endUtc &&
          other.tz == this.tz &&
          other.rrule == this.rrule &&
          other.exdates == this.exdates &&
          other.location == this.location &&
          other.attendees == this.attendees &&
          other.reminders == this.reminders);
}

class EventRowsCompanion extends UpdateCompanion<EventRow> {
  final Value<String> workspaceId;
  final Value<String> id;
  final Value<String> title;
  final Value<int> colorIndex;
  final Value<String> noteId;
  final Value<int> revision;
  final Value<bool> allDay;
  final Value<DateTime?> startDate;
  final Value<DateTime?> endDate;
  final Value<DateTime?> startUtc;
  final Value<DateTime?> endUtc;
  final Value<String?> tz;
  final Value<String?> rrule;
  final Value<String?> exdates;
  final Value<String> location;
  final Value<String?> attendees;
  final Value<String?> reminders;
  final Value<int> rowid;
  const EventRowsCompanion({
    this.workspaceId = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.noteId = const Value.absent(),
    this.revision = const Value.absent(),
    this.allDay = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.startUtc = const Value.absent(),
    this.endUtc = const Value.absent(),
    this.tz = const Value.absent(),
    this.rrule = const Value.absent(),
    this.exdates = const Value.absent(),
    this.location = const Value.absent(),
    this.attendees = const Value.absent(),
    this.reminders = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventRowsCompanion.insert({
    required String workspaceId,
    required String id,
    required String title,
    this.colorIndex = const Value.absent(),
    this.noteId = const Value.absent(),
    this.revision = const Value.absent(),
    required bool allDay,
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.startUtc = const Value.absent(),
    this.endUtc = const Value.absent(),
    this.tz = const Value.absent(),
    this.rrule = const Value.absent(),
    this.exdates = const Value.absent(),
    this.location = const Value.absent(),
    this.attendees = const Value.absent(),
    this.reminders = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       id = Value(id),
       title = Value(title),
       allDay = Value(allDay);
  static Insertable<EventRow> custom({
    Expression<String>? workspaceId,
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? colorIndex,
    Expression<String>? noteId,
    Expression<int>? revision,
    Expression<bool>? allDay,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<DateTime>? startUtc,
    Expression<DateTime>? endUtc,
    Expression<String>? tz,
    Expression<String>? rrule,
    Expression<String>? exdates,
    Expression<String>? location,
    Expression<String>? attendees,
    Expression<String>? reminders,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (colorIndex != null) 'color_index': colorIndex,
      if (noteId != null) 'note_id': noteId,
      if (revision != null) 'revision': revision,
      if (allDay != null) 'all_day': allDay,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (startUtc != null) 'start_utc': startUtc,
      if (endUtc != null) 'end_utc': endUtc,
      if (tz != null) 'tz': tz,
      if (rrule != null) 'rrule': rrule,
      if (exdates != null) 'exdates': exdates,
      if (location != null) 'location': location,
      if (attendees != null) 'attendees': attendees,
      if (reminders != null) 'reminders': reminders,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventRowsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? id,
    Value<String>? title,
    Value<int>? colorIndex,
    Value<String>? noteId,
    Value<int>? revision,
    Value<bool>? allDay,
    Value<DateTime?>? startDate,
    Value<DateTime?>? endDate,
    Value<DateTime?>? startUtc,
    Value<DateTime?>? endUtc,
    Value<String?>? tz,
    Value<String?>? rrule,
    Value<String?>? exdates,
    Value<String>? location,
    Value<String?>? attendees,
    Value<String?>? reminders,
    Value<int>? rowid,
  }) {
    return EventRowsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      id: id ?? this.id,
      title: title ?? this.title,
      colorIndex: colorIndex ?? this.colorIndex,
      noteId: noteId ?? this.noteId,
      revision: revision ?? this.revision,
      allDay: allDay ?? this.allDay,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      startUtc: startUtc ?? this.startUtc,
      endUtc: endUtc ?? this.endUtc,
      tz: tz ?? this.tz,
      rrule: rrule ?? this.rrule,
      exdates: exdates ?? this.exdates,
      location: location ?? this.location,
      attendees: attendees ?? this.attendees,
      reminders: reminders ?? this.reminders,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (allDay.present) {
      map['all_day'] = Variable<bool>(allDay.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (startUtc.present) {
      map['start_utc'] = Variable<DateTime>(startUtc.value);
    }
    if (endUtc.present) {
      map['end_utc'] = Variable<DateTime>(endUtc.value);
    }
    if (tz.present) {
      map['tz'] = Variable<String>(tz.value);
    }
    if (rrule.present) {
      map['rrule'] = Variable<String>(rrule.value);
    }
    if (exdates.present) {
      map['exdates'] = Variable<String>(exdates.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (attendees.present) {
      map['attendees'] = Variable<String>(attendees.value);
    }
    if (reminders.present) {
      map['reminders'] = Variable<String>(reminders.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventRowsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('noteId: $noteId, ')
          ..write('revision: $revision, ')
          ..write('allDay: $allDay, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('startUtc: $startUtc, ')
          ..write('endUtc: $endUtc, ')
          ..write('tz: $tz, ')
          ..write('rrule: $rrule, ')
          ..write('exdates: $exdates, ')
          ..write('location: $location, ')
          ..write('attendees: $attendees, ')
          ..write('reminders: $reminders, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskRowsTable extends TaskRows with TableInfo<$TaskRowsTable, TaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assigneeIdMeta = const VerificationMeta(
    'assigneeId',
  );
  @override
  late final GeneratedColumn<String> assigneeId = GeneratedColumn<String>(
    'assignee_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _blockIdMeta = const VerificationMeta(
    'blockId',
  );
  @override
  late final GeneratedColumn<String> blockId = GeneratedColumn<String>(
    'block_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _remindMinutesMeta = const VerificationMeta(
    'remindMinutes',
  );
  @override
  late final GeneratedColumn<int> remindMinutes = GeneratedColumn<int>(
    'remind_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueUtcMeta = const VerificationMeta('dueUtc');
  @override
  late final GeneratedColumn<DateTime> dueUtc = GeneratedColumn<DateTime>(
    'due_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tzMeta = const VerificationMeta('tz');
  @override
  late final GeneratedColumn<String> tz = GeneratedColumn<String>(
    'tz',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    assigneeId,
    noteId,
    blockId,
    remindMinutes,
    id,
    title,
    done,
    revision,
    dueDate,
    dueUtc,
    tz,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('assignee_id')) {
      context.handle(
        _assigneeIdMeta,
        assigneeId.isAcceptableOrUnknown(data['assignee_id']!, _assigneeIdMeta),
      );
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    }
    if (data.containsKey('block_id')) {
      context.handle(
        _blockIdMeta,
        blockId.isAcceptableOrUnknown(data['block_id']!, _blockIdMeta),
      );
    }
    if (data.containsKey('remind_minutes')) {
      context.handle(
        _remindMinutesMeta,
        remindMinutes.isAcceptableOrUnknown(
          data['remind_minutes']!,
          _remindMinutesMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('due_utc')) {
      context.handle(
        _dueUtcMeta,
        dueUtc.isAcceptableOrUnknown(data['due_utc']!, _dueUtcMeta),
      );
    }
    if (data.containsKey('tz')) {
      context.handle(_tzMeta, tz.isAcceptableOrUnknown(data['tz']!, _tzMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskRow(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      assigneeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      blockId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}block_id'],
      )!,
      remindMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_minutes'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      dueUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_utc'],
      ),
      tz: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tz'],
      ),
    );
  }

  @override
  $TaskRowsTable createAlias(String alias) {
    return $TaskRowsTable(attachedDatabase, alias);
  }
}

class TaskRow extends DataClass implements Insertable<TaskRow> {
  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  final String workspaceId;

  /// v6: người được giao và liên kết tới khối việc trong ghi chú (rỗng = chưa giao / việc tự do).
  final String assigneeId;
  final String noteId;
  final String blockId;

  /// v10: nhắc trước hạn bao nhiêu phút (null = không nhắc).
  final int? remindMinutes;
  final String id;
  final String title;
  final bool done;
  final int revision;
  final DateTime? dueDate;
  final DateTime? dueUtc;
  final String? tz;
  const TaskRow({
    required this.workspaceId,
    required this.assigneeId,
    required this.noteId,
    required this.blockId,
    this.remindMinutes,
    required this.id,
    required this.title,
    required this.done,
    required this.revision,
    this.dueDate,
    this.dueUtc,
    this.tz,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['assignee_id'] = Variable<String>(assigneeId);
    map['note_id'] = Variable<String>(noteId);
    map['block_id'] = Variable<String>(blockId);
    if (!nullToAbsent || remindMinutes != null) {
      map['remind_minutes'] = Variable<int>(remindMinutes);
    }
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['done'] = Variable<bool>(done);
    map['revision'] = Variable<int>(revision);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    if (!nullToAbsent || dueUtc != null) {
      map['due_utc'] = Variable<DateTime>(dueUtc);
    }
    if (!nullToAbsent || tz != null) {
      map['tz'] = Variable<String>(tz);
    }
    return map;
  }

  TaskRowsCompanion toCompanion(bool nullToAbsent) {
    return TaskRowsCompanion(
      workspaceId: Value(workspaceId),
      assigneeId: Value(assigneeId),
      noteId: Value(noteId),
      blockId: Value(blockId),
      remindMinutes: remindMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(remindMinutes),
      id: Value(id),
      title: Value(title),
      done: Value(done),
      revision: Value(revision),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      dueUtc: dueUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(dueUtc),
      tz: tz == null && nullToAbsent ? const Value.absent() : Value(tz),
    );
  }

  factory TaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskRow(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      assigneeId: serializer.fromJson<String>(json['assigneeId']),
      noteId: serializer.fromJson<String>(json['noteId']),
      blockId: serializer.fromJson<String>(json['blockId']),
      remindMinutes: serializer.fromJson<int?>(json['remindMinutes']),
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      done: serializer.fromJson<bool>(json['done']),
      revision: serializer.fromJson<int>(json['revision']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      dueUtc: serializer.fromJson<DateTime?>(json['dueUtc']),
      tz: serializer.fromJson<String?>(json['tz']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'assigneeId': serializer.toJson<String>(assigneeId),
      'noteId': serializer.toJson<String>(noteId),
      'blockId': serializer.toJson<String>(blockId),
      'remindMinutes': serializer.toJson<int?>(remindMinutes),
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'done': serializer.toJson<bool>(done),
      'revision': serializer.toJson<int>(revision),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'dueUtc': serializer.toJson<DateTime?>(dueUtc),
      'tz': serializer.toJson<String?>(tz),
    };
  }

  TaskRow copyWith({
    String? workspaceId,
    String? assigneeId,
    String? noteId,
    String? blockId,
    Value<int?> remindMinutes = const Value.absent(),
    String? id,
    String? title,
    bool? done,
    int? revision,
    Value<DateTime?> dueDate = const Value.absent(),
    Value<DateTime?> dueUtc = const Value.absent(),
    Value<String?> tz = const Value.absent(),
  }) => TaskRow(
    workspaceId: workspaceId ?? this.workspaceId,
    assigneeId: assigneeId ?? this.assigneeId,
    noteId: noteId ?? this.noteId,
    blockId: blockId ?? this.blockId,
    remindMinutes: remindMinutes.present
        ? remindMinutes.value
        : this.remindMinutes,
    id: id ?? this.id,
    title: title ?? this.title,
    done: done ?? this.done,
    revision: revision ?? this.revision,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    dueUtc: dueUtc.present ? dueUtc.value : this.dueUtc,
    tz: tz.present ? tz.value : this.tz,
  );
  TaskRow copyWithCompanion(TaskRowsCompanion data) {
    return TaskRow(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      assigneeId: data.assigneeId.present
          ? data.assigneeId.value
          : this.assigneeId,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      blockId: data.blockId.present ? data.blockId.value : this.blockId,
      remindMinutes: data.remindMinutes.present
          ? data.remindMinutes.value
          : this.remindMinutes,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      done: data.done.present ? data.done.value : this.done,
      revision: data.revision.present ? data.revision.value : this.revision,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      dueUtc: data.dueUtc.present ? data.dueUtc.value : this.dueUtc,
      tz: data.tz.present ? data.tz.value : this.tz,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskRow(')
          ..write('workspaceId: $workspaceId, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('noteId: $noteId, ')
          ..write('blockId: $blockId, ')
          ..write('remindMinutes: $remindMinutes, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('done: $done, ')
          ..write('revision: $revision, ')
          ..write('dueDate: $dueDate, ')
          ..write('dueUtc: $dueUtc, ')
          ..write('tz: $tz')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    assigneeId,
    noteId,
    blockId,
    remindMinutes,
    id,
    title,
    done,
    revision,
    dueDate,
    dueUtc,
    tz,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskRow &&
          other.workspaceId == this.workspaceId &&
          other.assigneeId == this.assigneeId &&
          other.noteId == this.noteId &&
          other.blockId == this.blockId &&
          other.remindMinutes == this.remindMinutes &&
          other.id == this.id &&
          other.title == this.title &&
          other.done == this.done &&
          other.revision == this.revision &&
          other.dueDate == this.dueDate &&
          other.dueUtc == this.dueUtc &&
          other.tz == this.tz);
}

class TaskRowsCompanion extends UpdateCompanion<TaskRow> {
  final Value<String> workspaceId;
  final Value<String> assigneeId;
  final Value<String> noteId;
  final Value<String> blockId;
  final Value<int?> remindMinutes;
  final Value<String> id;
  final Value<String> title;
  final Value<bool> done;
  final Value<int> revision;
  final Value<DateTime?> dueDate;
  final Value<DateTime?> dueUtc;
  final Value<String?> tz;
  final Value<int> rowid;
  const TaskRowsCompanion({
    this.workspaceId = const Value.absent(),
    this.assigneeId = const Value.absent(),
    this.noteId = const Value.absent(),
    this.blockId = const Value.absent(),
    this.remindMinutes = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.done = const Value.absent(),
    this.revision = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.dueUtc = const Value.absent(),
    this.tz = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskRowsCompanion.insert({
    required String workspaceId,
    this.assigneeId = const Value.absent(),
    this.noteId = const Value.absent(),
    this.blockId = const Value.absent(),
    this.remindMinutes = const Value.absent(),
    required String id,
    required String title,
    this.done = const Value.absent(),
    this.revision = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.dueUtc = const Value.absent(),
    this.tz = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       id = Value(id),
       title = Value(title);
  static Insertable<TaskRow> custom({
    Expression<String>? workspaceId,
    Expression<String>? assigneeId,
    Expression<String>? noteId,
    Expression<String>? blockId,
    Expression<int>? remindMinutes,
    Expression<String>? id,
    Expression<String>? title,
    Expression<bool>? done,
    Expression<int>? revision,
    Expression<DateTime>? dueDate,
    Expression<DateTime>? dueUtc,
    Expression<String>? tz,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (assigneeId != null) 'assignee_id': assigneeId,
      if (noteId != null) 'note_id': noteId,
      if (blockId != null) 'block_id': blockId,
      if (remindMinutes != null) 'remind_minutes': remindMinutes,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (done != null) 'done': done,
      if (revision != null) 'revision': revision,
      if (dueDate != null) 'due_date': dueDate,
      if (dueUtc != null) 'due_utc': dueUtc,
      if (tz != null) 'tz': tz,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskRowsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? assigneeId,
    Value<String>? noteId,
    Value<String>? blockId,
    Value<int?>? remindMinutes,
    Value<String>? id,
    Value<String>? title,
    Value<bool>? done,
    Value<int>? revision,
    Value<DateTime?>? dueDate,
    Value<DateTime?>? dueUtc,
    Value<String?>? tz,
    Value<int>? rowid,
  }) {
    return TaskRowsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      assigneeId: assigneeId ?? this.assigneeId,
      noteId: noteId ?? this.noteId,
      blockId: blockId ?? this.blockId,
      remindMinutes: remindMinutes ?? this.remindMinutes,
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
      revision: revision ?? this.revision,
      dueDate: dueDate ?? this.dueDate,
      dueUtc: dueUtc ?? this.dueUtc,
      tz: tz ?? this.tz,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (assigneeId.present) {
      map['assignee_id'] = Variable<String>(assigneeId.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (blockId.present) {
      map['block_id'] = Variable<String>(blockId.value);
    }
    if (remindMinutes.present) {
      map['remind_minutes'] = Variable<int>(remindMinutes.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (dueUtc.present) {
      map['due_utc'] = Variable<DateTime>(dueUtc.value);
    }
    if (tz.present) {
      map['tz'] = Variable<String>(tz.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskRowsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('noteId: $noteId, ')
          ..write('blockId: $blockId, ')
          ..write('remindMinutes: $remindMinutes, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('done: $done, ')
          ..write('revision: $revision, ')
          ..write('dueDate: $dueDate, ')
          ..write('dueUtc: $dueUtc, ')
          ..write('tz: $tz, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemberRowsTable extends MemberRows
    with TableInfo<$MemberRowsTable, MemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemberRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _initialMeta = const VerificationMeta(
    'initial',
  );
  @override
  late final GeneratedColumn<String> initial = GeneratedColumn<String>(
    'initial',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<int> role = GeneratedColumn<int>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    initial,
    colorIndex,
    email,
    role,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('initial')) {
      context.handle(
        _initialMeta,
        initial.isAcceptableOrUnknown(data['initial']!, _initialMeta),
      );
    } else if (isInserting) {
      context.missing(_initialMeta);
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemberRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      initial: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}initial'],
      )!,
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}role'],
      )!,
    );
  }

  @override
  $MemberRowsTable createAlias(String alias) {
    return $MemberRowsTable(attachedDatabase, alias);
  }
}

class MemberRow extends DataClass implements Insertable<MemberRow> {
  final String id;
  final String name;
  final String initial;
  final int colorIndex;
  final String? email;
  final int role;
  const MemberRow({
    required this.id,
    required this.name,
    required this.initial,
    required this.colorIndex,
    this.email,
    required this.role,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['initial'] = Variable<String>(initial);
    map['color_index'] = Variable<int>(colorIndex);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['role'] = Variable<int>(role);
    return map;
  }

  MemberRowsCompanion toCompanion(bool nullToAbsent) {
    return MemberRowsCompanion(
      id: Value(id),
      name: Value(name),
      initial: Value(initial),
      colorIndex: Value(colorIndex),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      role: Value(role),
    );
  }

  factory MemberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemberRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      initial: serializer.fromJson<String>(json['initial']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      email: serializer.fromJson<String?>(json['email']),
      role: serializer.fromJson<int>(json['role']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'initial': serializer.toJson<String>(initial),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'email': serializer.toJson<String?>(email),
      'role': serializer.toJson<int>(role),
    };
  }

  MemberRow copyWith({
    String? id,
    String? name,
    String? initial,
    int? colorIndex,
    Value<String?> email = const Value.absent(),
    int? role,
  }) => MemberRow(
    id: id ?? this.id,
    name: name ?? this.name,
    initial: initial ?? this.initial,
    colorIndex: colorIndex ?? this.colorIndex,
    email: email.present ? email.value : this.email,
    role: role ?? this.role,
  );
  MemberRow copyWithCompanion(MemberRowsCompanion data) {
    return MemberRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      initial: data.initial.present ? data.initial.value : this.initial,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      email: data.email.present ? data.email.value : this.email,
      role: data.role.present ? data.role.value : this.role,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemberRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('initial: $initial, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('email: $email, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, initial, colorIndex, email, role);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemberRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.initial == this.initial &&
          other.colorIndex == this.colorIndex &&
          other.email == this.email &&
          other.role == this.role);
}

class MemberRowsCompanion extends UpdateCompanion<MemberRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> initial;
  final Value<int> colorIndex;
  final Value<String?> email;
  final Value<int> role;
  final Value<int> rowid;
  const MemberRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.initial = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.email = const Value.absent(),
    this.role = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemberRowsCompanion.insert({
    required String id,
    required String name,
    required String initial,
    this.colorIndex = const Value.absent(),
    this.email = const Value.absent(),
    required int role,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       initial = Value(initial),
       role = Value(role);
  static Insertable<MemberRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? initial,
    Expression<int>? colorIndex,
    Expression<String>? email,
    Expression<int>? role,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (initial != null) 'initial': initial,
      if (colorIndex != null) 'color_index': colorIndex,
      if (email != null) 'email': email,
      if (role != null) 'role': role,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemberRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? initial,
    Value<int>? colorIndex,
    Value<String?>? email,
    Value<int>? role,
    Value<int>? rowid,
  }) {
    return MemberRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      initial: initial ?? this.initial,
      colorIndex: colorIndex ?? this.colorIndex,
      email: email ?? this.email,
      role: role ?? this.role,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (initial.present) {
      map['initial'] = Variable<String>(initial.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (role.present) {
      map['role'] = Variable<int>(role.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemberRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('initial: $initial, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('email: $email, ')
          ..write('role: $role, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxRowsTable extends OutboxRows
    with TableInfo<$OutboxRowsTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<int> kind = GeneratedColumn<int>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseRevisionMeta = const VerificationMeta(
    'baseRevision',
  );
  @override
  late final GeneratedColumn<int> baseRevision = GeneratedColumn<int>(
    'base_revision',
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteMeta = const VerificationMeta('remote');
  @override
  late final GeneratedColumn<String> remote = GeneratedColumn<String>(
    'remote',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baseDocMeta = const VerificationMeta(
    'baseDoc',
  );
  @override
  late final GeneratedColumn<String> baseDoc = GeneratedColumn<String>(
    'base_doc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    seq,
    opId,
    entity,
    entityId,
    kind,
    payload,
    baseRevision,
    createdAt,
    status,
    attempts,
    nextAttemptAt,
    lastError,
    remote,
    baseDoc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('base_revision')) {
      context.handle(
        _baseRevisionMeta,
        baseRevision.isAcceptableOrUnknown(
          data['base_revision']!,
          _baseRevisionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_baseRevisionMeta);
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
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('remote')) {
      context.handle(
        _remoteMeta,
        remote.isAcceptableOrUnknown(data['remote']!, _remoteMeta),
      );
    }
    if (data.containsKey('base_doc')) {
      context.handle(
        _baseDocMeta,
        baseDoc.isAcceptableOrUnknown(data['base_doc']!, _baseDocMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kind'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      baseRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_revision'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      remote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote'],
      ),
      baseDoc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_doc'],
      ),
    );
  }

  @override
  $OutboxRowsTable createAlias(String alias) {
    return $OutboxRowsTable(attachedDatabase, alias);
  }
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  final String workspaceId;
  final int seq;
  final String opId;
  final String entity;
  final String entityId;

  /// Chỉ số của `OutboxKind`.
  final int kind;
  final String payload;
  final int baseRevision;
  final DateTime createdAt;

  /// Chỉ số của `OutboxStatus`.
  final int status;
  final int attempts;
  final DateTime? nextAttemptAt;
  final String? lastError;
  final String? remote;

  /// Bản gốc chung của ghi chú (JSON như `payload`): bản người dùng đã thấy NGAY TRƯỚC lần sửa chưa đồng bộ đầu tiên. Dùng để gộp ba bên khi xung đột; rỗng ở thao tác cũ hoặc không phải ghi chú.
  final String? baseDoc;
  const OutboxRow({
    required this.workspaceId,
    required this.seq,
    required this.opId,
    required this.entity,
    required this.entityId,
    required this.kind,
    required this.payload,
    required this.baseRevision,
    required this.createdAt,
    required this.status,
    required this.attempts,
    this.nextAttemptAt,
    this.lastError,
    this.remote,
    this.baseDoc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['seq'] = Variable<int>(seq);
    map['op_id'] = Variable<String>(opId);
    map['entity'] = Variable<String>(entity);
    map['entity_id'] = Variable<String>(entityId);
    map['kind'] = Variable<int>(kind);
    map['payload'] = Variable<String>(payload);
    map['base_revision'] = Variable<int>(baseRevision);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['status'] = Variable<int>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || remote != null) {
      map['remote'] = Variable<String>(remote);
    }
    if (!nullToAbsent || baseDoc != null) {
      map['base_doc'] = Variable<String>(baseDoc);
    }
    return map;
  }

  OutboxRowsCompanion toCompanion(bool nullToAbsent) {
    return OutboxRowsCompanion(
      workspaceId: Value(workspaceId),
      seq: Value(seq),
      opId: Value(opId),
      entity: Value(entity),
      entityId: Value(entityId),
      kind: Value(kind),
      payload: Value(payload),
      baseRevision: Value(baseRevision),
      createdAt: Value(createdAt),
      status: Value(status),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      remote: remote == null && nullToAbsent
          ? const Value.absent()
          : Value(remote),
      baseDoc: baseDoc == null && nullToAbsent
          ? const Value.absent()
          : Value(baseDoc),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      seq: serializer.fromJson<int>(json['seq']),
      opId: serializer.fromJson<String>(json['opId']),
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String>(json['entityId']),
      kind: serializer.fromJson<int>(json['kind']),
      payload: serializer.fromJson<String>(json['payload']),
      baseRevision: serializer.fromJson<int>(json['baseRevision']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      status: serializer.fromJson<int>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      remote: serializer.fromJson<String?>(json['remote']),
      baseDoc: serializer.fromJson<String?>(json['baseDoc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'seq': serializer.toJson<int>(seq),
      'opId': serializer.toJson<String>(opId),
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String>(entityId),
      'kind': serializer.toJson<int>(kind),
      'payload': serializer.toJson<String>(payload),
      'baseRevision': serializer.toJson<int>(baseRevision),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'status': serializer.toJson<int>(status),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
      'remote': serializer.toJson<String?>(remote),
      'baseDoc': serializer.toJson<String?>(baseDoc),
    };
  }

  OutboxRow copyWith({
    String? workspaceId,
    int? seq,
    String? opId,
    String? entity,
    String? entityId,
    int? kind,
    String? payload,
    int? baseRevision,
    DateTime? createdAt,
    int? status,
    int? attempts,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    Value<String?> remote = const Value.absent(),
    Value<String?> baseDoc = const Value.absent(),
  }) => OutboxRow(
    workspaceId: workspaceId ?? this.workspaceId,
    seq: seq ?? this.seq,
    opId: opId ?? this.opId,
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    kind: kind ?? this.kind,
    payload: payload ?? this.payload,
    baseRevision: baseRevision ?? this.baseRevision,
    createdAt: createdAt ?? this.createdAt,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    remote: remote.present ? remote.value : this.remote,
    baseDoc: baseDoc.present ? baseDoc.value : this.baseDoc,
  );
  OutboxRow copyWithCompanion(OutboxRowsCompanion data) {
    return OutboxRow(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      seq: data.seq.present ? data.seq.value : this.seq,
      opId: data.opId.present ? data.opId.value : this.opId,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      kind: data.kind.present ? data.kind.value : this.kind,
      payload: data.payload.present ? data.payload.value : this.payload,
      baseRevision: data.baseRevision.present
          ? data.baseRevision.value
          : this.baseRevision,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      remote: data.remote.present ? data.remote.value : this.remote,
      baseDoc: data.baseDoc.present ? data.baseDoc.value : this.baseDoc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('workspaceId: $workspaceId, ')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('baseRevision: $baseRevision, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('remote: $remote, ')
          ..write('baseDoc: $baseDoc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workspaceId,
    seq,
    opId,
    entity,
    entityId,
    kind,
    payload,
    baseRevision,
    createdAt,
    status,
    attempts,
    nextAttemptAt,
    lastError,
    remote,
    baseDoc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.workspaceId == this.workspaceId &&
          other.seq == this.seq &&
          other.opId == this.opId &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.kind == this.kind &&
          other.payload == this.payload &&
          other.baseRevision == this.baseRevision &&
          other.createdAt == this.createdAt &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastError == this.lastError &&
          other.remote == this.remote &&
          other.baseDoc == this.baseDoc);
}

class OutboxRowsCompanion extends UpdateCompanion<OutboxRow> {
  final Value<String> workspaceId;
  final Value<int> seq;
  final Value<String> opId;
  final Value<String> entity;
  final Value<String> entityId;
  final Value<int> kind;
  final Value<String> payload;
  final Value<int> baseRevision;
  final Value<DateTime> createdAt;
  final Value<int> status;
  final Value<int> attempts;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastError;
  final Value<String?> remote;
  final Value<String?> baseDoc;
  const OutboxRowsCompanion({
    this.workspaceId = const Value.absent(),
    this.seq = const Value.absent(),
    this.opId = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.kind = const Value.absent(),
    this.payload = const Value.absent(),
    this.baseRevision = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.remote = const Value.absent(),
    this.baseDoc = const Value.absent(),
  });
  OutboxRowsCompanion.insert({
    required String workspaceId,
    this.seq = const Value.absent(),
    required String opId,
    required String entity,
    required String entityId,
    required int kind,
    required String payload,
    required int baseRevision,
    required DateTime createdAt,
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.remote = const Value.absent(),
    this.baseDoc = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       opId = Value(opId),
       entity = Value(entity),
       entityId = Value(entityId),
       kind = Value(kind),
       payload = Value(payload),
       baseRevision = Value(baseRevision),
       createdAt = Value(createdAt);
  static Insertable<OutboxRow> custom({
    Expression<String>? workspaceId,
    Expression<int>? seq,
    Expression<String>? opId,
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<int>? kind,
    Expression<String>? payload,
    Expression<int>? baseRevision,
    Expression<DateTime>? createdAt,
    Expression<int>? status,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? lastError,
    Expression<String>? remote,
    Expression<String>? baseDoc,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (seq != null) 'seq': seq,
      if (opId != null) 'op_id': opId,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (kind != null) 'kind': kind,
      if (payload != null) 'payload': payload,
      if (baseRevision != null) 'base_revision': baseRevision,
      if (createdAt != null) 'created_at': createdAt,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (remote != null) 'remote': remote,
      if (baseDoc != null) 'base_doc': baseDoc,
    });
  }

  OutboxRowsCompanion copyWith({
    Value<String>? workspaceId,
    Value<int>? seq,
    Value<String>? opId,
    Value<String>? entity,
    Value<String>? entityId,
    Value<int>? kind,
    Value<String>? payload,
    Value<int>? baseRevision,
    Value<DateTime>? createdAt,
    Value<int>? status,
    Value<int>? attempts,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastError,
    Value<String?>? remote,
    Value<String?>? baseDoc,
  }) {
    return OutboxRowsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      seq: seq ?? this.seq,
      opId: opId ?? this.opId,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      baseRevision: baseRevision ?? this.baseRevision,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastError: lastError ?? this.lastError,
      remote: remote ?? this.remote,
      baseDoc: baseDoc ?? this.baseDoc,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(kind.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (baseRevision.present) {
      map['base_revision'] = Variable<int>(baseRevision.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (remote.present) {
      map['remote'] = Variable<String>(remote.value);
    }
    if (baseDoc.present) {
      map['base_doc'] = Variable<String>(baseDoc.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRowsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('baseRevision: $baseRevision, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('remote: $remote, ')
          ..write('baseDoc: $baseDoc')
          ..write(')'))
        .toString();
  }
}

class $EventNoteRowsTable extends EventNoteRows
    with TableInfo<$EventNoteRowsTable, EventNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventNoteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceMsMeta = const VerificationMeta(
    'occurrenceMs',
  );
  @override
  late final GeneratedColumn<int> occurrenceMs = GeneratedColumn<int>(
    'occurrence_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(-1),
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [eventId, occurrenceMs, noteId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('occurrence_ms')) {
      context.handle(
        _occurrenceMsMeta,
        occurrenceMs.isAcceptableOrUnknown(
          data['occurrence_ms']!,
          _occurrenceMsMeta,
        ),
      );
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId, occurrenceMs};
  @override
  EventNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventNoteRow(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      occurrenceMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurrence_ms'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
    );
  }

  @override
  $EventNoteRowsTable createAlias(String alias) {
    return $EventNoteRowsTable(attachedDatabase, alias);
  }
}

class EventNoteRow extends DataClass implements Insertable<EventNoteRow> {
  final String eventId;
  final int occurrenceMs;
  final String noteId;
  const EventNoteRow({
    required this.eventId,
    required this.occurrenceMs,
    required this.noteId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['occurrence_ms'] = Variable<int>(occurrenceMs);
    map['note_id'] = Variable<String>(noteId);
    return map;
  }

  EventNoteRowsCompanion toCompanion(bool nullToAbsent) {
    return EventNoteRowsCompanion(
      eventId: Value(eventId),
      occurrenceMs: Value(occurrenceMs),
      noteId: Value(noteId),
    );
  }

  factory EventNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventNoteRow(
      eventId: serializer.fromJson<String>(json['eventId']),
      occurrenceMs: serializer.fromJson<int>(json['occurrenceMs']),
      noteId: serializer.fromJson<String>(json['noteId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'occurrenceMs': serializer.toJson<int>(occurrenceMs),
      'noteId': serializer.toJson<String>(noteId),
    };
  }

  EventNoteRow copyWith({String? eventId, int? occurrenceMs, String? noteId}) =>
      EventNoteRow(
        eventId: eventId ?? this.eventId,
        occurrenceMs: occurrenceMs ?? this.occurrenceMs,
        noteId: noteId ?? this.noteId,
      );
  EventNoteRow copyWithCompanion(EventNoteRowsCompanion data) {
    return EventNoteRow(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      occurrenceMs: data.occurrenceMs.present
          ? data.occurrenceMs.value
          : this.occurrenceMs,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventNoteRow(')
          ..write('eventId: $eventId, ')
          ..write('occurrenceMs: $occurrenceMs, ')
          ..write('noteId: $noteId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(eventId, occurrenceMs, noteId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventNoteRow &&
          other.eventId == this.eventId &&
          other.occurrenceMs == this.occurrenceMs &&
          other.noteId == this.noteId);
}

class EventNoteRowsCompanion extends UpdateCompanion<EventNoteRow> {
  final Value<String> eventId;
  final Value<int> occurrenceMs;
  final Value<String> noteId;
  final Value<int> rowid;
  const EventNoteRowsCompanion({
    this.eventId = const Value.absent(),
    this.occurrenceMs = const Value.absent(),
    this.noteId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventNoteRowsCompanion.insert({
    required String eventId,
    this.occurrenceMs = const Value.absent(),
    required String noteId,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       noteId = Value(noteId);
  static Insertable<EventNoteRow> custom({
    Expression<String>? eventId,
    Expression<int>? occurrenceMs,
    Expression<String>? noteId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (occurrenceMs != null) 'occurrence_ms': occurrenceMs,
      if (noteId != null) 'note_id': noteId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventNoteRowsCompanion copyWith({
    Value<String>? eventId,
    Value<int>? occurrenceMs,
    Value<String>? noteId,
    Value<int>? rowid,
  }) {
    return EventNoteRowsCompanion(
      eventId: eventId ?? this.eventId,
      occurrenceMs: occurrenceMs ?? this.occurrenceMs,
      noteId: noteId ?? this.noteId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (occurrenceMs.present) {
      map['occurrence_ms'] = Variable<int>(occurrenceMs.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventNoteRowsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('occurrenceMs: $occurrenceMs, ')
          ..write('noteId: $noteId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteAttachmentRowsTable extends NoteAttachmentRows
    with TableInfo<$NoteAttachmentRowsTable, NoteAttachmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteAttachmentRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id) ON DELETE CASCADE',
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
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _addedByMeta = const VerificationMeta(
    'addedBy',
  );
  @override
  late final GeneratedColumn<String> addedBy = GeneratedColumn<String>(
    'added_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    noteId,
    name,
    sizeBytes,
    localPath,
    status,
    addedBy,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteAttachmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('added_by')) {
      context.handle(
        _addedByMeta,
        addedBy.isAcceptableOrUnknown(data['added_by']!, _addedByMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteAttachmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteAttachmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      addedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}added_by'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $NoteAttachmentRowsTable createAlias(String alias) {
    return $NoteAttachmentRowsTable(attachedDatabase, alias);
  }
}

class NoteAttachmentRow extends DataClass
    implements Insertable<NoteAttachmentRow> {
  final String id;
  final String noteId;
  final String name;
  final int sizeBytes;
  final String localPath;
  final int status;
  final String addedBy;
  final DateTime addedAt;
  const NoteAttachmentRow({
    required this.id,
    required this.noteId,
    required this.name,
    required this.sizeBytes,
    required this.localPath,
    required this.status,
    required this.addedBy,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['note_id'] = Variable<String>(noteId);
    map['name'] = Variable<String>(name);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['local_path'] = Variable<String>(localPath);
    map['status'] = Variable<int>(status);
    map['added_by'] = Variable<String>(addedBy);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  NoteAttachmentRowsCompanion toCompanion(bool nullToAbsent) {
    return NoteAttachmentRowsCompanion(
      id: Value(id),
      noteId: Value(noteId),
      name: Value(name),
      sizeBytes: Value(sizeBytes),
      localPath: Value(localPath),
      status: Value(status),
      addedBy: Value(addedBy),
      addedAt: Value(addedAt),
    );
  }

  factory NoteAttachmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteAttachmentRow(
      id: serializer.fromJson<String>(json['id']),
      noteId: serializer.fromJson<String>(json['noteId']),
      name: serializer.fromJson<String>(json['name']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      localPath: serializer.fromJson<String>(json['localPath']),
      status: serializer.fromJson<int>(json['status']),
      addedBy: serializer.fromJson<String>(json['addedBy']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'noteId': serializer.toJson<String>(noteId),
      'name': serializer.toJson<String>(name),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'localPath': serializer.toJson<String>(localPath),
      'status': serializer.toJson<int>(status),
      'addedBy': serializer.toJson<String>(addedBy),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  NoteAttachmentRow copyWith({
    String? id,
    String? noteId,
    String? name,
    int? sizeBytes,
    String? localPath,
    int? status,
    String? addedBy,
    DateTime? addedAt,
  }) => NoteAttachmentRow(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    name: name ?? this.name,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    localPath: localPath ?? this.localPath,
    status: status ?? this.status,
    addedBy: addedBy ?? this.addedBy,
    addedAt: addedAt ?? this.addedAt,
  );
  NoteAttachmentRow copyWithCompanion(NoteAttachmentRowsCompanion data) {
    return NoteAttachmentRow(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      name: data.name.present ? data.name.value : this.name,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      status: data.status.present ? data.status.value : this.status,
      addedBy: data.addedBy.present ? data.addedBy.value : this.addedBy,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteAttachmentRow(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('name: $name, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('localPath: $localPath, ')
          ..write('status: $status, ')
          ..write('addedBy: $addedBy, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    noteId,
    name,
    sizeBytes,
    localPath,
    status,
    addedBy,
    addedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteAttachmentRow &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.name == this.name &&
          other.sizeBytes == this.sizeBytes &&
          other.localPath == this.localPath &&
          other.status == this.status &&
          other.addedBy == this.addedBy &&
          other.addedAt == this.addedAt);
}

class NoteAttachmentRowsCompanion extends UpdateCompanion<NoteAttachmentRow> {
  final Value<String> id;
  final Value<String> noteId;
  final Value<String> name;
  final Value<int> sizeBytes;
  final Value<String> localPath;
  final Value<int> status;
  final Value<String> addedBy;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const NoteAttachmentRowsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.name = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.localPath = const Value.absent(),
    this.status = const Value.absent(),
    this.addedBy = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteAttachmentRowsCompanion.insert({
    required String id,
    required String noteId,
    required String name,
    required int sizeBytes,
    this.localPath = const Value.absent(),
    this.status = const Value.absent(),
    this.addedBy = const Value.absent(),
    required DateTime addedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       noteId = Value(noteId),
       name = Value(name),
       sizeBytes = Value(sizeBytes),
       addedAt = Value(addedAt);
  static Insertable<NoteAttachmentRow> custom({
    Expression<String>? id,
    Expression<String>? noteId,
    Expression<String>? name,
    Expression<int>? sizeBytes,
    Expression<String>? localPath,
    Expression<int>? status,
    Expression<String>? addedBy,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (name != null) 'name': name,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (localPath != null) 'local_path': localPath,
      if (status != null) 'status': status,
      if (addedBy != null) 'added_by': addedBy,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteAttachmentRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? noteId,
    Value<String>? name,
    Value<int>? sizeBytes,
    Value<String>? localPath,
    Value<int>? status,
    Value<String>? addedBy,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return NoteAttachmentRowsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      name: name ?? this.name,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      localPath: localPath ?? this.localPath,
      status: status ?? this.status,
      addedBy: addedBy ?? this.addedBy,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (addedBy.present) {
      map['added_by'] = Variable<String>(addedBy.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteAttachmentRowsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('name: $name, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('localPath: $localPath, ')
          ..write('status: $status, ')
          ..write('addedBy: $addedBy, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncCursorRowsTable extends SyncCursorRows
    with TableInfo<$SyncCursorRowsTable, SyncCursorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCursorRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUsMeta = const VerificationMeta(
    'updatedAtUs',
  );
  @override
  late final GeneratedColumn<int> updatedAtUs = GeneratedColumn<int>(
    'updated_at_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _docIdMeta = const VerificationMeta('docId');
  @override
  late final GeneratedColumn<String> docId = GeneratedColumn<String>(
    'doc_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workspaceId,
    entity,
    updatedAtUs,
    docId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_cursors';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncCursorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('updated_at_us')) {
      context.handle(
        _updatedAtUsMeta,
        updatedAtUs.isAcceptableOrUnknown(
          data['updated_at_us']!,
          _updatedAtUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUsMeta);
    }
    if (data.containsKey('doc_id')) {
      context.handle(
        _docIdMeta,
        docId.isAcceptableOrUnknown(data['doc_id']!, _docIdMeta),
      );
    } else if (isInserting) {
      context.missing(_docIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, entity};
  @override
  SyncCursorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCursorRow(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      updatedAtUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_us'],
      )!,
      docId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doc_id'],
      )!,
    );
  }

  @override
  $SyncCursorRowsTable createAlias(String alias) {
    return $SyncCursorRowsTable(attachedDatabase, alias);
  }
}

class SyncCursorRow extends DataClass implements Insertable<SyncCursorRow> {
  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  final String workspaceId;
  final String entity;
  final int updatedAtUs;
  final String docId;
  const SyncCursorRow({
    required this.workspaceId,
    required this.entity,
    required this.updatedAtUs,
    required this.docId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['entity'] = Variable<String>(entity);
    map['updated_at_us'] = Variable<int>(updatedAtUs);
    map['doc_id'] = Variable<String>(docId);
    return map;
  }

  SyncCursorRowsCompanion toCompanion(bool nullToAbsent) {
    return SyncCursorRowsCompanion(
      workspaceId: Value(workspaceId),
      entity: Value(entity),
      updatedAtUs: Value(updatedAtUs),
      docId: Value(docId),
    );
  }

  factory SyncCursorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCursorRow(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      entity: serializer.fromJson<String>(json['entity']),
      updatedAtUs: serializer.fromJson<int>(json['updatedAtUs']),
      docId: serializer.fromJson<String>(json['docId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'entity': serializer.toJson<String>(entity),
      'updatedAtUs': serializer.toJson<int>(updatedAtUs),
      'docId': serializer.toJson<String>(docId),
    };
  }

  SyncCursorRow copyWith({
    String? workspaceId,
    String? entity,
    int? updatedAtUs,
    String? docId,
  }) => SyncCursorRow(
    workspaceId: workspaceId ?? this.workspaceId,
    entity: entity ?? this.entity,
    updatedAtUs: updatedAtUs ?? this.updatedAtUs,
    docId: docId ?? this.docId,
  );
  SyncCursorRow copyWithCompanion(SyncCursorRowsCompanion data) {
    return SyncCursorRow(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      entity: data.entity.present ? data.entity.value : this.entity,
      updatedAtUs: data.updatedAtUs.present
          ? data.updatedAtUs.value
          : this.updatedAtUs,
      docId: data.docId.present ? data.docId.value : this.docId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorRow(')
          ..write('workspaceId: $workspaceId, ')
          ..write('entity: $entity, ')
          ..write('updatedAtUs: $updatedAtUs, ')
          ..write('docId: $docId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workspaceId, entity, updatedAtUs, docId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCursorRow &&
          other.workspaceId == this.workspaceId &&
          other.entity == this.entity &&
          other.updatedAtUs == this.updatedAtUs &&
          other.docId == this.docId);
}

class SyncCursorRowsCompanion extends UpdateCompanion<SyncCursorRow> {
  final Value<String> workspaceId;
  final Value<String> entity;
  final Value<int> updatedAtUs;
  final Value<String> docId;
  final Value<int> rowid;
  const SyncCursorRowsCompanion({
    this.workspaceId = const Value.absent(),
    this.entity = const Value.absent(),
    this.updatedAtUs = const Value.absent(),
    this.docId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCursorRowsCompanion.insert({
    required String workspaceId,
    required String entity,
    required int updatedAtUs,
    required String docId,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       entity = Value(entity),
       updatedAtUs = Value(updatedAtUs),
       docId = Value(docId);
  static Insertable<SyncCursorRow> custom({
    Expression<String>? workspaceId,
    Expression<String>? entity,
    Expression<int>? updatedAtUs,
    Expression<String>? docId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (entity != null) 'entity': entity,
      if (updatedAtUs != null) 'updated_at_us': updatedAtUs,
      if (docId != null) 'doc_id': docId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCursorRowsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? entity,
    Value<int>? updatedAtUs,
    Value<String>? docId,
    Value<int>? rowid,
  }) {
    return SyncCursorRowsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      entity: entity ?? this.entity,
      updatedAtUs: updatedAtUs ?? this.updatedAtUs,
      docId: docId ?? this.docId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (updatedAtUs.present) {
      map['updated_at_us'] = Variable<int>(updatedAtUs.value);
    }
    if (docId.present) {
      map['doc_id'] = Variable<String>(docId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorRowsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('entity: $entity, ')
          ..write('updatedAtUs: $updatedAtUs, ')
          ..write('docId: $docId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncDeferredRowsTable extends SyncDeferredRows
    with TableInfo<$SyncDeferredRowsTable, SyncDeferredRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncDeferredRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _docIdMeta = const VerificationMeta('docId');
  @override
  late final GeneratedColumn<String> docId = GeneratedColumn<String>(
    'doc_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [workspaceId, entity, docId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_deferred';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncDeferredRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('doc_id')) {
      context.handle(
        _docIdMeta,
        docId.isAcceptableOrUnknown(data['doc_id']!, _docIdMeta),
      );
    } else if (isInserting) {
      context.missing(_docIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, entity, docId};
  @override
  SyncDeferredRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncDeferredRow(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      docId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doc_id'],
      )!,
    );
  }

  @override
  $SyncDeferredRowsTable createAlias(String alias) {
    return $SyncDeferredRowsTable(attachedDatabase, alias);
  }
}

class SyncDeferredRow extends DataClass implements Insertable<SyncDeferredRow> {
  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  final String workspaceId;
  final String entity;
  final String docId;
  const SyncDeferredRow({
    required this.workspaceId,
    required this.entity,
    required this.docId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['entity'] = Variable<String>(entity);
    map['doc_id'] = Variable<String>(docId);
    return map;
  }

  SyncDeferredRowsCompanion toCompanion(bool nullToAbsent) {
    return SyncDeferredRowsCompanion(
      workspaceId: Value(workspaceId),
      entity: Value(entity),
      docId: Value(docId),
    );
  }

  factory SyncDeferredRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncDeferredRow(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      entity: serializer.fromJson<String>(json['entity']),
      docId: serializer.fromJson<String>(json['docId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'entity': serializer.toJson<String>(entity),
      'docId': serializer.toJson<String>(docId),
    };
  }

  SyncDeferredRow copyWith({
    String? workspaceId,
    String? entity,
    String? docId,
  }) => SyncDeferredRow(
    workspaceId: workspaceId ?? this.workspaceId,
    entity: entity ?? this.entity,
    docId: docId ?? this.docId,
  );
  SyncDeferredRow copyWithCompanion(SyncDeferredRowsCompanion data) {
    return SyncDeferredRow(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      entity: data.entity.present ? data.entity.value : this.entity,
      docId: data.docId.present ? data.docId.value : this.docId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncDeferredRow(')
          ..write('workspaceId: $workspaceId, ')
          ..write('entity: $entity, ')
          ..write('docId: $docId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workspaceId, entity, docId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncDeferredRow &&
          other.workspaceId == this.workspaceId &&
          other.entity == this.entity &&
          other.docId == this.docId);
}

class SyncDeferredRowsCompanion extends UpdateCompanion<SyncDeferredRow> {
  final Value<String> workspaceId;
  final Value<String> entity;
  final Value<String> docId;
  final Value<int> rowid;
  const SyncDeferredRowsCompanion({
    this.workspaceId = const Value.absent(),
    this.entity = const Value.absent(),
    this.docId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncDeferredRowsCompanion.insert({
    required String workspaceId,
    required String entity,
    required String docId,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       entity = Value(entity),
       docId = Value(docId);
  static Insertable<SyncDeferredRow> custom({
    Expression<String>? workspaceId,
    Expression<String>? entity,
    Expression<String>? docId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (entity != null) 'entity': entity,
      if (docId != null) 'doc_id': docId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncDeferredRowsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? entity,
    Value<String>? docId,
    Value<int>? rowid,
  }) {
    return SyncDeferredRowsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      entity: entity ?? this.entity,
      docId: docId ?? this.docId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (docId.present) {
      map['doc_id'] = Variable<String>(docId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncDeferredRowsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('entity: $entity, ')
          ..write('docId: $docId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncLogRowsTable extends SyncLogRows
    with TableInfo<$SyncLogRowsTable, SyncLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLogRowsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _atUsMeta = const VerificationMeta('atUs');
  @override
  late final GeneratedColumn<int> atUs = GeneratedColumn<int>(
    'at_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    atUs,
    kind,
    entity,
    entityId,
    detail,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at_us')) {
      context.handle(
        _atUsMeta,
        atUs.isAcceptableOrUnknown(data['at_us']!, _atUsMeta),
      );
    } else if (isInserting) {
      context.missing(_atUsMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      atUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_us'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
    );
  }

  @override
  $SyncLogRowsTable createAlias(String alias) {
    return $SyncLogRowsTable(attachedDatabase, alias);
  }
}

class SyncLogRow extends DataClass implements Insertable<SyncLogRow> {
  final int id;
  final int atUs;
  final String kind;
  final String entity;
  final String entityId;
  final String detail;
  const SyncLogRow({
    required this.id,
    required this.atUs,
    required this.kind,
    required this.entity,
    required this.entityId,
    required this.detail,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at_us'] = Variable<int>(atUs);
    map['kind'] = Variable<String>(kind);
    map['entity'] = Variable<String>(entity);
    map['entity_id'] = Variable<String>(entityId);
    map['detail'] = Variable<String>(detail);
    return map;
  }

  SyncLogRowsCompanion toCompanion(bool nullToAbsent) {
    return SyncLogRowsCompanion(
      id: Value(id),
      atUs: Value(atUs),
      kind: Value(kind),
      entity: Value(entity),
      entityId: Value(entityId),
      detail: Value(detail),
    );
  }

  factory SyncLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLogRow(
      id: serializer.fromJson<int>(json['id']),
      atUs: serializer.fromJson<int>(json['atUs']),
      kind: serializer.fromJson<String>(json['kind']),
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String>(json['entityId']),
      detail: serializer.fromJson<String>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'atUs': serializer.toJson<int>(atUs),
      'kind': serializer.toJson<String>(kind),
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String>(entityId),
      'detail': serializer.toJson<String>(detail),
    };
  }

  SyncLogRow copyWith({
    int? id,
    int? atUs,
    String? kind,
    String? entity,
    String? entityId,
    String? detail,
  }) => SyncLogRow(
    id: id ?? this.id,
    atUs: atUs ?? this.atUs,
    kind: kind ?? this.kind,
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    detail: detail ?? this.detail,
  );
  SyncLogRow copyWithCompanion(SyncLogRowsCompanion data) {
    return SyncLogRow(
      id: data.id.present ? data.id.value : this.id,
      atUs: data.atUs.present ? data.atUs.value : this.atUs,
      kind: data.kind.present ? data.kind.value : this.kind,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogRow(')
          ..write('id: $id, ')
          ..write('atUs: $atUs, ')
          ..write('kind: $kind, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, atUs, kind, entity, entityId, detail);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLogRow &&
          other.id == this.id &&
          other.atUs == this.atUs &&
          other.kind == this.kind &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.detail == this.detail);
}

class SyncLogRowsCompanion extends UpdateCompanion<SyncLogRow> {
  final Value<int> id;
  final Value<int> atUs;
  final Value<String> kind;
  final Value<String> entity;
  final Value<String> entityId;
  final Value<String> detail;
  const SyncLogRowsCompanion({
    this.id = const Value.absent(),
    this.atUs = const Value.absent(),
    this.kind = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.detail = const Value.absent(),
  });
  SyncLogRowsCompanion.insert({
    this.id = const Value.absent(),
    required int atUs,
    required String kind,
    required String entity,
    required String entityId,
    this.detail = const Value.absent(),
  }) : atUs = Value(atUs),
       kind = Value(kind),
       entity = Value(entity),
       entityId = Value(entityId);
  static Insertable<SyncLogRow> custom({
    Expression<int>? id,
    Expression<int>? atUs,
    Expression<String>? kind,
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<String>? detail,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (atUs != null) 'at_us': atUs,
      if (kind != null) 'kind': kind,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (detail != null) 'detail': detail,
    });
  }

  SyncLogRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? atUs,
    Value<String>? kind,
    Value<String>? entity,
    Value<String>? entityId,
    Value<String>? detail,
  }) {
    return SyncLogRowsCompanion(
      id: id ?? this.id,
      atUs: atUs ?? this.atUs,
      kind: kind ?? this.kind,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      detail: detail ?? this.detail,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (atUs.present) {
      map['at_us'] = Variable<int>(atUs.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogRowsCompanion(')
          ..write('id: $id, ')
          ..write('atUs: $atUs, ')
          ..write('kind: $kind, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }
}

class $CommentCacheRowsTable extends CommentCacheRows
    with TableInfo<$CommentCacheRowsTable, CommentCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommentCacheRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commentIdMeta = const VerificationMeta(
    'commentId',
  );
  @override
  late final GeneratedColumn<String> commentId = GeneratedColumn<String>(
    'comment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [workspaceId, noteId, commentId, data];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comment_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommentCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('comment_id')) {
      context.handle(
        _commentIdMeta,
        commentId.isAcceptableOrUnknown(data['comment_id']!, _commentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_commentIdMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workspaceId, noteId, commentId};
  @override
  CommentCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommentCacheRow(
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      commentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment_id'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
    );
  }

  @override
  $CommentCacheRowsTable createAlias(String alias) {
    return $CommentCacheRowsTable(attachedDatabase, alias);
  }
}

class CommentCacheRow extends DataClass implements Insertable<CommentCacheRow> {
  final String workspaceId;
  final String noteId;
  final String commentId;

  /// Tài liệu dạng JSON; giờ lưu chuỗi ISO 8601 UTC.
  final String data;
  const CommentCacheRow({
    required this.workspaceId,
    required this.noteId,
    required this.commentId,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workspace_id'] = Variable<String>(workspaceId);
    map['note_id'] = Variable<String>(noteId);
    map['comment_id'] = Variable<String>(commentId);
    map['data'] = Variable<String>(data);
    return map;
  }

  CommentCacheRowsCompanion toCompanion(bool nullToAbsent) {
    return CommentCacheRowsCompanion(
      workspaceId: Value(workspaceId),
      noteId: Value(noteId),
      commentId: Value(commentId),
      data: Value(data),
    );
  }

  factory CommentCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommentCacheRow(
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      noteId: serializer.fromJson<String>(json['noteId']),
      commentId: serializer.fromJson<String>(json['commentId']),
      data: serializer.fromJson<String>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workspaceId': serializer.toJson<String>(workspaceId),
      'noteId': serializer.toJson<String>(noteId),
      'commentId': serializer.toJson<String>(commentId),
      'data': serializer.toJson<String>(data),
    };
  }

  CommentCacheRow copyWith({
    String? workspaceId,
    String? noteId,
    String? commentId,
    String? data,
  }) => CommentCacheRow(
    workspaceId: workspaceId ?? this.workspaceId,
    noteId: noteId ?? this.noteId,
    commentId: commentId ?? this.commentId,
    data: data ?? this.data,
  );
  CommentCacheRow copyWithCompanion(CommentCacheRowsCompanion data) {
    return CommentCacheRow(
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      commentId: data.commentId.present ? data.commentId.value : this.commentId,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommentCacheRow(')
          ..write('workspaceId: $workspaceId, ')
          ..write('noteId: $noteId, ')
          ..write('commentId: $commentId, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workspaceId, noteId, commentId, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommentCacheRow &&
          other.workspaceId == this.workspaceId &&
          other.noteId == this.noteId &&
          other.commentId == this.commentId &&
          other.data == this.data);
}

class CommentCacheRowsCompanion extends UpdateCompanion<CommentCacheRow> {
  final Value<String> workspaceId;
  final Value<String> noteId;
  final Value<String> commentId;
  final Value<String> data;
  final Value<int> rowid;
  const CommentCacheRowsCompanion({
    this.workspaceId = const Value.absent(),
    this.noteId = const Value.absent(),
    this.commentId = const Value.absent(),
    this.data = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommentCacheRowsCompanion.insert({
    required String workspaceId,
    required String noteId,
    required String commentId,
    required String data,
    this.rowid = const Value.absent(),
  }) : workspaceId = Value(workspaceId),
       noteId = Value(noteId),
       commentId = Value(commentId),
       data = Value(data);
  static Insertable<CommentCacheRow> custom({
    Expression<String>? workspaceId,
    Expression<String>? noteId,
    Expression<String>? commentId,
    Expression<String>? data,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (noteId != null) 'note_id': noteId,
      if (commentId != null) 'comment_id': commentId,
      if (data != null) 'data': data,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommentCacheRowsCompanion copyWith({
    Value<String>? workspaceId,
    Value<String>? noteId,
    Value<String>? commentId,
    Value<String>? data,
    Value<int>? rowid,
  }) {
    return CommentCacheRowsCompanion(
      workspaceId: workspaceId ?? this.workspaceId,
      noteId: noteId ?? this.noteId,
      commentId: commentId ?? this.commentId,
      data: data ?? this.data,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (commentId.present) {
      map['comment_id'] = Variable<String>(commentId.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentCacheRowsCompanion(')
          ..write('workspaceId: $workspaceId, ')
          ..write('noteId: $noteId, ')
          ..write('commentId: $commentId, ')
          ..write('data: $data, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FolderRowsTable folderRows = $FolderRowsTable(this);
  late final $TagRowsTable tagRows = $TagRowsTable(this);
  late final $NoteRowsTable noteRows = $NoteRowsTable(this);
  late final $NoteBlockRowsTable noteBlockRows = $NoteBlockRowsTable(this);
  late final $NoteTagRowsTable noteTagRows = $NoteTagRowsTable(this);
  late final $TemplateRowsTable templateRows = $TemplateRowsTable(this);
  late final $EventRowsTable eventRows = $EventRowsTable(this);
  late final $TaskRowsTable taskRows = $TaskRowsTable(this);
  late final $MemberRowsTable memberRows = $MemberRowsTable(this);
  late final $OutboxRowsTable outboxRows = $OutboxRowsTable(this);
  late final $EventNoteRowsTable eventNoteRows = $EventNoteRowsTable(this);
  late final $NoteAttachmentRowsTable noteAttachmentRows =
      $NoteAttachmentRowsTable(this);
  late final $SyncCursorRowsTable syncCursorRows = $SyncCursorRowsTable(this);
  late final $SyncDeferredRowsTable syncDeferredRows = $SyncDeferredRowsTable(
    this,
  );
  late final $SyncLogRowsTable syncLogRows = $SyncLogRowsTable(this);
  late final $CommentCacheRowsTable commentCacheRows = $CommentCacheRowsTable(
    this,
  );
  late final Index idxNotesFolder = Index(
    'idx_notes_folder',
    'CREATE INDEX idx_notes_folder ON notes (folder_id)',
  );
  late final Index idxNotesDeletedAt = Index(
    'idx_notes_deleted_at',
    'CREATE INDEX idx_notes_deleted_at ON notes (deleted_at)',
  );
  late final Index idxNoteTagsTag = Index(
    'idx_note_tags_tag',
    'CREATE INDEX idx_note_tags_tag ON note_tags (tag_id)',
  );
  late final Index idxEventsStartUtc = Index(
    'idx_events_start_utc',
    'CREATE INDEX idx_events_start_utc ON events (start_utc)',
  );
  late final Index idxEventsStartDate = Index(
    'idx_events_start_date',
    'CREATE INDEX idx_events_start_date ON events (start_date)',
  );
  late final Index idxTasksDueUtc = Index(
    'idx_tasks_due_utc',
    'CREATE INDEX idx_tasks_due_utc ON tasks (due_utc)',
  );
  late final Index idxTasksDueDate = Index(
    'idx_tasks_due_date',
    'CREATE INDEX idx_tasks_due_date ON tasks (due_date)',
  );
  late final Index idxOutboxEntity = Index(
    'idx_outbox_entity',
    'CREATE INDEX idx_outbox_entity ON outbox (entity, entity_id, seq)',
  );
  late final Index idxNoteAttachmentsNote = Index(
    'idx_note_attachments_note',
    'CREATE INDEX idx_note_attachments_note ON note_attachments (note_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    folderRows,
    tagRows,
    noteRows,
    noteBlockRows,
    noteTagRows,
    templateRows,
    eventRows,
    taskRows,
    memberRows,
    outboxRows,
    eventNoteRows,
    noteAttachmentRows,
    syncCursorRows,
    syncDeferredRows,
    syncLogRows,
    commentCacheRows,
    idxNotesFolder,
    idxNotesDeletedAt,
    idxNoteTagsTag,
    idxEventsStartUtc,
    idxEventsStartDate,
    idxTasksDueUtc,
    idxTasksDueDate,
    idxOutboxEntity,
    idxNoteAttachmentsNote,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'folders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_blocks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_attachments', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$FolderRowsTableCreateCompanionBuilder = FolderRowsCompanion Function({
  required String workspaceId,
  required String id,
  required String name,
  Value<int> colorIndex,
  required int position,
  Value<int> rowid,
});
typedef $$FolderRowsTableUpdateCompanionBuilder = FolderRowsCompanion Function({
  Value<String> workspaceId,
  Value<String> id,
  Value<String> name,
  Value<int> colorIndex,
  Value<int> position,
  Value<int> rowid,
});

final class $$FolderRowsTableReferences
    extends BaseReferences<_$AppDatabase, $FolderRowsTable, FolderRow> {
  $$FolderRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NoteRowsTable, List<NoteRow>> _noteRowsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.noteRows,
    aliasName: 'folders__id__notes__folder_id',
  );

  $$NoteRowsTableProcessedTableManager get noteRowsRefs {
    final manager = $$NoteRowsTableTableManager(
      $_db,
      $_db.noteRows,
    ).filter((f) => f.folderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FolderRowsTableFilterComposer
    extends Composer<_$AppDatabase, $FolderRowsTable> {
  $$FolderRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> noteRowsRefs(
    Expression<bool> Function($$NoteRowsTableFilterComposer f) f,
  ) {
    final $$NoteRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteRows,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRowsTableFilterComposer(
            $db: $db,
            $table: $db.noteRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FolderRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $FolderRowsTable> {
  $$FolderRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FolderRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FolderRowsTable> {
  $$FolderRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  Expression<T> noteRowsRefs<T extends Object>(
    Expression<T> Function($$NoteRowsTableAnnotationComposer a) f,
  ) {
    final $$NoteRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteRows,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FolderRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FolderRowsTable,
          FolderRow,
          $$FolderRowsTableFilterComposer,
          $$FolderRowsTableOrderingComposer,
          $$FolderRowsTableAnnotationComposer,
          $$FolderRowsTableCreateCompanionBuilder,
          $$FolderRowsTableUpdateCompanionBuilder,
          (FolderRow, $$FolderRowsTableReferences),
          FolderRow,
          PrefetchHooks Function({bool noteRowsRefs})
        > {
  $$FolderRowsTableTableManager(_$AppDatabase db, $FolderRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FolderRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FolderRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FolderRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FolderRowsCompanion(
                workspaceId: workspaceId,
                id: id,
                name: name,
                colorIndex: colorIndex,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String id,
                required String name,
                Value<int> colorIndex = const Value.absent(),
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => FolderRowsCompanion.insert(
                workspaceId: workspaceId,
                id: id,
                name: name,
                colorIndex: colorIndex,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FolderRowsTable, FolderRow>(table),
                  $$FolderRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteRowsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (noteRowsRefs) db.noteRows],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (noteRowsRefs)
                    await $_getPrefetchedDataByColumns<
                      FolderRow,
                      $FolderRowsTable,
                      NoteRow,
                      $NoteRowsTable
                    >(
                      currentTable: table,
                      referencedTable: $$FolderRowsTableReferences
                          ._noteRowsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FolderRowsTableReferences(
                            db,
                            table,
                            p0,
                          ).noteRowsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'folder_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FolderRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FolderRowsTable,
      FolderRow,
      $$FolderRowsTableFilterComposer,
      $$FolderRowsTableOrderingComposer,
      $$FolderRowsTableAnnotationComposer,
      $$FolderRowsTableCreateCompanionBuilder,
      $$FolderRowsTableUpdateCompanionBuilder,
      (FolderRow, $$FolderRowsTableReferences),
      FolderRow,
      PrefetchHooks Function({bool noteRowsRefs})
    >;
typedef $$TagRowsTableCreateCompanionBuilder = TagRowsCompanion Function({
  required String workspaceId,
  required String id,
  required String name,
  Value<int> colorIndex,
  required int position,
  Value<int> rowid,
});
typedef $$TagRowsTableUpdateCompanionBuilder = TagRowsCompanion Function({
  Value<String> workspaceId,
  Value<String> id,
  Value<String> name,
  Value<int> colorIndex,
  Value<int> position,
  Value<int> rowid,
});

final class $$TagRowsTableReferences
    extends BaseReferences<_$AppDatabase, $TagRowsTable, TagRow> {
  $$TagRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NoteTagRowsTable, List<NoteTagRow>>
  _noteTagRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteTagRows,
    aliasName: 'tags__id__note_tags__tag_id',
  );

  $$NoteTagRowsTableProcessedTableManager get noteTagRowsRefs {
    final manager = $$NoteTagRowsTableTableManager(
      $_db,
      $_db.noteTagRows,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteTagRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagRowsTableFilterComposer
    extends Composer<_$AppDatabase, $TagRowsTable> {
  $$TagRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> noteTagRowsRefs(
    Expression<bool> Function($$NoteTagRowsTableFilterComposer f) f,
  ) {
    final $$NoteTagRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTagRows,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagRowsTableFilterComposer(
            $db: $db,
            $table: $db.noteTagRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $TagRowsTable> {
  $$TagRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagRowsTable> {
  $$TagRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  Expression<T> noteTagRowsRefs<T extends Object>(
    Expression<T> Function($$NoteTagRowsTableAnnotationComposer a) f,
  ) {
    final $$NoteTagRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTagRows,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteTagRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagRowsTable,
          TagRow,
          $$TagRowsTableFilterComposer,
          $$TagRowsTableOrderingComposer,
          $$TagRowsTableAnnotationComposer,
          $$TagRowsTableCreateCompanionBuilder,
          $$TagRowsTableUpdateCompanionBuilder,
          (TagRow, $$TagRowsTableReferences),
          TagRow,
          PrefetchHooks Function({bool noteTagRowsRefs})
        > {
  $$TagRowsTableTableManager(_$AppDatabase db, $TagRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagRowsCompanion(
                workspaceId: workspaceId,
                id: id,
                name: name,
                colorIndex: colorIndex,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String id,
                required String name,
                Value<int> colorIndex = const Value.absent(),
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => TagRowsCompanion.insert(
                workspaceId: workspaceId,
                id: id,
                name: name,
                colorIndex: colorIndex,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagRowsTable, TagRow>(table),
                  $$TagRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteTagRowsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (noteTagRowsRefs) db.noteTagRows],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (noteTagRowsRefs)
                    await $_getPrefetchedDataByColumns<
                      TagRow,
                      $TagRowsTable,
                      NoteTagRow,
                      $NoteTagRowsTable
                    >(
                      currentTable: table,
                      referencedTable: $$TagRowsTableReferences
                          ._noteTagRowsRefsTable(db),
                      managerFromTypedResult: (p0) => $$TagRowsTableReferences(
                        db,
                        table,
                        p0,
                      ).noteTagRowsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'tag_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TagRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagRowsTable,
      TagRow,
      $$TagRowsTableFilterComposer,
      $$TagRowsTableOrderingComposer,
      $$TagRowsTableAnnotationComposer,
      $$TagRowsTableCreateCompanionBuilder,
      $$TagRowsTableUpdateCompanionBuilder,
      (TagRow, $$TagRowsTableReferences),
      TagRow,
      PrefetchHooks Function({bool noteTagRowsRefs})
    >;
typedef $$NoteRowsTableCreateCompanionBuilder = NoteRowsCompanion Function({
  required String workspaceId,
  required String id,
  required String title,
  Value<String?> folderId,
  Value<bool> pinned,
  Value<int> colorIndex,
  Value<String> icon,
  Value<String> authorId,
  Value<int> revision,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> deletedBy,
  Value<int> rowid,
});
typedef $$NoteRowsTableUpdateCompanionBuilder = NoteRowsCompanion Function({
  Value<String> workspaceId,
  Value<String> id,
  Value<String> title,
  Value<String?> folderId,
  Value<bool> pinned,
  Value<int> colorIndex,
  Value<String> icon,
  Value<String> authorId,
  Value<int> revision,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> deletedBy,
  Value<int> rowid,
});

final class $$NoteRowsTableReferences
    extends BaseReferences<_$AppDatabase, $NoteRowsTable, NoteRow> {
  $$NoteRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FolderRowsTable _folderIdTable(_$AppDatabase db) =>
      db.folderRows.createAlias('notes__folder_id__folders__id');

  $$FolderRowsTableProcessedTableManager? get folderId {
    final $_column = $_itemColumn<String>('folder_id');
    if ($_column == null) return null;
    final manager = $$FolderRowsTableTableManager(
      $_db,
      $_db.folderRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_folderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$NoteBlockRowsTable, List<NoteBlockRow>>
  _noteBlockRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteBlockRows,
    aliasName: 'notes__id__note_blocks__note_id',
  );

  $$NoteBlockRowsTableProcessedTableManager get noteBlockRowsRefs {
    final manager = $$NoteBlockRowsTableTableManager(
      $_db,
      $_db.noteBlockRows,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteBlockRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NoteTagRowsTable, List<NoteTagRow>>
  _noteTagRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteTagRows,
    aliasName: 'notes__id__note_tags__note_id',
  );

  $$NoteTagRowsTableProcessedTableManager get noteTagRowsRefs {
    final manager = $$NoteTagRowsTableTableManager(
      $_db,
      $_db.noteTagRows,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteTagRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NoteAttachmentRowsTable, List<NoteAttachmentRow>>
  _noteAttachmentRowsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.noteAttachmentRows,
        aliasName: 'notes__id__note_attachments__note_id',
      );

  $$NoteAttachmentRowsTableProcessedTableManager get noteAttachmentRowsRefs {
    final manager = $$NoteAttachmentRowsTableTableManager(
      $_db,
      $_db.noteAttachmentRows,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _noteAttachmentRowsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NoteRowsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteRowsTable> {
  $$NoteRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedBy => $composableBuilder(
    column: $table.deletedBy,
    builder: (column) => ColumnFilters(column),
  );

  $$FolderRowsTableFilterComposer get folderId {
    final $$FolderRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.folderRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderRowsTableFilterComposer(
            $db: $db,
            $table: $db.folderRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> noteBlockRowsRefs(
    Expression<bool> Function($$NoteBlockRowsTableFilterComposer f) f,
  ) {
    final $$NoteBlockRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteBlockRows,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteBlockRowsTableFilterComposer(
            $db: $db,
            $table: $db.noteBlockRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> noteTagRowsRefs(
    Expression<bool> Function($$NoteTagRowsTableFilterComposer f) f,
  ) {
    final $$NoteTagRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTagRows,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagRowsTableFilterComposer(
            $db: $db,
            $table: $db.noteTagRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> noteAttachmentRowsRefs(
    Expression<bool> Function($$NoteAttachmentRowsTableFilterComposer f) f,
  ) {
    final $$NoteAttachmentRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteAttachmentRows,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteAttachmentRowsTableFilterComposer(
            $db: $db,
            $table: $db.noteAttachmentRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NoteRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteRowsTable> {
  $$NoteRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedBy => $composableBuilder(
    column: $table.deletedBy,
    builder: (column) => ColumnOrderings(column),
  );

  $$FolderRowsTableOrderingComposer get folderId {
    final $$FolderRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.folderRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderRowsTableOrderingComposer(
            $db: $db,
            $table: $db.folderRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteRowsTable> {
  $$NoteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedBy =>
      $composableBuilder(column: $table.deletedBy, builder: (column) => column);

  $$FolderRowsTableAnnotationComposer get folderId {
    final $$FolderRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.folderRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FolderRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.folderRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> noteBlockRowsRefs<T extends Object>(
    Expression<T> Function($$NoteBlockRowsTableAnnotationComposer a) f,
  ) {
    final $$NoteBlockRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteBlockRows,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteBlockRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteBlockRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> noteTagRowsRefs<T extends Object>(
    Expression<T> Function($$NoteTagRowsTableAnnotationComposer a) f,
  ) {
    final $$NoteTagRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTagRows,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteTagRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> noteAttachmentRowsRefs<T extends Object>(
    Expression<T> Function($$NoteAttachmentRowsTableAnnotationComposer a) f,
  ) {
    final $$NoteAttachmentRowsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.noteAttachmentRows,
          getReferencedColumn: (t) => t.noteId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NoteAttachmentRowsTableAnnotationComposer(
                $db: $db,
                $table: $db.noteAttachmentRows,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$NoteRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteRowsTable,
          NoteRow,
          $$NoteRowsTableFilterComposer,
          $$NoteRowsTableOrderingComposer,
          $$NoteRowsTableAnnotationComposer,
          $$NoteRowsTableCreateCompanionBuilder,
          $$NoteRowsTableUpdateCompanionBuilder,
          (NoteRow, $$NoteRowsTableReferences),
          NoteRow,
          PrefetchHooks Function({
            bool folderId,
            bool noteBlockRowsRefs,
            bool noteTagRowsRefs,
            bool noteAttachmentRowsRefs,
          })
        > {
  $$NoteRowsTableTableManager(_$AppDatabase db, $NoteRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> deletedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteRowsCompanion(
                workspaceId: workspaceId,
                id: id,
                title: title,
                folderId: folderId,
                pinned: pinned,
                colorIndex: colorIndex,
                icon: icon,
                authorId: authorId,
                revision: revision,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deletedBy: deletedBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String id,
                required String title,
                Value<String?> folderId = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<int> revision = const Value.absent(),
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> deletedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteRowsCompanion.insert(
                workspaceId: workspaceId,
                id: id,
                title: title,
                folderId: folderId,
                pinned: pinned,
                colorIndex: colorIndex,
                icon: icon,
                authorId: authorId,
                revision: revision,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deletedBy: deletedBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteRowsTable, NoteRow>(table),
                  $$NoteRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                folderId = false,
                noteBlockRowsRefs = false,
                noteTagRowsRefs = false,
                noteAttachmentRowsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (noteBlockRowsRefs) db.noteBlockRows,
                    if (noteTagRowsRefs) db.noteTagRows,
                    if (noteAttachmentRowsRefs) db.noteAttachmentRows,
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
                        if (folderId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.folderId,
                            referencedTable: $$NoteRowsTableReferences
                                ._folderIdTable(db),
                            referencedColumn: $$NoteRowsTableReferences
                                ._folderIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (noteBlockRowsRefs)
                        await $_getPrefetchedDataByColumns<
                          NoteRow,
                          $NoteRowsTable,
                          NoteBlockRow,
                          $NoteBlockRowsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NoteRowsTableReferences
                              ._noteBlockRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NoteRowsTableReferences(
                                db,
                                table,
                                p0,
                              ).noteBlockRowsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                      if (noteTagRowsRefs)
                        await $_getPrefetchedDataByColumns<
                          NoteRow,
                          $NoteRowsTable,
                          NoteTagRow,
                          $NoteTagRowsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NoteRowsTableReferences
                              ._noteTagRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NoteRowsTableReferences(
                                db,
                                table,
                                p0,
                              ).noteTagRowsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                      if (noteAttachmentRowsRefs)
                        await $_getPrefetchedDataByColumns<
                          NoteRow,
                          $NoteRowsTable,
                          NoteAttachmentRow,
                          $NoteAttachmentRowsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NoteRowsTableReferences
                              ._noteAttachmentRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NoteRowsTableReferences(
                                db,
                                table,
                                p0,
                              ).noteAttachmentRowsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$NoteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteRowsTable,
      NoteRow,
      $$NoteRowsTableFilterComposer,
      $$NoteRowsTableOrderingComposer,
      $$NoteRowsTableAnnotationComposer,
      $$NoteRowsTableCreateCompanionBuilder,
      $$NoteRowsTableUpdateCompanionBuilder,
      (NoteRow, $$NoteRowsTableReferences),
      NoteRow,
      PrefetchHooks Function({
        bool folderId,
        bool noteBlockRowsRefs,
        bool noteTagRowsRefs,
        bool noteAttachmentRowsRefs,
      })
    >;
typedef $$NoteBlockRowsTableCreateCompanionBuilder =
    NoteBlockRowsCompanion Function({
      required String noteId,
      required int position,
      required String blockId,
      required int kind,
      Value<String> body,
      Value<bool> done,
      Value<int> highlight,
      Value<String> spans,
      Value<int> rowid,
    });
typedef $$NoteBlockRowsTableUpdateCompanionBuilder =
    NoteBlockRowsCompanion Function({
      Value<String> noteId,
      Value<int> position,
      Value<String> blockId,
      Value<int> kind,
      Value<String> body,
      Value<bool> done,
      Value<int> highlight,
      Value<String> spans,
      Value<int> rowid,
    });

final class $$NoteBlockRowsTableReferences
    extends BaseReferences<_$AppDatabase, $NoteBlockRowsTable, NoteBlockRow> {
  $$NoteBlockRowsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $NoteRowsTable _noteIdTable(_$AppDatabase db) =>
      db.noteRows.createAlias('note_blocks__note_id__notes__id');

  $$NoteRowsTableProcessedTableManager get noteId {
    final $_column = $_itemColumn<String>('note_id')!;

    final manager = $$NoteRowsTableTableManager(
      $_db,
      $_db.noteRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoteBlockRowsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteBlockRowsTable> {
  $$NoteBlockRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blockId => $composableBuilder(
    column: $table.blockId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get highlight => $composableBuilder(
    column: $table.highlight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spans => $composableBuilder(
    column: $table.spans,
    builder: (column) => ColumnFilters(column),
  );

  $$NoteRowsTableFilterComposer get noteId {
    final $$NoteRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.noteRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRowsTableFilterComposer(
            $db: $db,
            $table: $db.noteRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteBlockRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteBlockRowsTable> {
  $$NoteBlockRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blockId => $composableBuilder(
    column: $table.blockId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get highlight => $composableBuilder(
    column: $table.highlight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spans => $composableBuilder(
    column: $table.spans,
    builder: (column) => ColumnOrderings(column),
  );

  $$NoteRowsTableOrderingComposer get noteId {
    final $$NoteRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.noteRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRowsTableOrderingComposer(
            $db: $db,
            $table: $db.noteRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteBlockRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteBlockRowsTable> {
  $$NoteBlockRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get blockId =>
      $composableBuilder(column: $table.blockId, builder: (column) => column);

  GeneratedColumn<int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<int> get highlight =>
      $composableBuilder(column: $table.highlight, builder: (column) => column);

  GeneratedColumn<String> get spans =>
      $composableBuilder(column: $table.spans, builder: (column) => column);

  $$NoteRowsTableAnnotationComposer get noteId {
    final $$NoteRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.noteRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteBlockRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteBlockRowsTable,
          NoteBlockRow,
          $$NoteBlockRowsTableFilterComposer,
          $$NoteBlockRowsTableOrderingComposer,
          $$NoteBlockRowsTableAnnotationComposer,
          $$NoteBlockRowsTableCreateCompanionBuilder,
          $$NoteBlockRowsTableUpdateCompanionBuilder,
          (NoteBlockRow, $$NoteBlockRowsTableReferences),
          NoteBlockRow,
          PrefetchHooks Function({bool noteId})
        > {
  $$NoteBlockRowsTableTableManager(_$AppDatabase db, $NoteBlockRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteBlockRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteBlockRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteBlockRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> noteId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> blockId = const Value.absent(),
                Value<int> kind = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int> highlight = const Value.absent(),
                Value<String> spans = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteBlockRowsCompanion(
                noteId: noteId,
                position: position,
                blockId: blockId,
                kind: kind,
                body: body,
                done: done,
                highlight: highlight,
                spans: spans,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String noteId,
                required int position,
                required String blockId,
                required int kind,
                Value<String> body = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int> highlight = const Value.absent(),
                Value<String> spans = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteBlockRowsCompanion.insert(
                noteId: noteId,
                position: position,
                blockId: blockId,
                kind: kind,
                body: body,
                done: done,
                highlight: highlight,
                spans: spans,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteBlockRowsTable, NoteBlockRow>(table),
                  $$NoteBlockRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false}) {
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
                    if (noteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.noteId,
                        referencedTable: $$NoteBlockRowsTableReferences
                            ._noteIdTable(db),
                        referencedColumn: $$NoteBlockRowsTableReferences
                            ._noteIdTable(db)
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

typedef $$NoteBlockRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteBlockRowsTable,
      NoteBlockRow,
      $$NoteBlockRowsTableFilterComposer,
      $$NoteBlockRowsTableOrderingComposer,
      $$NoteBlockRowsTableAnnotationComposer,
      $$NoteBlockRowsTableCreateCompanionBuilder,
      $$NoteBlockRowsTableUpdateCompanionBuilder,
      (NoteBlockRow, $$NoteBlockRowsTableReferences),
      NoteBlockRow,
      PrefetchHooks Function({bool noteId})
    >;
typedef $$NoteTagRowsTableCreateCompanionBuilder =
    NoteTagRowsCompanion Function({
      required String noteId,
      required String tagId,
      Value<int> rowid,
    });
typedef $$NoteTagRowsTableUpdateCompanionBuilder =
    NoteTagRowsCompanion Function({
      Value<String> noteId,
      Value<String> tagId,
      Value<int> rowid,
    });

final class $$NoteTagRowsTableReferences
    extends BaseReferences<_$AppDatabase, $NoteTagRowsTable, NoteTagRow> {
  $$NoteTagRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NoteRowsTable _noteIdTable(_$AppDatabase db) =>
      db.noteRows.createAlias('note_tags__note_id__notes__id');

  $$NoteRowsTableProcessedTableManager get noteId {
    final $_column = $_itemColumn<String>('note_id')!;

    final manager = $$NoteRowsTableTableManager(
      $_db,
      $_db.noteRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagRowsTable _tagIdTable(_$AppDatabase db) =>
      db.tagRows.createAlias('note_tags__tag_id__tags__id');

  $$TagRowsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<String>('tag_id')!;

    final manager = $$TagRowsTableTableManager(
      $_db,
      $_db.tagRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoteTagRowsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteTagRowsTable> {
  $$NoteTagRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$NoteRowsTableFilterComposer get noteId {
    final $$NoteRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.noteRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRowsTableFilterComposer(
            $db: $db,
            $table: $db.noteRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagRowsTableFilterComposer get tagId {
    final $$TagRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagRowsTableFilterComposer(
            $db: $db,
            $table: $db.tagRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteTagRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteTagRowsTable> {
  $$NoteTagRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$NoteRowsTableOrderingComposer get noteId {
    final $$NoteRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.noteRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRowsTableOrderingComposer(
            $db: $db,
            $table: $db.noteRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagRowsTableOrderingComposer get tagId {
    final $$TagRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagRowsTableOrderingComposer(
            $db: $db,
            $table: $db.tagRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteTagRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteTagRowsTable> {
  $$NoteTagRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$NoteRowsTableAnnotationComposer get noteId {
    final $$NoteRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.noteRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagRowsTableAnnotationComposer get tagId {
    final $$TagRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.tagRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteTagRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteTagRowsTable,
          NoteTagRow,
          $$NoteTagRowsTableFilterComposer,
          $$NoteTagRowsTableOrderingComposer,
          $$NoteTagRowsTableAnnotationComposer,
          $$NoteTagRowsTableCreateCompanionBuilder,
          $$NoteTagRowsTableUpdateCompanionBuilder,
          (NoteTagRow, $$NoteTagRowsTableReferences),
          NoteTagRow,
          PrefetchHooks Function({bool noteId, bool tagId})
        > {
  $$NoteTagRowsTableTableManager(_$AppDatabase db, $NoteTagRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteTagRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteTagRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteTagRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> noteId = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteTagRowsCompanion(
                noteId: noteId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String noteId,
                required String tagId,
                Value<int> rowid = const Value.absent(),
              }) => NoteTagRowsCompanion.insert(
                noteId: noteId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteTagRowsTable, NoteTagRow>(table),
                  $$NoteTagRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false, tagId = false}) {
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
                    if (noteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.noteId,
                        referencedTable: $$NoteTagRowsTableReferences
                            ._noteIdTable(db),
                        referencedColumn: $$NoteTagRowsTableReferences
                            ._noteIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagId,
                        referencedTable: $$NoteTagRowsTableReferences
                            ._tagIdTable(db),
                        referencedColumn: $$NoteTagRowsTableReferences
                            ._tagIdTable(db)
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

typedef $$NoteTagRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteTagRowsTable,
      NoteTagRow,
      $$NoteTagRowsTableFilterComposer,
      $$NoteTagRowsTableOrderingComposer,
      $$NoteTagRowsTableAnnotationComposer,
      $$NoteTagRowsTableCreateCompanionBuilder,
      $$NoteTagRowsTableUpdateCompanionBuilder,
      (NoteTagRow, $$NoteTagRowsTableReferences),
      NoteTagRow,
      PrefetchHooks Function({bool noteId, bool tagId})
    >;
typedef $$TemplateRowsTableCreateCompanionBuilder =
    TemplateRowsCompanion Function({
      required String workspaceId,
      required String id,
      required String name,
      Value<String> description,
      Value<String> icon,
      Value<int> colorIndex,
      Value<String> createdBy,
      required String blocksJson,
      required int position,
      Value<int> rowid,
    });
typedef $$TemplateRowsTableUpdateCompanionBuilder =
    TemplateRowsCompanion Function({
      Value<String> workspaceId,
      Value<String> id,
      Value<String> name,
      Value<String> description,
      Value<String> icon,
      Value<int> colorIndex,
      Value<String> createdBy,
      Value<String> blocksJson,
      Value<int> position,
      Value<int> rowid,
    });

class $$TemplateRowsTableFilterComposer
    extends Composer<_$AppDatabase, $TemplateRowsTable> {
  $$TemplateRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TemplateRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $TemplateRowsTable> {
  $$TemplateRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TemplateRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TemplateRowsTable> {
  $$TemplateRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$TemplateRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TemplateRowsTable,
          TemplateRow,
          $$TemplateRowsTableFilterComposer,
          $$TemplateRowsTableOrderingComposer,
          $$TemplateRowsTableAnnotationComposer,
          $$TemplateRowsTableCreateCompanionBuilder,
          $$TemplateRowsTableUpdateCompanionBuilder,
          (
            TemplateRow,
            BaseReferences<_$AppDatabase, $TemplateRowsTable, TemplateRow>,
          ),
          TemplateRow,
          PrefetchHooks Function()
        > {
  $$TemplateRowsTableTableManager(_$AppDatabase db, $TemplateRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemplateRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemplateRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemplateRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<String> blocksJson = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TemplateRowsCompanion(
                workspaceId: workspaceId,
                id: id,
                name: name,
                description: description,
                icon: icon,
                colorIndex: colorIndex,
                createdBy: createdBy,
                blocksJson: blocksJson,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String id,
                required String name,
                Value<String> description = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                required String blocksJson,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => TemplateRowsCompanion.insert(
                workspaceId: workspaceId,
                id: id,
                name: name,
                description: description,
                icon: icon,
                colorIndex: colorIndex,
                createdBy: createdBy,
                blocksJson: blocksJson,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TemplateRowsTable, TemplateRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TemplateRowsTable,
                    TemplateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TemplateRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TemplateRowsTable,
      TemplateRow,
      $$TemplateRowsTableFilterComposer,
      $$TemplateRowsTableOrderingComposer,
      $$TemplateRowsTableAnnotationComposer,
      $$TemplateRowsTableCreateCompanionBuilder,
      $$TemplateRowsTableUpdateCompanionBuilder,
      (
        TemplateRow,
        BaseReferences<_$AppDatabase, $TemplateRowsTable, TemplateRow>,
      ),
      TemplateRow,
      PrefetchHooks Function()
    >;
typedef $$EventRowsTableCreateCompanionBuilder = EventRowsCompanion Function({
  required String workspaceId,
  required String id,
  required String title,
  Value<int> colorIndex,
  Value<String> noteId,
  Value<int> revision,
  required bool allDay,
  Value<DateTime?> startDate,
  Value<DateTime?> endDate,
  Value<DateTime?> startUtc,
  Value<DateTime?> endUtc,
  Value<String?> tz,
  Value<String?> rrule,
  Value<String?> exdates,
  Value<String> location,
  Value<String?> attendees,
  Value<String?> reminders,
  Value<int> rowid,
});
typedef $$EventRowsTableUpdateCompanionBuilder = EventRowsCompanion Function({
  Value<String> workspaceId,
  Value<String> id,
  Value<String> title,
  Value<int> colorIndex,
  Value<String> noteId,
  Value<int> revision,
  Value<bool> allDay,
  Value<DateTime?> startDate,
  Value<DateTime?> endDate,
  Value<DateTime?> startUtc,
  Value<DateTime?> endUtc,
  Value<String?> tz,
  Value<String?> rrule,
  Value<String?> exdates,
  Value<String> location,
  Value<String?> attendees,
  Value<String?> reminders,
  Value<int> rowid,
});

class $$EventRowsTableFilterComposer
    extends Composer<_$AppDatabase, $EventRowsTable> {
  $$EventRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startUtc => $composableBuilder(
    column: $table.startUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endUtc => $composableBuilder(
    column: $table.endUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tz => $composableBuilder(
    column: $table.tz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exdates => $composableBuilder(
    column: $table.exdates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attendees => $composableBuilder(
    column: $table.attendees,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminders => $composableBuilder(
    column: $table.reminders,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventRowsTable> {
  $$EventRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startUtc => $composableBuilder(
    column: $table.startUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endUtc => $composableBuilder(
    column: $table.endUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tz => $composableBuilder(
    column: $table.tz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exdates => $composableBuilder(
    column: $table.exdates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attendees => $composableBuilder(
    column: $table.attendees,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminders => $composableBuilder(
    column: $table.reminders,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventRowsTable> {
  $$EventRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<bool> get allDay =>
      $composableBuilder(column: $table.allDay, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<DateTime> get startUtc =>
      $composableBuilder(column: $table.startUtc, builder: (column) => column);

  GeneratedColumn<DateTime> get endUtc =>
      $composableBuilder(column: $table.endUtc, builder: (column) => column);

  GeneratedColumn<String> get tz =>
      $composableBuilder(column: $table.tz, builder: (column) => column);

  GeneratedColumn<String> get rrule =>
      $composableBuilder(column: $table.rrule, builder: (column) => column);

  GeneratedColumn<String> get exdates =>
      $composableBuilder(column: $table.exdates, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get attendees =>
      $composableBuilder(column: $table.attendees, builder: (column) => column);

  GeneratedColumn<String> get reminders =>
      $composableBuilder(column: $table.reminders, builder: (column) => column);
}

class $$EventRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventRowsTable,
          EventRow,
          $$EventRowsTableFilterComposer,
          $$EventRowsTableOrderingComposer,
          $$EventRowsTableAnnotationComposer,
          $$EventRowsTableCreateCompanionBuilder,
          $$EventRowsTableUpdateCompanionBuilder,
          (EventRow, BaseReferences<_$AppDatabase, $EventRowsTable, EventRow>),
          EventRow,
          PrefetchHooks Function()
        > {
  $$EventRowsTableTableManager(_$AppDatabase db, $EventRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<bool> allDay = const Value.absent(),
                Value<DateTime?> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<DateTime?> startUtc = const Value.absent(),
                Value<DateTime?> endUtc = const Value.absent(),
                Value<String?> tz = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<String?> exdates = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String?> attendees = const Value.absent(),
                Value<String?> reminders = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventRowsCompanion(
                workspaceId: workspaceId,
                id: id,
                title: title,
                colorIndex: colorIndex,
                noteId: noteId,
                revision: revision,
                allDay: allDay,
                startDate: startDate,
                endDate: endDate,
                startUtc: startUtc,
                endUtc: endUtc,
                tz: tz,
                rrule: rrule,
                exdates: exdates,
                location: location,
                attendees: attendees,
                reminders: reminders,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String id,
                required String title,
                Value<int> colorIndex = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<int> revision = const Value.absent(),
                required bool allDay,
                Value<DateTime?> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<DateTime?> startUtc = const Value.absent(),
                Value<DateTime?> endUtc = const Value.absent(),
                Value<String?> tz = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<String?> exdates = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String?> attendees = const Value.absent(),
                Value<String?> reminders = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventRowsCompanion.insert(
                workspaceId: workspaceId,
                id: id,
                title: title,
                colorIndex: colorIndex,
                noteId: noteId,
                revision: revision,
                allDay: allDay,
                startDate: startDate,
                endDate: endDate,
                startUtc: startUtc,
                endUtc: endUtc,
                tz: tz,
                rrule: rrule,
                exdates: exdates,
                location: location,
                attendees: attendees,
                reminders: reminders,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventRowsTable, EventRow>(table),
                  BaseReferences<_$AppDatabase, $EventRowsTable, EventRow>(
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

typedef $$EventRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventRowsTable,
      EventRow,
      $$EventRowsTableFilterComposer,
      $$EventRowsTableOrderingComposer,
      $$EventRowsTableAnnotationComposer,
      $$EventRowsTableCreateCompanionBuilder,
      $$EventRowsTableUpdateCompanionBuilder,
      (EventRow, BaseReferences<_$AppDatabase, $EventRowsTable, EventRow>),
      EventRow,
      PrefetchHooks Function()
    >;
typedef $$TaskRowsTableCreateCompanionBuilder = TaskRowsCompanion Function({
  required String workspaceId,
  Value<String> assigneeId,
  Value<String> noteId,
  Value<String> blockId,
  Value<int?> remindMinutes,
  required String id,
  required String title,
  Value<bool> done,
  Value<int> revision,
  Value<DateTime?> dueDate,
  Value<DateTime?> dueUtc,
  Value<String?> tz,
  Value<int> rowid,
});
typedef $$TaskRowsTableUpdateCompanionBuilder = TaskRowsCompanion Function({
  Value<String> workspaceId,
  Value<String> assigneeId,
  Value<String> noteId,
  Value<String> blockId,
  Value<int?> remindMinutes,
  Value<String> id,
  Value<String> title,
  Value<bool> done,
  Value<int> revision,
  Value<DateTime?> dueDate,
  Value<DateTime?> dueUtc,
  Value<String?> tz,
  Value<int> rowid,
});

class $$TaskRowsTableFilterComposer
    extends Composer<_$AppDatabase, $TaskRowsTable> {
  $$TaskRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blockId => $composableBuilder(
    column: $table.blockId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindMinutes => $composableBuilder(
    column: $table.remindMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueUtc => $composableBuilder(
    column: $table.dueUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tz => $composableBuilder(
    column: $table.tz,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaskRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $TaskRowsTable> {
  $$TaskRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blockId => $composableBuilder(
    column: $table.blockId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindMinutes => $composableBuilder(
    column: $table.remindMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueUtc => $composableBuilder(
    column: $table.dueUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tz => $composableBuilder(
    column: $table.tz,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaskRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TaskRowsTable> {
  $$TaskRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get blockId =>
      $composableBuilder(column: $table.blockId, builder: (column) => column);

  GeneratedColumn<int> get remindMinutes => $composableBuilder(
    column: $table.remindMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<DateTime> get dueUtc =>
      $composableBuilder(column: $table.dueUtc, builder: (column) => column);

  GeneratedColumn<String> get tz =>
      $composableBuilder(column: $table.tz, builder: (column) => column);
}

class $$TaskRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TaskRowsTable,
          TaskRow,
          $$TaskRowsTableFilterComposer,
          $$TaskRowsTableOrderingComposer,
          $$TaskRowsTableAnnotationComposer,
          $$TaskRowsTableCreateCompanionBuilder,
          $$TaskRowsTableUpdateCompanionBuilder,
          (TaskRow, BaseReferences<_$AppDatabase, $TaskRowsTable, TaskRow>),
          TaskRow,
          PrefetchHooks Function()
        > {
  $$TaskRowsTableTableManager(_$AppDatabase db, $TaskRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> assigneeId = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<String> blockId = const Value.absent(),
                Value<int?> remindMinutes = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<DateTime?> dueUtc = const Value.absent(),
                Value<String?> tz = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskRowsCompanion(
                workspaceId: workspaceId,
                assigneeId: assigneeId,
                noteId: noteId,
                blockId: blockId,
                remindMinutes: remindMinutes,
                id: id,
                title: title,
                done: done,
                revision: revision,
                dueDate: dueDate,
                dueUtc: dueUtc,
                tz: tz,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                Value<String> assigneeId = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<String> blockId = const Value.absent(),
                Value<int?> remindMinutes = const Value.absent(),
                required String id,
                required String title,
                Value<bool> done = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<DateTime?> dueUtc = const Value.absent(),
                Value<String?> tz = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskRowsCompanion.insert(
                workspaceId: workspaceId,
                assigneeId: assigneeId,
                noteId: noteId,
                blockId: blockId,
                remindMinutes: remindMinutes,
                id: id,
                title: title,
                done: done,
                revision: revision,
                dueDate: dueDate,
                dueUtc: dueUtc,
                tz: tz,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskRowsTable, TaskRow>(table),
                  BaseReferences<_$AppDatabase, $TaskRowsTable, TaskRow>(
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

typedef $$TaskRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TaskRowsTable,
      TaskRow,
      $$TaskRowsTableFilterComposer,
      $$TaskRowsTableOrderingComposer,
      $$TaskRowsTableAnnotationComposer,
      $$TaskRowsTableCreateCompanionBuilder,
      $$TaskRowsTableUpdateCompanionBuilder,
      (TaskRow, BaseReferences<_$AppDatabase, $TaskRowsTable, TaskRow>),
      TaskRow,
      PrefetchHooks Function()
    >;
typedef $$MemberRowsTableCreateCompanionBuilder = MemberRowsCompanion Function({
  required String id,
  required String name,
  required String initial,
  Value<int> colorIndex,
  Value<String?> email,
  required int role,
  Value<int> rowid,
});
typedef $$MemberRowsTableUpdateCompanionBuilder = MemberRowsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> initial,
  Value<int> colorIndex,
  Value<String?> email,
  Value<int> role,
  Value<int> rowid,
});

class $$MemberRowsTableFilterComposer
    extends Composer<_$AppDatabase, $MemberRowsTable> {
  $$MemberRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get initial => $composableBuilder(
    column: $table.initial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemberRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $MemberRowsTable> {
  $$MemberRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get initial => $composableBuilder(
    column: $table.initial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemberRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemberRowsTable> {
  $$MemberRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get initial =>
      $composableBuilder(column: $table.initial, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<int> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);
}

class $$MemberRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemberRowsTable,
          MemberRow,
          $$MemberRowsTableFilterComposer,
          $$MemberRowsTableOrderingComposer,
          $$MemberRowsTableAnnotationComposer,
          $$MemberRowsTableCreateCompanionBuilder,
          $$MemberRowsTableUpdateCompanionBuilder,
          (
            MemberRow,
            BaseReferences<_$AppDatabase, $MemberRowsTable, MemberRow>,
          ),
          MemberRow,
          PrefetchHooks Function()
        > {
  $$MemberRowsTableTableManager(_$AppDatabase db, $MemberRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemberRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemberRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemberRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> initial = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<int> role = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemberRowsCompanion(
                id: id,
                name: name,
                initial: initial,
                colorIndex: colorIndex,
                email: email,
                role: role,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String initial,
                Value<int> colorIndex = const Value.absent(),
                Value<String?> email = const Value.absent(),
                required int role,
                Value<int> rowid = const Value.absent(),
              }) => MemberRowsCompanion.insert(
                id: id,
                name: name,
                initial: initial,
                colorIndex: colorIndex,
                email: email,
                role: role,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MemberRowsTable, MemberRow>(table),
                  BaseReferences<_$AppDatabase, $MemberRowsTable, MemberRow>(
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

typedef $$MemberRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemberRowsTable,
      MemberRow,
      $$MemberRowsTableFilterComposer,
      $$MemberRowsTableOrderingComposer,
      $$MemberRowsTableAnnotationComposer,
      $$MemberRowsTableCreateCompanionBuilder,
      $$MemberRowsTableUpdateCompanionBuilder,
      (MemberRow, BaseReferences<_$AppDatabase, $MemberRowsTable, MemberRow>),
      MemberRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxRowsTableCreateCompanionBuilder = OutboxRowsCompanion Function({
  required String workspaceId,
  Value<int> seq,
  required String opId,
  required String entity,
  required String entityId,
  required int kind,
  required String payload,
  required int baseRevision,
  required DateTime createdAt,
  Value<int> status,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastError,
  Value<String?> remote,
  Value<String?> baseDoc,
});
typedef $$OutboxRowsTableUpdateCompanionBuilder = OutboxRowsCompanion Function({
  Value<String> workspaceId,
  Value<int> seq,
  Value<String> opId,
  Value<String> entity,
  Value<String> entityId,
  Value<int> kind,
  Value<String> payload,
  Value<int> baseRevision,
  Value<DateTime> createdAt,
  Value<int> status,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastError,
  Value<String?> remote,
  Value<String?> baseDoc,
});

class $$OutboxRowsTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxRowsTable> {
  $$OutboxRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseRevision => $composableBuilder(
    column: $table.baseRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remote => $composableBuilder(
    column: $table.remote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseDoc => $composableBuilder(
    column: $table.baseDoc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxRowsTable> {
  $$OutboxRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseRevision => $composableBuilder(
    column: $table.baseRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remote => $composableBuilder(
    column: $table.remote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseDoc => $composableBuilder(
    column: $table.baseDoc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxRowsTable> {
  $$OutboxRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get baseRevision => $composableBuilder(
    column: $table.baseRevision,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get remote =>
      $composableBuilder(column: $table.remote, builder: (column) => column);

  GeneratedColumn<String> get baseDoc =>
      $composableBuilder(column: $table.baseDoc, builder: (column) => column);
}

class $$OutboxRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxRowsTable,
          OutboxRow,
          $$OutboxRowsTableFilterComposer,
          $$OutboxRowsTableOrderingComposer,
          $$OutboxRowsTableAnnotationComposer,
          $$OutboxRowsTableCreateCompanionBuilder,
          $$OutboxRowsTableUpdateCompanionBuilder,
          (
            OutboxRow,
            BaseReferences<_$AppDatabase, $OutboxRowsTable, OutboxRow>,
          ),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxRowsTableTableManager(_$AppDatabase db, $OutboxRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<int> kind = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> baseRevision = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> remote = const Value.absent(),
                Value<String?> baseDoc = const Value.absent(),
              }) => OutboxRowsCompanion(
                workspaceId: workspaceId,
                seq: seq,
                opId: opId,
                entity: entity,
                entityId: entityId,
                kind: kind,
                payload: payload,
                baseRevision: baseRevision,
                createdAt: createdAt,
                status: status,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                remote: remote,
                baseDoc: baseDoc,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                Value<int> seq = const Value.absent(),
                required String opId,
                required String entity,
                required String entityId,
                required int kind,
                required String payload,
                required int baseRevision,
                required DateTime createdAt,
                Value<int> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> remote = const Value.absent(),
                Value<String?> baseDoc = const Value.absent(),
              }) => OutboxRowsCompanion.insert(
                workspaceId: workspaceId,
                seq: seq,
                opId: opId,
                entity: entity,
                entityId: entityId,
                kind: kind,
                payload: payload,
                baseRevision: baseRevision,
                createdAt: createdAt,
                status: status,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                remote: remote,
                baseDoc: baseDoc,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxRowsTable, OutboxRow>(table),
                  BaseReferences<_$AppDatabase, $OutboxRowsTable, OutboxRow>(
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

typedef $$OutboxRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxRowsTable,
      OutboxRow,
      $$OutboxRowsTableFilterComposer,
      $$OutboxRowsTableOrderingComposer,
      $$OutboxRowsTableAnnotationComposer,
      $$OutboxRowsTableCreateCompanionBuilder,
      $$OutboxRowsTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$AppDatabase, $OutboxRowsTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$EventNoteRowsTableCreateCompanionBuilder =
    EventNoteRowsCompanion Function({
      required String eventId,
      Value<int> occurrenceMs,
      required String noteId,
      Value<int> rowid,
    });
typedef $$EventNoteRowsTableUpdateCompanionBuilder =
    EventNoteRowsCompanion Function({
      Value<String> eventId,
      Value<int> occurrenceMs,
      Value<String> noteId,
      Value<int> rowid,
    });

class $$EventNoteRowsTableFilterComposer
    extends Composer<_$AppDatabase, $EventNoteRowsTable> {
  $$EventNoteRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurrenceMs => $composableBuilder(
    column: $table.occurrenceMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventNoteRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventNoteRowsTable> {
  $$EventNoteRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurrenceMs => $composableBuilder(
    column: $table.occurrenceMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventNoteRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventNoteRowsTable> {
  $$EventNoteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<int> get occurrenceMs => $composableBuilder(
    column: $table.occurrenceMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);
}

class $$EventNoteRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventNoteRowsTable,
          EventNoteRow,
          $$EventNoteRowsTableFilterComposer,
          $$EventNoteRowsTableOrderingComposer,
          $$EventNoteRowsTableAnnotationComposer,
          $$EventNoteRowsTableCreateCompanionBuilder,
          $$EventNoteRowsTableUpdateCompanionBuilder,
          (
            EventNoteRow,
            BaseReferences<_$AppDatabase, $EventNoteRowsTable, EventNoteRow>,
          ),
          EventNoteRow,
          PrefetchHooks Function()
        > {
  $$EventNoteRowsTableTableManager(_$AppDatabase db, $EventNoteRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventNoteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventNoteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventNoteRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<int> occurrenceMs = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventNoteRowsCompanion(
                eventId: eventId,
                occurrenceMs: occurrenceMs,
                noteId: noteId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                Value<int> occurrenceMs = const Value.absent(),
                required String noteId,
                Value<int> rowid = const Value.absent(),
              }) => EventNoteRowsCompanion.insert(
                eventId: eventId,
                occurrenceMs: occurrenceMs,
                noteId: noteId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventNoteRowsTable, EventNoteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EventNoteRowsTable,
                    EventNoteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventNoteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventNoteRowsTable,
      EventNoteRow,
      $$EventNoteRowsTableFilterComposer,
      $$EventNoteRowsTableOrderingComposer,
      $$EventNoteRowsTableAnnotationComposer,
      $$EventNoteRowsTableCreateCompanionBuilder,
      $$EventNoteRowsTableUpdateCompanionBuilder,
      (
        EventNoteRow,
        BaseReferences<_$AppDatabase, $EventNoteRowsTable, EventNoteRow>,
      ),
      EventNoteRow,
      PrefetchHooks Function()
    >;
typedef $$NoteAttachmentRowsTableCreateCompanionBuilder =
    NoteAttachmentRowsCompanion Function({
      required String id,
      required String noteId,
      required String name,
      required int sizeBytes,
      Value<String> localPath,
      Value<int> status,
      Value<String> addedBy,
      required DateTime addedAt,
      Value<int> rowid,
    });
typedef $$NoteAttachmentRowsTableUpdateCompanionBuilder =
    NoteAttachmentRowsCompanion Function({
      Value<String> id,
      Value<String> noteId,
      Value<String> name,
      Value<int> sizeBytes,
      Value<String> localPath,
      Value<int> status,
      Value<String> addedBy,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

final class $$NoteAttachmentRowsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $NoteAttachmentRowsTable,
          NoteAttachmentRow
        > {
  $$NoteAttachmentRowsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $NoteRowsTable _noteIdTable(_$AppDatabase db) =>
      db.noteRows.createAlias('note_attachments__note_id__notes__id');

  $$NoteRowsTableProcessedTableManager get noteId {
    final $_column = $_itemColumn<String>('note_id')!;

    final manager = $$NoteRowsTableTableManager(
      $_db,
      $_db.noteRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoteAttachmentRowsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteAttachmentRowsTable> {
  $$NoteAttachmentRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addedBy => $composableBuilder(
    column: $table.addedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NoteRowsTableFilterComposer get noteId {
    final $$NoteRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.noteRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRowsTableFilterComposer(
            $db: $db,
            $table: $db.noteRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteAttachmentRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteAttachmentRowsTable> {
  $$NoteAttachmentRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addedBy => $composableBuilder(
    column: $table.addedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NoteRowsTableOrderingComposer get noteId {
    final $$NoteRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.noteRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRowsTableOrderingComposer(
            $db: $db,
            $table: $db.noteRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteAttachmentRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteAttachmentRowsTable> {
  $$NoteAttachmentRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get addedBy =>
      $composableBuilder(column: $table.addedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$NoteRowsTableAnnotationComposer get noteId {
    final $$NoteRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.noteRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteAttachmentRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteAttachmentRowsTable,
          NoteAttachmentRow,
          $$NoteAttachmentRowsTableFilterComposer,
          $$NoteAttachmentRowsTableOrderingComposer,
          $$NoteAttachmentRowsTableAnnotationComposer,
          $$NoteAttachmentRowsTableCreateCompanionBuilder,
          $$NoteAttachmentRowsTableUpdateCompanionBuilder,
          (NoteAttachmentRow, $$NoteAttachmentRowsTableReferences),
          NoteAttachmentRow,
          PrefetchHooks Function({bool noteId})
        > {
  $$NoteAttachmentRowsTableTableManager(
    _$AppDatabase db,
    $NoteAttachmentRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteAttachmentRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteAttachmentRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteAttachmentRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<String> addedBy = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteAttachmentRowsCompanion(
                id: id,
                noteId: noteId,
                name: name,
                sizeBytes: sizeBytes,
                localPath: localPath,
                status: status,
                addedBy: addedBy,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String noteId,
                required String name,
                required int sizeBytes,
                Value<String> localPath = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<String> addedBy = const Value.absent(),
                required DateTime addedAt,
                Value<int> rowid = const Value.absent(),
              }) => NoteAttachmentRowsCompanion.insert(
                id: id,
                noteId: noteId,
                name: name,
                sizeBytes: sizeBytes,
                localPath: localPath,
                status: status,
                addedBy: addedBy,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteAttachmentRowsTable, NoteAttachmentRow>(
                    table,
                  ),
                  $$NoteAttachmentRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false}) {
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
                    if (noteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.noteId,
                        referencedTable: $$NoteAttachmentRowsTableReferences
                            ._noteIdTable(db),
                        referencedColumn: $$NoteAttachmentRowsTableReferences
                            ._noteIdTable(db)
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

typedef $$NoteAttachmentRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteAttachmentRowsTable,
      NoteAttachmentRow,
      $$NoteAttachmentRowsTableFilterComposer,
      $$NoteAttachmentRowsTableOrderingComposer,
      $$NoteAttachmentRowsTableAnnotationComposer,
      $$NoteAttachmentRowsTableCreateCompanionBuilder,
      $$NoteAttachmentRowsTableUpdateCompanionBuilder,
      (NoteAttachmentRow, $$NoteAttachmentRowsTableReferences),
      NoteAttachmentRow,
      PrefetchHooks Function({bool noteId})
    >;
typedef $$SyncCursorRowsTableCreateCompanionBuilder =
    SyncCursorRowsCompanion Function({
      required String workspaceId,
      required String entity,
      required int updatedAtUs,
      required String docId,
      Value<int> rowid,
    });
typedef $$SyncCursorRowsTableUpdateCompanionBuilder =
    SyncCursorRowsCompanion Function({
      Value<String> workspaceId,
      Value<String> entity,
      Value<int> updatedAtUs,
      Value<String> docId,
      Value<int> rowid,
    });

class $$SyncCursorRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncCursorRowsTable> {
  $$SyncCursorRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUs => $composableBuilder(
    column: $table.updatedAtUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncCursorRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncCursorRowsTable> {
  $$SyncCursorRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUs => $composableBuilder(
    column: $table.updatedAtUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncCursorRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncCursorRowsTable> {
  $$SyncCursorRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<int> get updatedAtUs => $composableBuilder(
    column: $table.updatedAtUs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get docId =>
      $composableBuilder(column: $table.docId, builder: (column) => column);
}

class $$SyncCursorRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncCursorRowsTable,
          SyncCursorRow,
          $$SyncCursorRowsTableFilterComposer,
          $$SyncCursorRowsTableOrderingComposer,
          $$SyncCursorRowsTableAnnotationComposer,
          $$SyncCursorRowsTableCreateCompanionBuilder,
          $$SyncCursorRowsTableUpdateCompanionBuilder,
          (
            SyncCursorRow,
            BaseReferences<_$AppDatabase, $SyncCursorRowsTable, SyncCursorRow>,
          ),
          SyncCursorRow,
          PrefetchHooks Function()
        > {
  $$SyncCursorRowsTableTableManager(
    _$AppDatabase db,
    $SyncCursorRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCursorRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCursorRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCursorRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<int> updatedAtUs = const Value.absent(),
                Value<String> docId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCursorRowsCompanion(
                workspaceId: workspaceId,
                entity: entity,
                updatedAtUs: updatedAtUs,
                docId: docId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String entity,
                required int updatedAtUs,
                required String docId,
                Value<int> rowid = const Value.absent(),
              }) => SyncCursorRowsCompanion.insert(
                workspaceId: workspaceId,
                entity: entity,
                updatedAtUs: updatedAtUs,
                docId: docId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncCursorRowsTable, SyncCursorRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncCursorRowsTable,
                    SyncCursorRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncCursorRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncCursorRowsTable,
      SyncCursorRow,
      $$SyncCursorRowsTableFilterComposer,
      $$SyncCursorRowsTableOrderingComposer,
      $$SyncCursorRowsTableAnnotationComposer,
      $$SyncCursorRowsTableCreateCompanionBuilder,
      $$SyncCursorRowsTableUpdateCompanionBuilder,
      (
        SyncCursorRow,
        BaseReferences<_$AppDatabase, $SyncCursorRowsTable, SyncCursorRow>,
      ),
      SyncCursorRow,
      PrefetchHooks Function()
    >;
typedef $$SyncDeferredRowsTableCreateCompanionBuilder =
    SyncDeferredRowsCompanion Function({
      required String workspaceId,
      required String entity,
      required String docId,
      Value<int> rowid,
    });
typedef $$SyncDeferredRowsTableUpdateCompanionBuilder =
    SyncDeferredRowsCompanion Function({
      Value<String> workspaceId,
      Value<String> entity,
      Value<String> docId,
      Value<int> rowid,
    });

class $$SyncDeferredRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncDeferredRowsTable> {
  $$SyncDeferredRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncDeferredRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncDeferredRowsTable> {
  $$SyncDeferredRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncDeferredRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncDeferredRowsTable> {
  $$SyncDeferredRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get docId =>
      $composableBuilder(column: $table.docId, builder: (column) => column);
}

class $$SyncDeferredRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncDeferredRowsTable,
          SyncDeferredRow,
          $$SyncDeferredRowsTableFilterComposer,
          $$SyncDeferredRowsTableOrderingComposer,
          $$SyncDeferredRowsTableAnnotationComposer,
          $$SyncDeferredRowsTableCreateCompanionBuilder,
          $$SyncDeferredRowsTableUpdateCompanionBuilder,
          (
            SyncDeferredRow,
            BaseReferences<
              _$AppDatabase,
              $SyncDeferredRowsTable,
              SyncDeferredRow
            >,
          ),
          SyncDeferredRow,
          PrefetchHooks Function()
        > {
  $$SyncDeferredRowsTableTableManager(
    _$AppDatabase db,
    $SyncDeferredRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncDeferredRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncDeferredRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncDeferredRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> docId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncDeferredRowsCompanion(
                workspaceId: workspaceId,
                entity: entity,
                docId: docId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String entity,
                required String docId,
                Value<int> rowid = const Value.absent(),
              }) => SyncDeferredRowsCompanion.insert(
                workspaceId: workspaceId,
                entity: entity,
                docId: docId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncDeferredRowsTable, SyncDeferredRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncDeferredRowsTable,
                    SyncDeferredRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncDeferredRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncDeferredRowsTable,
      SyncDeferredRow,
      $$SyncDeferredRowsTableFilterComposer,
      $$SyncDeferredRowsTableOrderingComposer,
      $$SyncDeferredRowsTableAnnotationComposer,
      $$SyncDeferredRowsTableCreateCompanionBuilder,
      $$SyncDeferredRowsTableUpdateCompanionBuilder,
      (
        SyncDeferredRow,
        BaseReferences<_$AppDatabase, $SyncDeferredRowsTable, SyncDeferredRow>,
      ),
      SyncDeferredRow,
      PrefetchHooks Function()
    >;
typedef $$SyncLogRowsTableCreateCompanionBuilder =
    SyncLogRowsCompanion Function({
      Value<int> id,
      required int atUs,
      required String kind,
      required String entity,
      required String entityId,
      Value<String> detail,
    });
typedef $$SyncLogRowsTableUpdateCompanionBuilder =
    SyncLogRowsCompanion Function({
      Value<int> id,
      Value<int> atUs,
      Value<String> kind,
      Value<String> entity,
      Value<String> entityId,
      Value<String> detail,
    });

class $$SyncLogRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncLogRowsTable> {
  $$SyncLogRowsTableFilterComposer({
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

  ColumnFilters<int> get atUs => $composableBuilder(
    column: $table.atUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncLogRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncLogRowsTable> {
  $$SyncLogRowsTableOrderingComposer({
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

  ColumnOrderings<int> get atUs => $composableBuilder(
    column: $table.atUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncLogRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncLogRowsTable> {
  $$SyncLogRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get atUs =>
      $composableBuilder(column: $table.atUs, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);
}

class $$SyncLogRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncLogRowsTable,
          SyncLogRow,
          $$SyncLogRowsTableFilterComposer,
          $$SyncLogRowsTableOrderingComposer,
          $$SyncLogRowsTableAnnotationComposer,
          $$SyncLogRowsTableCreateCompanionBuilder,
          $$SyncLogRowsTableUpdateCompanionBuilder,
          (
            SyncLogRow,
            BaseReferences<_$AppDatabase, $SyncLogRowsTable, SyncLogRow>,
          ),
          SyncLogRow,
          PrefetchHooks Function()
        > {
  $$SyncLogRowsTableTableManager(_$AppDatabase db, $SyncLogRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLogRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLogRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLogRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> atUs = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> detail = const Value.absent(),
              }) => SyncLogRowsCompanion(
                id: id,
                atUs: atUs,
                kind: kind,
                entity: entity,
                entityId: entityId,
                detail: detail,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int atUs,
                required String kind,
                required String entity,
                required String entityId,
                Value<String> detail = const Value.absent(),
              }) => SyncLogRowsCompanion.insert(
                id: id,
                atUs: atUs,
                kind: kind,
                entity: entity,
                entityId: entityId,
                detail: detail,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncLogRowsTable, SyncLogRow>(table),
                  BaseReferences<_$AppDatabase, $SyncLogRowsTable, SyncLogRow>(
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

typedef $$SyncLogRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncLogRowsTable,
      SyncLogRow,
      $$SyncLogRowsTableFilterComposer,
      $$SyncLogRowsTableOrderingComposer,
      $$SyncLogRowsTableAnnotationComposer,
      $$SyncLogRowsTableCreateCompanionBuilder,
      $$SyncLogRowsTableUpdateCompanionBuilder,
      (
        SyncLogRow,
        BaseReferences<_$AppDatabase, $SyncLogRowsTable, SyncLogRow>,
      ),
      SyncLogRow,
      PrefetchHooks Function()
    >;
typedef $$CommentCacheRowsTableCreateCompanionBuilder =
    CommentCacheRowsCompanion Function({
      required String workspaceId,
      required String noteId,
      required String commentId,
      required String data,
      Value<int> rowid,
    });
typedef $$CommentCacheRowsTableUpdateCompanionBuilder =
    CommentCacheRowsCompanion Function({
      Value<String> workspaceId,
      Value<String> noteId,
      Value<String> commentId,
      Value<String> data,
      Value<int> rowid,
    });

class $$CommentCacheRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CommentCacheRowsTable> {
  $$CommentCacheRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commentId => $composableBuilder(
    column: $table.commentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommentCacheRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CommentCacheRowsTable> {
  $$CommentCacheRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commentId => $composableBuilder(
    column: $table.commentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommentCacheRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommentCacheRowsTable> {
  $$CommentCacheRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workspaceId => $composableBuilder(
    column: $table.workspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get commentId =>
      $composableBuilder(column: $table.commentId, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);
}

class $$CommentCacheRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CommentCacheRowsTable,
          CommentCacheRow,
          $$CommentCacheRowsTableFilterComposer,
          $$CommentCacheRowsTableOrderingComposer,
          $$CommentCacheRowsTableAnnotationComposer,
          $$CommentCacheRowsTableCreateCompanionBuilder,
          $$CommentCacheRowsTableUpdateCompanionBuilder,
          (
            CommentCacheRow,
            BaseReferences<
              _$AppDatabase,
              $CommentCacheRowsTable,
              CommentCacheRow
            >,
          ),
          CommentCacheRow,
          PrefetchHooks Function()
        > {
  $$CommentCacheRowsTableTableManager(
    _$AppDatabase db,
    $CommentCacheRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommentCacheRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommentCacheRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommentCacheRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> workspaceId = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<String> commentId = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommentCacheRowsCompanion(
                workspaceId: workspaceId,
                noteId: noteId,
                commentId: commentId,
                data: data,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workspaceId,
                required String noteId,
                required String commentId,
                required String data,
                Value<int> rowid = const Value.absent(),
              }) => CommentCacheRowsCompanion.insert(
                workspaceId: workspaceId,
                noteId: noteId,
                commentId: commentId,
                data: data,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommentCacheRowsTable, CommentCacheRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CommentCacheRowsTable,
                    CommentCacheRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommentCacheRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CommentCacheRowsTable,
      CommentCacheRow,
      $$CommentCacheRowsTableFilterComposer,
      $$CommentCacheRowsTableOrderingComposer,
      $$CommentCacheRowsTableAnnotationComposer,
      $$CommentCacheRowsTableCreateCompanionBuilder,
      $$CommentCacheRowsTableUpdateCompanionBuilder,
      (
        CommentCacheRow,
        BaseReferences<_$AppDatabase, $CommentCacheRowsTable, CommentCacheRow>,
      ),
      CommentCacheRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FolderRowsTableTableManager get folderRows =>
      $$FolderRowsTableTableManager(_db, _db.folderRows);
  $$TagRowsTableTableManager get tagRows =>
      $$TagRowsTableTableManager(_db, _db.tagRows);
  $$NoteRowsTableTableManager get noteRows =>
      $$NoteRowsTableTableManager(_db, _db.noteRows);
  $$NoteBlockRowsTableTableManager get noteBlockRows =>
      $$NoteBlockRowsTableTableManager(_db, _db.noteBlockRows);
  $$NoteTagRowsTableTableManager get noteTagRows =>
      $$NoteTagRowsTableTableManager(_db, _db.noteTagRows);
  $$TemplateRowsTableTableManager get templateRows =>
      $$TemplateRowsTableTableManager(_db, _db.templateRows);
  $$EventRowsTableTableManager get eventRows =>
      $$EventRowsTableTableManager(_db, _db.eventRows);
  $$TaskRowsTableTableManager get taskRows =>
      $$TaskRowsTableTableManager(_db, _db.taskRows);
  $$MemberRowsTableTableManager get memberRows =>
      $$MemberRowsTableTableManager(_db, _db.memberRows);
  $$OutboxRowsTableTableManager get outboxRows =>
      $$OutboxRowsTableTableManager(_db, _db.outboxRows);
  $$EventNoteRowsTableTableManager get eventNoteRows =>
      $$EventNoteRowsTableTableManager(_db, _db.eventNoteRows);
  $$NoteAttachmentRowsTableTableManager get noteAttachmentRows =>
      $$NoteAttachmentRowsTableTableManager(_db, _db.noteAttachmentRows);
  $$SyncCursorRowsTableTableManager get syncCursorRows =>
      $$SyncCursorRowsTableTableManager(_db, _db.syncCursorRows);
  $$SyncDeferredRowsTableTableManager get syncDeferredRows =>
      $$SyncDeferredRowsTableTableManager(_db, _db.syncDeferredRows);
  $$SyncLogRowsTableTableManager get syncLogRows =>
      $$SyncLogRowsTableTableManager(_db, _db.syncLogRows);
  $$CommentCacheRowsTableTableManager get commentCacheRows =>
      $$CommentCacheRowsTableTableManager(_db, _db.commentCacheRows);
}
