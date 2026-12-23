// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recitation_database.dart';

// ignore_for_file: type=lint
class $RecitationSessionsTable extends RecitationSessions
    with TableInfo<$RecitationSessionsTable, RecitationSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecitationSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _targetStartAyahIdMeta = const VerificationMeta(
    'targetStartAyahId',
  );
  @override
  late final GeneratedColumn<int> targetStartAyahId = GeneratedColumn<int>(
    'target_start_ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetEndAyahIdMeta = const VerificationMeta(
    'targetEndAyahId',
  );
  @override
  late final GeneratedColumn<int> targetEndAyahId = GeneratedColumn<int>(
    'target_end_ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelVersionMeta = const VerificationMeta(
    'modelVersion',
  );
  @override
  late final GeneratedColumn<String> modelVersion = GeneratedColumn<String>(
    'model_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioLocalPathMeta = const VerificationMeta(
    'audioLocalPath',
  );
  @override
  late final GeneratedColumn<String> audioLocalPath = GeneratedColumn<String>(
    'audio_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _surahIdMeta = const VerificationMeta(
    'surahId',
  );
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
    'surah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fromAyahMeta = const VerificationMeta(
    'fromAyah',
  );
  @override
  late final GeneratedColumn<int> fromAyah = GeneratedColumn<int>(
    'from_ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _toAyahMeta = const VerificationMeta('toAyah');
  @override
  late final GeneratedColumn<int> toAyah = GeneratedColumn<int>(
    'to_ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('self_check'),
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<String> grade = GeneratedColumn<String>(
    'grade',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    targetStartAyahId,
    targetEndAyahId,
    startedAt,
    completedAt,
    modelVersion,
    summary,
    audioLocalPath,
    surahId,
    fromAyah,
    toAyah,
    mode,
    grade,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recitation_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecitationSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('target_start_ayah_id')) {
      context.handle(
        _targetStartAyahIdMeta,
        targetStartAyahId.isAcceptableOrUnknown(
          data['target_start_ayah_id']!,
          _targetStartAyahIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetStartAyahIdMeta);
    }
    if (data.containsKey('target_end_ayah_id')) {
      context.handle(
        _targetEndAyahIdMeta,
        targetEndAyahId.isAcceptableOrUnknown(
          data['target_end_ayah_id']!,
          _targetEndAyahIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetEndAyahIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('model_version')) {
      context.handle(
        _modelVersionMeta,
        modelVersion.isAcceptableOrUnknown(
          data['model_version']!,
          _modelVersionMeta,
        ),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('audio_local_path')) {
      context.handle(
        _audioLocalPathMeta,
        audioLocalPath.isAcceptableOrUnknown(
          data['audio_local_path']!,
          _audioLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('surah_id')) {
      context.handle(
        _surahIdMeta,
        surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta),
      );
    }
    if (data.containsKey('from_ayah')) {
      context.handle(
        _fromAyahMeta,
        fromAyah.isAcceptableOrUnknown(data['from_ayah']!, _fromAyahMeta),
      );
    }
    if (data.containsKey('to_ayah')) {
      context.handle(
        _toAyahMeta,
        toAyah.isAcceptableOrUnknown(data['to_ayah']!, _toAyahMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecitationSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecitationSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      targetStartAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_start_ayah_id'],
      )!,
      targetEndAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_end_ayah_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      modelVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_version'],
      ),
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      ),
      audioLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_local_path'],
      ),
      surahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_id'],
      )!,
      fromAyah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_ayah'],
      )!,
      toAyah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_ayah'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade'],
      ),
    );
  }

  @override
  $RecitationSessionsTable createAlias(String alias) {
    return $RecitationSessionsTable(attachedDatabase, alias);
  }
}

