// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StudyGoalsTable extends StudyGoals
    with TableInfo<$StudyGoalsTable, StudyGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyGoalsTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 160,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<String> dayKey = GeneratedColumn<String>(
    'day_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 16,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMsMeta = const VerificationMeta(
    'completedAtMs',
  );
  @override
  late final GeneratedColumn<int> completedAtMs = GeneratedColumn<int>(
    'completed_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    isCompleted,
    dayKey,
    createdAtMs,
    completedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudyGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('completed_at_ms')) {
      context.handle(
        _completedAtMsMeta,
        completedAtMs.isAcceptableOrUnknown(
          data['completed_at_ms']!,
          _completedAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudyGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_key'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      completedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_ms'],
      ),
    );
  }

  @override
  $StudyGoalsTable createAlias(String alias) {
    return $StudyGoalsTable(attachedDatabase, alias);
  }
}

class StudyGoal extends DataClass implements Insertable<StudyGoal> {
  final int id;
  final String title;
  final bool isCompleted;
  final String dayKey;
  final int createdAtMs;
  final int? completedAtMs;
  const StudyGoal({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.dayKey,
    required this.createdAtMs,
    this.completedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['day_key'] = Variable<String>(dayKey);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    if (!nullToAbsent || completedAtMs != null) {
      map['completed_at_ms'] = Variable<int>(completedAtMs);
    }
    return map;
  }

  StudyGoalsCompanion toCompanion(bool nullToAbsent) {
    return StudyGoalsCompanion(
      id: Value(id),
      title: Value(title),
      isCompleted: Value(isCompleted),
      dayKey: Value(dayKey),
      createdAtMs: Value(createdAtMs),
      completedAtMs: completedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAtMs),
    );
  }

