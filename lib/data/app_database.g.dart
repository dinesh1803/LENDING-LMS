// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BorrowerGroupsTable extends BorrowerGroups
    with TableInfo<$BorrowerGroupsTable, BorrowerGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BorrowerGroupsTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    archived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'borrower_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<BorrowerGroup> instance, {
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
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BorrowerGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BorrowerGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BorrowerGroupsTable createAlias(String alias) {
    return $BorrowerGroupsTable(attachedDatabase, alias);
  }
}

class BorrowerGroup extends DataClass implements Insertable<BorrowerGroup> {
  final int id;
  final String name;
  final String? description;
  final bool archived;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BorrowerGroup({
    required this.id,
    required this.name,
    this.description,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['archived'] = Variable<bool>(archived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BorrowerGroupsCompanion toCompanion(bool nullToAbsent) {
    return BorrowerGroupsCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      archived: Value(archived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BorrowerGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BorrowerGroup(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      archived: serializer.fromJson<bool>(json['archived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'archived': serializer.toJson<bool>(archived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BorrowerGroup copyWith({
    int? id,
    String? name,
    Value<String?> description = const Value.absent(),
    bool? archived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BorrowerGroup(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BorrowerGroup copyWithCompanion(BorrowerGroupsCompanion data) {
    return BorrowerGroup(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BorrowerGroup(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, archived, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BorrowerGroup &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BorrowerGroupsCompanion extends UpdateCompanion<BorrowerGroup> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<bool> archived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const BorrowerGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BorrowerGroupsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.archived = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BorrowerGroup> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<bool>? archived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BorrowerGroupsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<bool>? archived,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return BorrowerGroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BorrowerGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BorrowersTable extends Borrowers
    with TableInfo<$BorrowersTable, Borrower> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BorrowersTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mobileMeta = const VerificationMeta('mobile');
  @override
  late final GeneratedColumn<String> mobile = GeneratedColumn<String>(
    'mobile',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alternateMobileMeta = const VerificationMeta(
    'alternateMobile',
  );
  @override
  late final GeneratedColumn<String> alternateMobile = GeneratedColumn<String>(
    'alternate_mobile',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES borrower_groups (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<BorrowerStatus, int> status =
      GeneratedColumn<int>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        clientDefault: () => BorrowerStatus.active.index,
      ).withConverter<BorrowerStatus>($BorrowersTable.$converterstatus);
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    mobile,
    alternateMobile,
    address,
    notes,
    photoPath,
    groupId,
    status,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'borrowers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Borrower> instance, {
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
    if (data.containsKey('mobile')) {
      context.handle(
        _mobileMeta,
        mobile.isAcceptableOrUnknown(data['mobile']!, _mobileMeta),
      );
    }
    if (data.containsKey('alternate_mobile')) {
      context.handle(
        _alternateMobileMeta,
        alternateMobile.isAcceptableOrUnknown(
          data['alternate_mobile']!,
          _alternateMobileMeta,
        ),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Borrower map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Borrower(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      mobile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mobile'],
      ),
      alternateMobile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alternate_mobile'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      ),
      status: $BorrowersTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BorrowersTable createAlias(String alias) {
    return $BorrowersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BorrowerStatus, int, int> $converterstatus =
      const EnumIndexConverter<BorrowerStatus>(BorrowerStatus.values);
}

class Borrower extends DataClass implements Insertable<Borrower> {
  final int id;
  final String name;
  final String? mobile;
  final String? alternateMobile;
  final String? address;
  final String? notes;
  final String? photoPath;
  final int? groupId;
  final BorrowerStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Borrower({
    required this.id,
    required this.name,
    this.mobile,
    this.alternateMobile,
    this.address,
    this.notes,
    this.photoPath,
    this.groupId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || mobile != null) {
      map['mobile'] = Variable<String>(mobile);
    }
    if (!nullToAbsent || alternateMobile != null) {
      map['alternate_mobile'] = Variable<String>(alternateMobile);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<int>(groupId);
    }
    {
      map['status'] = Variable<int>(
        $BorrowersTable.$converterstatus.toSql(status),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BorrowersCompanion toCompanion(bool nullToAbsent) {
    return BorrowersCompanion(
      id: Value(id),
      name: Value(name),
      mobile: mobile == null && nullToAbsent
          ? const Value.absent()
          : Value(mobile),
      alternateMobile: alternateMobile == null && nullToAbsent
          ? const Value.absent()
          : Value(alternateMobile),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Borrower.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Borrower(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      mobile: serializer.fromJson<String?>(json['mobile']),
      alternateMobile: serializer.fromJson<String?>(json['alternateMobile']),
      address: serializer.fromJson<String?>(json['address']),
      notes: serializer.fromJson<String?>(json['notes']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      groupId: serializer.fromJson<int?>(json['groupId']),
      status: $BorrowersTable.$converterstatus.fromJson(
        serializer.fromJson<int>(json['status']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'mobile': serializer.toJson<String?>(mobile),
      'alternateMobile': serializer.toJson<String?>(alternateMobile),
      'address': serializer.toJson<String?>(address),
      'notes': serializer.toJson<String?>(notes),
      'photoPath': serializer.toJson<String?>(photoPath),
      'groupId': serializer.toJson<int?>(groupId),
      'status': serializer.toJson<int>(
        $BorrowersTable.$converterstatus.toJson(status),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Borrower copyWith({
    int? id,
    String? name,
    Value<String?> mobile = const Value.absent(),
    Value<String?> alternateMobile = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    Value<int?> groupId = const Value.absent(),
    BorrowerStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Borrower(
    id: id ?? this.id,
    name: name ?? this.name,
    mobile: mobile.present ? mobile.value : this.mobile,
    alternateMobile: alternateMobile.present
        ? alternateMobile.value
        : this.alternateMobile,
    address: address.present ? address.value : this.address,
    notes: notes.present ? notes.value : this.notes,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    groupId: groupId.present ? groupId.value : this.groupId,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Borrower copyWithCompanion(BorrowersCompanion data) {
    return Borrower(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      mobile: data.mobile.present ? data.mobile.value : this.mobile,
      alternateMobile: data.alternateMobile.present
          ? data.alternateMobile.value
          : this.alternateMobile,
      address: data.address.present ? data.address.value : this.address,
      notes: data.notes.present ? data.notes.value : this.notes,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Borrower(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('mobile: $mobile, ')
          ..write('alternateMobile: $alternateMobile, ')
          ..write('address: $address, ')
          ..write('notes: $notes, ')
          ..write('photoPath: $photoPath, ')
          ..write('groupId: $groupId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    mobile,
    alternateMobile,
    address,
    notes,
    photoPath,
    groupId,
    status,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Borrower &&
          other.id == this.id &&
          other.name == this.name &&
          other.mobile == this.mobile &&
          other.alternateMobile == this.alternateMobile &&
          other.address == this.address &&
          other.notes == this.notes &&
          other.photoPath == this.photoPath &&
          other.groupId == this.groupId &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BorrowersCompanion extends UpdateCompanion<Borrower> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> mobile;
  final Value<String?> alternateMobile;
  final Value<String?> address;
  final Value<String?> notes;
  final Value<String?> photoPath;
  final Value<int?> groupId;
  final Value<BorrowerStatus> status;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const BorrowersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.mobile = const Value.absent(),
    this.alternateMobile = const Value.absent(),
    this.address = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.groupId = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BorrowersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.mobile = const Value.absent(),
    this.alternateMobile = const Value.absent(),
    this.address = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.groupId = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Borrower> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? mobile,
    Expression<String>? alternateMobile,
    Expression<String>? address,
    Expression<String>? notes,
    Expression<String>? photoPath,
    Expression<int>? groupId,
    Expression<int>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (mobile != null) 'mobile': mobile,
      if (alternateMobile != null) 'alternate_mobile': alternateMobile,
      if (address != null) 'address': address,
      if (notes != null) 'notes': notes,
      if (photoPath != null) 'photo_path': photoPath,
      if (groupId != null) 'group_id': groupId,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BorrowersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? mobile,
    Value<String?>? alternateMobile,
    Value<String?>? address,
    Value<String?>? notes,
    Value<String?>? photoPath,
    Value<int?>? groupId,
    Value<BorrowerStatus>? status,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return BorrowersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      alternateMobile: alternateMobile ?? this.alternateMobile,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      photoPath: photoPath ?? this.photoPath,
      groupId: groupId ?? this.groupId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (mobile.present) {
      map['mobile'] = Variable<String>(mobile.value);
    }
    if (alternateMobile.present) {
      map['alternate_mobile'] = Variable<String>(alternateMobile.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(
        $BorrowersTable.$converterstatus.toSql(status.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BorrowersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('mobile: $mobile, ')
          ..write('alternateMobile: $alternateMobile, ')
          ..write('address: $address, ')
          ..write('notes: $notes, ')
          ..write('photoPath: $photoPath, ')
          ..write('groupId: $groupId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AuditLogsTable extends AuditLogs
    with TableInfo<$AuditLogsTable, AuditLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditLogsTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumn<int> entityId = GeneratedColumn<int>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entity,
    entityId,
    action,
    detail,
    at,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entity_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $AuditLogsTable createAlias(String alias) {
    return $AuditLogsTable(attachedDatabase, alias);
  }
}

class AuditLog extends DataClass implements Insertable<AuditLog> {
  final int id;
  final String entity;
  final int entityId;
  final String action;
  final String? detail;
  final DateTime at;
  const AuditLog({
    required this.id,
    required this.entity,
    required this.entityId,
    required this.action,
    this.detail,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity'] = Variable<String>(entity);
    map['entity_id'] = Variable<int>(entityId);
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  AuditLogsCompanion toCompanion(bool nullToAbsent) {
    return AuditLogsCompanion(
      id: Value(id),
      entity: Value(entity),
      entityId: Value(entityId),
      action: Value(action),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
      at: Value(at),
    );
  }

  factory AuditLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditLog(
      id: serializer.fromJson<int>(json['id']),
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<int>(json['entityId']),
      action: serializer.fromJson<String>(json['action']),
      detail: serializer.fromJson<String?>(json['detail']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<int>(entityId),
      'action': serializer.toJson<String>(action),
      'detail': serializer.toJson<String?>(detail),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  AuditLog copyWith({
    int? id,
    String? entity,
    int? entityId,
    String? action,
    Value<String?> detail = const Value.absent(),
    DateTime? at,
  }) => AuditLog(
    id: id ?? this.id,
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    action: action ?? this.action,
    detail: detail.present ? detail.value : this.detail,
    at: at ?? this.at,
  );
  AuditLog copyWithCompanion(AuditLogsCompanion data) {
    return AuditLog(
      id: data.id.present ? data.id.value : this.id,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      action: data.action.present ? data.action.value : this.action,
      detail: data.detail.present ? data.detail.value : this.detail,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditLog(')
          ..write('id: $id, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('detail: $detail, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, entity, entityId, action, detail, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditLog &&
          other.id == this.id &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.action == this.action &&
          other.detail == this.detail &&
          other.at == this.at);
}

class AuditLogsCompanion extends UpdateCompanion<AuditLog> {
  final Value<int> id;
  final Value<String> entity;
  final Value<int> entityId;
  final Value<String> action;
  final Value<String?> detail;
  final Value<DateTime> at;
  const AuditLogsCompanion({
    this.id = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.action = const Value.absent(),
    this.detail = const Value.absent(),
    this.at = const Value.absent(),
  });
  AuditLogsCompanion.insert({
    this.id = const Value.absent(),
    required String entity,
    required int entityId,
    required String action,
    this.detail = const Value.absent(),
    required DateTime at,
  }) : entity = Value(entity),
       entityId = Value(entityId),
       action = Value(action),
       at = Value(at);
  static Insertable<AuditLog> custom({
    Expression<int>? id,
    Expression<String>? entity,
    Expression<int>? entityId,
    Expression<String>? action,
    Expression<String>? detail,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (action != null) 'action': action,
      if (detail != null) 'detail': detail,
      if (at != null) 'at': at,
    });
  }

  AuditLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? entity,
    Value<int>? entityId,
    Value<String>? action,
    Value<String?>? detail,
    Value<DateTime>? at,
  }) {
    return AuditLogsCompanion(
      id: id ?? this.id,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      action: action ?? this.action,
      detail: detail ?? this.detail,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<int>(entityId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogsCompanion(')
          ..write('id: $id, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('detail: $detail, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $LoansTable extends Loans with TableInfo<$LoansTable, Loan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _borrowerIdMeta = const VerificationMeta(
    'borrowerId',
  );
  @override
  late final GeneratedColumn<int> borrowerId = GeneratedColumn<int>(
    'borrower_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES borrowers (id)',
    ),
  );
  static const VerificationMeta _startDayMeta = const VerificationMeta(
    'startDay',
  );
  @override
  late final GeneratedColumn<int> startDay = GeneratedColumn<int>(
    'start_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<int> method = GeneratedColumn<int>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repaymentModeMeta = const VerificationMeta(
    'repaymentMode',
  );
  @override
  late final GeneratedColumn<int> repaymentMode = GeneratedColumn<int>(
    'repayment_mode',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthlyPrincipalPaiseMeta =
      const VerificationMeta('monthlyPrincipalPaise');
  @override
  late final GeneratedColumn<int> monthlyPrincipalPaise = GeneratedColumn<int>(
    'monthly_principal_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accruedThroughDayMeta = const VerificationMeta(
    'accruedThroughDay',
  );
  @override
  late final GeneratedColumn<int> accruedThroughDay = GeneratedColumn<int>(
    'accrued_through_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    clientDefault: () => LoanStatus.active.index,
  );
  static const VerificationMeta _isOpeningBalanceMeta = const VerificationMeta(
    'isOpeningBalance',
  );
  @override
  late final GeneratedColumn<bool> isOpeningBalance = GeneratedColumn<bool>(
    'is_opening_balance',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_opening_balance" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _closedDayMeta = const VerificationMeta(
    'closedDay',
  );
  @override
  late final GeneratedColumn<int> closedDay = GeneratedColumn<int>(
    'closed_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    borrowerId,
    startDay,
    dueDay,
    method,
    repaymentMode,
    monthlyPrincipalPaise,
    accruedThroughDay,
    status,
    isOpeningBalance,
    notes,
    createdAt,
    closedDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loans';
  @override
  VerificationContext validateIntegrity(
    Insertable<Loan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('borrower_id')) {
      context.handle(
        _borrowerIdMeta,
        borrowerId.isAcceptableOrUnknown(data['borrower_id']!, _borrowerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_borrowerIdMeta);
    }
    if (data.containsKey('start_day')) {
      context.handle(
        _startDayMeta,
        startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta),
      );
    } else if (isInserting) {
      context.missing(_startDayMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('repayment_mode')) {
      context.handle(
        _repaymentModeMeta,
        repaymentMode.isAcceptableOrUnknown(
          data['repayment_mode']!,
          _repaymentModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_repaymentModeMeta);
    }
    if (data.containsKey('monthly_principal_paise')) {
      context.handle(
        _monthlyPrincipalPaiseMeta,
        monthlyPrincipalPaise.isAcceptableOrUnknown(
          data['monthly_principal_paise']!,
          _monthlyPrincipalPaiseMeta,
        ),
      );
    }
    if (data.containsKey('accrued_through_day')) {
      context.handle(
        _accruedThroughDayMeta,
        accruedThroughDay.isAcceptableOrUnknown(
          data['accrued_through_day']!,
          _accruedThroughDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accruedThroughDayMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('is_opening_balance')) {
      context.handle(
        _isOpeningBalanceMeta,
        isOpeningBalance.isAcceptableOrUnknown(
          data['is_opening_balance']!,
          _isOpeningBalanceMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('closed_day')) {
      context.handle(
        _closedDayMeta,
        closedDay.isAcceptableOrUnknown(data['closed_day']!, _closedDayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Loan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Loan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      borrowerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}borrower_id'],
      )!,
      startDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_day'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}method'],
      )!,
      repaymentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repayment_mode'],
      )!,
      monthlyPrincipalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_principal_paise'],
      ),
      accruedThroughDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accrued_through_day'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      isOpeningBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_opening_balance'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      closedDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closed_day'],
      ),
    );
  }

  @override
  $LoansTable createAlias(String alias) {
    return $LoansTable(attachedDatabase, alias);
  }
}

class Loan extends DataClass implements Insertable<Loan> {
  final int id;
  final int borrowerId;
  final int startDay;
  final int dueDay;
  final int method;
  final int repaymentMode;
  final int? monthlyPrincipalPaise;

  /// Interest is accounted for up to this day (start day, or migration date).
  final int accruedThroughDay;
  final int status;
  final bool isOpeningBalance;
  final String? notes;
  final DateTime createdAt;
  final int? closedDay;
  const Loan({
    required this.id,
    required this.borrowerId,
    required this.startDay,
    required this.dueDay,
    required this.method,
    required this.repaymentMode,
    this.monthlyPrincipalPaise,
    required this.accruedThroughDay,
    required this.status,
    required this.isOpeningBalance,
    this.notes,
    required this.createdAt,
    this.closedDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['borrower_id'] = Variable<int>(borrowerId);
    map['start_day'] = Variable<int>(startDay);
    map['due_day'] = Variable<int>(dueDay);
    map['method'] = Variable<int>(method);
    map['repayment_mode'] = Variable<int>(repaymentMode);
    if (!nullToAbsent || monthlyPrincipalPaise != null) {
      map['monthly_principal_paise'] = Variable<int>(monthlyPrincipalPaise);
    }
    map['accrued_through_day'] = Variable<int>(accruedThroughDay);
    map['status'] = Variable<int>(status);
    map['is_opening_balance'] = Variable<bool>(isOpeningBalance);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || closedDay != null) {
      map['closed_day'] = Variable<int>(closedDay);
    }
    return map;
  }

  LoansCompanion toCompanion(bool nullToAbsent) {
    return LoansCompanion(
      id: Value(id),
      borrowerId: Value(borrowerId),
      startDay: Value(startDay),
      dueDay: Value(dueDay),
      method: Value(method),
      repaymentMode: Value(repaymentMode),
      monthlyPrincipalPaise: monthlyPrincipalPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyPrincipalPaise),
      accruedThroughDay: Value(accruedThroughDay),
      status: Value(status),
      isOpeningBalance: Value(isOpeningBalance),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      closedDay: closedDay == null && nullToAbsent
          ? const Value.absent()
          : Value(closedDay),
    );
  }

  factory Loan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Loan(
      id: serializer.fromJson<int>(json['id']),
      borrowerId: serializer.fromJson<int>(json['borrowerId']),
      startDay: serializer.fromJson<int>(json['startDay']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      method: serializer.fromJson<int>(json['method']),
      repaymentMode: serializer.fromJson<int>(json['repaymentMode']),
      monthlyPrincipalPaise: serializer.fromJson<int?>(
        json['monthlyPrincipalPaise'],
      ),
      accruedThroughDay: serializer.fromJson<int>(json['accruedThroughDay']),
      status: serializer.fromJson<int>(json['status']),
      isOpeningBalance: serializer.fromJson<bool>(json['isOpeningBalance']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      closedDay: serializer.fromJson<int?>(json['closedDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'borrowerId': serializer.toJson<int>(borrowerId),
      'startDay': serializer.toJson<int>(startDay),
      'dueDay': serializer.toJson<int>(dueDay),
      'method': serializer.toJson<int>(method),
      'repaymentMode': serializer.toJson<int>(repaymentMode),
      'monthlyPrincipalPaise': serializer.toJson<int?>(monthlyPrincipalPaise),
      'accruedThroughDay': serializer.toJson<int>(accruedThroughDay),
      'status': serializer.toJson<int>(status),
      'isOpeningBalance': serializer.toJson<bool>(isOpeningBalance),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'closedDay': serializer.toJson<int?>(closedDay),
    };
  }

  Loan copyWith({
    int? id,
    int? borrowerId,
    int? startDay,
    int? dueDay,
    int? method,
    int? repaymentMode,
    Value<int?> monthlyPrincipalPaise = const Value.absent(),
    int? accruedThroughDay,
    int? status,
    bool? isOpeningBalance,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    Value<int?> closedDay = const Value.absent(),
  }) => Loan(
    id: id ?? this.id,
    borrowerId: borrowerId ?? this.borrowerId,
    startDay: startDay ?? this.startDay,
    dueDay: dueDay ?? this.dueDay,
    method: method ?? this.method,
    repaymentMode: repaymentMode ?? this.repaymentMode,
    monthlyPrincipalPaise: monthlyPrincipalPaise.present
        ? monthlyPrincipalPaise.value
        : this.monthlyPrincipalPaise,
    accruedThroughDay: accruedThroughDay ?? this.accruedThroughDay,
    status: status ?? this.status,
    isOpeningBalance: isOpeningBalance ?? this.isOpeningBalance,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    closedDay: closedDay.present ? closedDay.value : this.closedDay,
  );
  Loan copyWithCompanion(LoansCompanion data) {
    return Loan(
      id: data.id.present ? data.id.value : this.id,
      borrowerId: data.borrowerId.present
          ? data.borrowerId.value
          : this.borrowerId,
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      method: data.method.present ? data.method.value : this.method,
      repaymentMode: data.repaymentMode.present
          ? data.repaymentMode.value
          : this.repaymentMode,
      monthlyPrincipalPaise: data.monthlyPrincipalPaise.present
          ? data.monthlyPrincipalPaise.value
          : this.monthlyPrincipalPaise,
      accruedThroughDay: data.accruedThroughDay.present
          ? data.accruedThroughDay.value
          : this.accruedThroughDay,
      status: data.status.present ? data.status.value : this.status,
      isOpeningBalance: data.isOpeningBalance.present
          ? data.isOpeningBalance.value
          : this.isOpeningBalance,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      closedDay: data.closedDay.present ? data.closedDay.value : this.closedDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Loan(')
          ..write('id: $id, ')
          ..write('borrowerId: $borrowerId, ')
          ..write('startDay: $startDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('method: $method, ')
          ..write('repaymentMode: $repaymentMode, ')
          ..write('monthlyPrincipalPaise: $monthlyPrincipalPaise, ')
          ..write('accruedThroughDay: $accruedThroughDay, ')
          ..write('status: $status, ')
          ..write('isOpeningBalance: $isOpeningBalance, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('closedDay: $closedDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    borrowerId,
    startDay,
    dueDay,
    method,
    repaymentMode,
    monthlyPrincipalPaise,
    accruedThroughDay,
    status,
    isOpeningBalance,
    notes,
    createdAt,
    closedDay,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Loan &&
          other.id == this.id &&
          other.borrowerId == this.borrowerId &&
          other.startDay == this.startDay &&
          other.dueDay == this.dueDay &&
          other.method == this.method &&
          other.repaymentMode == this.repaymentMode &&
          other.monthlyPrincipalPaise == this.monthlyPrincipalPaise &&
          other.accruedThroughDay == this.accruedThroughDay &&
          other.status == this.status &&
          other.isOpeningBalance == this.isOpeningBalance &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.closedDay == this.closedDay);
}

class LoansCompanion extends UpdateCompanion<Loan> {
  final Value<int> id;
  final Value<int> borrowerId;
  final Value<int> startDay;
  final Value<int> dueDay;
  final Value<int> method;
  final Value<int> repaymentMode;
  final Value<int?> monthlyPrincipalPaise;
  final Value<int> accruedThroughDay;
  final Value<int> status;
  final Value<bool> isOpeningBalance;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<int?> closedDay;
  const LoansCompanion({
    this.id = const Value.absent(),
    this.borrowerId = const Value.absent(),
    this.startDay = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.method = const Value.absent(),
    this.repaymentMode = const Value.absent(),
    this.monthlyPrincipalPaise = const Value.absent(),
    this.accruedThroughDay = const Value.absent(),
    this.status = const Value.absent(),
    this.isOpeningBalance = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.closedDay = const Value.absent(),
  });
  LoansCompanion.insert({
    this.id = const Value.absent(),
    required int borrowerId,
    required int startDay,
    required int dueDay,
    required int method,
    required int repaymentMode,
    this.monthlyPrincipalPaise = const Value.absent(),
    required int accruedThroughDay,
    this.status = const Value.absent(),
    this.isOpeningBalance = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    this.closedDay = const Value.absent(),
  }) : borrowerId = Value(borrowerId),
       startDay = Value(startDay),
       dueDay = Value(dueDay),
       method = Value(method),
       repaymentMode = Value(repaymentMode),
       accruedThroughDay = Value(accruedThroughDay),
       createdAt = Value(createdAt);
  static Insertable<Loan> custom({
    Expression<int>? id,
    Expression<int>? borrowerId,
    Expression<int>? startDay,
    Expression<int>? dueDay,
    Expression<int>? method,
    Expression<int>? repaymentMode,
    Expression<int>? monthlyPrincipalPaise,
    Expression<int>? accruedThroughDay,
    Expression<int>? status,
    Expression<bool>? isOpeningBalance,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? closedDay,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (borrowerId != null) 'borrower_id': borrowerId,
      if (startDay != null) 'start_day': startDay,
      if (dueDay != null) 'due_day': dueDay,
      if (method != null) 'method': method,
      if (repaymentMode != null) 'repayment_mode': repaymentMode,
      if (monthlyPrincipalPaise != null)
        'monthly_principal_paise': monthlyPrincipalPaise,
      if (accruedThroughDay != null) 'accrued_through_day': accruedThroughDay,
      if (status != null) 'status': status,
      if (isOpeningBalance != null) 'is_opening_balance': isOpeningBalance,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (closedDay != null) 'closed_day': closedDay,
    });
  }

  LoansCompanion copyWith({
    Value<int>? id,
    Value<int>? borrowerId,
    Value<int>? startDay,
    Value<int>? dueDay,
    Value<int>? method,
    Value<int>? repaymentMode,
    Value<int?>? monthlyPrincipalPaise,
    Value<int>? accruedThroughDay,
    Value<int>? status,
    Value<bool>? isOpeningBalance,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<int?>? closedDay,
  }) {
    return LoansCompanion(
      id: id ?? this.id,
      borrowerId: borrowerId ?? this.borrowerId,
      startDay: startDay ?? this.startDay,
      dueDay: dueDay ?? this.dueDay,
      method: method ?? this.method,
      repaymentMode: repaymentMode ?? this.repaymentMode,
      monthlyPrincipalPaise:
          monthlyPrincipalPaise ?? this.monthlyPrincipalPaise,
      accruedThroughDay: accruedThroughDay ?? this.accruedThroughDay,
      status: status ?? this.status,
      isOpeningBalance: isOpeningBalance ?? this.isOpeningBalance,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      closedDay: closedDay ?? this.closedDay,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (borrowerId.present) {
      map['borrower_id'] = Variable<int>(borrowerId.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<int>(startDay.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (method.present) {
      map['method'] = Variable<int>(method.value);
    }
    if (repaymentMode.present) {
      map['repayment_mode'] = Variable<int>(repaymentMode.value);
    }
    if (monthlyPrincipalPaise.present) {
      map['monthly_principal_paise'] = Variable<int>(
        monthlyPrincipalPaise.value,
      );
    }
    if (accruedThroughDay.present) {
      map['accrued_through_day'] = Variable<int>(accruedThroughDay.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (isOpeningBalance.present) {
      map['is_opening_balance'] = Variable<bool>(isOpeningBalance.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (closedDay.present) {
      map['closed_day'] = Variable<int>(closedDay.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoansCompanion(')
          ..write('id: $id, ')
          ..write('borrowerId: $borrowerId, ')
          ..write('startDay: $startDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('method: $method, ')
          ..write('repaymentMode: $repaymentMode, ')
          ..write('monthlyPrincipalPaise: $monthlyPrincipalPaise, ')
          ..write('accruedThroughDay: $accruedThroughDay, ')
          ..write('status: $status, ')
          ..write('isOpeningBalance: $isOpeningBalance, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('closedDay: $closedDay')
          ..write(')'))
        .toString();
  }
}

class $LoanRatesTable extends LoanRates
    with TableInfo<$LoanRatesTable, LoanRate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoanRatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<int> loanId = GeneratedColumn<int>(
    'loan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES loans (id)',
    ),
  );
  static const VerificationMeta _effectiveFromDayMeta = const VerificationMeta(
    'effectiveFromDay',
  );
  @override
  late final GeneratedColumn<int> effectiveFromDay = GeneratedColumn<int>(
    'effective_from_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rateBpMeta = const VerificationMeta('rateBp');
  @override
  late final GeneratedColumn<int> rateBp = GeneratedColumn<int>(
    'rate_bp',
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
    loanId,
    effectiveFromDay,
    rateBp,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loan_rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoanRate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('loan_id')) {
      context.handle(
        _loanIdMeta,
        loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loanIdMeta);
    }
    if (data.containsKey('effective_from_day')) {
      context.handle(
        _effectiveFromDayMeta,
        effectiveFromDay.isAcceptableOrUnknown(
          data['effective_from_day']!,
          _effectiveFromDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromDayMeta);
    }
    if (data.containsKey('rate_bp')) {
      context.handle(
        _rateBpMeta,
        rateBp.isAcceptableOrUnknown(data['rate_bp']!, _rateBpMeta),
      );
    } else if (isInserting) {
      context.missing(_rateBpMeta);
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
  LoanRate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanRate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      loanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_id'],
      )!,
      effectiveFromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effective_from_day'],
      )!,
      rateBp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_bp'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LoanRatesTable createAlias(String alias) {
    return $LoanRatesTable(attachedDatabase, alias);
  }
}

class LoanRate extends DataClass implements Insertable<LoanRate> {
  final int id;
  final int loanId;
  final int effectiveFromDay;
  final int rateBp;
  final DateTime createdAt;
  const LoanRate({
    required this.id,
    required this.loanId,
    required this.effectiveFromDay,
    required this.rateBp,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['loan_id'] = Variable<int>(loanId);
    map['effective_from_day'] = Variable<int>(effectiveFromDay);
    map['rate_bp'] = Variable<int>(rateBp);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LoanRatesCompanion toCompanion(bool nullToAbsent) {
    return LoanRatesCompanion(
      id: Value(id),
      loanId: Value(loanId),
      effectiveFromDay: Value(effectiveFromDay),
      rateBp: Value(rateBp),
      createdAt: Value(createdAt),
    );
  }

  factory LoanRate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanRate(
      id: serializer.fromJson<int>(json['id']),
      loanId: serializer.fromJson<int>(json['loanId']),
      effectiveFromDay: serializer.fromJson<int>(json['effectiveFromDay']),
      rateBp: serializer.fromJson<int>(json['rateBp']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'loanId': serializer.toJson<int>(loanId),
      'effectiveFromDay': serializer.toJson<int>(effectiveFromDay),
      'rateBp': serializer.toJson<int>(rateBp),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LoanRate copyWith({
    int? id,
    int? loanId,
    int? effectiveFromDay,
    int? rateBp,
    DateTime? createdAt,
  }) => LoanRate(
    id: id ?? this.id,
    loanId: loanId ?? this.loanId,
    effectiveFromDay: effectiveFromDay ?? this.effectiveFromDay,
    rateBp: rateBp ?? this.rateBp,
    createdAt: createdAt ?? this.createdAt,
  );
  LoanRate copyWithCompanion(LoanRatesCompanion data) {
    return LoanRate(
      id: data.id.present ? data.id.value : this.id,
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
      effectiveFromDay: data.effectiveFromDay.present
          ? data.effectiveFromDay.value
          : this.effectiveFromDay,
      rateBp: data.rateBp.present ? data.rateBp.value : this.rateBp,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanRate(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('effectiveFromDay: $effectiveFromDay, ')
          ..write('rateBp: $rateBp, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, loanId, effectiveFromDay, rateBp, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanRate &&
          other.id == this.id &&
          other.loanId == this.loanId &&
          other.effectiveFromDay == this.effectiveFromDay &&
          other.rateBp == this.rateBp &&
          other.createdAt == this.createdAt);
}

class LoanRatesCompanion extends UpdateCompanion<LoanRate> {
  final Value<int> id;
  final Value<int> loanId;
  final Value<int> effectiveFromDay;
  final Value<int> rateBp;
  final Value<DateTime> createdAt;
  const LoanRatesCompanion({
    this.id = const Value.absent(),
    this.loanId = const Value.absent(),
    this.effectiveFromDay = const Value.absent(),
    this.rateBp = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LoanRatesCompanion.insert({
    this.id = const Value.absent(),
    required int loanId,
    required int effectiveFromDay,
    required int rateBp,
    required DateTime createdAt,
  }) : loanId = Value(loanId),
       effectiveFromDay = Value(effectiveFromDay),
       rateBp = Value(rateBp),
       createdAt = Value(createdAt);
  static Insertable<LoanRate> custom({
    Expression<int>? id,
    Expression<int>? loanId,
    Expression<int>? effectiveFromDay,
    Expression<int>? rateBp,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loanId != null) 'loan_id': loanId,
      if (effectiveFromDay != null) 'effective_from_day': effectiveFromDay,
      if (rateBp != null) 'rate_bp': rateBp,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LoanRatesCompanion copyWith({
    Value<int>? id,
    Value<int>? loanId,
    Value<int>? effectiveFromDay,
    Value<int>? rateBp,
    Value<DateTime>? createdAt,
  }) {
    return LoanRatesCompanion(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      effectiveFromDay: effectiveFromDay ?? this.effectiveFromDay,
      rateBp: rateBp ?? this.rateBp,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (loanId.present) {
      map['loan_id'] = Variable<int>(loanId.value);
    }
    if (effectiveFromDay.present) {
      map['effective_from_day'] = Variable<int>(effectiveFromDay.value);
    }
    if (rateBp.present) {
      map['rate_bp'] = Variable<int>(rateBp.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoanRatesCompanion(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('effectiveFromDay: $effectiveFromDay, ')
          ..write('rateBp: $rateBp, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LedgerEntriesTable extends LedgerEntries
    with TableInfo<$LedgerEntriesTable, LedgerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<int> loanId = GeneratedColumn<int>(
    'loan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES loans (id)',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<int> type = GeneratedColumn<int>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effectiveDayMeta = const VerificationMeta(
    'effectiveDay',
  );
  @override
  late final GeneratedColumn<int> effectiveDay = GeneratedColumn<int>(
    'effective_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reversesIdMeta = const VerificationMeta(
    'reversesId',
  );
  @override
  late final GeneratedColumn<int> reversesId = GeneratedColumn<int>(
    'reverses_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ledger_entries (id)',
    ),
  );
  static const VerificationMeta _periodEndDayMeta = const VerificationMeta(
    'periodEndDay',
  );
  @override
  late final GeneratedColumn<int> periodEndDay = GeneratedColumn<int>(
    'period_end_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _collectionIdMeta = const VerificationMeta(
    'collectionId',
  );
  @override
  late final GeneratedColumn<int> collectionId = GeneratedColumn<int>(
    'collection_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<int> batchId = GeneratedColumn<int>(
    'batch_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    loanId,
    type,
    amountPaise,
    effectiveDay,
    reversesId,
    periodEndDay,
    collectionId,
    batchId,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('loan_id')) {
      context.handle(
        _loanIdMeta,
        loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loanIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('effective_day')) {
      context.handle(
        _effectiveDayMeta,
        effectiveDay.isAcceptableOrUnknown(
          data['effective_day']!,
          _effectiveDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveDayMeta);
    }
    if (data.containsKey('reverses_id')) {
      context.handle(
        _reversesIdMeta,
        reversesId.isAcceptableOrUnknown(data['reverses_id']!, _reversesIdMeta),
      );
    }
    if (data.containsKey('period_end_day')) {
      context.handle(
        _periodEndDayMeta,
        periodEndDay.isAcceptableOrUnknown(
          data['period_end_day']!,
          _periodEndDayMeta,
        ),
      );
    }
    if (data.containsKey('collection_id')) {
      context.handle(
        _collectionIdMeta,
        collectionId.isAcceptableOrUnknown(
          data['collection_id']!,
          _collectionIdMeta,
        ),
      );
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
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
  LedgerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      loanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      effectiveDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effective_day'],
      )!,
      reversesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reverses_id'],
      ),
      periodEndDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_end_day'],
      ),
      collectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}collection_id'],
      ),
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}batch_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LedgerEntriesTable createAlias(String alias) {
    return $LedgerEntriesTable(attachedDatabase, alias);
  }
}

class LedgerEntry extends DataClass implements Insertable<LedgerEntry> {
  final int id;
  final int loanId;
  final int type;
  final int amountPaise;
  final int effectiveDay;
  final int? reversesId;

  /// For interest accruals: the due day the interest belongs to. A partial
  /// unique index makes a second accrual for the same loan+period impossible.
  final int? periodEndDay;
  final int? collectionId;
  final int? batchId;
  final String? note;
  final DateTime createdAt;
  const LedgerEntry({
    required this.id,
    required this.loanId,
    required this.type,
    required this.amountPaise,
    required this.effectiveDay,
    this.reversesId,
    this.periodEndDay,
    this.collectionId,
    this.batchId,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['loan_id'] = Variable<int>(loanId);
    map['type'] = Variable<int>(type);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['effective_day'] = Variable<int>(effectiveDay);
    if (!nullToAbsent || reversesId != null) {
      map['reverses_id'] = Variable<int>(reversesId);
    }
    if (!nullToAbsent || periodEndDay != null) {
      map['period_end_day'] = Variable<int>(periodEndDay);
    }
    if (!nullToAbsent || collectionId != null) {
      map['collection_id'] = Variable<int>(collectionId);
    }
    if (!nullToAbsent || batchId != null) {
      map['batch_id'] = Variable<int>(batchId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LedgerEntriesCompanion toCompanion(bool nullToAbsent) {
    return LedgerEntriesCompanion(
      id: Value(id),
      loanId: Value(loanId),
      type: Value(type),
      amountPaise: Value(amountPaise),
      effectiveDay: Value(effectiveDay),
      reversesId: reversesId == null && nullToAbsent
          ? const Value.absent()
          : Value(reversesId),
      periodEndDay: periodEndDay == null && nullToAbsent
          ? const Value.absent()
          : Value(periodEndDay),
      collectionId: collectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(collectionId),
      batchId: batchId == null && nullToAbsent
          ? const Value.absent()
          : Value(batchId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory LedgerEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerEntry(
      id: serializer.fromJson<int>(json['id']),
      loanId: serializer.fromJson<int>(json['loanId']),
      type: serializer.fromJson<int>(json['type']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      effectiveDay: serializer.fromJson<int>(json['effectiveDay']),
      reversesId: serializer.fromJson<int?>(json['reversesId']),
      periodEndDay: serializer.fromJson<int?>(json['periodEndDay']),
      collectionId: serializer.fromJson<int?>(json['collectionId']),
      batchId: serializer.fromJson<int?>(json['batchId']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'loanId': serializer.toJson<int>(loanId),
      'type': serializer.toJson<int>(type),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'effectiveDay': serializer.toJson<int>(effectiveDay),
      'reversesId': serializer.toJson<int?>(reversesId),
      'periodEndDay': serializer.toJson<int?>(periodEndDay),
      'collectionId': serializer.toJson<int?>(collectionId),
      'batchId': serializer.toJson<int?>(batchId),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LedgerEntry copyWith({
    int? id,
    int? loanId,
    int? type,
    int? amountPaise,
    int? effectiveDay,
    Value<int?> reversesId = const Value.absent(),
    Value<int?> periodEndDay = const Value.absent(),
    Value<int?> collectionId = const Value.absent(),
    Value<int?> batchId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => LedgerEntry(
    id: id ?? this.id,
    loanId: loanId ?? this.loanId,
    type: type ?? this.type,
    amountPaise: amountPaise ?? this.amountPaise,
    effectiveDay: effectiveDay ?? this.effectiveDay,
    reversesId: reversesId.present ? reversesId.value : this.reversesId,
    periodEndDay: periodEndDay.present ? periodEndDay.value : this.periodEndDay,
    collectionId: collectionId.present ? collectionId.value : this.collectionId,
    batchId: batchId.present ? batchId.value : this.batchId,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  LedgerEntry copyWithCompanion(LedgerEntriesCompanion data) {
    return LedgerEntry(
      id: data.id.present ? data.id.value : this.id,
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
      type: data.type.present ? data.type.value : this.type,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      effectiveDay: data.effectiveDay.present
          ? data.effectiveDay.value
          : this.effectiveDay,
      reversesId: data.reversesId.present
          ? data.reversesId.value
          : this.reversesId,
      periodEndDay: data.periodEndDay.present
          ? data.periodEndDay.value
          : this.periodEndDay,
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntry(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('type: $type, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('effectiveDay: $effectiveDay, ')
          ..write('reversesId: $reversesId, ')
          ..write('periodEndDay: $periodEndDay, ')
          ..write('collectionId: $collectionId, ')
          ..write('batchId: $batchId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    loanId,
    type,
    amountPaise,
    effectiveDay,
    reversesId,
    periodEndDay,
    collectionId,
    batchId,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerEntry &&
          other.id == this.id &&
          other.loanId == this.loanId &&
          other.type == this.type &&
          other.amountPaise == this.amountPaise &&
          other.effectiveDay == this.effectiveDay &&
          other.reversesId == this.reversesId &&
          other.periodEndDay == this.periodEndDay &&
          other.collectionId == this.collectionId &&
          other.batchId == this.batchId &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class LedgerEntriesCompanion extends UpdateCompanion<LedgerEntry> {
  final Value<int> id;
  final Value<int> loanId;
  final Value<int> type;
  final Value<int> amountPaise;
  final Value<int> effectiveDay;
  final Value<int?> reversesId;
  final Value<int?> periodEndDay;
  final Value<int?> collectionId;
  final Value<int?> batchId;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  const LedgerEntriesCompanion({
    this.id = const Value.absent(),
    this.loanId = const Value.absent(),
    this.type = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.effectiveDay = const Value.absent(),
    this.reversesId = const Value.absent(),
    this.periodEndDay = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.batchId = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LedgerEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int loanId,
    required int type,
    required int amountPaise,
    required int effectiveDay,
    this.reversesId = const Value.absent(),
    this.periodEndDay = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.batchId = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
  }) : loanId = Value(loanId),
       type = Value(type),
       amountPaise = Value(amountPaise),
       effectiveDay = Value(effectiveDay),
       createdAt = Value(createdAt);
  static Insertable<LedgerEntry> custom({
    Expression<int>? id,
    Expression<int>? loanId,
    Expression<int>? type,
    Expression<int>? amountPaise,
    Expression<int>? effectiveDay,
    Expression<int>? reversesId,
    Expression<int>? periodEndDay,
    Expression<int>? collectionId,
    Expression<int>? batchId,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loanId != null) 'loan_id': loanId,
      if (type != null) 'type': type,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (effectiveDay != null) 'effective_day': effectiveDay,
      if (reversesId != null) 'reverses_id': reversesId,
      if (periodEndDay != null) 'period_end_day': periodEndDay,
      if (collectionId != null) 'collection_id': collectionId,
      if (batchId != null) 'batch_id': batchId,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LedgerEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? loanId,
    Value<int>? type,
    Value<int>? amountPaise,
    Value<int>? effectiveDay,
    Value<int?>? reversesId,
    Value<int?>? periodEndDay,
    Value<int?>? collectionId,
    Value<int?>? batchId,
    Value<String?>? note,
    Value<DateTime>? createdAt,
  }) {
    return LedgerEntriesCompanion(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      type: type ?? this.type,
      amountPaise: amountPaise ?? this.amountPaise,
      effectiveDay: effectiveDay ?? this.effectiveDay,
      reversesId: reversesId ?? this.reversesId,
      periodEndDay: periodEndDay ?? this.periodEndDay,
      collectionId: collectionId ?? this.collectionId,
      batchId: batchId ?? this.batchId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (loanId.present) {
      map['loan_id'] = Variable<int>(loanId.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (effectiveDay.present) {
      map['effective_day'] = Variable<int>(effectiveDay.value);
    }
    if (reversesId.present) {
      map['reverses_id'] = Variable<int>(reversesId.value);
    }
    if (periodEndDay.present) {
      map['period_end_day'] = Variable<int>(periodEndDay.value);
    }
    if (collectionId.present) {
      map['collection_id'] = Variable<int>(collectionId.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<int>(batchId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntriesCompanion(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('type: $type, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('effectiveDay: $effectiveDay, ')
          ..write('reversesId: $reversesId, ')
          ..write('periodEndDay: $periodEndDay, ')
          ..write('collectionId: $collectionId, ')
          ..write('batchId: $batchId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CollectionsTable extends Collections
    with TableInfo<$CollectionsTable, Collection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<int> loanId = GeneratedColumn<int>(
    'loan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES loans (id)',
    ),
  );
  static const VerificationMeta _borrowerIdMeta = const VerificationMeta(
    'borrowerId',
  );
  @override
  late final GeneratedColumn<int> borrowerId = GeneratedColumn<int>(
    'borrower_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES borrowers (id)',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interestPaiseMeta = const VerificationMeta(
    'interestPaise',
  );
  @override
  late final GeneratedColumn<int> interestPaise = GeneratedColumn<int>(
    'interest_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _principalPaiseMeta = const VerificationMeta(
    'principalPaise',
  );
  @override
  late final GeneratedColumn<int> principalPaise = GeneratedColumn<int>(
    'principal_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentModeMeta = const VerificationMeta(
    'paymentMode',
  );
  @override
  late final GeneratedColumn<String> paymentMode = GeneratedColumn<String>(
    'payment_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Cash'),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _reversedAtMeta = const VerificationMeta(
    'reversedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reversedAt = GeneratedColumn<DateTime>(
    'reversed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    loanId,
    borrowerId,
    day,
    interestPaise,
    principalPaise,
    paymentMode,
    note,
    createdAt,
    reversedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collections';
  @override
  VerificationContext validateIntegrity(
    Insertable<Collection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('loan_id')) {
      context.handle(
        _loanIdMeta,
        loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loanIdMeta);
    }
    if (data.containsKey('borrower_id')) {
      context.handle(
        _borrowerIdMeta,
        borrowerId.isAcceptableOrUnknown(data['borrower_id']!, _borrowerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_borrowerIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('interest_paise')) {
      context.handle(
        _interestPaiseMeta,
        interestPaise.isAcceptableOrUnknown(
          data['interest_paise']!,
          _interestPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_interestPaiseMeta);
    }
    if (data.containsKey('principal_paise')) {
      context.handle(
        _principalPaiseMeta,
        principalPaise.isAcceptableOrUnknown(
          data['principal_paise']!,
          _principalPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_principalPaiseMeta);
    }
    if (data.containsKey('payment_mode')) {
      context.handle(
        _paymentModeMeta,
        paymentMode.isAcceptableOrUnknown(
          data['payment_mode']!,
          _paymentModeMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('reversed_at')) {
      context.handle(
        _reversedAtMeta,
        reversedAt.isAcceptableOrUnknown(data['reversed_at']!, _reversedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Collection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Collection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      loanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_id'],
      )!,
      borrowerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}borrower_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      interestPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interest_paise'],
      )!,
      principalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal_paise'],
      )!,
      paymentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_mode'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      reversedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reversed_at'],
      ),
    );
  }

  @override
  $CollectionsTable createAlias(String alias) {
    return $CollectionsTable(attachedDatabase, alias);
  }
}

class Collection extends DataClass implements Insertable<Collection> {
  final int id;
  final int loanId;
  final int borrowerId;
  final int day;
  final int interestPaise;
  final int principalPaise;
  final String paymentMode;
  final String? note;
  final DateTime createdAt;
  final DateTime? reversedAt;
  const Collection({
    required this.id,
    required this.loanId,
    required this.borrowerId,
    required this.day,
    required this.interestPaise,
    required this.principalPaise,
    required this.paymentMode,
    this.note,
    required this.createdAt,
    this.reversedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['loan_id'] = Variable<int>(loanId);
    map['borrower_id'] = Variable<int>(borrowerId);
    map['day'] = Variable<int>(day);
    map['interest_paise'] = Variable<int>(interestPaise);
    map['principal_paise'] = Variable<int>(principalPaise);
    map['payment_mode'] = Variable<String>(paymentMode);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || reversedAt != null) {
      map['reversed_at'] = Variable<DateTime>(reversedAt);
    }
    return map;
  }

  CollectionsCompanion toCompanion(bool nullToAbsent) {
    return CollectionsCompanion(
      id: Value(id),
      loanId: Value(loanId),
      borrowerId: Value(borrowerId),
      day: Value(day),
      interestPaise: Value(interestPaise),
      principalPaise: Value(principalPaise),
      paymentMode: Value(paymentMode),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      reversedAt: reversedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reversedAt),
    );
  }

  factory Collection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Collection(
      id: serializer.fromJson<int>(json['id']),
      loanId: serializer.fromJson<int>(json['loanId']),
      borrowerId: serializer.fromJson<int>(json['borrowerId']),
      day: serializer.fromJson<int>(json['day']),
      interestPaise: serializer.fromJson<int>(json['interestPaise']),
      principalPaise: serializer.fromJson<int>(json['principalPaise']),
      paymentMode: serializer.fromJson<String>(json['paymentMode']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      reversedAt: serializer.fromJson<DateTime?>(json['reversedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'loanId': serializer.toJson<int>(loanId),
      'borrowerId': serializer.toJson<int>(borrowerId),
      'day': serializer.toJson<int>(day),
      'interestPaise': serializer.toJson<int>(interestPaise),
      'principalPaise': serializer.toJson<int>(principalPaise),
      'paymentMode': serializer.toJson<String>(paymentMode),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'reversedAt': serializer.toJson<DateTime?>(reversedAt),
    };
  }

  Collection copyWith({
    int? id,
    int? loanId,
    int? borrowerId,
    int? day,
    int? interestPaise,
    int? principalPaise,
    String? paymentMode,
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> reversedAt = const Value.absent(),
  }) => Collection(
    id: id ?? this.id,
    loanId: loanId ?? this.loanId,
    borrowerId: borrowerId ?? this.borrowerId,
    day: day ?? this.day,
    interestPaise: interestPaise ?? this.interestPaise,
    principalPaise: principalPaise ?? this.principalPaise,
    paymentMode: paymentMode ?? this.paymentMode,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    reversedAt: reversedAt.present ? reversedAt.value : this.reversedAt,
  );
  Collection copyWithCompanion(CollectionsCompanion data) {
    return Collection(
      id: data.id.present ? data.id.value : this.id,
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
      borrowerId: data.borrowerId.present
          ? data.borrowerId.value
          : this.borrowerId,
      day: data.day.present ? data.day.value : this.day,
      interestPaise: data.interestPaise.present
          ? data.interestPaise.value
          : this.interestPaise,
      principalPaise: data.principalPaise.present
          ? data.principalPaise.value
          : this.principalPaise,
      paymentMode: data.paymentMode.present
          ? data.paymentMode.value
          : this.paymentMode,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      reversedAt: data.reversedAt.present
          ? data.reversedAt.value
          : this.reversedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Collection(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('borrowerId: $borrowerId, ')
          ..write('day: $day, ')
          ..write('interestPaise: $interestPaise, ')
          ..write('principalPaise: $principalPaise, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('reversedAt: $reversedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    loanId,
    borrowerId,
    day,
    interestPaise,
    principalPaise,
    paymentMode,
    note,
    createdAt,
    reversedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Collection &&
          other.id == this.id &&
          other.loanId == this.loanId &&
          other.borrowerId == this.borrowerId &&
          other.day == this.day &&
          other.interestPaise == this.interestPaise &&
          other.principalPaise == this.principalPaise &&
          other.paymentMode == this.paymentMode &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.reversedAt == this.reversedAt);
}

class CollectionsCompanion extends UpdateCompanion<Collection> {
  final Value<int> id;
  final Value<int> loanId;
  final Value<int> borrowerId;
  final Value<int> day;
  final Value<int> interestPaise;
  final Value<int> principalPaise;
  final Value<String> paymentMode;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime?> reversedAt;
  const CollectionsCompanion({
    this.id = const Value.absent(),
    this.loanId = const Value.absent(),
    this.borrowerId = const Value.absent(),
    this.day = const Value.absent(),
    this.interestPaise = const Value.absent(),
    this.principalPaise = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.reversedAt = const Value.absent(),
  });
  CollectionsCompanion.insert({
    this.id = const Value.absent(),
    required int loanId,
    required int borrowerId,
    required int day,
    required int interestPaise,
    required int principalPaise,
    this.paymentMode = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    this.reversedAt = const Value.absent(),
  }) : loanId = Value(loanId),
       borrowerId = Value(borrowerId),
       day = Value(day),
       interestPaise = Value(interestPaise),
       principalPaise = Value(principalPaise),
       createdAt = Value(createdAt);
  static Insertable<Collection> custom({
    Expression<int>? id,
    Expression<int>? loanId,
    Expression<int>? borrowerId,
    Expression<int>? day,
    Expression<int>? interestPaise,
    Expression<int>? principalPaise,
    Expression<String>? paymentMode,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? reversedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loanId != null) 'loan_id': loanId,
      if (borrowerId != null) 'borrower_id': borrowerId,
      if (day != null) 'day': day,
      if (interestPaise != null) 'interest_paise': interestPaise,
      if (principalPaise != null) 'principal_paise': principalPaise,
      if (paymentMode != null) 'payment_mode': paymentMode,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (reversedAt != null) 'reversed_at': reversedAt,
    });
  }

  CollectionsCompanion copyWith({
    Value<int>? id,
    Value<int>? loanId,
    Value<int>? borrowerId,
    Value<int>? day,
    Value<int>? interestPaise,
    Value<int>? principalPaise,
    Value<String>? paymentMode,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<DateTime?>? reversedAt,
  }) {
    return CollectionsCompanion(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      borrowerId: borrowerId ?? this.borrowerId,
      day: day ?? this.day,
      interestPaise: interestPaise ?? this.interestPaise,
      principalPaise: principalPaise ?? this.principalPaise,
      paymentMode: paymentMode ?? this.paymentMode,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      reversedAt: reversedAt ?? this.reversedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (loanId.present) {
      map['loan_id'] = Variable<int>(loanId.value);
    }
    if (borrowerId.present) {
      map['borrower_id'] = Variable<int>(borrowerId.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (interestPaise.present) {
      map['interest_paise'] = Variable<int>(interestPaise.value);
    }
    if (principalPaise.present) {
      map['principal_paise'] = Variable<int>(principalPaise.value);
    }
    if (paymentMode.present) {
      map['payment_mode'] = Variable<String>(paymentMode.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (reversedAt.present) {
      map['reversed_at'] = Variable<DateTime>(reversedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionsCompanion(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('borrowerId: $borrowerId, ')
          ..write('day: $day, ')
          ..write('interestPaise: $interestPaise, ')
          ..write('principalPaise: $principalPaise, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('reversedAt: $reversedAt')
          ..write(')'))
        .toString();
  }
}

class $DueSnapshotsTable extends DueSnapshots
    with TableInfo<$DueSnapshotsTable, DueSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DueSnapshotsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<String> month = GeneratedColumn<String>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<int> loanId = GeneratedColumn<int>(
    'loan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _borrowerIdMeta = const VerificationMeta(
    'borrowerId',
  );
  @override
  late final GeneratedColumn<int> borrowerId = GeneratedColumn<int>(
    'borrower_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _borrowerNameMeta = const VerificationMeta(
    'borrowerName',
  );
  @override
  late final GeneratedColumn<String> borrowerName = GeneratedColumn<String>(
    'borrower_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupNameMeta = const VerificationMeta(
    'groupName',
  );
  @override
  late final GeneratedColumn<String> groupName = GeneratedColumn<String>(
    'group_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interestDuePaiseMeta = const VerificationMeta(
    'interestDuePaise',
  );
  @override
  late final GeneratedColumn<int> interestDuePaise = GeneratedColumn<int>(
    'interest_due_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _principalDuePaiseMeta = const VerificationMeta(
    'principalDuePaise',
  );
  @override
  late final GeneratedColumn<int> principalDuePaise = GeneratedColumn<int>(
    'principal_due_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outstandingPrincipalPaiseMeta =
      const VerificationMeta('outstandingPrincipalPaise');
  @override
  late final GeneratedColumn<int> outstandingPrincipalPaise =
      GeneratedColumn<int>(
        'outstanding_principal_paise',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _generatedAtMeta = const VerificationMeta(
    'generatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> generatedAt = GeneratedColumn<DateTime>(
    'generated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    month,
    loanId,
    borrowerId,
    borrowerName,
    groupId,
    groupName,
    dueDay,
    interestDuePaise,
    principalDuePaise,
    outstandingPrincipalPaise,
    generatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'due_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<DueSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('loan_id')) {
      context.handle(
        _loanIdMeta,
        loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loanIdMeta);
    }
    if (data.containsKey('borrower_id')) {
      context.handle(
        _borrowerIdMeta,
        borrowerId.isAcceptableOrUnknown(data['borrower_id']!, _borrowerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_borrowerIdMeta);
    }
    if (data.containsKey('borrower_name')) {
      context.handle(
        _borrowerNameMeta,
        borrowerName.isAcceptableOrUnknown(
          data['borrower_name']!,
          _borrowerNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_borrowerNameMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('group_name')) {
      context.handle(
        _groupNameMeta,
        groupName.isAcceptableOrUnknown(data['group_name']!, _groupNameMeta),
      );
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('interest_due_paise')) {
      context.handle(
        _interestDuePaiseMeta,
        interestDuePaise.isAcceptableOrUnknown(
          data['interest_due_paise']!,
          _interestDuePaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_interestDuePaiseMeta);
    }
    if (data.containsKey('principal_due_paise')) {
      context.handle(
        _principalDuePaiseMeta,
        principalDuePaise.isAcceptableOrUnknown(
          data['principal_due_paise']!,
          _principalDuePaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_principalDuePaiseMeta);
    }
    if (data.containsKey('outstanding_principal_paise')) {
      context.handle(
        _outstandingPrincipalPaiseMeta,
        outstandingPrincipalPaise.isAcceptableOrUnknown(
          data['outstanding_principal_paise']!,
          _outstandingPrincipalPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outstandingPrincipalPaiseMeta);
    }
    if (data.containsKey('generated_at')) {
      context.handle(
        _generatedAtMeta,
        generatedAt.isAcceptableOrUnknown(
          data['generated_at']!,
          _generatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_generatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DueSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DueSnapshot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month'],
      )!,
      loanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_id'],
      )!,
      borrowerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}borrower_id'],
      )!,
      borrowerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}borrower_name'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      ),
      groupName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_name'],
      ),
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      interestDuePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interest_due_paise'],
      )!,
      principalDuePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal_due_paise'],
      )!,
      outstandingPrincipalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outstanding_principal_paise'],
      )!,
      generatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}generated_at'],
      )!,
    );
  }

  @override
  $DueSnapshotsTable createAlias(String alias) {
    return $DueSnapshotsTable(attachedDatabase, alias);
  }
}

class DueSnapshot extends DataClass implements Insertable<DueSnapshot> {
  final int id;
  final String month;
  final int loanId;
  final int borrowerId;
  final String borrowerName;
  final int? groupId;
  final String? groupName;
  final int dueDay;
  final int interestDuePaise;
  final int principalDuePaise;
  final int outstandingPrincipalPaise;
  final DateTime generatedAt;
  const DueSnapshot({
    required this.id,
    required this.month,
    required this.loanId,
    required this.borrowerId,
    required this.borrowerName,
    this.groupId,
    this.groupName,
    required this.dueDay,
    required this.interestDuePaise,
    required this.principalDuePaise,
    required this.outstandingPrincipalPaise,
    required this.generatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['month'] = Variable<String>(month);
    map['loan_id'] = Variable<int>(loanId);
    map['borrower_id'] = Variable<int>(borrowerId);
    map['borrower_name'] = Variable<String>(borrowerName);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<int>(groupId);
    }
    if (!nullToAbsent || groupName != null) {
      map['group_name'] = Variable<String>(groupName);
    }
    map['due_day'] = Variable<int>(dueDay);
    map['interest_due_paise'] = Variable<int>(interestDuePaise);
    map['principal_due_paise'] = Variable<int>(principalDuePaise);
    map['outstanding_principal_paise'] = Variable<int>(
      outstandingPrincipalPaise,
    );
    map['generated_at'] = Variable<DateTime>(generatedAt);
    return map;
  }

  DueSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return DueSnapshotsCompanion(
      id: Value(id),
      month: Value(month),
      loanId: Value(loanId),
      borrowerId: Value(borrowerId),
      borrowerName: Value(borrowerName),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      groupName: groupName == null && nullToAbsent
          ? const Value.absent()
          : Value(groupName),
      dueDay: Value(dueDay),
      interestDuePaise: Value(interestDuePaise),
      principalDuePaise: Value(principalDuePaise),
      outstandingPrincipalPaise: Value(outstandingPrincipalPaise),
      generatedAt: Value(generatedAt),
    );
  }

  factory DueSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DueSnapshot(
      id: serializer.fromJson<int>(json['id']),
      month: serializer.fromJson<String>(json['month']),
      loanId: serializer.fromJson<int>(json['loanId']),
      borrowerId: serializer.fromJson<int>(json['borrowerId']),
      borrowerName: serializer.fromJson<String>(json['borrowerName']),
      groupId: serializer.fromJson<int?>(json['groupId']),
      groupName: serializer.fromJson<String?>(json['groupName']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      interestDuePaise: serializer.fromJson<int>(json['interestDuePaise']),
      principalDuePaise: serializer.fromJson<int>(json['principalDuePaise']),
      outstandingPrincipalPaise: serializer.fromJson<int>(
        json['outstandingPrincipalPaise'],
      ),
      generatedAt: serializer.fromJson<DateTime>(json['generatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'month': serializer.toJson<String>(month),
      'loanId': serializer.toJson<int>(loanId),
      'borrowerId': serializer.toJson<int>(borrowerId),
      'borrowerName': serializer.toJson<String>(borrowerName),
      'groupId': serializer.toJson<int?>(groupId),
      'groupName': serializer.toJson<String?>(groupName),
      'dueDay': serializer.toJson<int>(dueDay),
      'interestDuePaise': serializer.toJson<int>(interestDuePaise),
      'principalDuePaise': serializer.toJson<int>(principalDuePaise),
      'outstandingPrincipalPaise': serializer.toJson<int>(
        outstandingPrincipalPaise,
      ),
      'generatedAt': serializer.toJson<DateTime>(generatedAt),
    };
  }

  DueSnapshot copyWith({
    int? id,
    String? month,
    int? loanId,
    int? borrowerId,
    String? borrowerName,
    Value<int?> groupId = const Value.absent(),
    Value<String?> groupName = const Value.absent(),
    int? dueDay,
    int? interestDuePaise,
    int? principalDuePaise,
    int? outstandingPrincipalPaise,
    DateTime? generatedAt,
  }) => DueSnapshot(
    id: id ?? this.id,
    month: month ?? this.month,
    loanId: loanId ?? this.loanId,
    borrowerId: borrowerId ?? this.borrowerId,
    borrowerName: borrowerName ?? this.borrowerName,
    groupId: groupId.present ? groupId.value : this.groupId,
    groupName: groupName.present ? groupName.value : this.groupName,
    dueDay: dueDay ?? this.dueDay,
    interestDuePaise: interestDuePaise ?? this.interestDuePaise,
    principalDuePaise: principalDuePaise ?? this.principalDuePaise,
    outstandingPrincipalPaise:
        outstandingPrincipalPaise ?? this.outstandingPrincipalPaise,
    generatedAt: generatedAt ?? this.generatedAt,
  );
  DueSnapshot copyWithCompanion(DueSnapshotsCompanion data) {
    return DueSnapshot(
      id: data.id.present ? data.id.value : this.id,
      month: data.month.present ? data.month.value : this.month,
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
      borrowerId: data.borrowerId.present
          ? data.borrowerId.value
          : this.borrowerId,
      borrowerName: data.borrowerName.present
          ? data.borrowerName.value
          : this.borrowerName,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      groupName: data.groupName.present ? data.groupName.value : this.groupName,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      interestDuePaise: data.interestDuePaise.present
          ? data.interestDuePaise.value
          : this.interestDuePaise,
      principalDuePaise: data.principalDuePaise.present
          ? data.principalDuePaise.value
          : this.principalDuePaise,
      outstandingPrincipalPaise: data.outstandingPrincipalPaise.present
          ? data.outstandingPrincipalPaise.value
          : this.outstandingPrincipalPaise,
      generatedAt: data.generatedAt.present
          ? data.generatedAt.value
          : this.generatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DueSnapshot(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('loanId: $loanId, ')
          ..write('borrowerId: $borrowerId, ')
          ..write('borrowerName: $borrowerName, ')
          ..write('groupId: $groupId, ')
          ..write('groupName: $groupName, ')
          ..write('dueDay: $dueDay, ')
          ..write('interestDuePaise: $interestDuePaise, ')
          ..write('principalDuePaise: $principalDuePaise, ')
          ..write('outstandingPrincipalPaise: $outstandingPrincipalPaise, ')
          ..write('generatedAt: $generatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    month,
    loanId,
    borrowerId,
    borrowerName,
    groupId,
    groupName,
    dueDay,
    interestDuePaise,
    principalDuePaise,
    outstandingPrincipalPaise,
    generatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DueSnapshot &&
          other.id == this.id &&
          other.month == this.month &&
          other.loanId == this.loanId &&
          other.borrowerId == this.borrowerId &&
          other.borrowerName == this.borrowerName &&
          other.groupId == this.groupId &&
          other.groupName == this.groupName &&
          other.dueDay == this.dueDay &&
          other.interestDuePaise == this.interestDuePaise &&
          other.principalDuePaise == this.principalDuePaise &&
          other.outstandingPrincipalPaise == this.outstandingPrincipalPaise &&
          other.generatedAt == this.generatedAt);
}

class DueSnapshotsCompanion extends UpdateCompanion<DueSnapshot> {
  final Value<int> id;
  final Value<String> month;
  final Value<int> loanId;
  final Value<int> borrowerId;
  final Value<String> borrowerName;
  final Value<int?> groupId;
  final Value<String?> groupName;
  final Value<int> dueDay;
  final Value<int> interestDuePaise;
  final Value<int> principalDuePaise;
  final Value<int> outstandingPrincipalPaise;
  final Value<DateTime> generatedAt;
  const DueSnapshotsCompanion({
    this.id = const Value.absent(),
    this.month = const Value.absent(),
    this.loanId = const Value.absent(),
    this.borrowerId = const Value.absent(),
    this.borrowerName = const Value.absent(),
    this.groupId = const Value.absent(),
    this.groupName = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.interestDuePaise = const Value.absent(),
    this.principalDuePaise = const Value.absent(),
    this.outstandingPrincipalPaise = const Value.absent(),
    this.generatedAt = const Value.absent(),
  });
  DueSnapshotsCompanion.insert({
    this.id = const Value.absent(),
    required String month,
    required int loanId,
    required int borrowerId,
    required String borrowerName,
    this.groupId = const Value.absent(),
    this.groupName = const Value.absent(),
    required int dueDay,
    required int interestDuePaise,
    required int principalDuePaise,
    required int outstandingPrincipalPaise,
    required DateTime generatedAt,
  }) : month = Value(month),
       loanId = Value(loanId),
       borrowerId = Value(borrowerId),
       borrowerName = Value(borrowerName),
       dueDay = Value(dueDay),
       interestDuePaise = Value(interestDuePaise),
       principalDuePaise = Value(principalDuePaise),
       outstandingPrincipalPaise = Value(outstandingPrincipalPaise),
       generatedAt = Value(generatedAt);
  static Insertable<DueSnapshot> custom({
    Expression<int>? id,
    Expression<String>? month,
    Expression<int>? loanId,
    Expression<int>? borrowerId,
    Expression<String>? borrowerName,
    Expression<int>? groupId,
    Expression<String>? groupName,
    Expression<int>? dueDay,
    Expression<int>? interestDuePaise,
    Expression<int>? principalDuePaise,
    Expression<int>? outstandingPrincipalPaise,
    Expression<DateTime>? generatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (month != null) 'month': month,
      if (loanId != null) 'loan_id': loanId,
      if (borrowerId != null) 'borrower_id': borrowerId,
      if (borrowerName != null) 'borrower_name': borrowerName,
      if (groupId != null) 'group_id': groupId,
      if (groupName != null) 'group_name': groupName,
      if (dueDay != null) 'due_day': dueDay,
      if (interestDuePaise != null) 'interest_due_paise': interestDuePaise,
      if (principalDuePaise != null) 'principal_due_paise': principalDuePaise,
      if (outstandingPrincipalPaise != null)
        'outstanding_principal_paise': outstandingPrincipalPaise,
      if (generatedAt != null) 'generated_at': generatedAt,
    });
  }

  DueSnapshotsCompanion copyWith({
    Value<int>? id,
    Value<String>? month,
    Value<int>? loanId,
    Value<int>? borrowerId,
    Value<String>? borrowerName,
    Value<int?>? groupId,
    Value<String?>? groupName,
    Value<int>? dueDay,
    Value<int>? interestDuePaise,
    Value<int>? principalDuePaise,
    Value<int>? outstandingPrincipalPaise,
    Value<DateTime>? generatedAt,
  }) {
    return DueSnapshotsCompanion(
      id: id ?? this.id,
      month: month ?? this.month,
      loanId: loanId ?? this.loanId,
      borrowerId: borrowerId ?? this.borrowerId,
      borrowerName: borrowerName ?? this.borrowerName,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      dueDay: dueDay ?? this.dueDay,
      interestDuePaise: interestDuePaise ?? this.interestDuePaise,
      principalDuePaise: principalDuePaise ?? this.principalDuePaise,
      outstandingPrincipalPaise:
          outstandingPrincipalPaise ?? this.outstandingPrincipalPaise,
      generatedAt: generatedAt ?? this.generatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (loanId.present) {
      map['loan_id'] = Variable<int>(loanId.value);
    }
    if (borrowerId.present) {
      map['borrower_id'] = Variable<int>(borrowerId.value);
    }
    if (borrowerName.present) {
      map['borrower_name'] = Variable<String>(borrowerName.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (groupName.present) {
      map['group_name'] = Variable<String>(groupName.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (interestDuePaise.present) {
      map['interest_due_paise'] = Variable<int>(interestDuePaise.value);
    }
    if (principalDuePaise.present) {
      map['principal_due_paise'] = Variable<int>(principalDuePaise.value);
    }
    if (outstandingPrincipalPaise.present) {
      map['outstanding_principal_paise'] = Variable<int>(
        outstandingPrincipalPaise.value,
      );
    }
    if (generatedAt.present) {
      map['generated_at'] = Variable<DateTime>(generatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DueSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('loanId: $loanId, ')
          ..write('borrowerId: $borrowerId, ')
          ..write('borrowerName: $borrowerName, ')
          ..write('groupId: $groupId, ')
          ..write('groupName: $groupName, ')
          ..write('dueDay: $dueDay, ')
          ..write('interestDuePaise: $interestDuePaise, ')
          ..write('principalDuePaise: $principalDuePaise, ')
          ..write('outstandingPrincipalPaise: $outstandingPrincipalPaise, ')
          ..write('generatedAt: $generatedAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BorrowerFilesTable extends BorrowerFiles
    with TableInfo<$BorrowerFilesTable, BorrowerFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BorrowerFilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _borrowerIdMeta = const VerificationMeta(
    'borrowerId',
  );
  @override
  late final GeneratedColumn<int> borrowerId = GeneratedColumn<int>(
    'borrower_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES borrowers (id)',
    ),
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  @override
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<Uint8List> data = GeneratedColumn<Uint8List>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.blob,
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
    borrowerId,
    kind,
    name,
    mime,
    data,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'borrower_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<BorrowerFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('borrower_id')) {
      context.handle(
        _borrowerIdMeta,
        borrowerId.isAcceptableOrUnknown(data['borrower_id']!, _borrowerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_borrowerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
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
  BorrowerFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BorrowerFile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      borrowerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}borrower_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      ),
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}data'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BorrowerFilesTable createAlias(String alias) {
    return $BorrowerFilesTable(attachedDatabase, alias);
  }
}

class BorrowerFile extends DataClass implements Insertable<BorrowerFile> {
  final int id;
  final int borrowerId;
  final int kind;
  final String name;
  final String? mime;
  final Uint8List data;
  final DateTime createdAt;
  const BorrowerFile({
    required this.id,
    required this.borrowerId,
    required this.kind,
    required this.name,
    this.mime,
    required this.data,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['borrower_id'] = Variable<int>(borrowerId);
    map['kind'] = Variable<int>(kind);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || mime != null) {
      map['mime'] = Variable<String>(mime);
    }
    map['data'] = Variable<Uint8List>(data);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BorrowerFilesCompanion toCompanion(bool nullToAbsent) {
    return BorrowerFilesCompanion(
      id: Value(id),
      borrowerId: Value(borrowerId),
      kind: Value(kind),
      name: Value(name),
      mime: mime == null && nullToAbsent ? const Value.absent() : Value(mime),
      data: Value(data),
      createdAt: Value(createdAt),
    );
  }

  factory BorrowerFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BorrowerFile(
      id: serializer.fromJson<int>(json['id']),
      borrowerId: serializer.fromJson<int>(json['borrowerId']),
      kind: serializer.fromJson<int>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      mime: serializer.fromJson<String?>(json['mime']),
      data: serializer.fromJson<Uint8List>(json['data']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'borrowerId': serializer.toJson<int>(borrowerId),
      'kind': serializer.toJson<int>(kind),
      'name': serializer.toJson<String>(name),
      'mime': serializer.toJson<String?>(mime),
      'data': serializer.toJson<Uint8List>(data),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BorrowerFile copyWith({
    int? id,
    int? borrowerId,
    int? kind,
    String? name,
    Value<String?> mime = const Value.absent(),
    Uint8List? data,
    DateTime? createdAt,
  }) => BorrowerFile(
    id: id ?? this.id,
    borrowerId: borrowerId ?? this.borrowerId,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    mime: mime.present ? mime.value : this.mime,
    data: data ?? this.data,
    createdAt: createdAt ?? this.createdAt,
  );
  BorrowerFile copyWithCompanion(BorrowerFilesCompanion data) {
    return BorrowerFile(
      id: data.id.present ? data.id.value : this.id,
      borrowerId: data.borrowerId.present
          ? data.borrowerId.value
          : this.borrowerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      mime: data.mime.present ? data.mime.value : this.mime,
      data: data.data.present ? data.data.value : this.data,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BorrowerFile(')
          ..write('id: $id, ')
          ..write('borrowerId: $borrowerId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('mime: $mime, ')
          ..write('data: $data, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    borrowerId,
    kind,
    name,
    mime,
    $driftBlobEquality.hash(data),
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BorrowerFile &&
          other.id == this.id &&
          other.borrowerId == this.borrowerId &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.mime == this.mime &&
          $driftBlobEquality.equals(other.data, this.data) &&
          other.createdAt == this.createdAt);
}

class BorrowerFilesCompanion extends UpdateCompanion<BorrowerFile> {
  final Value<int> id;
  final Value<int> borrowerId;
  final Value<int> kind;
  final Value<String> name;
  final Value<String?> mime;
  final Value<Uint8List> data;
  final Value<DateTime> createdAt;
  const BorrowerFilesCompanion({
    this.id = const Value.absent(),
    this.borrowerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.mime = const Value.absent(),
    this.data = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BorrowerFilesCompanion.insert({
    this.id = const Value.absent(),
    required int borrowerId,
    required int kind,
    required String name,
    this.mime = const Value.absent(),
    required Uint8List data,
    required DateTime createdAt,
  }) : borrowerId = Value(borrowerId),
       kind = Value(kind),
       name = Value(name),
       data = Value(data),
       createdAt = Value(createdAt);
  static Insertable<BorrowerFile> custom({
    Expression<int>? id,
    Expression<int>? borrowerId,
    Expression<int>? kind,
    Expression<String>? name,
    Expression<String>? mime,
    Expression<Uint8List>? data,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (borrowerId != null) 'borrower_id': borrowerId,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (mime != null) 'mime': mime,
      if (data != null) 'data': data,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BorrowerFilesCompanion copyWith({
    Value<int>? id,
    Value<int>? borrowerId,
    Value<int>? kind,
    Value<String>? name,
    Value<String?>? mime,
    Value<Uint8List>? data,
    Value<DateTime>? createdAt,
  }) {
    return BorrowerFilesCompanion(
      id: id ?? this.id,
      borrowerId: borrowerId ?? this.borrowerId,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      mime: mime ?? this.mime,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (borrowerId.present) {
      map['borrower_id'] = Variable<int>(borrowerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (data.present) {
      map['data'] = Variable<Uint8List>(data.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BorrowerFilesCompanion(')
          ..write('id: $id, ')
          ..write('borrowerId: $borrowerId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('mime: $mime, ')
          ..write('data: $data, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BorrowerGroupsTable borrowerGroups = $BorrowerGroupsTable(this);
  late final $BorrowersTable borrowers = $BorrowersTable(this);
  late final $AuditLogsTable auditLogs = $AuditLogsTable(this);
  late final $LoansTable loans = $LoansTable(this);
  late final $LoanRatesTable loanRates = $LoanRatesTable(this);
  late final $LedgerEntriesTable ledgerEntries = $LedgerEntriesTable(this);
  late final $CollectionsTable collections = $CollectionsTable(this);
  late final $DueSnapshotsTable dueSnapshots = $DueSnapshotsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $BorrowerFilesTable borrowerFiles = $BorrowerFilesTable(this);
  late final Index idxBorrowersName = Index(
    'idx_borrowers_name',
    'CREATE INDEX idx_borrowers_name ON borrowers (name)',
  );
  late final Index idxBorrowersMobile = Index(
    'idx_borrowers_mobile',
    'CREATE INDEX idx_borrowers_mobile ON borrowers (mobile)',
  );
  late final Index idxBorrowersGroup = Index(
    'idx_borrowers_group',
    'CREATE INDEX idx_borrowers_group ON borrowers (group_id)',
  );
  late final Index idxBorrowersStatus = Index(
    'idx_borrowers_status',
    'CREATE INDEX idx_borrowers_status ON borrowers (status)',
  );
  late final Index idxAuditEntity = Index(
    'idx_audit_entity',
    'CREATE INDEX idx_audit_entity ON audit_logs (entity, entity_id)',
  );
  late final Index idxLoansBorrower = Index(
    'idx_loans_borrower',
    'CREATE INDEX idx_loans_borrower ON loans (borrower_id)',
  );
  late final Index idxLoansStatus = Index(
    'idx_loans_status',
    'CREATE INDEX idx_loans_status ON loans (status)',
  );
  late final Index idxRatesLoan = Index(
    'idx_rates_loan',
    'CREATE INDEX idx_rates_loan ON loan_rates (loan_id)',
  );
  late final Index idxLedgerLoan = Index(
    'idx_ledger_loan',
    'CREATE INDEX idx_ledger_loan ON ledger_entries (loan_id, effective_day)',
  );
  late final Index idxCollectionsLoan = Index(
    'idx_collections_loan',
    'CREATE INDEX idx_collections_loan ON collections (loan_id)',
  );
  late final Index idxCollectionsDay = Index(
    'idx_collections_day',
    'CREATE INDEX idx_collections_day ON collections (day)',
  );
  late final Index idxSnapMonth = Index(
    'idx_snap_month',
    'CREATE INDEX idx_snap_month ON due_snapshots (month)',
  );
  late final Index idxBfilesBorrower = Index(
    'idx_bfiles_borrower',
    'CREATE INDEX idx_bfiles_borrower ON borrower_files (borrower_id, kind)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    borrowerGroups,
    borrowers,
    auditLogs,
    loans,
    loanRates,
    ledgerEntries,
    collections,
    dueSnapshots,
    appSettings,
    borrowerFiles,
    idxBorrowersName,
    idxBorrowersMobile,
    idxBorrowersGroup,
    idxBorrowersStatus,
    idxAuditEntity,
    idxLoansBorrower,
    idxLoansStatus,
    idxRatesLoan,
    idxLedgerLoan,
    idxCollectionsLoan,
    idxCollectionsDay,
    idxSnapMonth,
    idxBfilesBorrower,
  ];
}

typedef $$BorrowerGroupsTableCreateCompanionBuilder =
    BorrowerGroupsCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> description,
      Value<bool> archived,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$BorrowerGroupsTableUpdateCompanionBuilder =
    BorrowerGroupsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> description,
      Value<bool> archived,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$BorrowerGroupsTableReferences
    extends BaseReferences<_$AppDatabase, $BorrowerGroupsTable, BorrowerGroup> {
  $$BorrowerGroupsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$BorrowersTable, List<Borrower>>
  _borrowersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.borrowers,
    aliasName: 'borrower_groups__id__borrowers__group_id',
  );

  $$BorrowersTableProcessedTableManager get borrowersRefs {
    final manager = $$BorrowersTableTableManager(
      $_db,
      $_db.borrowers,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_borrowersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BorrowerGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $BorrowerGroupsTable> {
  $$BorrowerGroupsTableFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> borrowersRefs(
    Expression<bool> Function($$BorrowersTableFilterComposer f) f,
  ) {
    final $$BorrowersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.borrowers,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowersTableFilterComposer(
            $db: $db,
            $table: $db.borrowers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BorrowerGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $BorrowerGroupsTable> {
  $$BorrowerGroupsTableOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BorrowerGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BorrowerGroupsTable> {
  $$BorrowerGroupsTableAnnotationComposer({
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

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> borrowersRefs<T extends Object>(
    Expression<T> Function($$BorrowersTableAnnotationComposer a) f,
  ) {
    final $$BorrowersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.borrowers,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowersTableAnnotationComposer(
            $db: $db,
            $table: $db.borrowers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BorrowerGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BorrowerGroupsTable,
          BorrowerGroup,
          $$BorrowerGroupsTableFilterComposer,
          $$BorrowerGroupsTableOrderingComposer,
          $$BorrowerGroupsTableAnnotationComposer,
          $$BorrowerGroupsTableCreateCompanionBuilder,
          $$BorrowerGroupsTableUpdateCompanionBuilder,
          (BorrowerGroup, $$BorrowerGroupsTableReferences),
          BorrowerGroup,
          PrefetchHooks Function({bool borrowersRefs})
        > {
  $$BorrowerGroupsTableTableManager(
    _$AppDatabase db,
    $BorrowerGroupsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BorrowerGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BorrowerGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BorrowerGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BorrowerGroupsCompanion(
                id: id,
                name: name,
                description: description,
                archived: archived,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => BorrowerGroupsCompanion.insert(
                id: id,
                name: name,
                description: description,
                archived: archived,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BorrowerGroupsTable, BorrowerGroup>(table),
                  $$BorrowerGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({borrowersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (borrowersRefs) db.borrowers],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (borrowersRefs)
                    await $_getPrefetchedDataByColumns<
                      BorrowerGroup,
                      $BorrowerGroupsTable,
                      Borrower,
                      $BorrowersTable
                    >(
                      currentTable: table,
                      referencedTable: $$BorrowerGroupsTableReferences
                          ._borrowersRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$BorrowerGroupsTableReferences(
                            db,
                            table,
                            p0,
                          ).borrowersRefs,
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

typedef $$BorrowerGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BorrowerGroupsTable,
      BorrowerGroup,
      $$BorrowerGroupsTableFilterComposer,
      $$BorrowerGroupsTableOrderingComposer,
      $$BorrowerGroupsTableAnnotationComposer,
      $$BorrowerGroupsTableCreateCompanionBuilder,
      $$BorrowerGroupsTableUpdateCompanionBuilder,
      (BorrowerGroup, $$BorrowerGroupsTableReferences),
      BorrowerGroup,
      PrefetchHooks Function({bool borrowersRefs})
    >;
typedef $$BorrowersTableCreateCompanionBuilder = BorrowersCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> mobile,
  Value<String?> alternateMobile,
  Value<String?> address,
  Value<String?> notes,
  Value<String?> photoPath,
  Value<int?> groupId,
  Value<BorrowerStatus> status,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$BorrowersTableUpdateCompanionBuilder = BorrowersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> mobile,
  Value<String?> alternateMobile,
  Value<String?> address,
  Value<String?> notes,
  Value<String?> photoPath,
  Value<int?> groupId,
  Value<BorrowerStatus> status,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$BorrowersTableReferences
    extends BaseReferences<_$AppDatabase, $BorrowersTable, Borrower> {
  $$BorrowersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BorrowerGroupsTable _groupIdTable(_$AppDatabase db) =>
      db.borrowerGroups.createAlias('borrowers__group_id__borrower_groups__id');

  $$BorrowerGroupsTableProcessedTableManager? get groupId {
    final $_column = $_itemColumn<int>('group_id');
    if ($_column == null) return null;
    final manager = $$BorrowerGroupsTableTableManager(
      $_db,
      $_db.borrowerGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LoansTable, List<Loan>> _loansRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.loans,
    aliasName: 'borrowers__id__loans__borrower_id',
  );

  $$LoansTableProcessedTableManager get loansRefs {
    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.borrowerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_loansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CollectionsTable, List<Collection>>
  _collectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.collections,
    aliasName: 'borrowers__id__collections__borrower_id',
  );

  $$CollectionsTableProcessedTableManager get collectionsRefs {
    final manager = $$CollectionsTableTableManager(
      $_db,
      $_db.collections,
    ).filter((f) => f.borrowerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_collectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BorrowerFilesTable, List<BorrowerFile>>
  _borrowerFilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.borrowerFiles,
    aliasName: 'borrowers__id__borrower_files__borrower_id',
  );

  $$BorrowerFilesTableProcessedTableManager get borrowerFilesRefs {
    final manager = $$BorrowerFilesTableTableManager(
      $_db,
      $_db.borrowerFiles,
    ).filter((f) => f.borrowerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_borrowerFilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BorrowersTableFilterComposer
    extends Composer<_$AppDatabase, $BorrowersTable> {
  $$BorrowersTableFilterComposer({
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

  ColumnFilters<String> get mobile => $composableBuilder(
    column: $table.mobile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alternateMobile => $composableBuilder(
    column: $table.alternateMobile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BorrowerStatus, BorrowerStatus, int>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BorrowerGroupsTableFilterComposer get groupId {
    final $$BorrowerGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.borrowerGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowerGroupsTableFilterComposer(
            $db: $db,
            $table: $db.borrowerGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> loansRefs(
    Expression<bool> Function($$LoansTableFilterComposer f) f,
  ) {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.borrowerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> collectionsRefs(
    Expression<bool> Function($$CollectionsTableFilterComposer f) f,
  ) {
    final $$CollectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.borrowerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableFilterComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> borrowerFilesRefs(
    Expression<bool> Function($$BorrowerFilesTableFilterComposer f) f,
  ) {
    final $$BorrowerFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.borrowerFiles,
      getReferencedColumn: (t) => t.borrowerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowerFilesTableFilterComposer(
            $db: $db,
            $table: $db.borrowerFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BorrowersTableOrderingComposer
    extends Composer<_$AppDatabase, $BorrowersTable> {
  $$BorrowersTableOrderingComposer({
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

  ColumnOrderings<String> get mobile => $composableBuilder(
    column: $table.mobile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alternateMobile => $composableBuilder(
    column: $table.alternateMobile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BorrowerGroupsTableOrderingComposer get groupId {
    final $$BorrowerGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.borrowerGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowerGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.borrowerGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BorrowersTableAnnotationComposer
    extends Composer<_$AppDatabase, $BorrowersTable> {
  $$BorrowersTableAnnotationComposer({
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

  GeneratedColumn<String> get mobile =>
      $composableBuilder(column: $table.mobile, builder: (column) => column);

  GeneratedColumn<String> get alternateMobile => $composableBuilder(
    column: $table.alternateMobile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BorrowerStatus, int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BorrowerGroupsTableAnnotationComposer get groupId {
    final $$BorrowerGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.borrowerGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowerGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.borrowerGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> loansRefs<T extends Object>(
    Expression<T> Function($$LoansTableAnnotationComposer a) f,
  ) {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.borrowerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> collectionsRefs<T extends Object>(
    Expression<T> Function($$CollectionsTableAnnotationComposer a) f,
  ) {
    final $$CollectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.borrowerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> borrowerFilesRefs<T extends Object>(
    Expression<T> Function($$BorrowerFilesTableAnnotationComposer a) f,
  ) {
    final $$BorrowerFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.borrowerFiles,
      getReferencedColumn: (t) => t.borrowerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowerFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.borrowerFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BorrowersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BorrowersTable,
          Borrower,
          $$BorrowersTableFilterComposer,
          $$BorrowersTableOrderingComposer,
          $$BorrowersTableAnnotationComposer,
          $$BorrowersTableCreateCompanionBuilder,
          $$BorrowersTableUpdateCompanionBuilder,
          (Borrower, $$BorrowersTableReferences),
          Borrower,
          PrefetchHooks Function({
            bool groupId,
            bool loansRefs,
            bool collectionsRefs,
            bool borrowerFilesRefs,
          })
        > {
  $$BorrowersTableTableManager(_$AppDatabase db, $BorrowersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BorrowersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BorrowersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BorrowersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> mobile = const Value.absent(),
                Value<String?> alternateMobile = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
                Value<BorrowerStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BorrowersCompanion(
                id: id,
                name: name,
                mobile: mobile,
                alternateMobile: alternateMobile,
                address: address,
                notes: notes,
                photoPath: photoPath,
                groupId: groupId,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> mobile = const Value.absent(),
                Value<String?> alternateMobile = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
                Value<BorrowerStatus> status = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => BorrowersCompanion.insert(
                id: id,
                name: name,
                mobile: mobile,
                alternateMobile: alternateMobile,
                address: address,
                notes: notes,
                photoPath: photoPath,
                groupId: groupId,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BorrowersTable, Borrower>(table),
                  $$BorrowersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                groupId = false,
                loansRefs = false,
                collectionsRefs = false,
                borrowerFilesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (loansRefs) db.loans,
                    if (collectionsRefs) db.collections,
                    if (borrowerFilesRefs) db.borrowerFiles,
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
                        if (groupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $$BorrowersTableReferences
                                ._groupIdTable(db),
                            referencedColumn: $$BorrowersTableReferences
                                ._groupIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (loansRefs)
                        await $_getPrefetchedDataByColumns<
                          Borrower,
                          $BorrowersTable,
                          Loan,
                          $LoansTable
                        >(
                          currentTable: table,
                          referencedTable: $$BorrowersTableReferences
                              ._loansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BorrowersTableReferences(
                                db,
                                table,
                                p0,
                              ).loansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'borrower_id',
                          typedResults: items,
                        ),
                      if (collectionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Borrower,
                          $BorrowersTable,
                          Collection,
                          $CollectionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BorrowersTableReferences
                              ._collectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BorrowersTableReferences(
                                db,
                                table,
                                p0,
                              ).collectionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'borrower_id',
                          typedResults: items,
                        ),
                      if (borrowerFilesRefs)
                        await $_getPrefetchedDataByColumns<
                          Borrower,
                          $BorrowersTable,
                          BorrowerFile,
                          $BorrowerFilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BorrowersTableReferences
                              ._borrowerFilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BorrowersTableReferences(
                                db,
                                table,
                                p0,
                              ).borrowerFilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'borrower_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BorrowersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BorrowersTable,
      Borrower,
      $$BorrowersTableFilterComposer,
      $$BorrowersTableOrderingComposer,
      $$BorrowersTableAnnotationComposer,
      $$BorrowersTableCreateCompanionBuilder,
      $$BorrowersTableUpdateCompanionBuilder,
      (Borrower, $$BorrowersTableReferences),
      Borrower,
      PrefetchHooks Function({
        bool groupId,
        bool loansRefs,
        bool collectionsRefs,
        bool borrowerFilesRefs,
      })
    >;
typedef $$AuditLogsTableCreateCompanionBuilder = AuditLogsCompanion Function({
  Value<int> id,
  required String entity,
  required int entityId,
  required String action,
  Value<String?> detail,
  required DateTime at,
});
typedef $$AuditLogsTableUpdateCompanionBuilder = AuditLogsCompanion Function({
  Value<int> id,
  Value<String> entity,
  Value<int> entityId,
  Value<String> action,
  Value<String?> detail,
  Value<DateTime> at,
});

class $$AuditLogsTableFilterComposer
    extends Composer<_$AppDatabase, $AuditLogsTable> {
  $$AuditLogsTableFilterComposer({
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

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $AuditLogsTable> {
  $$AuditLogsTableOrderingComposer({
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

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuditLogsTable> {
  $$AuditLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<int> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$AuditLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuditLogsTable,
          AuditLog,
          $$AuditLogsTableFilterComposer,
          $$AuditLogsTableOrderingComposer,
          $$AuditLogsTableAnnotationComposer,
          $$AuditLogsTableCreateCompanionBuilder,
          $$AuditLogsTableUpdateCompanionBuilder,
          (AuditLog, BaseReferences<_$AppDatabase, $AuditLogsTable, AuditLog>),
          AuditLog,
          PrefetchHooks Function()
        > {
  $$AuditLogsTableTableManager(_$AppDatabase db, $AuditLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<int> entityId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => AuditLogsCompanion(
                id: id,
                entity: entity,
                entityId: entityId,
                action: action,
                detail: detail,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entity,
                required int entityId,
                required String action,
                Value<String?> detail = const Value.absent(),
                required DateTime at,
              }) => AuditLogsCompanion.insert(
                id: id,
                entity: entity,
                entityId: entityId,
                action: action,
                detail: detail,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuditLogsTable, AuditLog>(table),
                  BaseReferences<_$AppDatabase, $AuditLogsTable, AuditLog>(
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

typedef $$AuditLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuditLogsTable,
      AuditLog,
      $$AuditLogsTableFilterComposer,
      $$AuditLogsTableOrderingComposer,
      $$AuditLogsTableAnnotationComposer,
      $$AuditLogsTableCreateCompanionBuilder,
      $$AuditLogsTableUpdateCompanionBuilder,
      (AuditLog, BaseReferences<_$AppDatabase, $AuditLogsTable, AuditLog>),
      AuditLog,
      PrefetchHooks Function()
    >;
typedef $$LoansTableCreateCompanionBuilder = LoansCompanion Function({
  Value<int> id,
  required int borrowerId,
  required int startDay,
  required int dueDay,
  required int method,
  required int repaymentMode,
  Value<int?> monthlyPrincipalPaise,
  required int accruedThroughDay,
  Value<int> status,
  Value<bool> isOpeningBalance,
  Value<String?> notes,
  required DateTime createdAt,
  Value<int?> closedDay,
});
typedef $$LoansTableUpdateCompanionBuilder = LoansCompanion Function({
  Value<int> id,
  Value<int> borrowerId,
  Value<int> startDay,
  Value<int> dueDay,
  Value<int> method,
  Value<int> repaymentMode,
  Value<int?> monthlyPrincipalPaise,
  Value<int> accruedThroughDay,
  Value<int> status,
  Value<bool> isOpeningBalance,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<int?> closedDay,
});

final class $$LoansTableReferences
    extends BaseReferences<_$AppDatabase, $LoansTable, Loan> {
  $$LoansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BorrowersTable _borrowerIdTable(_$AppDatabase db) =>
      db.borrowers.createAlias('loans__borrower_id__borrowers__id');

  $$BorrowersTableProcessedTableManager get borrowerId {
    final $_column = $_itemColumn<int>('borrower_id')!;

    final manager = $$BorrowersTableTableManager(
      $_db,
      $_db.borrowers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_borrowerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LoanRatesTable, List<LoanRate>>
  _loanRatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.loanRates,
    aliasName: 'loans__id__loan_rates__loan_id',
  );

  $$LoanRatesTableProcessedTableManager get loanRatesRefs {
    final manager = $$LoanRatesTableTableManager(
      $_db,
      $_db.loanRates,
    ).filter((f) => f.loanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_loanRatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LedgerEntriesTable, List<LedgerEntry>>
  _ledgerEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ledgerEntries,
    aliasName: 'loans__id__ledger_entries__loan_id',
  );

  $$LedgerEntriesTableProcessedTableManager get ledgerEntriesRefs {
    final manager = $$LedgerEntriesTableTableManager(
      $_db,
      $_db.ledgerEntries,
    ).filter((f) => f.loanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ledgerEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CollectionsTable, List<Collection>>
  _collectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.collections,
    aliasName: 'loans__id__collections__loan_id',
  );

  $$CollectionsTableProcessedTableManager get collectionsRefs {
    final manager = $$CollectionsTableTableManager(
      $_db,
      $_db.collections,
    ).filter((f) => f.loanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_collectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LoansTableFilterComposer extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableFilterComposer({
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

  ColumnFilters<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repaymentMode => $composableBuilder(
    column: $table.repaymentMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyPrincipalPaise => $composableBuilder(
    column: $table.monthlyPrincipalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accruedThroughDay => $composableBuilder(
    column: $table.accruedThroughDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOpeningBalance => $composableBuilder(
    column: $table.isOpeningBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get closedDay => $composableBuilder(
    column: $table.closedDay,
    builder: (column) => ColumnFilters(column),
  );

  $$BorrowersTableFilterComposer get borrowerId {
    final $$BorrowersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.borrowerId,
      referencedTable: $db.borrowers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowersTableFilterComposer(
            $db: $db,
            $table: $db.borrowers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> loanRatesRefs(
    Expression<bool> Function($$LoanRatesTableFilterComposer f) f,
  ) {
    final $$LoanRatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanRates,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanRatesTableFilterComposer(
            $db: $db,
            $table: $db.loanRates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ledgerEntriesRefs(
    Expression<bool> Function($$LedgerEntriesTableFilterComposer f) f,
  ) {
    final $$LedgerEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEntriesTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> collectionsRefs(
    Expression<bool> Function($$CollectionsTableFilterComposer f) f,
  ) {
    final $$CollectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableFilterComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LoansTableOrderingComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableOrderingComposer({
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

  ColumnOrderings<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repaymentMode => $composableBuilder(
    column: $table.repaymentMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyPrincipalPaise => $composableBuilder(
    column: $table.monthlyPrincipalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accruedThroughDay => $composableBuilder(
    column: $table.accruedThroughDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOpeningBalance => $composableBuilder(
    column: $table.isOpeningBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closedDay => $composableBuilder(
    column: $table.closedDay,
    builder: (column) => ColumnOrderings(column),
  );

  $$BorrowersTableOrderingComposer get borrowerId {
    final $$BorrowersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.borrowerId,
      referencedTable: $db.borrowers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowersTableOrderingComposer(
            $db: $db,
            $table: $db.borrowers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoansTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startDay =>
      $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get repaymentMode => $composableBuilder(
    column: $table.repaymentMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyPrincipalPaise => $composableBuilder(
    column: $table.monthlyPrincipalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get accruedThroughDay => $composableBuilder(
    column: $table.accruedThroughDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isOpeningBalance => $composableBuilder(
    column: $table.isOpeningBalance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get closedDay =>
      $composableBuilder(column: $table.closedDay, builder: (column) => column);

  $$BorrowersTableAnnotationComposer get borrowerId {
    final $$BorrowersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.borrowerId,
      referencedTable: $db.borrowers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowersTableAnnotationComposer(
            $db: $db,
            $table: $db.borrowers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> loanRatesRefs<T extends Object>(
    Expression<T> Function($$LoanRatesTableAnnotationComposer a) f,
  ) {
    final $$LoanRatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanRates,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanRatesTableAnnotationComposer(
            $db: $db,
            $table: $db.loanRates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ledgerEntriesRefs<T extends Object>(
    Expression<T> Function($$LedgerEntriesTableAnnotationComposer a) f,
  ) {
    final $$LedgerEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> collectionsRefs<T extends Object>(
    Expression<T> Function($$CollectionsTableAnnotationComposer a) f,
  ) {
    final $$CollectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LoansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoansTable,
          Loan,
          $$LoansTableFilterComposer,
          $$LoansTableOrderingComposer,
          $$LoansTableAnnotationComposer,
          $$LoansTableCreateCompanionBuilder,
          $$LoansTableUpdateCompanionBuilder,
          (Loan, $$LoansTableReferences),
          Loan,
          PrefetchHooks Function({
            bool borrowerId,
            bool loanRatesRefs,
            bool ledgerEntriesRefs,
            bool collectionsRefs,
          })
        > {
  $$LoansTableTableManager(_$AppDatabase db, $LoansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> borrowerId = const Value.absent(),
                Value<int> startDay = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<int> method = const Value.absent(),
                Value<int> repaymentMode = const Value.absent(),
                Value<int?> monthlyPrincipalPaise = const Value.absent(),
                Value<int> accruedThroughDay = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<bool> isOpeningBalance = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> closedDay = const Value.absent(),
              }) => LoansCompanion(
                id: id,
                borrowerId: borrowerId,
                startDay: startDay,
                dueDay: dueDay,
                method: method,
                repaymentMode: repaymentMode,
                monthlyPrincipalPaise: monthlyPrincipalPaise,
                accruedThroughDay: accruedThroughDay,
                status: status,
                isOpeningBalance: isOpeningBalance,
                notes: notes,
                createdAt: createdAt,
                closedDay: closedDay,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int borrowerId,
                required int startDay,
                required int dueDay,
                required int method,
                required int repaymentMode,
                Value<int?> monthlyPrincipalPaise = const Value.absent(),
                required int accruedThroughDay,
                Value<int> status = const Value.absent(),
                Value<bool> isOpeningBalance = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                Value<int?> closedDay = const Value.absent(),
              }) => LoansCompanion.insert(
                id: id,
                borrowerId: borrowerId,
                startDay: startDay,
                dueDay: dueDay,
                method: method,
                repaymentMode: repaymentMode,
                monthlyPrincipalPaise: monthlyPrincipalPaise,
                accruedThroughDay: accruedThroughDay,
                status: status,
                isOpeningBalance: isOpeningBalance,
                notes: notes,
                createdAt: createdAt,
                closedDay: closedDay,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoansTable, Loan>(table),
                  $$LoansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                borrowerId = false,
                loanRatesRefs = false,
                ledgerEntriesRefs = false,
                collectionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (loanRatesRefs) db.loanRates,
                    if (ledgerEntriesRefs) db.ledgerEntries,
                    if (collectionsRefs) db.collections,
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
                        if (borrowerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.borrowerId,
                            referencedTable: $$LoansTableReferences
                                ._borrowerIdTable(db),
                            referencedColumn: $$LoansTableReferences
                                ._borrowerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (loanRatesRefs)
                        await $_getPrefetchedDataByColumns<
                          Loan,
                          $LoansTable,
                          LoanRate,
                          $LoanRatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LoansTableReferences
                              ._loanRatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LoansTableReferences(
                                db,
                                table,
                                p0,
                              ).loanRatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'loan_id',
                          typedResults: items,
                        ),
                      if (ledgerEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Loan,
                          $LoansTable,
                          LedgerEntry,
                          $LedgerEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LoansTableReferences
                              ._ledgerEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LoansTableReferences(
                                db,
                                table,
                                p0,
                              ).ledgerEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'loan_id',
                          typedResults: items,
                        ),
                      if (collectionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Loan,
                          $LoansTable,
                          Collection,
                          $CollectionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LoansTableReferences
                              ._collectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LoansTableReferences(
                                db,
                                table,
                                p0,
                              ).collectionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'loan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LoansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoansTable,
      Loan,
      $$LoansTableFilterComposer,
      $$LoansTableOrderingComposer,
      $$LoansTableAnnotationComposer,
      $$LoansTableCreateCompanionBuilder,
      $$LoansTableUpdateCompanionBuilder,
      (Loan, $$LoansTableReferences),
      Loan,
      PrefetchHooks Function({
        bool borrowerId,
        bool loanRatesRefs,
        bool ledgerEntriesRefs,
        bool collectionsRefs,
      })
    >;
typedef $$LoanRatesTableCreateCompanionBuilder = LoanRatesCompanion Function({
  Value<int> id,
  required int loanId,
  required int effectiveFromDay,
  required int rateBp,
  required DateTime createdAt,
});
typedef $$LoanRatesTableUpdateCompanionBuilder = LoanRatesCompanion Function({
  Value<int> id,
  Value<int> loanId,
  Value<int> effectiveFromDay,
  Value<int> rateBp,
  Value<DateTime> createdAt,
});

final class $$LoanRatesTableReferences
    extends BaseReferences<_$AppDatabase, $LoanRatesTable, LoanRate> {
  $$LoanRatesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LoansTable _loanIdTable(_$AppDatabase db) =>
      db.loans.createAlias('loan_rates__loan_id__loans__id');

  $$LoansTableProcessedTableManager get loanId {
    final $_column = $_itemColumn<int>('loan_id')!;

    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LoanRatesTableFilterComposer
    extends Composer<_$AppDatabase, $LoanRatesTable> {
  $$LoanRatesTableFilterComposer({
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

  ColumnFilters<int> get effectiveFromDay => $composableBuilder(
    column: $table.effectiveFromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rateBp => $composableBuilder(
    column: $table.rateBp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LoansTableFilterComposer get loanId {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $LoanRatesTable> {
  $$LoanRatesTableOrderingComposer({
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

  ColumnOrderings<int> get effectiveFromDay => $composableBuilder(
    column: $table.effectiveFromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rateBp => $composableBuilder(
    column: $table.rateBp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LoansTableOrderingComposer get loanId {
    final $$LoansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableOrderingComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoanRatesTable> {
  $$LoanRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get effectiveFromDay => $composableBuilder(
    column: $table.effectiveFromDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rateBp =>
      $composableBuilder(column: $table.rateBp, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$LoansTableAnnotationComposer get loanId {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanRatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoanRatesTable,
          LoanRate,
          $$LoanRatesTableFilterComposer,
          $$LoanRatesTableOrderingComposer,
          $$LoanRatesTableAnnotationComposer,
          $$LoanRatesTableCreateCompanionBuilder,
          $$LoanRatesTableUpdateCompanionBuilder,
          (LoanRate, $$LoanRatesTableReferences),
          LoanRate,
          PrefetchHooks Function({bool loanId})
        > {
  $$LoanRatesTableTableManager(_$AppDatabase db, $LoanRatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoanRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoanRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoanRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> loanId = const Value.absent(),
                Value<int> effectiveFromDay = const Value.absent(),
                Value<int> rateBp = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LoanRatesCompanion(
                id: id,
                loanId: loanId,
                effectiveFromDay: effectiveFromDay,
                rateBp: rateBp,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int loanId,
                required int effectiveFromDay,
                required int rateBp,
                required DateTime createdAt,
              }) => LoanRatesCompanion.insert(
                id: id,
                loanId: loanId,
                effectiveFromDay: effectiveFromDay,
                rateBp: rateBp,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoanRatesTable, LoanRate>(table),
                  $$LoanRatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({loanId = false}) {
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
                    if (loanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.loanId,
                        referencedTable: $$LoanRatesTableReferences
                            ._loanIdTable(db),
                        referencedColumn: $$LoanRatesTableReferences
                            ._loanIdTable(db)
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

typedef $$LoanRatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoanRatesTable,
      LoanRate,
      $$LoanRatesTableFilterComposer,
      $$LoanRatesTableOrderingComposer,
      $$LoanRatesTableAnnotationComposer,
      $$LoanRatesTableCreateCompanionBuilder,
      $$LoanRatesTableUpdateCompanionBuilder,
      (LoanRate, $$LoanRatesTableReferences),
      LoanRate,
      PrefetchHooks Function({bool loanId})
    >;
typedef $$LedgerEntriesTableCreateCompanionBuilder =
    LedgerEntriesCompanion Function({
      Value<int> id,
      required int loanId,
      required int type,
      required int amountPaise,
      required int effectiveDay,
      Value<int?> reversesId,
      Value<int?> periodEndDay,
      Value<int?> collectionId,
      Value<int?> batchId,
      Value<String?> note,
      required DateTime createdAt,
    });
typedef $$LedgerEntriesTableUpdateCompanionBuilder =
    LedgerEntriesCompanion Function({
      Value<int> id,
      Value<int> loanId,
      Value<int> type,
      Value<int> amountPaise,
      Value<int> effectiveDay,
      Value<int?> reversesId,
      Value<int?> periodEndDay,
      Value<int?> collectionId,
      Value<int?> batchId,
      Value<String?> note,
      Value<DateTime> createdAt,
    });

final class $$LedgerEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $LedgerEntriesTable, LedgerEntry> {
  $$LedgerEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LoansTable _loanIdTable(_$AppDatabase db) =>
      db.loans.createAlias('ledger_entries__loan_id__loans__id');

  $$LoansTableProcessedTableManager get loanId {
    final $_column = $_itemColumn<int>('loan_id')!;

    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LedgerEntriesTable _reversesIdTable(_$AppDatabase db) => db
      .ledgerEntries
      .createAlias('ledger_entries__reverses_id__ledger_entries__id');

  $$LedgerEntriesTableProcessedTableManager? get reversesId {
    final $_column = $_itemColumn<int>('reverses_id');
    if ($_column == null) return null;
    final manager = $$LedgerEntriesTableTableManager(
      $_db,
      $_db.ledgerEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reversesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LedgerEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableFilterComposer({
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

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get effectiveDay => $composableBuilder(
    column: $table.effectiveDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodEndDay => $composableBuilder(
    column: $table.periodEndDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LoansTableFilterComposer get loanId {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LedgerEntriesTableFilterComposer get reversesId {
    final $$LedgerEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reversesId,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEntriesTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LedgerEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableOrderingComposer({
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

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get effectiveDay => $composableBuilder(
    column: $table.effectiveDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodEndDay => $composableBuilder(
    column: $table.periodEndDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LoansTableOrderingComposer get loanId {
    final $$LoansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableOrderingComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LedgerEntriesTableOrderingComposer get reversesId {
    final $$LedgerEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reversesId,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LedgerEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get effectiveDay => $composableBuilder(
    column: $table.effectiveDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodEndDay => $composableBuilder(
    column: $table.periodEndDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$LoansTableAnnotationComposer get loanId {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LedgerEntriesTableAnnotationComposer get reversesId {
    final $$LedgerEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reversesId,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LedgerEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LedgerEntriesTable,
          LedgerEntry,
          $$LedgerEntriesTableFilterComposer,
          $$LedgerEntriesTableOrderingComposer,
          $$LedgerEntriesTableAnnotationComposer,
          $$LedgerEntriesTableCreateCompanionBuilder,
          $$LedgerEntriesTableUpdateCompanionBuilder,
          (LedgerEntry, $$LedgerEntriesTableReferences),
          LedgerEntry,
          PrefetchHooks Function({bool loanId, bool reversesId})
        > {
  $$LedgerEntriesTableTableManager(_$AppDatabase db, $LedgerEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> loanId = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<int> effectiveDay = const Value.absent(),
                Value<int?> reversesId = const Value.absent(),
                Value<int?> periodEndDay = const Value.absent(),
                Value<int?> collectionId = const Value.absent(),
                Value<int?> batchId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LedgerEntriesCompanion(
                id: id,
                loanId: loanId,
                type: type,
                amountPaise: amountPaise,
                effectiveDay: effectiveDay,
                reversesId: reversesId,
                periodEndDay: periodEndDay,
                collectionId: collectionId,
                batchId: batchId,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int loanId,
                required int type,
                required int amountPaise,
                required int effectiveDay,
                Value<int?> reversesId = const Value.absent(),
                Value<int?> periodEndDay = const Value.absent(),
                Value<int?> collectionId = const Value.absent(),
                Value<int?> batchId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
              }) => LedgerEntriesCompanion.insert(
                id: id,
                loanId: loanId,
                type: type,
                amountPaise: amountPaise,
                effectiveDay: effectiveDay,
                reversesId: reversesId,
                periodEndDay: periodEndDay,
                collectionId: collectionId,
                batchId: batchId,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LedgerEntriesTable, LedgerEntry>(table),
                  $$LedgerEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({loanId = false, reversesId = false}) {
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
                    if (loanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.loanId,
                        referencedTable: $$LedgerEntriesTableReferences
                            ._loanIdTable(db),
                        referencedColumn: $$LedgerEntriesTableReferences
                            ._loanIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (reversesId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.reversesId,
                        referencedTable: $$LedgerEntriesTableReferences
                            ._reversesIdTable(db),
                        referencedColumn: $$LedgerEntriesTableReferences
                            ._reversesIdTable(db)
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

typedef $$LedgerEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LedgerEntriesTable,
      LedgerEntry,
      $$LedgerEntriesTableFilterComposer,
      $$LedgerEntriesTableOrderingComposer,
      $$LedgerEntriesTableAnnotationComposer,
      $$LedgerEntriesTableCreateCompanionBuilder,
      $$LedgerEntriesTableUpdateCompanionBuilder,
      (LedgerEntry, $$LedgerEntriesTableReferences),
      LedgerEntry,
      PrefetchHooks Function({bool loanId, bool reversesId})
    >;
typedef $$CollectionsTableCreateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      required int loanId,
      required int borrowerId,
      required int day,
      required int interestPaise,
      required int principalPaise,
      Value<String> paymentMode,
      Value<String?> note,
      required DateTime createdAt,
      Value<DateTime?> reversedAt,
    });
typedef $$CollectionsTableUpdateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      Value<int> loanId,
      Value<int> borrowerId,
      Value<int> day,
      Value<int> interestPaise,
      Value<int> principalPaise,
      Value<String> paymentMode,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<DateTime?> reversedAt,
    });

final class $$CollectionsTableReferences
    extends BaseReferences<_$AppDatabase, $CollectionsTable, Collection> {
  $$CollectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LoansTable _loanIdTable(_$AppDatabase db) =>
      db.loans.createAlias('collections__loan_id__loans__id');

  $$LoansTableProcessedTableManager get loanId {
    final $_column = $_itemColumn<int>('loan_id')!;

    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BorrowersTable _borrowerIdTable(_$AppDatabase db) =>
      db.borrowers.createAlias('collections__borrower_id__borrowers__id');

  $$BorrowersTableProcessedTableManager get borrowerId {
    final $_column = $_itemColumn<int>('borrower_id')!;

    final manager = $$BorrowersTableTableManager(
      $_db,
      $_db.borrowers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_borrowerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableFilterComposer({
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

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interestPaise => $composableBuilder(
    column: $table.interestPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LoansTableFilterComposer get loanId {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BorrowersTableFilterComposer get borrowerId {
    final $$BorrowersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.borrowerId,
      referencedTable: $db.borrowers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowersTableFilterComposer(
            $db: $db,
            $table: $db.borrowers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableOrderingComposer({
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

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interestPaise => $composableBuilder(
    column: $table.interestPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LoansTableOrderingComposer get loanId {
    final $$LoansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableOrderingComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BorrowersTableOrderingComposer get borrowerId {
    final $$BorrowersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.borrowerId,
      referencedTable: $db.borrowers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowersTableOrderingComposer(
            $db: $db,
            $table: $db.borrowers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get interestPaise => $composableBuilder(
    column: $table.interestPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => column,
  );

  $$LoansTableAnnotationComposer get loanId {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BorrowersTableAnnotationComposer get borrowerId {
    final $$BorrowersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.borrowerId,
      referencedTable: $db.borrowers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowersTableAnnotationComposer(
            $db: $db,
            $table: $db.borrowers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CollectionsTable,
          Collection,
          $$CollectionsTableFilterComposer,
          $$CollectionsTableOrderingComposer,
          $$CollectionsTableAnnotationComposer,
          $$CollectionsTableCreateCompanionBuilder,
          $$CollectionsTableUpdateCompanionBuilder,
          (Collection, $$CollectionsTableReferences),
          Collection,
          PrefetchHooks Function({bool loanId, bool borrowerId})
        > {
  $$CollectionsTableTableManager(_$AppDatabase db, $CollectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> loanId = const Value.absent(),
                Value<int> borrowerId = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> interestPaise = const Value.absent(),
                Value<int> principalPaise = const Value.absent(),
                Value<String> paymentMode = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> reversedAt = const Value.absent(),
              }) => CollectionsCompanion(
                id: id,
                loanId: loanId,
                borrowerId: borrowerId,
                day: day,
                interestPaise: interestPaise,
                principalPaise: principalPaise,
                paymentMode: paymentMode,
                note: note,
                createdAt: createdAt,
                reversedAt: reversedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int loanId,
                required int borrowerId,
                required int day,
                required int interestPaise,
                required int principalPaise,
                Value<String> paymentMode = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> reversedAt = const Value.absent(),
              }) => CollectionsCompanion.insert(
                id: id,
                loanId: loanId,
                borrowerId: borrowerId,
                day: day,
                interestPaise: interestPaise,
                principalPaise: principalPaise,
                paymentMode: paymentMode,
                note: note,
                createdAt: createdAt,
                reversedAt: reversedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CollectionsTable, Collection>(table),
                  $$CollectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({loanId = false, borrowerId = false}) {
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
                    if (loanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.loanId,
                        referencedTable: $$CollectionsTableReferences
                            ._loanIdTable(db),
                        referencedColumn: $$CollectionsTableReferences
                            ._loanIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (borrowerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.borrowerId,
                        referencedTable: $$CollectionsTableReferences
                            ._borrowerIdTable(db),
                        referencedColumn: $$CollectionsTableReferences
                            ._borrowerIdTable(db)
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

typedef $$CollectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CollectionsTable,
      Collection,
      $$CollectionsTableFilterComposer,
      $$CollectionsTableOrderingComposer,
      $$CollectionsTableAnnotationComposer,
      $$CollectionsTableCreateCompanionBuilder,
      $$CollectionsTableUpdateCompanionBuilder,
      (Collection, $$CollectionsTableReferences),
      Collection,
      PrefetchHooks Function({bool loanId, bool borrowerId})
    >;
typedef $$DueSnapshotsTableCreateCompanionBuilder =
    DueSnapshotsCompanion Function({
      Value<int> id,
      required String month,
      required int loanId,
      required int borrowerId,
      required String borrowerName,
      Value<int?> groupId,
      Value<String?> groupName,
      required int dueDay,
      required int interestDuePaise,
      required int principalDuePaise,
      required int outstandingPrincipalPaise,
      required DateTime generatedAt,
    });
typedef $$DueSnapshotsTableUpdateCompanionBuilder =
    DueSnapshotsCompanion Function({
      Value<int> id,
      Value<String> month,
      Value<int> loanId,
      Value<int> borrowerId,
      Value<String> borrowerName,
      Value<int?> groupId,
      Value<String?> groupName,
      Value<int> dueDay,
      Value<int> interestDuePaise,
      Value<int> principalDuePaise,
      Value<int> outstandingPrincipalPaise,
      Value<DateTime> generatedAt,
    });

class $$DueSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $DueSnapshotsTable> {
  $$DueSnapshotsTableFilterComposer({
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

  ColumnFilters<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loanId => $composableBuilder(
    column: $table.loanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get borrowerId => $composableBuilder(
    column: $table.borrowerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get borrowerName => $composableBuilder(
    column: $table.borrowerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interestDuePaise => $composableBuilder(
    column: $table.interestDuePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get principalDuePaise => $composableBuilder(
    column: $table.principalDuePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outstandingPrincipalPaise => $composableBuilder(
    column: $table.outstandingPrincipalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DueSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $DueSnapshotsTable> {
  $$DueSnapshotsTableOrderingComposer({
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

  ColumnOrderings<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loanId => $composableBuilder(
    column: $table.loanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get borrowerId => $composableBuilder(
    column: $table.borrowerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get borrowerName => $composableBuilder(
    column: $table.borrowerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interestDuePaise => $composableBuilder(
    column: $table.interestDuePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get principalDuePaise => $composableBuilder(
    column: $table.principalDuePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outstandingPrincipalPaise => $composableBuilder(
    column: $table.outstandingPrincipalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DueSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DueSnapshotsTable> {
  $$DueSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<int> get loanId =>
      $composableBuilder(column: $table.loanId, builder: (column) => column);

  GeneratedColumn<int> get borrowerId => $composableBuilder(
    column: $table.borrowerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get borrowerName => $composableBuilder(
    column: $table.borrowerName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get groupName =>
      $composableBuilder(column: $table.groupName, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get interestDuePaise => $composableBuilder(
    column: $table.interestDuePaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get principalDuePaise => $composableBuilder(
    column: $table.principalDuePaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outstandingPrincipalPaise => $composableBuilder(
    column: $table.outstandingPrincipalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => column,
  );
}

class $$DueSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DueSnapshotsTable,
          DueSnapshot,
          $$DueSnapshotsTableFilterComposer,
          $$DueSnapshotsTableOrderingComposer,
          $$DueSnapshotsTableAnnotationComposer,
          $$DueSnapshotsTableCreateCompanionBuilder,
          $$DueSnapshotsTableUpdateCompanionBuilder,
          (
            DueSnapshot,
            BaseReferences<_$AppDatabase, $DueSnapshotsTable, DueSnapshot>,
          ),
          DueSnapshot,
          PrefetchHooks Function()
        > {
  $$DueSnapshotsTableTableManager(_$AppDatabase db, $DueSnapshotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DueSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DueSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DueSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> month = const Value.absent(),
                Value<int> loanId = const Value.absent(),
                Value<int> borrowerId = const Value.absent(),
                Value<String> borrowerName = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
                Value<String?> groupName = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<int> interestDuePaise = const Value.absent(),
                Value<int> principalDuePaise = const Value.absent(),
                Value<int> outstandingPrincipalPaise = const Value.absent(),
                Value<DateTime> generatedAt = const Value.absent(),
              }) => DueSnapshotsCompanion(
                id: id,
                month: month,
                loanId: loanId,
                borrowerId: borrowerId,
                borrowerName: borrowerName,
                groupId: groupId,
                groupName: groupName,
                dueDay: dueDay,
                interestDuePaise: interestDuePaise,
                principalDuePaise: principalDuePaise,
                outstandingPrincipalPaise: outstandingPrincipalPaise,
                generatedAt: generatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String month,
                required int loanId,
                required int borrowerId,
                required String borrowerName,
                Value<int?> groupId = const Value.absent(),
                Value<String?> groupName = const Value.absent(),
                required int dueDay,
                required int interestDuePaise,
                required int principalDuePaise,
                required int outstandingPrincipalPaise,
                required DateTime generatedAt,
              }) => DueSnapshotsCompanion.insert(
                id: id,
                month: month,
                loanId: loanId,
                borrowerId: borrowerId,
                borrowerName: borrowerName,
                groupId: groupId,
                groupName: groupName,
                dueDay: dueDay,
                interestDuePaise: interestDuePaise,
                principalDuePaise: principalDuePaise,
                outstandingPrincipalPaise: outstandingPrincipalPaise,
                generatedAt: generatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DueSnapshotsTable, DueSnapshot>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DueSnapshotsTable,
                    DueSnapshot
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DueSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DueSnapshotsTable,
      DueSnapshot,
      $$DueSnapshotsTableFilterComposer,
      $$DueSnapshotsTableOrderingComposer,
      $$DueSnapshotsTableAnnotationComposer,
      $$DueSnapshotsTableCreateCompanionBuilder,
      $$DueSnapshotsTableUpdateCompanionBuilder,
      (
        DueSnapshot,
        BaseReferences<_$AppDatabase, $DueSnapshotsTable, DueSnapshot>,
      ),
      DueSnapshot,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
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

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$BorrowerFilesTableCreateCompanionBuilder =
    BorrowerFilesCompanion Function({
      Value<int> id,
      required int borrowerId,
      required int kind,
      required String name,
      Value<String?> mime,
      required Uint8List data,
      required DateTime createdAt,
    });
typedef $$BorrowerFilesTableUpdateCompanionBuilder =
    BorrowerFilesCompanion Function({
      Value<int> id,
      Value<int> borrowerId,
      Value<int> kind,
      Value<String> name,
      Value<String?> mime,
      Value<Uint8List> data,
      Value<DateTime> createdAt,
    });

final class $$BorrowerFilesTableReferences
    extends BaseReferences<_$AppDatabase, $BorrowerFilesTable, BorrowerFile> {
  $$BorrowerFilesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BorrowersTable _borrowerIdTable(_$AppDatabase db) =>
      db.borrowers.createAlias('borrower_files__borrower_id__borrowers__id');

  $$BorrowersTableProcessedTableManager get borrowerId {
    final $_column = $_itemColumn<int>('borrower_id')!;

    final manager = $$BorrowersTableTableManager(
      $_db,
      $_db.borrowers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_borrowerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BorrowerFilesTableFilterComposer
    extends Composer<_$AppDatabase, $BorrowerFilesTable> {
  $$BorrowerFilesTableFilterComposer({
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

  ColumnFilters<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BorrowersTableFilterComposer get borrowerId {
    final $$BorrowersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.borrowerId,
      referencedTable: $db.borrowers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowersTableFilterComposer(
            $db: $db,
            $table: $db.borrowers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BorrowerFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $BorrowerFilesTable> {
  $$BorrowerFilesTableOrderingComposer({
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

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BorrowersTableOrderingComposer get borrowerId {
    final $$BorrowersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.borrowerId,
      referencedTable: $db.borrowers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowersTableOrderingComposer(
            $db: $db,
            $table: $db.borrowers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BorrowerFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BorrowerFilesTable> {
  $$BorrowerFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<Uint8List> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BorrowersTableAnnotationComposer get borrowerId {
    final $$BorrowersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.borrowerId,
      referencedTable: $db.borrowers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BorrowersTableAnnotationComposer(
            $db: $db,
            $table: $db.borrowers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BorrowerFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BorrowerFilesTable,
          BorrowerFile,
          $$BorrowerFilesTableFilterComposer,
          $$BorrowerFilesTableOrderingComposer,
          $$BorrowerFilesTableAnnotationComposer,
          $$BorrowerFilesTableCreateCompanionBuilder,
          $$BorrowerFilesTableUpdateCompanionBuilder,
          (BorrowerFile, $$BorrowerFilesTableReferences),
          BorrowerFile,
          PrefetchHooks Function({bool borrowerId})
        > {
  $$BorrowerFilesTableTableManager(_$AppDatabase db, $BorrowerFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BorrowerFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BorrowerFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BorrowerFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> borrowerId = const Value.absent(),
                Value<int> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> mime = const Value.absent(),
                Value<Uint8List> data = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BorrowerFilesCompanion(
                id: id,
                borrowerId: borrowerId,
                kind: kind,
                name: name,
                mime: mime,
                data: data,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int borrowerId,
                required int kind,
                required String name,
                Value<String?> mime = const Value.absent(),
                required Uint8List data,
                required DateTime createdAt,
              }) => BorrowerFilesCompanion.insert(
                id: id,
                borrowerId: borrowerId,
                kind: kind,
                name: name,
                mime: mime,
                data: data,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BorrowerFilesTable, BorrowerFile>(table),
                  $$BorrowerFilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({borrowerId = false}) {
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
                    if (borrowerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.borrowerId,
                        referencedTable: $$BorrowerFilesTableReferences
                            ._borrowerIdTable(db),
                        referencedColumn: $$BorrowerFilesTableReferences
                            ._borrowerIdTable(db)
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

typedef $$BorrowerFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BorrowerFilesTable,
      BorrowerFile,
      $$BorrowerFilesTableFilterComposer,
      $$BorrowerFilesTableOrderingComposer,
      $$BorrowerFilesTableAnnotationComposer,
      $$BorrowerFilesTableCreateCompanionBuilder,
      $$BorrowerFilesTableUpdateCompanionBuilder,
      (BorrowerFile, $$BorrowerFilesTableReferences),
      BorrowerFile,
      PrefetchHooks Function({bool borrowerId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BorrowerGroupsTableTableManager get borrowerGroups =>
      $$BorrowerGroupsTableTableManager(_db, _db.borrowerGroups);
  $$BorrowersTableTableManager get borrowers =>
      $$BorrowersTableTableManager(_db, _db.borrowers);
  $$AuditLogsTableTableManager get auditLogs =>
      $$AuditLogsTableTableManager(_db, _db.auditLogs);
  $$LoansTableTableManager get loans =>
      $$LoansTableTableManager(_db, _db.loans);
  $$LoanRatesTableTableManager get loanRates =>
      $$LoanRatesTableTableManager(_db, _db.loanRates);
  $$LedgerEntriesTableTableManager get ledgerEntries =>
      $$LedgerEntriesTableTableManager(_db, _db.ledgerEntries);
  $$CollectionsTableTableManager get collections =>
      $$CollectionsTableTableManager(_db, _db.collections);
  $$DueSnapshotsTableTableManager get dueSnapshots =>
      $$DueSnapshotsTableTableManager(_db, _db.dueSnapshots);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$BorrowerFilesTableTableManager get borrowerFiles =>
      $$BorrowerFilesTableTableManager(_db, _db.borrowerFiles);
}