class RecitationSession extends DataClass
    implements Insertable<RecitationSession> {
  final int id;
  final int targetStartAyahId;
  final int targetEndAyahId;
  final DateTime startedAt;
  final DateTime? completedAt;
  final String? modelVersion;
  final String? summary;
  final String? audioLocalPath;
  final int surahId;
  final int fromAyah;
  final int toAyah;
  final String mode;
  final String? grade;
  const RecitationSession({
    required this.id,
    required this.targetStartAyahId,
    required this.targetEndAyahId,
    required this.startedAt,
    this.completedAt,
    this.modelVersion,
    this.summary,
    this.audioLocalPath,
    required this.surahId,
    required this.fromAyah,
    required this.toAyah,
    required this.mode,
    this.grade,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['target_start_ayah_id'] = Variable<int>(targetStartAyahId);
    map['target_end_ayah_id'] = Variable<int>(targetEndAyahId);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || modelVersion != null) {
      map['model_version'] = Variable<String>(modelVersion);
    }
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    if (!nullToAbsent || audioLocalPath != null) {
      map['audio_local_path'] = Variable<String>(audioLocalPath);
    }
    map['surah_id'] = Variable<int>(surahId);
    map['from_ayah'] = Variable<int>(fromAyah);
    map['to_ayah'] = Variable<int>(toAyah);
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || grade != null) {
      map['grade'] = Variable<String>(grade);
    }
    return map;
  }

  RecitationSessionsCompanion toCompanion(bool nullToAbsent) {
    return RecitationSessionsCompanion(
      id: Value(id),
      targetStartAyahId: Value(targetStartAyahId),
      targetEndAyahId: Value(targetEndAyahId),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      modelVersion: modelVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(modelVersion),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
      audioLocalPath: audioLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioLocalPath),
      surahId: Value(surahId),
      fromAyah: Value(fromAyah),
      toAyah: Value(toAyah),
      mode: Value(mode),
      grade: grade == null && nullToAbsent
          ? const Value.absent()
          : Value(grade),
    );
  }

  factory RecitationSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecitationSession(
      id: serializer.fromJson<int>(json['id']),
      targetStartAyahId: serializer.fromJson<int>(json['targetStartAyahId']),
      targetEndAyahId: serializer.fromJson<int>(json['targetEndAyahId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      modelVersion: serializer.fromJson<String?>(json['modelVersion']),
      summary: serializer.fromJson<String?>(json['summary']),
      audioLocalPath: serializer.fromJson<String?>(json['audioLocalPath']),
      surahId: serializer.fromJson<int>(json['surahId']),
      fromAyah: serializer.fromJson<int>(json['fromAyah']),
      toAyah: serializer.fromJson<int>(json['toAyah']),
      mode: serializer.fromJson<String>(json['mode']),
      grade: serializer.fromJson<String?>(json['grade']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'targetStartAyahId': serializer.toJson<int>(targetStartAyahId),
      'targetEndAyahId': serializer.toJson<int>(targetEndAyahId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'modelVersion': serializer.toJson<String?>(modelVersion),
      'summary': serializer.toJson<String?>(summary),
      'audioLocalPath': serializer.toJson<String?>(audioLocalPath),
      'surahId': serializer.toJson<int>(surahId),
      'fromAyah': serializer.toJson<int>(fromAyah),
      'toAyah': serializer.toJson<int>(toAyah),
      'mode': serializer.toJson<String>(mode),
      'grade': serializer.toJson<String?>(grade),
    };
  }

  RecitationSession copyWith({
    int? id,
    int? targetStartAyahId,
    int? targetEndAyahId,
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<String?> modelVersion = const Value.absent(),
    Value<String?> summary = const Value.absent(),
    Value<String?> audioLocalPath = const Value.absent(),
    int? surahId,
    int? fromAyah,
    int? toAyah,
    String? mode,
    Value<String?> grade = const Value.absent(),
  }) => RecitationSession(
    id: id ?? this.id,
    targetStartAyahId: targetStartAyahId ?? this.targetStartAyahId,
    targetEndAyahId: targetEndAyahId ?? this.targetEndAyahId,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    modelVersion: modelVersion.present ? modelVersion.value : this.modelVersion,
    summary: summary.present ? summary.value : this.summary,
    audioLocalPath: audioLocalPath.present
        ? audioLocalPath.value
        : this.audioLocalPath,
    surahId: surahId ?? this.surahId,
    fromAyah: fromAyah ?? this.fromAyah,
    toAyah: toAyah ?? this.toAyah,
    mode: mode ?? this.mode,
    grade: grade.present ? grade.value : this.grade,
  );
  RecitationSession copyWithCompanion(RecitationSessionsCompanion data) {
    return RecitationSession(
      id: data.id.present ? data.id.value : this.id,
      targetStartAyahId: data.targetStartAyahId.present
          ? data.targetStartAyahId.value
          : this.targetStartAyahId,
      targetEndAyahId: data.targetEndAyahId.present
          ? data.targetEndAyahId.value
          : this.targetEndAyahId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      modelVersion: data.modelVersion.present
          ? data.modelVersion.value
          : this.modelVersion,
      summary: data.summary.present ? data.summary.value : this.summary,
      audioLocalPath: data.audioLocalPath.present
          ? data.audioLocalPath.value
          : this.audioLocalPath,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      fromAyah: data.fromAyah.present ? data.fromAyah.value : this.fromAyah,
      toAyah: data.toAyah.present ? data.toAyah.value : this.toAyah,
      mode: data.mode.present ? data.mode.value : this.mode,
      grade: data.grade.present ? data.grade.value : this.grade,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecitationSession(')
          ..write('id: $id, ')
          ..write('targetStartAyahId: $targetStartAyahId, ')
          ..write('targetEndAyahId: $targetEndAyahId, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('modelVersion: $modelVersion, ')
          ..write('summary: $summary, ')
          ..write('audioLocalPath: $audioLocalPath, ')
          ..write('surahId: $surahId, ')
          ..write('fromAyah: $fromAyah, ')
          ..write('toAyah: $toAyah, ')
          ..write('mode: $mode, ')
          ..write('grade: $grade')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    targetStartAyahId,
    targetEndAyahId,
    startedAt,
    completedAt,
    modelVersion,
    summary,
    audioLocalPath,
    surahId,
    fromAyah,
    toAyah,
    mode,
    grade,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecitationSession &&
          other.id == this.id &&
          other.targetStartAyahId == this.targetStartAyahId &&
          other.targetEndAyahId == this.targetEndAyahId &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.modelVersion == this.modelVersion &&
          other.summary == this.summary &&
          other.audioLocalPath == this.audioLocalPath &&
          other.surahId == this.surahId &&
          other.fromAyah == this.fromAyah &&
          other.toAyah == this.toAyah &&
          other.mode == this.mode &&
          other.grade == this.grade);
}

class RecitationSessionsCompanion extends UpdateCompanion<RecitationSession> {
  final Value<int> id;
  final Value<int> targetStartAyahId;
  final Value<int> targetEndAyahId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<String?> modelVersion;
  final Value<String?> summary;
  final Value<String?> audioLocalPath;
  final Value<int> surahId;
  final Value<int> fromAyah;
  final Value<int> toAyah;
  final Value<String> mode;
  final Value<String?> grade;
  const RecitationSessionsCompanion({
    this.id = const Value.absent(),
    this.targetStartAyahId = const Value.absent(),
    this.targetEndAyahId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.modelVersion = const Value.absent(),
    this.summary = const Value.absent(),
    this.audioLocalPath = const Value.absent(),
    this.surahId = const Value.absent(),
    this.fromAyah = const Value.absent(),
    this.toAyah = const Value.absent(),
    this.mode = const Value.absent(),
    this.grade = const Value.absent(),
  });
  RecitationSessionsCompanion.insert({
    this.id = const Value.absent(),
    required int targetStartAyahId,
    required int targetEndAyahId,
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    this.modelVersion = const Value.absent(),
    this.summary = const Value.absent(),
    this.audioLocalPath = const Value.absent(),
    this.surahId = const Value.absent(),
    this.fromAyah = const Value.absent(),
    this.toAyah = const Value.absent(),
    this.mode = const Value.absent(),
    this.grade = const Value.absent(),
  }) : targetStartAyahId = Value(targetStartAyahId),
       targetEndAyahId = Value(targetEndAyahId),
       startedAt = Value(startedAt);
  static Insertable<RecitationSession> custom({
    Expression<int>? id,
    Expression<int>? targetStartAyahId,
    Expression<int>? targetEndAyahId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? modelVersion,
    Expression<String>? summary,
    Expression<String>? audioLocalPath,
    Expression<int>? surahId,
    Expression<int>? fromAyah,
    Expression<int>? toAyah,
    Expression<String>? mode,
    Expression<String>? grade,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetStartAyahId != null) 'target_start_ayah_id': targetStartAyahId,
      if (targetEndAyahId != null) 'target_end_ayah_id': targetEndAyahId,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (modelVersion != null) 'model_version': modelVersion,
      if (summary != null) 'summary': summary,
      if (audioLocalPath != null) 'audio_local_path': audioLocalPath,
      if (surahId != null) 'surah_id': surahId,
      if (fromAyah != null) 'from_ayah': fromAyah,
      if (toAyah != null) 'to_ayah': toAyah,
      if (mode != null) 'mode': mode,
      if (grade != null) 'grade': grade,
    });
  }

  RecitationSessionsCompanion copyWith({
    Value<int>? id,
    Value<int>? targetStartAyahId,
    Value<int>? targetEndAyahId,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<String?>? modelVersion,
    Value<String?>? summary,
    Value<String?>? audioLocalPath,
    Value<int>? surahId,
    Value<int>? fromAyah,
    Value<int>? toAyah,
    Value<String>? mode,
    Value<String?>? grade,
  }) {
    return RecitationSessionsCompanion(
      id: id ?? this.id,
      targetStartAyahId: targetStartAyahId ?? this.targetStartAyahId,
      targetEndAyahId: targetEndAyahId ?? this.targetEndAyahId,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      modelVersion: modelVersion ?? this.modelVersion,
      summary: summary ?? this.summary,
      audioLocalPath: audioLocalPath ?? this.audioLocalPath,
      surahId: surahId ?? this.surahId,
      fromAyah: fromAyah ?? this.fromAyah,
      toAyah: toAyah ?? this.toAyah,
      mode: mode ?? this.mode,
      grade: grade ?? this.grade,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (targetStartAyahId.present) {
      map['target_start_ayah_id'] = Variable<int>(targetStartAyahId.value);
    }
    if (targetEndAyahId.present) {
      map['target_end_ayah_id'] = Variable<int>(targetEndAyahId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (modelVersion.present) {
      map['model_version'] = Variable<String>(modelVersion.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (audioLocalPath.present) {
      map['audio_local_path'] = Variable<String>(audioLocalPath.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (fromAyah.present) {
      map['from_ayah'] = Variable<int>(fromAyah.value);
    }
    if (toAyah.present) {
      map['to_ayah'] = Variable<int>(toAyah.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (grade.present) {
      map['grade'] = Variable<String>(grade.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecitationSessionsCompanion(')
          ..write('id: $id, ')
          ..write('targetStartAyahId: $targetStartAyahId, ')
          ..write('targetEndAyahId: $targetEndAyahId, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('modelVersion: $modelVersion, ')
          ..write('summary: $summary, ')
          ..write('audioLocalPath: $audioLocalPath, ')
          ..write('surahId: $surahId, ')
          ..write('fromAyah: $fromAyah, ')
          ..write('toAyah: $toAyah, ')
          ..write('mode: $mode, ')
          ..write('grade: $grade')
          ..write(')'))
        .toString();
  }
}

class $RecitationEventsTable extends RecitationEvents
    with TableInfo<$RecitationEventsTable, RecitationEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecitationEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recitation_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedTextMeta = const VerificationMeta(
    'expectedText',
  );
  @override
  late final GeneratedColumn<String> expectedText = GeneratedColumn<String>(
    'expected_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recognizedTextMeta = const VerificationMeta(
    'recognizedText',
  );
  @override
  late final GeneratedColumn<String> recognizedText = GeneratedColumn<String>(
    'recognized_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startOffsetMsMeta = const VerificationMeta(
    'startOffsetMs',
  );
  @override
  late final GeneratedColumn<int> startOffsetMs = GeneratedColumn<int>(
    'start_offset_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endOffsetMsMeta = const VerificationMeta(
    'endOffsetMs',
  );
  @override
  late final GeneratedColumn<int> endOffsetMs = GeneratedColumn<int>(
    'end_offset_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewStatusMeta = const VerificationMeta(
    'reviewStatus',
  );
  @override
  late final GeneratedColumn<String> reviewStatus = GeneratedColumn<String>(
    'review_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    eventType,
    expectedText,
    recognizedText,
    confidence,
    startOffsetMs,
    endOffsetMs,
    reviewStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recitation_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecitationEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('expected_text')) {
      context.handle(
        _expectedTextMeta,
        expectedText.isAcceptableOrUnknown(
          data['expected_text']!,
          _expectedTextMeta,
        ),
      );
    }
    if (data.containsKey('recognized_text')) {
      context.handle(
        _recognizedTextMeta,
        recognizedText.isAcceptableOrUnknown(
          data['recognized_text']!,
          _recognizedTextMeta,
        ),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('start_offset_ms')) {
      context.handle(
        _startOffsetMsMeta,
        startOffsetMs.isAcceptableOrUnknown(
          data['start_offset_ms']!,
          _startOffsetMsMeta,
        ),
      );
    }
    if (data.containsKey('end_offset_ms')) {
      context.handle(
        _endOffsetMsMeta,
        endOffsetMs.isAcceptableOrUnknown(
          data['end_offset_ms']!,
          _endOffsetMsMeta,
        ),
      );
    }
    if (data.containsKey('review_status')) {
      context.handle(
        _reviewStatusMeta,
        reviewStatus.isAcceptableOrUnknown(
          data['review_status']!,
          _reviewStatusMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecitationEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecitationEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      expectedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expected_text'],
      ),
      recognizedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recognized_text'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      ),
      startOffsetMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_offset_ms'],
      ),
      endOffsetMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_offset_ms'],
      ),
      reviewStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_status'],
      ),
    );
  }

  @override
  $RecitationEventsTable createAlias(String alias) {
    return $RecitationEventsTable(attachedDatabase, alias);
  }
}

class RecitationEvent extends DataClass implements Insertable<RecitationEvent> {
  final int id;
  final int sessionId;
  final String eventType;
  final String? expectedText;
  final String? recognizedText;
  final double? confidence;
  final int? startOffsetMs;
  final int? endOffsetMs;
  final String? reviewStatus;
  const RecitationEvent({
    required this.id,
    required this.sessionId,
    required this.eventType,
    this.expectedText,
    this.recognizedText,
    this.confidence,
    this.startOffsetMs,
    this.endOffsetMs,
    this.reviewStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || expectedText != null) {
      map['expected_text'] = Variable<String>(expectedText);
    }
    if (!nullToAbsent || recognizedText != null) {
      map['recognized_text'] = Variable<String>(recognizedText);
    }
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<double>(confidence);
    }
    if (!nullToAbsent || startOffsetMs != null) {
      map['start_offset_ms'] = Variable<int>(startOffsetMs);
    }
    if (!nullToAbsent || endOffsetMs != null) {
      map['end_offset_ms'] = Variable<int>(endOffsetMs);
    }
    if (!nullToAbsent || reviewStatus != null) {
      map['review_status'] = Variable<String>(reviewStatus);
    }
    return map;
  }

  RecitationEventsCompanion toCompanion(bool nullToAbsent) {
    return RecitationEventsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      eventType: Value(eventType),
      expectedText: expectedText == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedText),
      recognizedText: recognizedText == null && nullToAbsent
          ? const Value.absent()
          : Value(recognizedText),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      startOffsetMs: startOffsetMs == null && nullToAbsent
          ? const Value.absent()
          : Value(startOffsetMs),
      endOffsetMs: endOffsetMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endOffsetMs),
      reviewStatus: reviewStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewStatus),
    );
  }

  factory RecitationEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecitationEvent(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      expectedText: serializer.fromJson<String?>(json['expectedText']),
      recognizedText: serializer.fromJson<String?>(json['recognizedText']),
      confidence: serializer.fromJson<double?>(json['confidence']),
      startOffsetMs: serializer.fromJson<int?>(json['startOffsetMs']),
      endOffsetMs: serializer.fromJson<int?>(json['endOffsetMs']),
      reviewStatus: serializer.fromJson<String?>(json['reviewStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'eventType': serializer.toJson<String>(eventType),
      'expectedText': serializer.toJson<String?>(expectedText),
      'recognizedText': serializer.toJson<String?>(recognizedText),
      'confidence': serializer.toJson<double?>(confidence),
      'startOffsetMs': serializer.toJson<int?>(startOffsetMs),
      'endOffsetMs': serializer.toJson<int?>(endOffsetMs),
      'reviewStatus': serializer.toJson<String?>(reviewStatus),
    };
  }

  RecitationEvent copyWith({
    int? id,
    int? sessionId,
    String? eventType,
    Value<String?> expectedText = const Value.absent(),
    Value<String?> recognizedText = const Value.absent(),
    Value<double?> confidence = const Value.absent(),
    Value<int?> startOffsetMs = const Value.absent(),
    Value<int?> endOffsetMs = const Value.absent(),
    Value<String?> reviewStatus = const Value.absent(),
  }) => RecitationEvent(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    eventType: eventType ?? this.eventType,
    expectedText: expectedText.present ? expectedText.value : this.expectedText,
    recognizedText: recognizedText.present
        ? recognizedText.value
        : this.recognizedText,
    confidence: confidence.present ? confidence.value : this.confidence,
    startOffsetMs: startOffsetMs.present
        ? startOffsetMs.value
        : this.startOffsetMs,
    endOffsetMs: endOffsetMs.present ? endOffsetMs.value : this.endOffsetMs,
    reviewStatus: reviewStatus.present ? reviewStatus.value : this.reviewStatus,
  );
  RecitationEvent copyWithCompanion(RecitationEventsCompanion data) {
    return RecitationEvent(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      expectedText: data.expectedText.present
          ? data.expectedText.value
          : this.expectedText,
      recognizedText: data.recognizedText.present
          ? data.recognizedText.value
          : this.recognizedText,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      startOffsetMs: data.startOffsetMs.present
          ? data.startOffsetMs.value
          : this.startOffsetMs,
      endOffsetMs: data.endOffsetMs.present
          ? data.endOffsetMs.value
          : this.endOffsetMs,
      reviewStatus: data.reviewStatus.present
          ? data.reviewStatus.value
          : this.reviewStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecitationEvent(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('eventType: $eventType, ')
          ..write('expectedText: $expectedText, ')
          ..write('recognizedText: $recognizedText, ')
          ..write('confidence: $confidence, ')
          ..write('startOffsetMs: $startOffsetMs, ')
          ..write('endOffsetMs: $endOffsetMs, ')
          ..write('reviewStatus: $reviewStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    eventType,
    expectedText,
    recognizedText,
    confidence,
    startOffsetMs,
    endOffsetMs,
    reviewStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecitationEvent &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.eventType == this.eventType &&
          other.expectedText == this.expectedText &&
          other.recognizedText == this.recognizedText &&
          other.confidence == this.confidence &&
          other.startOffsetMs == this.startOffsetMs &&
          other.endOffsetMs == this.endOffsetMs &&
          other.reviewStatus == this.reviewStatus);
}

class RecitationEventsCompanion extends UpdateCompanion<RecitationEvent> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<String> eventType;
  final Value<String?> expectedText;
  final Value<String?> recognizedText;
  final Value<double?> confidence;
  final Value<int?> startOffsetMs;
  final Value<int?> endOffsetMs;
  final Value<String?> reviewStatus;
  const RecitationEventsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.expectedText = const Value.absent(),
    this.recognizedText = const Value.absent(),
    this.confidence = const Value.absent(),
    this.startOffsetMs = const Value.absent(),
    this.endOffsetMs = const Value.absent(),
    this.reviewStatus = const Value.absent(),
  });
  RecitationEventsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required String eventType,
    this.expectedText = const Value.absent(),
    this.recognizedText = const Value.absent(),
    this.confidence = const Value.absent(),
    this.startOffsetMs = const Value.absent(),
    this.endOffsetMs = const Value.absent(),
    this.reviewStatus = const Value.absent(),
  }) : sessionId = Value(sessionId),
       eventType = Value(eventType);
  static Insertable<RecitationEvent> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<String>? eventType,
    Expression<String>? expectedText,
    Expression<String>? recognizedText,
    Expression<double>? confidence,
    Expression<int>? startOffsetMs,
    Expression<int>? endOffsetMs,
    Expression<String>? reviewStatus,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (eventType != null) 'event_type': eventType,
      if (expectedText != null) 'expected_text': expectedText,
      if (recognizedText != null) 'recognized_text': recognizedText,
      if (confidence != null) 'confidence': confidence,
      if (startOffsetMs != null) 'start_offset_ms': startOffsetMs,
      if (endOffsetMs != null) 'end_offset_ms': endOffsetMs,
      if (reviewStatus != null) 'review_status': reviewStatus,
    });
  }

  RecitationEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<String>? eventType,
    Value<String?>? expectedText,
    Value<String?>? recognizedText,
    Value<double?>? confidence,
    Value<int?>? startOffsetMs,
    Value<int?>? endOffsetMs,
    Value<String?>? reviewStatus,
  }) {
    return RecitationEventsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      eventType: eventType ?? this.eventType,
      expectedText: expectedText ?? this.expectedText,
      recognizedText: recognizedText ?? this.recognizedText,
      confidence: confidence ?? this.confidence,
      startOffsetMs: startOffsetMs ?? this.startOffsetMs,
      endOffsetMs: endOffsetMs ?? this.endOffsetMs,
      reviewStatus: reviewStatus ?? this.reviewStatus,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (expectedText.present) {
      map['expected_text'] = Variable<String>(expectedText.value);
    }
    if (recognizedText.present) {
      map['recognized_text'] = Variable<String>(recognizedText.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (startOffsetMs.present) {
      map['start_offset_ms'] = Variable<int>(startOffsetMs.value);
    }
    if (endOffsetMs.present) {
      map['end_offset_ms'] = Variable<int>(endOffsetMs.value);
    }
    if (reviewStatus.present) {
      map['review_status'] = Variable<String>(reviewStatus.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecitationEventsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('eventType: $eventType, ')
          ..write('expectedText: $expectedText, ')
          ..write('recognizedText: $recognizedText, ')
          ..write('confidence: $confidence, ')
          ..write('startOffsetMs: $startOffsetMs, ')
          ..write('endOffsetMs: $endOffsetMs, ')
          ..write('reviewStatus: $reviewStatus')
          ..write(')'))
        .toString();
  }
}

abstract class _$RecitationDatabase extends GeneratedDatabase {
  _$RecitationDatabase(QueryExecutor e) : super(e);
  $RecitationDatabaseManager get managers => $RecitationDatabaseManager(this);
  late final $RecitationSessionsTable recitationSessions =
      $RecitationSessionsTable(this);
  late final $RecitationEventsTable recitationEvents = $RecitationEventsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    recitationSessions,
    recitationEvents,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recitation_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recitation_events', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$RecitationSessionsTableCreateCompanionBuilder =
    RecitationSessionsCompanion Function({
      Value<int> id,
      required int targetStartAyahId,
      required int targetEndAyahId,
      required DateTime startedAt,
      Value<DateTime?> completedAt,
      Value<String?> modelVersion,
      Value<String?> summary,
      Value<String?> audioLocalPath,
      Value<int> surahId,
      Value<int> fromAyah,
      Value<int> toAyah,
      Value<String> mode,
      Value<String?> grade,
    });
typedef $$RecitationSessionsTableUpdateCompanionBuilder =
    RecitationSessionsCompanion Function({
      Value<int> id,
      Value<int> targetStartAyahId,
      Value<int> targetEndAyahId,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<String?> modelVersion,
      Value<String?> summary,
      Value<String?> audioLocalPath,
      Value<int> surahId,
      Value<int> fromAyah,
      Value<int> toAyah,
      Value<String> mode,
      Value<String?> grade,
    });

final class $$RecitationSessionsTableReferences
    extends
        BaseReferences<
          _$RecitationDatabase,
          $RecitationSessionsTable,
          RecitationSession
        > {
  $$RecitationSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$RecitationEventsTable, List<RecitationEvent>>
  _recitationEventsRefsTable(_$RecitationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recitationEvents,
        aliasName: 'recitation_sessions__id__recitation_events__session_id',
      );

  $$RecitationEventsTableProcessedTableManager get recitationEventsRefs {
    final manager = $$RecitationEventsTableTableManager(
      $_db,
      $_db.recitationEvents,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recitationEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecitationSessionsTableFilterComposer
    extends Composer<_$RecitationDatabase, $RecitationSessionsTable> {
  $$RecitationSessionsTableFilterComposer({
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

  ColumnFilters<int> get targetStartAyahId => $composableBuilder(
    column: $table.targetStartAyahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetEndAyahId => $composableBuilder(
    column: $table.targetEndAyahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioLocalPath => $composableBuilder(
    column: $table.audioLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromAyah => $composableBuilder(
    column: $table.fromAyah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toAyah => $composableBuilder(
    column: $table.toAyah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recitationEventsRefs(
    Expression<bool> Function($$RecitationEventsTableFilterComposer f) f,
  ) {
    final $$RecitationEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recitationEvents,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecitationEventsTableFilterComposer(
            $db: $db,
            $table: $db.recitationEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecitationSessionsTableOrderingComposer
    extends Composer<_$RecitationDatabase, $RecitationSessionsTable> {
  $$RecitationSessionsTableOrderingComposer({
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

  ColumnOrderings<int> get targetStartAyahId => $composableBuilder(
    column: $table.targetStartAyahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetEndAyahId => $composableBuilder(
    column: $table.targetEndAyahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioLocalPath => $composableBuilder(
    column: $table.audioLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromAyah => $composableBuilder(
    column: $table.fromAyah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toAyah => $composableBuilder(
    column: $table.toAyah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecitationSessionsTableAnnotationComposer
    extends Composer<_$RecitationDatabase, $RecitationSessionsTable> {
  $$RecitationSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get targetStartAyahId => $composableBuilder(
    column: $table.targetStartAyahId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetEndAyahId => $composableBuilder(
    column: $table.targetEndAyahId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get audioLocalPath => $composableBuilder(
    column: $table.audioLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get surahId =>
      $composableBuilder(column: $table.surahId, builder: (column) => column);

  GeneratedColumn<int> get fromAyah =>
      $composableBuilder(column: $table.fromAyah, builder: (column) => column);

  GeneratedColumn<int> get toAyah =>
      $composableBuilder(column: $table.toAyah, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  Expression<T> recitationEventsRefs<T extends Object>(
    Expression<T> Function($$RecitationEventsTableAnnotationComposer a) f,
  ) {
    final $$RecitationEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recitationEvents,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecitationEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.recitationEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecitationSessionsTableTableManager
    extends
        RootTableManager<
          _$RecitationDatabase,
          $RecitationSessionsTable,
          RecitationSession,
          $$RecitationSessionsTableFilterComposer,
          $$RecitationSessionsTableOrderingComposer,
          $$RecitationSessionsTableAnnotationComposer,
          $$RecitationSessionsTableCreateCompanionBuilder,
          $$RecitationSessionsTableUpdateCompanionBuilder,
          (RecitationSession, $$RecitationSessionsTableReferences),
          RecitationSession,
          PrefetchHooks Function({bool recitationEventsRefs})
        > {
  $$RecitationSessionsTableTableManager(
    _$RecitationDatabase db,
    $RecitationSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecitationSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecitationSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecitationSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> targetStartAyahId = const Value.absent(),
                Value<int> targetEndAyahId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> modelVersion = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<String?> audioLocalPath = const Value.absent(),
                Value<int> surahId = const Value.absent(),
                Value<int> fromAyah = const Value.absent(),
                Value<int> toAyah = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> grade = const Value.absent(),
              }) => RecitationSessionsCompanion(
                id: id,
                targetStartAyahId: targetStartAyahId,
                targetEndAyahId: targetEndAyahId,
                startedAt: startedAt,
                completedAt: completedAt,
                modelVersion: modelVersion,
                summary: summary,
                audioLocalPath: audioLocalPath,
                surahId: surahId,
                fromAyah: fromAyah,
                toAyah: toAyah,
                mode: mode,
                grade: grade,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int targetStartAyahId,
                required int targetEndAyahId,
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> modelVersion = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<String?> audioLocalPath = const Value.absent(),
                Value<int> surahId = const Value.absent(),
                Value<int> fromAyah = const Value.absent(),
                Value<int> toAyah = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> grade = const Value.absent(),
              }) => RecitationSessionsCompanion.insert(
                id: id,
                targetStartAyahId: targetStartAyahId,
                targetEndAyahId: targetEndAyahId,
                startedAt: startedAt,
                completedAt: completedAt,
                modelVersion: modelVersion,
                summary: summary,
                audioLocalPath: audioLocalPath,
                surahId: surahId,
                fromAyah: fromAyah,
                toAyah: toAyah,
                mode: mode,
                grade: grade,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecitationSessionsTable, RecitationSession>(
                    table,
                  ),
                  $$RecitationSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recitationEventsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (recitationEventsRefs) db.recitationEvents,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (recitationEventsRefs)
                    await $_getPrefetchedDataByColumns<
                      RecitationSession,
                      $RecitationSessionsTable,
                      RecitationEvent,
                      $RecitationEventsTable
                    >(
                      currentTable: table,
                      referencedTable: $$RecitationSessionsTableReferences
                          ._recitationEventsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RecitationSessionsTableReferences(
                            db,
                            table,
                            p0,
                          ).recitationEventsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RecitationSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$RecitationDatabase,
      $RecitationSessionsTable,
      RecitationSession,
      $$RecitationSessionsTableFilterComposer,
      $$RecitationSessionsTableOrderingComposer,
      $$RecitationSessionsTableAnnotationComposer,
      $$RecitationSessionsTableCreateCompanionBuilder,
      $$RecitationSessionsTableUpdateCompanionBuilder,
      (RecitationSession, $$RecitationSessionsTableReferences),
      RecitationSession,
      PrefetchHooks Function({bool recitationEventsRefs})
    >;
typedef $$RecitationEventsTableCreateCompanionBuilder =
    RecitationEventsCompanion Function({
      Value<int> id,
      required int sessionId,
      required String eventType,
      Value<String?> expectedText,
      Value<String?> recognizedText,
      Value<double?> confidence,
      Value<int?> startOffsetMs,
      Value<int?> endOffsetMs,
      Value<String?> reviewStatus,
    });
typedef $$RecitationEventsTableUpdateCompanionBuilder =
    RecitationEventsCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<String> eventType,
      Value<String?> expectedText,
      Value<String?> recognizedText,
      Value<double?> confidence,
      Value<int?> startOffsetMs,
      Value<int?> endOffsetMs,
      Value<String?> reviewStatus,
    });

final class $$RecitationEventsTableReferences
    extends
        BaseReferences<
          _$RecitationDatabase,
          $RecitationEventsTable,
          RecitationEvent
        > {
  $$RecitationEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecitationSessionsTable _sessionIdTable(_$RecitationDatabase db) => db
      .recitationSessions
      .createAlias('recitation_events__session_id__recitation_sessions__id');

  $$RecitationSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$RecitationSessionsTableTableManager(
      $_db,
      $_db.recitationSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecitationEventsTableFilterComposer
    extends Composer<_$RecitationDatabase, $RecitationEventsTable> {
  $$RecitationEventsTableFilterComposer({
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

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expectedText => $composableBuilder(
    column: $table.expectedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recognizedText => $composableBuilder(
    column: $table.recognizedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startOffsetMs => $composableBuilder(
    column: $table.startOffsetMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endOffsetMs => $composableBuilder(
    column: $table.endOffsetMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewStatus => $composableBuilder(
    column: $table.reviewStatus,
    builder: (column) => ColumnFilters(column),
  );

  $$RecitationSessionsTableFilterComposer get sessionId {
    final $$RecitationSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.recitationSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecitationSessionsTableFilterComposer(
            $db: $db,
            $table: $db.recitationSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecitationEventsTableOrderingComposer
    extends Composer<_$RecitationDatabase, $RecitationEventsTable> {
  $$RecitationEventsTableOrderingComposer({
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

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expectedText => $composableBuilder(
    column: $table.expectedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recognizedText => $composableBuilder(
    column: $table.recognizedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startOffsetMs => $composableBuilder(
    column: $table.startOffsetMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endOffsetMs => $composableBuilder(
    column: $table.endOffsetMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewStatus => $composableBuilder(
    column: $table.reviewStatus,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecitationSessionsTableOrderingComposer get sessionId {
    final $$RecitationSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.recitationSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecitationSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.recitationSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecitationEventsTableAnnotationComposer
    extends Composer<_$RecitationDatabase, $RecitationEventsTable> {
  $$RecitationEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get expectedText => $composableBuilder(
    column: $table.expectedText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recognizedText => $composableBuilder(
    column: $table.recognizedText,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startOffsetMs => $composableBuilder(
    column: $table.startOffsetMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endOffsetMs => $composableBuilder(
    column: $table.endOffsetMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reviewStatus => $composableBuilder(
    column: $table.reviewStatus,
    builder: (column) => column,
  );

  $$RecitationSessionsTableAnnotationComposer get sessionId {
    final $$RecitationSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.recitationSessions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecitationSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.recitationSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$RecitationEventsTableTableManager
    extends
        RootTableManager<
          _$RecitationDatabase,
          $RecitationEventsTable,
          RecitationEvent,
          $$RecitationEventsTableFilterComposer,
          $$RecitationEventsTableOrderingComposer,
          $$RecitationEventsTableAnnotationComposer,
          $$RecitationEventsTableCreateCompanionBuilder,
          $$RecitationEventsTableUpdateCompanionBuilder,
          (RecitationEvent, $$RecitationEventsTableReferences),
          RecitationEvent,
          PrefetchHooks Function({bool sessionId})
        > {
  $$RecitationEventsTableTableManager(
    _$RecitationDatabase db,
    $RecitationEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecitationEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecitationEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecitationEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String?> expectedText = const Value.absent(),
                Value<String?> recognizedText = const Value.absent(),
                Value<double?> confidence = const Value.absent(),
                Value<int?> startOffsetMs = const Value.absent(),
                Value<int?> endOffsetMs = const Value.absent(),
                Value<String?> reviewStatus = const Value.absent(),
              }) => RecitationEventsCompanion(
                id: id,
                sessionId: sessionId,
                eventType: eventType,
                expectedText: expectedText,
                recognizedText: recognizedText,
                confidence: confidence,
                startOffsetMs: startOffsetMs,
                endOffsetMs: endOffsetMs,
                reviewStatus: reviewStatus,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required String eventType,
                Value<String?> expectedText = const Value.absent(),
                Value<String?> recognizedText = const Value.absent(),
                Value<double?> confidence = const Value.absent(),
                Value<int?> startOffsetMs = const Value.absent(),
                Value<int?> endOffsetMs = const Value.absent(),
                Value<String?> reviewStatus = const Value.absent(),
              }) => RecitationEventsCompanion.insert(
                id: id,
                sessionId: sessionId,
                eventType: eventType,
                expectedText: expectedText,
                recognizedText: recognizedText,
                confidence: confidence,
                startOffsetMs: startOffsetMs,
                endOffsetMs: endOffsetMs,
                reviewStatus: reviewStatus,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecitationEventsTable, RecitationEvent>(table),
                  $$RecitationEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$RecitationEventsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$RecitationEventsTableReferences
                            ._sessionIdTable(db)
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

typedef $$RecitationEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$RecitationDatabase,
      $RecitationEventsTable,
      RecitationEvent,
      $$RecitationEventsTableFilterComposer,
      $$RecitationEventsTableOrderingComposer,
      $$RecitationEventsTableAnnotationComposer,
      $$RecitationEventsTableCreateCompanionBuilder,
      $$RecitationEventsTableUpdateCompanionBuilder,
      (RecitationEvent, $$RecitationEventsTableReferences),
      RecitationEvent,
      PrefetchHooks Function({bool sessionId})
    >;

class $RecitationDatabaseManager {
  final _$RecitationDatabase _db;
  $RecitationDatabaseManager(this._db);
  $$RecitationSessionsTableTableManager get recitationSessions =>
      $$RecitationSessionsTableTableManager(_db, _db.recitationSessions);
  $$RecitationEventsTableTableManager get recitationEvents =>
      $$RecitationEventsTableTableManager(_db, _db.recitationEvents);
}