  factory StudyGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyGoal(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      dayKey: serializer.fromJson<String>(json['dayKey']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      completedAtMs: serializer.fromJson<int?>(json['completedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'dayKey': serializer.toJson<String>(dayKey),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'completedAtMs': serializer.toJson<int?>(completedAtMs),
    };
  }

  StudyGoal copyWith({
    int? id,
    String? title,
    bool? isCompleted,
    String? dayKey,
    int? createdAtMs,
    Value<int?> completedAtMs = const Value.absent(),
  }) => StudyGoal(
    id: id ?? this.id,
    title: title ?? this.title,
    isCompleted: isCompleted ?? this.isCompleted,
    dayKey: dayKey ?? this.dayKey,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    completedAtMs: completedAtMs.present
        ? completedAtMs.value
        : this.completedAtMs,
  );
  StudyGoal copyWithCompanion(StudyGoalsCompanion data) {
    return StudyGoal(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      completedAtMs: data.completedAtMs.present
          ? data.completedAtMs.value
          : this.completedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyGoal(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('dayKey: $dayKey, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('completedAtMs: $completedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, isCompleted, dayKey, createdAtMs, completedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyGoal &&
          other.id == this.id &&
          other.title == this.title &&
          other.isCompleted == this.isCompleted &&
          other.dayKey == this.dayKey &&
          other.createdAtMs == this.createdAtMs &&
          other.completedAtMs == this.completedAtMs);
}

class StudyGoalsCompanion extends UpdateCompanion<StudyGoal> {
  final Value<int> id;
  final Value<String> title;
  final Value<bool> isCompleted;
  final Value<String> dayKey;
  final Value<int> createdAtMs;
  final Value<int?> completedAtMs;
  const StudyGoalsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.completedAtMs = const Value.absent(),
  });
  StudyGoalsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.isCompleted = const Value.absent(),
    required String dayKey,
    required int createdAtMs,
    this.completedAtMs = const Value.absent(),
  }) : title = Value(title),
       dayKey = Value(dayKey),
       createdAtMs = Value(createdAtMs);
  static Insertable<StudyGoal> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<bool>? isCompleted,
    Expression<String>? dayKey,
    Expression<int>? createdAtMs,
    Expression<int>? completedAtMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (dayKey != null) 'day_key': dayKey,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (completedAtMs != null) 'completed_at_ms': completedAtMs,
    });
  }

  StudyGoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<bool>? isCompleted,
    Value<String>? dayKey,
    Value<int>? createdAtMs,
    Value<int?>? completedAtMs,
  }) {
    return StudyGoalsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      dayKey: dayKey ?? this.dayKey,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      completedAtMs: completedAtMs ?? this.completedAtMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<String>(dayKey.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (completedAtMs.present) {
      map['completed_at_ms'] = Variable<int>(completedAtMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyGoalsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('dayKey: $dayKey, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('completedAtMs: $completedAtMs')
          ..write(')'))
        .toString();
  }
}

class $FocusReflectionsTable extends FocusReflections
    with TableInfo<$FocusReflectionsTable, FocusReflection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FocusReflectionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionKindMeta = const VerificationMeta(
    'sessionKind',
  );
  @override
  late final GeneratedColumn<String> sessionKind = GeneratedColumn<String>(
    'session_kind',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _moodTagMeta = const VerificationMeta(
    'moodTag',
  );
  @override
  late final GeneratedColumn<String> moodTag = GeneratedColumn<String>(
    'mood_tag',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<String> dayKey = GeneratedColumn<String>(
    'day_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 16,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionKind,
    durationMinutes,
    moodTag,
    note,
    dayKey,
    createdAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'focus_reflections';
  @override
  VerificationContext validateIntegrity(
    Insertable<FocusReflection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_kind')) {
      context.handle(
        _sessionKindMeta,
        sessionKind.isAcceptableOrUnknown(
          data['session_kind']!,
          _sessionKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionKindMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('mood_tag')) {
      context.handle(
        _moodTagMeta,
        moodTag.isAcceptableOrUnknown(data['mood_tag']!, _moodTagMeta),
      );
    } else if (isInserting) {
      context.missing(_moodTagMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FocusReflection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FocusReflection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_kind'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      moodTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood_tag'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_key'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
    );
  }

  @override
  $FocusReflectionsTable createAlias(String alias) {
    return $FocusReflectionsTable(attachedDatabase, alias);
  }
}

class FocusReflection extends DataClass implements Insertable<FocusReflection> {
  final int id;
  final String sessionKind;
  final int durationMinutes;
  final String moodTag;
  final String note;
  final String dayKey;
  final int createdAtMs;
  const FocusReflection({
    required this.id,
    required this.sessionKind,
    required this.durationMinutes,
    required this.moodTag,
    required this.note,
    required this.dayKey,
    required this.createdAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_kind'] = Variable<String>(sessionKind);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    map['mood_tag'] = Variable<String>(moodTag);
    map['note'] = Variable<String>(note);
    map['day_key'] = Variable<String>(dayKey);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    return map;
  }

  FocusReflectionsCompanion toCompanion(bool nullToAbsent) {
    return FocusReflectionsCompanion(
      id: Value(id),
      sessionKind: Value(sessionKind),
      durationMinutes: Value(durationMinutes),
      moodTag: Value(moodTag),
      note: Value(note),
      dayKey: Value(dayKey),
      createdAtMs: Value(createdAtMs),
    );
  }

  factory FocusReflection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FocusReflection(
      id: serializer.fromJson<int>(json['id']),
      sessionKind: serializer.fromJson<String>(json['sessionKind']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      moodTag: serializer.fromJson<String>(json['moodTag']),
      note: serializer.fromJson<String>(json['note']),
      dayKey: serializer.fromJson<String>(json['dayKey']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionKind': serializer.toJson<String>(sessionKind),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'moodTag': serializer.toJson<String>(moodTag),
      'note': serializer.toJson<String>(note),
      'dayKey': serializer.toJson<String>(dayKey),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
    };
  }

  FocusReflection copyWith({
    int? id,
    String? sessionKind,
    int? durationMinutes,
    String? moodTag,
    String? note,
    String? dayKey,
    int? createdAtMs,
  }) => FocusReflection(
    id: id ?? this.id,
    sessionKind: sessionKind ?? this.sessionKind,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    moodTag: moodTag ?? this.moodTag,
    note: note ?? this.note,
    dayKey: dayKey ?? this.dayKey,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );
  FocusReflection copyWithCompanion(FocusReflectionsCompanion data) {
    return FocusReflection(
      id: data.id.present ? data.id.value : this.id,
      sessionKind: data.sessionKind.present
          ? data.sessionKind.value
          : this.sessionKind,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      moodTag: data.moodTag.present ? data.moodTag.value : this.moodTag,
      note: data.note.present ? data.note.value : this.note,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FocusReflection(')
          ..write('id: $id, ')
          ..write('sessionKind: $sessionKind, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('moodTag: $moodTag, ')
          ..write('note: $note, ')
          ..write('dayKey: $dayKey, ')
          ..write('createdAtMs: $createdAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionKind,
    durationMinutes,
    moodTag,
    note,
    dayKey,
    createdAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FocusReflection &&
          other.id == this.id &&
          other.sessionKind == this.sessionKind &&
          other.durationMinutes == this.durationMinutes &&
          other.moodTag == this.moodTag &&
          other.note == this.note &&
          other.dayKey == this.dayKey &&
          other.createdAtMs == this.createdAtMs);
}

class FocusReflectionsCompanion extends UpdateCompanion<FocusReflection> {
  final Value<int> id;
  final Value<String> sessionKind;
  final Value<int> durationMinutes;
  final Value<String> moodTag;
  final Value<String> note;
  final Value<String> dayKey;
  final Value<int> createdAtMs;
  const FocusReflectionsCompanion({
    this.id = const Value.absent(),
    this.sessionKind = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.moodTag = const Value.absent(),
    this.note = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.createdAtMs = const Value.absent(),
  });
  FocusReflectionsCompanion.insert({
    this.id = const Value.absent(),
    required String sessionKind,
    this.durationMinutes = const Value.absent(),
    required String moodTag,
    this.note = const Value.absent(),
    required String dayKey,
    required int createdAtMs,
  }) : sessionKind = Value(sessionKind),
       moodTag = Value(moodTag),
       dayKey = Value(dayKey),
       createdAtMs = Value(createdAtMs);
  static Insertable<FocusReflection> custom({
    Expression<int>? id,
    Expression<String>? sessionKind,
    Expression<int>? durationMinutes,
    Expression<String>? moodTag,
    Expression<String>? note,
    Expression<String>? dayKey,
    Expression<int>? createdAtMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionKind != null) 'session_kind': sessionKind,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (moodTag != null) 'mood_tag': moodTag,
      if (note != null) 'note': note,
      if (dayKey != null) 'day_key': dayKey,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
    });
  }

  FocusReflectionsCompanion copyWith({
    Value<int>? id,
    Value<String>? sessionKind,
    Value<int>? durationMinutes,
    Value<String>? moodTag,
    Value<String>? note,
    Value<String>? dayKey,
    Value<int>? createdAtMs,
  }) {
    return FocusReflectionsCompanion(
      id: id ?? this.id,
      sessionKind: sessionKind ?? this.sessionKind,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      moodTag: moodTag ?? this.moodTag,
      note: note ?? this.note,
      dayKey: dayKey ?? this.dayKey,
      createdAtMs: createdAtMs ?? this.createdAtMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionKind.present) {
      map['session_kind'] = Variable<String>(sessionKind.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (moodTag.present) {
      map['mood_tag'] = Variable<String>(moodTag.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<String>(dayKey.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FocusReflectionsCompanion(')
          ..write('id: $id, ')
          ..write('sessionKind: $sessionKind, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('moodTag: $moodTag, ')
          ..write('note: $note, ')
          ..write('dayKey: $dayKey, ')
          ..write('createdAtMs: $createdAtMs')
          ..write(')'))
        .toString();
  }
}

class $DetoxHistoryEntriesTable extends DetoxHistoryEntries
    with TableInfo<$DetoxHistoryEntriesTable, DetoxHistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DetoxHistoryEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<String> dayKey = GeneratedColumn<String>(
    'day_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 16,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _focusScoreMeta = const VerificationMeta(
    'focusScore',
  );
  @override
  late final GeneratedColumn<int> focusScore = GeneratedColumn<int>(
    'focus_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _screenTimeMinutesMeta = const VerificationMeta(
    'screenTimeMinutes',
  );
  @override
  late final GeneratedColumn<int> screenTimeMinutes = GeneratedColumn<int>(
    'screen_time_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distractingMinutesMeta =
      const VerificationMeta('distractingMinutes');
  @override
  late final GeneratedColumn<int> distractingMinutes = GeneratedColumn<int>(
    'distracting_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nightStreakMeta = const VerificationMeta(
    'nightStreak',
  );
  @override
  late final GeneratedColumn<int> nightStreak = GeneratedColumn<int>(
    'night_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMsMeta = const VerificationMeta(
    'recordedAtMs',
  );
  @override
  late final GeneratedColumn<int> recordedAtMs = GeneratedColumn<int>(
    'recorded_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dayKey,
    focusScore,
    screenTimeMinutes,
    distractingMinutes,
    nightStreak,
    recordedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'detox_history_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DetoxHistoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('focus_score')) {
      context.handle(
        _focusScoreMeta,
        focusScore.isAcceptableOrUnknown(data['focus_score']!, _focusScoreMeta),
      );
    } else if (isInserting) {
      context.missing(_focusScoreMeta);
    }
    if (data.containsKey('screen_time_minutes')) {
      context.handle(
        _screenTimeMinutesMeta,
        screenTimeMinutes.isAcceptableOrUnknown(
          data['screen_time_minutes']!,
          _screenTimeMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_screenTimeMinutesMeta);
    }
    if (data.containsKey('distracting_minutes')) {
      context.handle(
        _distractingMinutesMeta,
        distractingMinutes.isAcceptableOrUnknown(
          data['distracting_minutes']!,
          _distractingMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distractingMinutesMeta);
    }
    if (data.containsKey('night_streak')) {
      context.handle(
        _nightStreakMeta,
        nightStreak.isAcceptableOrUnknown(
          data['night_streak']!,
          _nightStreakMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nightStreakMeta);
    }
    if (data.containsKey('recorded_at_ms')) {
      context.handle(
        _recordedAtMsMeta,
        recordedAtMs.isAcceptableOrUnknown(
          data['recorded_at_ms']!,
          _recordedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DetoxHistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DetoxHistoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_key'],
      )!,
      focusScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}focus_score'],
      )!,
      screenTimeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}screen_time_minutes'],
      )!,
      distractingMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}distracting_minutes'],
      )!,
      nightStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}night_streak'],
      )!,
      recordedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at_ms'],
      )!,
    );
  }

  @override
  $DetoxHistoryEntriesTable createAlias(String alias) {
    return $DetoxHistoryEntriesTable(attachedDatabase, alias);
  }
}

class DetoxHistoryEntry extends DataClass
    implements Insertable<DetoxHistoryEntry> {
  final int id;
  final String dayKey;
  final int focusScore;
  final int screenTimeMinutes;
  final int distractingMinutes;
  final int nightStreak;
  final int recordedAtMs;
  const DetoxHistoryEntry({
    required this.id,
    required this.dayKey,
    required this.focusScore,
    required this.screenTimeMinutes,
    required this.distractingMinutes,
    required this.nightStreak,
    required this.recordedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['day_key'] = Variable<String>(dayKey);
    map['focus_score'] = Variable<int>(focusScore);
    map['screen_time_minutes'] = Variable<int>(screenTimeMinutes);
    map['distracting_minutes'] = Variable<int>(distractingMinutes);
    map['night_streak'] = Variable<int>(nightStreak);
    map['recorded_at_ms'] = Variable<int>(recordedAtMs);
    return map;
  }

  DetoxHistoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return DetoxHistoryEntriesCompanion(
      id: Value(id),
      dayKey: Value(dayKey),
      focusScore: Value(focusScore),
      screenTimeMinutes: Value(screenTimeMinutes),
      distractingMinutes: Value(distractingMinutes),
      nightStreak: Value(nightStreak),
      recordedAtMs: Value(recordedAtMs),
    );
  }

  factory DetoxHistoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DetoxHistoryEntry(
      id: serializer.fromJson<int>(json['id']),
      dayKey: serializer.fromJson<String>(json['dayKey']),
      focusScore: serializer.fromJson<int>(json['focusScore']),
      screenTimeMinutes: serializer.fromJson<int>(json['screenTimeMinutes']),
      distractingMinutes: serializer.fromJson<int>(json['distractingMinutes']),
      nightStreak: serializer.fromJson<int>(json['nightStreak']),
      recordedAtMs: serializer.fromJson<int>(json['recordedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dayKey': serializer.toJson<String>(dayKey),
      'focusScore': serializer.toJson<int>(focusScore),
      'screenTimeMinutes': serializer.toJson<int>(screenTimeMinutes),
      'distractingMinutes': serializer.toJson<int>(distractingMinutes),
      'nightStreak': serializer.toJson<int>(nightStreak),
      'recordedAtMs': serializer.toJson<int>(recordedAtMs),
    };
  }

  DetoxHistoryEntry copyWith({
    int? id,
    String? dayKey,
    int? focusScore,
    int? screenTimeMinutes,
    int? distractingMinutes,
    int? nightStreak,
    int? recordedAtMs,
  }) => DetoxHistoryEntry(
    id: id ?? this.id,
    dayKey: dayKey ?? this.dayKey,
    focusScore: focusScore ?? this.focusScore,
    screenTimeMinutes: screenTimeMinutes ?? this.screenTimeMinutes,
    distractingMinutes: distractingMinutes ?? this.distractingMinutes,
    nightStreak: nightStreak ?? this.nightStreak,
    recordedAtMs: recordedAtMs ?? this.recordedAtMs,
  );
  DetoxHistoryEntry copyWithCompanion(DetoxHistoryEntriesCompanion data) {
    return DetoxHistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      focusScore: data.focusScore.present
          ? data.focusScore.value
          : this.focusScore,
      screenTimeMinutes: data.screenTimeMinutes.present
          ? data.screenTimeMinutes.value
          : this.screenTimeMinutes,
      distractingMinutes: data.distractingMinutes.present
          ? data.distractingMinutes.value
          : this.distractingMinutes,
      nightStreak: data.nightStreak.present
          ? data.nightStreak.value
          : this.nightStreak,
      recordedAtMs: data.recordedAtMs.present
          ? data.recordedAtMs.value
          : this.recordedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DetoxHistoryEntry(')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('focusScore: $focusScore, ')
          ..write('screenTimeMinutes: $screenTimeMinutes, ')
          ..write('distractingMinutes: $distractingMinutes, ')
          ..write('nightStreak: $nightStreak, ')
          ..write('recordedAtMs: $recordedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dayKey,
    focusScore,
    screenTimeMinutes,
    distractingMinutes,
    nightStreak,
    recordedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DetoxHistoryEntry &&
          other.id == this.id &&
          other.dayKey == this.dayKey &&
          other.focusScore == this.focusScore &&
          other.screenTimeMinutes == this.screenTimeMinutes &&
          other.distractingMinutes == this.distractingMinutes &&
          other.nightStreak == this.nightStreak &&
          other.recordedAtMs == this.recordedAtMs);
}

class DetoxHistoryEntriesCompanion extends UpdateCompanion<DetoxHistoryEntry> {
  final Value<int> id;
  final Value<String> dayKey;
  final Value<int> focusScore;
  final Value<int> screenTimeMinutes;
  final Value<int> distractingMinutes;
  final Value<int> nightStreak;
  final Value<int> recordedAtMs;
  const DetoxHistoryEntriesCompanion({
    this.id = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.focusScore = const Value.absent(),
    this.screenTimeMinutes = const Value.absent(),
    this.distractingMinutes = const Value.absent(),
    this.nightStreak = const Value.absent(),
    this.recordedAtMs = const Value.absent(),
  });
  DetoxHistoryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String dayKey,
    required int focusScore,
    required int screenTimeMinutes,
    required int distractingMinutes,
    required int nightStreak,
    required int recordedAtMs,
  }) : dayKey = Value(dayKey),
       focusScore = Value(focusScore),
       screenTimeMinutes = Value(screenTimeMinutes),
       distractingMinutes = Value(distractingMinutes),
       nightStreak = Value(nightStreak),
       recordedAtMs = Value(recordedAtMs);
  static Insertable<DetoxHistoryEntry> custom({
    Expression<int>? id,
    Expression<String>? dayKey,
    Expression<int>? focusScore,
    Expression<int>? screenTimeMinutes,
    Expression<int>? distractingMinutes,
    Expression<int>? nightStreak,
    Expression<int>? recordedAtMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dayKey != null) 'day_key': dayKey,
      if (focusScore != null) 'focus_score': focusScore,
      if (screenTimeMinutes != null) 'screen_time_minutes': screenTimeMinutes,
      if (distractingMinutes != null) 'distracting_minutes': distractingMinutes,
      if (nightStreak != null) 'night_streak': nightStreak,
      if (recordedAtMs != null) 'recorded_at_ms': recordedAtMs,
    });
  }

  DetoxHistoryEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? dayKey,
    Value<int>? focusScore,
    Value<int>? screenTimeMinutes,
    Value<int>? distractingMinutes,
    Value<int>? nightStreak,
    Value<int>? recordedAtMs,
  }) {
    return DetoxHistoryEntriesCompanion(
      id: id ?? this.id,
      dayKey: dayKey ?? this.dayKey,
      focusScore: focusScore ?? this.focusScore,
      screenTimeMinutes: screenTimeMinutes ?? this.screenTimeMinutes,
      distractingMinutes: distractingMinutes ?? this.distractingMinutes,
      nightStreak: nightStreak ?? this.nightStreak,
      recordedAtMs: recordedAtMs ?? this.recordedAtMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<String>(dayKey.value);
    }
    if (focusScore.present) {
      map['focus_score'] = Variable<int>(focusScore.value);
    }
    if (screenTimeMinutes.present) {
      map['screen_time_minutes'] = Variable<int>(screenTimeMinutes.value);
    }
    if (distractingMinutes.present) {
      map['distracting_minutes'] = Variable<int>(distractingMinutes.value);
    }
    if (nightStreak.present) {
      map['night_streak'] = Variable<int>(nightStreak.value);
    }
    if (recordedAtMs.present) {
      map['recorded_at_ms'] = Variable<int>(recordedAtMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DetoxHistoryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('focusScore: $focusScore, ')
          ..write('screenTimeMinutes: $screenTimeMinutes, ')
          ..write('distractingMinutes: $distractingMinutes, ')
          ..write('nightStreak: $nightStreak, ')
          ..write('recordedAtMs: $recordedAtMs')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StudyGoalsTable studyGoals = $StudyGoalsTable(this);
  late final $FocusReflectionsTable focusReflections = $FocusReflectionsTable(
    this,
  );
  late final $DetoxHistoryEntriesTable detoxHistoryEntries =
      $DetoxHistoryEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    studyGoals,
    focusReflections,
    detoxHistoryEntries,
  ];
}

typedef $$StudyGoalsTableCreateCompanionBuilder = StudyGoalsCompanion Function({
  Value<int> id,
  required String title,
  Value<bool> isCompleted,
  required String dayKey,
  required int createdAtMs,
  Value<int?> completedAtMs,
});
typedef $$StudyGoalsTableUpdateCompanionBuilder = StudyGoalsCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<bool> isCompleted,
  Value<String> dayKey,
  Value<int> createdAtMs,
  Value<int?> completedAtMs,
});

class $$StudyGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $StudyGoalsTable> {
  $$StudyGoalsTableFilterComposer({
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

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StudyGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyGoalsTable> {
  $$StudyGoalsTableOrderingComposer({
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

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StudyGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyGoalsTable> {
  $$StudyGoalsTableAnnotationComposer({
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

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => column,
  );
}

class $$StudyGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudyGoalsTable,
          StudyGoal,
          $$StudyGoalsTableFilterComposer,
          $$StudyGoalsTableOrderingComposer,
          $$StudyGoalsTableAnnotationComposer,
          $$StudyGoalsTableCreateCompanionBuilder,
          $$StudyGoalsTableUpdateCompanionBuilder,
          (
            StudyGoal,
            BaseReferences<_$AppDatabase, $StudyGoalsTable, StudyGoal>,
          ),
          StudyGoal,
          PrefetchHooks Function()
        > {
  $$StudyGoalsTableTableManager(_$AppDatabase db, $StudyGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudyGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<String> dayKey = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int?> completedAtMs = const Value.absent(),
              }) => StudyGoalsCompanion(
                id: id,
                title: title,
                isCompleted: isCompleted,
                dayKey: dayKey,
                createdAtMs: createdAtMs,
                completedAtMs: completedAtMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<bool> isCompleted = const Value.absent(),
                required String dayKey,
                required int createdAtMs,
                Value<int?> completedAtMs = const Value.absent(),
              }) => StudyGoalsCompanion.insert(
                id: id,
                title: title,
                isCompleted: isCompleted,
                dayKey: dayKey,
                createdAtMs: createdAtMs,
                completedAtMs: completedAtMs,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StudyGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudyGoalsTable,
      StudyGoal,
      $$StudyGoalsTableFilterComposer,
      $$StudyGoalsTableOrderingComposer,
      $$StudyGoalsTableAnnotationComposer,
      $$StudyGoalsTableCreateCompanionBuilder,
      $$StudyGoalsTableUpdateCompanionBuilder,
      (StudyGoal, BaseReferences<_$AppDatabase, $StudyGoalsTable, StudyGoal>),
      StudyGoal,
      PrefetchHooks Function()
    >;
typedef $$FocusReflectionsTableCreateCompanionBuilder =
    FocusReflectionsCompanion Function({
      Value<int> id,
      required String sessionKind,
      Value<int> durationMinutes,
      required String moodTag,
      Value<String> note,
      required String dayKey,
      required int createdAtMs,
    });
typedef $$FocusReflectionsTableUpdateCompanionBuilder =
    FocusReflectionsCompanion Function({
      Value<int> id,
      Value<String> sessionKind,
      Value<int> durationMinutes,
      Value<String> moodTag,
      Value<String> note,
      Value<String> dayKey,
      Value<int> createdAtMs,
    });

class $$FocusReflectionsTableFilterComposer
    extends Composer<_$AppDatabase, $FocusReflectionsTable> {
  $$FocusReflectionsTableFilterComposer({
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

  ColumnFilters<String> get sessionKind => $composableBuilder(
    column: $table.sessionKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moodTag => $composableBuilder(
    column: $table.moodTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FocusReflectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $FocusReflectionsTable> {
  $$FocusReflectionsTableOrderingComposer({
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

  ColumnOrderings<String> get sessionKind => $composableBuilder(
    column: $table.sessionKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moodTag => $composableBuilder(
    column: $table.moodTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FocusReflectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FocusReflectionsTable> {
  $$FocusReflectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionKind => $composableBuilder(
    column: $table.sessionKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get moodTag =>
      $composableBuilder(column: $table.moodTag, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );
}

class $$FocusReflectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FocusReflectionsTable,
          FocusReflection,
          $$FocusReflectionsTableFilterComposer,
          $$FocusReflectionsTableOrderingComposer,
          $$FocusReflectionsTableAnnotationComposer,
          $$FocusReflectionsTableCreateCompanionBuilder,
          $$FocusReflectionsTableUpdateCompanionBuilder,
          (
            FocusReflection,
            BaseReferences<
              _$AppDatabase,
              $FocusReflectionsTable,
              FocusReflection
            >,
          ),
          FocusReflection,
          PrefetchHooks Function()
        > {
  $$FocusReflectionsTableTableManager(
    _$AppDatabase db,
    $FocusReflectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FocusReflectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FocusReflectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FocusReflectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sessionKind = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<String> moodTag = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> dayKey = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
              }) => FocusReflectionsCompanion(
                id: id,
                sessionKind: sessionKind,
                durationMinutes: durationMinutes,
                moodTag: moodTag,
                note: note,
                dayKey: dayKey,
                createdAtMs: createdAtMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sessionKind,
                Value<int> durationMinutes = const Value.absent(),
                required String moodTag,
                Value<String> note = const Value.absent(),
                required String dayKey,
                required int createdAtMs,
              }) => FocusReflectionsCompanion.insert(
                id: id,
                sessionKind: sessionKind,
                durationMinutes: durationMinutes,
                moodTag: moodTag,
                note: note,
                dayKey: dayKey,
                createdAtMs: createdAtMs,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FocusReflectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FocusReflectionsTable,
      FocusReflection,
      $$FocusReflectionsTableFilterComposer,
      $$FocusReflectionsTableOrderingComposer,
      $$FocusReflectionsTableAnnotationComposer,
      $$FocusReflectionsTableCreateCompanionBuilder,
      $$FocusReflectionsTableUpdateCompanionBuilder,
      (
        FocusReflection,
        BaseReferences<_$AppDatabase, $FocusReflectionsTable, FocusReflection>,
      ),
      FocusReflection,
      PrefetchHooks Function()
    >;
typedef $$DetoxHistoryEntriesTableCreateCompanionBuilder =
    DetoxHistoryEntriesCompanion Function({
      Value<int> id,
      required String dayKey,
      required int focusScore,
      required int screenTimeMinutes,
      required int distractingMinutes,
      required int nightStreak,
      required int recordedAtMs,
    });
typedef $$DetoxHistoryEntriesTableUpdateCompanionBuilder =
    DetoxHistoryEntriesCompanion Function({
      Value<int> id,
      Value<String> dayKey,
      Value<int> focusScore,
      Value<int> screenTimeMinutes,
      Value<int> distractingMinutes,
      Value<int> nightStreak,
      Value<int> recordedAtMs,
    });

class $$DetoxHistoryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $DetoxHistoryEntriesTable> {
  $$DetoxHistoryEntriesTableFilterComposer({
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

  ColumnFilters<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get focusScore => $composableBuilder(
    column: $table.focusScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get screenTimeMinutes => $composableBuilder(
    column: $table.screenTimeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get distractingMinutes => $composableBuilder(
    column: $table.distractingMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nightStreak => $composableBuilder(
    column: $table.nightStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DetoxHistoryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $DetoxHistoryEntriesTable> {
  $$DetoxHistoryEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get focusScore => $composableBuilder(
    column: $table.focusScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get screenTimeMinutes => $composableBuilder(
    column: $table.screenTimeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get distractingMinutes => $composableBuilder(
    column: $table.distractingMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nightStreak => $composableBuilder(
    column: $table.nightStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DetoxHistoryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DetoxHistoryEntriesTable> {
  $$DetoxHistoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<int> get focusScore => $composableBuilder(
    column: $table.focusScore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get screenTimeMinutes => $composableBuilder(
    column: $table.screenTimeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get distractingMinutes => $composableBuilder(
    column: $table.distractingMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nightStreak => $composableBuilder(
    column: $table.nightStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => column,
  );
}

class $$DetoxHistoryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DetoxHistoryEntriesTable,
          DetoxHistoryEntry,
          $$DetoxHistoryEntriesTableFilterComposer,
          $$DetoxHistoryEntriesTableOrderingComposer,
          $$DetoxHistoryEntriesTableAnnotationComposer,
          $$DetoxHistoryEntriesTableCreateCompanionBuilder,
          $$DetoxHistoryEntriesTableUpdateCompanionBuilder,
          (
            DetoxHistoryEntry,
            BaseReferences<
              _$AppDatabase,
              $DetoxHistoryEntriesTable,
              DetoxHistoryEntry
            >,
          ),
          DetoxHistoryEntry,
          PrefetchHooks Function()
        > {
  $$DetoxHistoryEntriesTableTableManager(
    _$AppDatabase db,
    $DetoxHistoryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DetoxHistoryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DetoxHistoryEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DetoxHistoryEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> dayKey = const Value.absent(),
                Value<int> focusScore = const Value.absent(),
                Value<int> screenTimeMinutes = const Value.absent(),
                Value<int> distractingMinutes = const Value.absent(),
                Value<int> nightStreak = const Value.absent(),
                Value<int> recordedAtMs = const Value.absent(),
              }) => DetoxHistoryEntriesCompanion(
                id: id,
                dayKey: dayKey,
                focusScore: focusScore,
                screenTimeMinutes: screenTimeMinutes,
                distractingMinutes: distractingMinutes,
                nightStreak: nightStreak,
                recordedAtMs: recordedAtMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String dayKey,
                required int focusScore,
                required int screenTimeMinutes,
                required int distractingMinutes,
                required int nightStreak,
                required int recordedAtMs,
              }) => DetoxHistoryEntriesCompanion.insert(
                id: id,
                dayKey: dayKey,
                focusScore: focusScore,
                screenTimeMinutes: screenTimeMinutes,
                distractingMinutes: distractingMinutes,
                nightStreak: nightStreak,
                recordedAtMs: recordedAtMs,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DetoxHistoryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DetoxHistoryEntriesTable,
      DetoxHistoryEntry,
      $$DetoxHistoryEntriesTableFilterComposer,
      $$DetoxHistoryEntriesTableOrderingComposer,
      $$DetoxHistoryEntriesTableAnnotationComposer,
      $$DetoxHistoryEntriesTableCreateCompanionBuilder,
      $$DetoxHistoryEntriesTableUpdateCompanionBuilder,
      (
        DetoxHistoryEntry,
        BaseReferences<
          _$AppDatabase,
          $DetoxHistoryEntriesTable,
          DetoxHistoryEntry
        >,
      ),
      DetoxHistoryEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StudyGoalsTableTableManager get studyGoals =>
      $$StudyGoalsTableTableManager(_db, _db.studyGoals);
  $$FocusReflectionsTableTableManager get focusReflections =>
      $$FocusReflectionsTableTableManager(_db, _db.focusReflections);
  $$DetoxHistoryEntriesTableTableManager get detoxHistoryEntries =>
      $$DetoxHistoryEntriesTableTableManager(_db, _db.detoxHistoryEntries);
}
