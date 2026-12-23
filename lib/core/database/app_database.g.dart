// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SurahsTable extends Surahs with TableInfo<$SurahsTable, Surah> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SurahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  @override
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
    'name_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameTransliterationMeta =
      const VerificationMeta('nameTransliteration');
  @override
  late final GeneratedColumn<String> nameTransliteration =
      GeneratedColumn<String>(
        'name_transliteration',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _revelationTypeMeta = const VerificationMeta(
    'revelationType',
  );
  @override
  late final GeneratedColumn<String> revelationType = GeneratedColumn<String>(
    'revelation_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahCountMeta = const VerificationMeta(
    'ayahCount',
  );
  @override
  late final GeneratedColumn<int> ayahCount = GeneratedColumn<int>(
    'ayah_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceVersionMeta = const VerificationMeta(
    'sourceVersion',
  );
  @override
  late final GeneratedColumn<String> sourceVersion = GeneratedColumn<String>(
    'source_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nameAr,
    nameTransliteration,
    revelationType,
    ayahCount,
    sourceVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'surahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Surah> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('name_transliteration')) {
      context.handle(
        _nameTransliterationMeta,
        nameTransliteration.isAcceptableOrUnknown(
          data['name_transliteration']!,
          _nameTransliterationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameTransliterationMeta);
    }
    if (data.containsKey('revelation_type')) {
      context.handle(
        _revelationTypeMeta,
        revelationType.isAcceptableOrUnknown(
          data['revelation_type']!,
          _revelationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revelationTypeMeta);
    }
    if (data.containsKey('ayah_count')) {
      context.handle(
        _ayahCountMeta,
        ayahCount.isAcceptableOrUnknown(data['ayah_count']!, _ayahCountMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahCountMeta);
    }
    if (data.containsKey('source_version')) {
      context.handle(
        _sourceVersionMeta,
        sourceVersion.isAcceptableOrUnknown(
          data['source_version']!,
          _sourceVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Surah map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Surah(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      nameTransliteration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_transliteration'],
      )!,
      revelationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revelation_type'],
      )!,
      ayahCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_count'],
      )!,
      sourceVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_version'],
      )!,
    );
  }

  @override
  $SurahsTable createAlias(String alias) {
    return $SurahsTable(attachedDatabase, alias);
  }
}

class Surah extends DataClass implements Insertable<Surah> {
  final int id;
  final String nameAr;
  final String nameTransliteration;
  final String revelationType;
  final int ayahCount;
  final String sourceVersion;
  const Surah({
    required this.id,
    required this.nameAr,
    required this.nameTransliteration,
    required this.revelationType,
    required this.ayahCount,
    required this.sourceVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name_ar'] = Variable<String>(nameAr);
    map['name_transliteration'] = Variable<String>(nameTransliteration);
    map['revelation_type'] = Variable<String>(revelationType);
    map['ayah_count'] = Variable<int>(ayahCount);
    map['source_version'] = Variable<String>(sourceVersion);
    return map;
  }

  SurahsCompanion toCompanion(bool nullToAbsent) {
    return SurahsCompanion(
      id: Value(id),
      nameAr: Value(nameAr),
      nameTransliteration: Value(nameTransliteration),
      revelationType: Value(revelationType),
      ayahCount: Value(ayahCount),
      sourceVersion: Value(sourceVersion),
    );
  }

  factory Surah.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Surah(
      id: serializer.fromJson<int>(json['id']),
      nameAr: serializer.fromJson<String>(json['nameAr']),
      nameTransliteration: serializer.fromJson<String>(
        json['nameTransliteration'],
      ),
      revelationType: serializer.fromJson<String>(json['revelationType']),
      ayahCount: serializer.fromJson<int>(json['ayahCount']),
      sourceVersion: serializer.fromJson<String>(json['sourceVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nameAr': serializer.toJson<String>(nameAr),
      'nameTransliteration': serializer.toJson<String>(nameTransliteration),
      'revelationType': serializer.toJson<String>(revelationType),
      'ayahCount': serializer.toJson<int>(ayahCount),
      'sourceVersion': serializer.toJson<String>(sourceVersion),
    };
  }

  Surah copyWith({
    int? id,
    String? nameAr,
    String? nameTransliteration,
    String? revelationType,
    int? ayahCount,
    String? sourceVersion,
  }) => Surah(
    id: id ?? this.id,
    nameAr: nameAr ?? this.nameAr,
    nameTransliteration: nameTransliteration ?? this.nameTransliteration,
    revelationType: revelationType ?? this.revelationType,
    ayahCount: ayahCount ?? this.ayahCount,
    sourceVersion: sourceVersion ?? this.sourceVersion,
  );
  Surah copyWithCompanion(SurahsCompanion data) {
    return Surah(
      id: data.id.present ? data.id.value : this.id,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      nameTransliteration: data.nameTransliteration.present
          ? data.nameTransliteration.value
          : this.nameTransliteration,
      revelationType: data.revelationType.present
          ? data.revelationType.value
          : this.revelationType,
      ayahCount: data.ayahCount.present ? data.ayahCount.value : this.ayahCount,
      sourceVersion: data.sourceVersion.present
          ? data.sourceVersion.value
          : this.sourceVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Surah(')
          ..write('id: $id, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameTransliteration: $nameTransliteration, ')
          ..write('revelationType: $revelationType, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('sourceVersion: $sourceVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nameAr,
    nameTransliteration,
    revelationType,
    ayahCount,
    sourceVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Surah &&
          other.id == this.id &&
          other.nameAr == this.nameAr &&
          other.nameTransliteration == this.nameTransliteration &&
          other.revelationType == this.revelationType &&
          other.ayahCount == this.ayahCount &&
          other.sourceVersion == this.sourceVersion);
}

class SurahsCompanion extends UpdateCompanion<Surah> {
  final Value<int> id;
  final Value<String> nameAr;
  final Value<String> nameTransliteration;
  final Value<String> revelationType;
  final Value<int> ayahCount;
  final Value<String> sourceVersion;
  const SurahsCompanion({
    this.id = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.nameTransliteration = const Value.absent(),
    this.revelationType = const Value.absent(),
    this.ayahCount = const Value.absent(),
    this.sourceVersion = const Value.absent(),
  });
  SurahsCompanion.insert({
    this.id = const Value.absent(),
    required String nameAr,
    required String nameTransliteration,
    required String revelationType,
    required int ayahCount,
    required String sourceVersion,
  }) : nameAr = Value(nameAr),
       nameTransliteration = Value(nameTransliteration),
       revelationType = Value(revelationType),
       ayahCount = Value(ayahCount),
       sourceVersion = Value(sourceVersion);
  static Insertable<Surah> custom({
    Expression<int>? id,
    Expression<String>? nameAr,
    Expression<String>? nameTransliteration,
    Expression<String>? revelationType,
    Expression<int>? ayahCount,
    Expression<String>? sourceVersion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameAr != null) 'name_ar': nameAr,
      if (nameTransliteration != null)
        'name_transliteration': nameTransliteration,
      if (revelationType != null) 'revelation_type': revelationType,
      if (ayahCount != null) 'ayah_count': ayahCount,
      if (sourceVersion != null) 'source_version': sourceVersion,
    });
  }

  SurahsCompanion copyWith({
    Value<int>? id,
    Value<String>? nameAr,
    Value<String>? nameTransliteration,
    Value<String>? revelationType,
    Value<int>? ayahCount,
    Value<String>? sourceVersion,
  }) {
    return SurahsCompanion(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameTransliteration: nameTransliteration ?? this.nameTransliteration,
      revelationType: revelationType ?? this.revelationType,
      ayahCount: ayahCount ?? this.ayahCount,
      sourceVersion: sourceVersion ?? this.sourceVersion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (nameTransliteration.present) {
      map['name_transliteration'] = Variable<String>(nameTransliteration.value);
    }
    if (revelationType.present) {
      map['revelation_type'] = Variable<String>(revelationType.value);
    }
    if (ayahCount.present) {
      map['ayah_count'] = Variable<int>(ayahCount.value);
    }
    if (sourceVersion.present) {
      map['source_version'] = Variable<String>(sourceVersion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurahsCompanion(')
          ..write('id: $id, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameTransliteration: $nameTransliteration, ')
          ..write('revelationType: $revelationType, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('sourceVersion: $sourceVersion')
          ..write(')'))
        .toString();
  }
}

class $AyahsTable extends Ayahs with TableInfo<$AyahsTable, Ayah> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES surahs (id)',
    ),
  );
  static const VerificationMeta _ayahNumberMeta = const VerificationMeta(
    'ayahNumber',
  );
  @override
  late final GeneratedColumn<int> ayahNumber = GeneratedColumn<int>(
    'ayah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canonicalTextMeta = const VerificationMeta(
    'canonicalText',
  );
  @override
  late final GeneratedColumn<String> canonicalText = GeneratedColumn<String>(
    'canonical_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _juzNumberMeta = const VerificationMeta(
    'juzNumber',
  );
  @override
  late final GeneratedColumn<int> juzNumber = GeneratedColumn<int>(
    'juz_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hizbNumberMeta = const VerificationMeta(
    'hizbNumber',
  );
  @override
  late final GeneratedColumn<int> hizbNumber = GeneratedColumn<int>(
    'hizb_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineStartMeta = const VerificationMeta(
    'lineStart',
  );
  @override
  late final GeneratedColumn<int> lineStart = GeneratedColumn<int>(
    'line_start',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lineEndMeta = const VerificationMeta(
    'lineEnd',
  );
  @override
  late final GeneratedColumn<int> lineEnd = GeneratedColumn<int>(
    'line_end',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    surahId,
    ayahNumber,
    canonicalText,
    searchText,
    juzNumber,
    hizbNumber,
    pageNumber,
    lineStart,
    lineEnd,
    contentHash,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ayah> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah_id')) {
      context.handle(
        _surahIdMeta,
        surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('ayah_number')) {
      context.handle(
        _ayahNumberMeta,
        ayahNumber.isAcceptableOrUnknown(data['ayah_number']!, _ayahNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahNumberMeta);
    }
    if (data.containsKey('canonical_text')) {
      context.handle(
        _canonicalTextMeta,
        canonicalText.isAcceptableOrUnknown(
          data['canonical_text']!,
          _canonicalTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalTextMeta);
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    } else if (isInserting) {
      context.missing(_searchTextMeta);
    }
    if (data.containsKey('juz_number')) {
      context.handle(
        _juzNumberMeta,
        juzNumber.isAcceptableOrUnknown(data['juz_number']!, _juzNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_juzNumberMeta);
    }
    if (data.containsKey('hizb_number')) {
      context.handle(
        _hizbNumberMeta,
        hizbNumber.isAcceptableOrUnknown(data['hizb_number']!, _hizbNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_hizbNumberMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('line_start')) {
      context.handle(
        _lineStartMeta,
        lineStart.isAcceptableOrUnknown(data['line_start']!, _lineStartMeta),
      );
    }
    if (data.containsKey('line_end')) {
      context.handle(
        _lineEndMeta,
        lineEnd.isAcceptableOrUnknown(data['line_end']!, _lineEndMeta),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Ayah map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ayah(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      surahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_id'],
      )!,
      ayahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_number'],
      )!,
      canonicalText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_text'],
      )!,
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      )!,
      juzNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}juz_number'],
      )!,
      hizbNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hizb_number'],
      )!,
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      lineStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_start'],
      ),
      lineEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_end'],
      ),
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
    );
  }

  @override
  $AyahsTable createAlias(String alias) {
    return $AyahsTable(attachedDatabase, alias);
  }
}

class Ayah extends DataClass implements Insertable<Ayah> {
  final int id;
  final int surahId;
  final int ayahNumber;
  final String canonicalText;
  final String searchText;
  final int juzNumber;
  final int hizbNumber;
  final int pageNumber;
  final int? lineStart;
  final int? lineEnd;
  final String contentHash;
  const Ayah({
    required this.id,
    required this.surahId,
    required this.ayahNumber,
    required this.canonicalText,
    required this.searchText,
    required this.juzNumber,
    required this.hizbNumber,
    required this.pageNumber,
    this.lineStart,
    this.lineEnd,
    required this.contentHash,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_id'] = Variable<int>(surahId);
    map['ayah_number'] = Variable<int>(ayahNumber);
    map['canonical_text'] = Variable<String>(canonicalText);
    map['search_text'] = Variable<String>(searchText);
    map['juz_number'] = Variable<int>(juzNumber);
    map['hizb_number'] = Variable<int>(hizbNumber);
    map['page_number'] = Variable<int>(pageNumber);
    if (!nullToAbsent || lineStart != null) {
      map['line_start'] = Variable<int>(lineStart);
    }
    if (!nullToAbsent || lineEnd != null) {
      map['line_end'] = Variable<int>(lineEnd);
    }
    map['content_hash'] = Variable<String>(contentHash);
    return map;
  }

  AyahsCompanion toCompanion(bool nullToAbsent) {
    return AyahsCompanion(
      id: Value(id),
      surahId: Value(surahId),
      ayahNumber: Value(ayahNumber),
      canonicalText: Value(canonicalText),
      searchText: Value(searchText),
      juzNumber: Value(juzNumber),
      hizbNumber: Value(hizbNumber),
      pageNumber: Value(pageNumber),
      lineStart: lineStart == null && nullToAbsent
          ? const Value.absent()
          : Value(lineStart),
      lineEnd: lineEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(lineEnd),
      contentHash: Value(contentHash),
    );
  }

  factory Ayah.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ayah(
      id: serializer.fromJson<int>(json['id']),
      surahId: serializer.fromJson<int>(json['surahId']),
      ayahNumber: serializer.fromJson<int>(json['ayahNumber']),
      canonicalText: serializer.fromJson<String>(json['canonicalText']),
      searchText: serializer.fromJson<String>(json['searchText']),
      juzNumber: serializer.fromJson<int>(json['juzNumber']),
      hizbNumber: serializer.fromJson<int>(json['hizbNumber']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      lineStart: serializer.fromJson<int?>(json['lineStart']),
      lineEnd: serializer.fromJson<int?>(json['lineEnd']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahId': serializer.toJson<int>(surahId),
      'ayahNumber': serializer.toJson<int>(ayahNumber),
      'canonicalText': serializer.toJson<String>(canonicalText),
      'searchText': serializer.toJson<String>(searchText),
      'juzNumber': serializer.toJson<int>(juzNumber),
      'hizbNumber': serializer.toJson<int>(hizbNumber),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'lineStart': serializer.toJson<int?>(lineStart),
      'lineEnd': serializer.toJson<int?>(lineEnd),
      'contentHash': serializer.toJson<String>(contentHash),
    };
  }

  Ayah copyWith({
    int? id,
    int? surahId,
    int? ayahNumber,
    String? canonicalText,
    String? searchText,
    int? juzNumber,
    int? hizbNumber,
    int? pageNumber,
    Value<int?> lineStart = const Value.absent(),
    Value<int?> lineEnd = const Value.absent(),
    String? contentHash,
  }) => Ayah(
    id: id ?? this.id,
    surahId: surahId ?? this.surahId,
    ayahNumber: ayahNumber ?? this.ayahNumber,
    canonicalText: canonicalText ?? this.canonicalText,
    searchText: searchText ?? this.searchText,
    juzNumber: juzNumber ?? this.juzNumber,
    hizbNumber: hizbNumber ?? this.hizbNumber,
    pageNumber: pageNumber ?? this.pageNumber,
    lineStart: lineStart.present ? lineStart.value : this.lineStart,
    lineEnd: lineEnd.present ? lineEnd.value : this.lineEnd,
    contentHash: contentHash ?? this.contentHash,
  );
  Ayah copyWithCompanion(AyahsCompanion data) {
    return Ayah(
      id: data.id.present ? data.id.value : this.id,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      ayahNumber: data.ayahNumber.present
          ? data.ayahNumber.value
          : this.ayahNumber,
      canonicalText: data.canonicalText.present
          ? data.canonicalText.value
          : this.canonicalText,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
      juzNumber: data.juzNumber.present ? data.juzNumber.value : this.juzNumber,
      hizbNumber: data.hizbNumber.present
          ? data.hizbNumber.value
          : this.hizbNumber,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      lineStart: data.lineStart.present ? data.lineStart.value : this.lineStart,
      lineEnd: data.lineEnd.present ? data.lineEnd.value : this.lineEnd,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ayah(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('canonicalText: $canonicalText, ')
          ..write('searchText: $searchText, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('lineStart: $lineStart, ')
          ..write('lineEnd: $lineEnd, ')
          ..write('contentHash: $contentHash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    surahId,
    ayahNumber,
    canonicalText,
    searchText,
    juzNumber,
    hizbNumber,
    pageNumber,
    lineStart,
    lineEnd,
    contentHash,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ayah &&
          other.id == this.id &&
          other.surahId == this.surahId &&
          other.ayahNumber == this.ayahNumber &&
          other.canonicalText == this.canonicalText &&
          other.searchText == this.searchText &&
          other.juzNumber == this.juzNumber &&
          other.hizbNumber == this.hizbNumber &&
          other.pageNumber == this.pageNumber &&
          other.lineStart == this.lineStart &&
          other.lineEnd == this.lineEnd &&
          other.contentHash == this.contentHash);
}

class AyahsCompanion extends UpdateCompanion<Ayah> {
  final Value<int> id;
  final Value<int> surahId;
  final Value<int> ayahNumber;
  final Value<String> canonicalText;
  final Value<String> searchText;
  final Value<int> juzNumber;
  final Value<int> hizbNumber;
  final Value<int> pageNumber;
  final Value<int?> lineStart;
  final Value<int?> lineEnd;
  final Value<String> contentHash;
  const AyahsCompanion({
    this.id = const Value.absent(),
    this.surahId = const Value.absent(),
    this.ayahNumber = const Value.absent(),
    this.canonicalText = const Value.absent(),
    this.searchText = const Value.absent(),
    this.juzNumber = const Value.absent(),
    this.hizbNumber = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.lineStart = const Value.absent(),
    this.lineEnd = const Value.absent(),
    this.contentHash = const Value.absent(),
  });
  AyahsCompanion.insert({
    this.id = const Value.absent(),
    required int surahId,
    required int ayahNumber,
    required String canonicalText,
    required String searchText,
    required int juzNumber,
    required int hizbNumber,
    required int pageNumber,
    this.lineStart = const Value.absent(),
    this.lineEnd = const Value.absent(),
    required String contentHash,
  }) : surahId = Value(surahId),
       ayahNumber = Value(ayahNumber),
       canonicalText = Value(canonicalText),
       searchText = Value(searchText),
       juzNumber = Value(juzNumber),
       hizbNumber = Value(hizbNumber),
       pageNumber = Value(pageNumber),
       contentHash = Value(contentHash);
  static Insertable<Ayah> custom({
    Expression<int>? id,
    Expression<int>? surahId,
    Expression<int>? ayahNumber,
    Expression<String>? canonicalText,
    Expression<String>? searchText,
    Expression<int>? juzNumber,
    Expression<int>? hizbNumber,
    Expression<int>? pageNumber,
    Expression<int>? lineStart,
    Expression<int>? lineEnd,
    Expression<String>? contentHash,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahId != null) 'surah_id': surahId,
      if (ayahNumber != null) 'ayah_number': ayahNumber,
      if (canonicalText != null) 'canonical_text': canonicalText,
      if (searchText != null) 'search_text': searchText,
      if (juzNumber != null) 'juz_number': juzNumber,
      if (hizbNumber != null) 'hizb_number': hizbNumber,
      if (pageNumber != null) 'page_number': pageNumber,
      if (lineStart != null) 'line_start': lineStart,
      if (lineEnd != null) 'line_end': lineEnd,
      if (contentHash != null) 'content_hash': contentHash,
    });
  }

  AyahsCompanion copyWith({
    Value<int>? id,
    Value<int>? surahId,
    Value<int>? ayahNumber,
    Value<String>? canonicalText,
    Value<String>? searchText,
    Value<int>? juzNumber,
    Value<int>? hizbNumber,
    Value<int>? pageNumber,
    Value<int?>? lineStart,
    Value<int?>? lineEnd,
    Value<String>? contentHash,
  }) {
    return AyahsCompanion(
      id: id ?? this.id,
      surahId: surahId ?? this.surahId,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      canonicalText: canonicalText ?? this.canonicalText,
      searchText: searchText ?? this.searchText,
      juzNumber: juzNumber ?? this.juzNumber,
      hizbNumber: hizbNumber ?? this.hizbNumber,
      pageNumber: pageNumber ?? this.pageNumber,
      lineStart: lineStart ?? this.lineStart,
      lineEnd: lineEnd ?? this.lineEnd,
      contentHash: contentHash ?? this.contentHash,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (ayahNumber.present) {
      map['ayah_number'] = Variable<int>(ayahNumber.value);
    }
    if (canonicalText.present) {
      map['canonical_text'] = Variable<String>(canonicalText.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (juzNumber.present) {
      map['juz_number'] = Variable<int>(juzNumber.value);
    }
    if (hizbNumber.present) {
      map['hizb_number'] = Variable<int>(hizbNumber.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (lineStart.present) {
      map['line_start'] = Variable<int>(lineStart.value);
    }
    if (lineEnd.present) {
      map['line_end'] = Variable<int>(lineEnd.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahsCompanion(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('canonicalText: $canonicalText, ')
          ..write('searchText: $searchText, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('lineStart: $lineStart, ')
          ..write('lineEnd: $lineEnd, ')
          ..write('contentHash: $contentHash')
          ..write(')'))
        .toString();
  }
}

class $MushafPagesTable extends MushafPages
    with TableInfo<$MushafPagesTable, MushafPage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MushafPagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstAyahIdMeta = const VerificationMeta(
    'firstAyahId',
  );
  @override
  late final GeneratedColumn<int> firstAyahId = GeneratedColumn<int>(
    'first_ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastAyahIdMeta = const VerificationMeta(
    'lastAyahId',
  );
  @override
  late final GeneratedColumn<int> lastAyahId = GeneratedColumn<int>(
    'last_ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _layoutAssetReferenceMeta =
      const VerificationMeta('layoutAssetReference');
  @override
  late final GeneratedColumn<String> layoutAssetReference =
      GeneratedColumn<String>(
        'layout_asset_reference',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _editionIdMeta = const VerificationMeta(
    'editionId',
  );
  @override
  late final GeneratedColumn<String> editionId = GeneratedColumn<String>(
    'edition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    pageNumber,
    firstAyahId,
    lastAyahId,
    layoutAssetReference,
    editionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mushaf_pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<MushafPage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    }
    if (data.containsKey('first_ayah_id')) {
      context.handle(
        _firstAyahIdMeta,
        firstAyahId.isAcceptableOrUnknown(
          data['first_ayah_id']!,
          _firstAyahIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstAyahIdMeta);
    }
    if (data.containsKey('last_ayah_id')) {
      context.handle(
        _lastAyahIdMeta,
        lastAyahId.isAcceptableOrUnknown(
          data['last_ayah_id']!,
          _lastAyahIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastAyahIdMeta);
    }
    if (data.containsKey('layout_asset_reference')) {
      context.handle(
        _layoutAssetReferenceMeta,
        layoutAssetReference.isAcceptableOrUnknown(
          data['layout_asset_reference']!,
          _layoutAssetReferenceMeta,
        ),
      );
    }
    if (data.containsKey('edition_id')) {
      context.handle(
        _editionIdMeta,
        editionId.isAcceptableOrUnknown(data['edition_id']!, _editionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_editionIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pageNumber};
  @override
  MushafPage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MushafPage(
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      firstAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_ayah_id'],
      )!,
      lastAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_ayah_id'],
      )!,
      layoutAssetReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}layout_asset_reference'],
      ),
      editionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition_id'],
      )!,
    );
  }

  @override
  $MushafPagesTable createAlias(String alias) {
    return $MushafPagesTable(attachedDatabase, alias);
  }
}

class MushafPage extends DataClass implements Insertable<MushafPage> {
  final int pageNumber;
  final int firstAyahId;
  final int lastAyahId;
  final String? layoutAssetReference;
  final String editionId;
  const MushafPage({
    required this.pageNumber,
    required this.firstAyahId,
    required this.lastAyahId,
    this.layoutAssetReference,
    required this.editionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['page_number'] = Variable<int>(pageNumber);
    map['first_ayah_id'] = Variable<int>(firstAyahId);
    map['last_ayah_id'] = Variable<int>(lastAyahId);
    if (!nullToAbsent || layoutAssetReference != null) {
      map['layout_asset_reference'] = Variable<String>(layoutAssetReference);
    }
    map['edition_id'] = Variable<String>(editionId);
    return map;
  }

  MushafPagesCompanion toCompanion(bool nullToAbsent) {
    return MushafPagesCompanion(
      pageNumber: Value(pageNumber),
      firstAyahId: Value(firstAyahId),
      lastAyahId: Value(lastAyahId),
      layoutAssetReference: layoutAssetReference == null && nullToAbsent
          ? const Value.absent()
          : Value(layoutAssetReference),
      editionId: Value(editionId),
    );
  }

  factory MushafPage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MushafPage(
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      firstAyahId: serializer.fromJson<int>(json['firstAyahId']),
      lastAyahId: serializer.fromJson<int>(json['lastAyahId']),
      layoutAssetReference: serializer.fromJson<String?>(
        json['layoutAssetReference'],
      ),
      editionId: serializer.fromJson<String>(json['editionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pageNumber': serializer.toJson<int>(pageNumber),
      'firstAyahId': serializer.toJson<int>(firstAyahId),
      'lastAyahId': serializer.toJson<int>(lastAyahId),
      'layoutAssetReference': serializer.toJson<String?>(layoutAssetReference),
      'editionId': serializer.toJson<String>(editionId),
    };
  }

  MushafPage copyWith({
    int? pageNumber,
    int? firstAyahId,
    int? lastAyahId,
    Value<String?> layoutAssetReference = const Value.absent(),
    String? editionId,
  }) => MushafPage(
    pageNumber: pageNumber ?? this.pageNumber,
    firstAyahId: firstAyahId ?? this.firstAyahId,
    lastAyahId: lastAyahId ?? this.lastAyahId,
    layoutAssetReference: layoutAssetReference.present
        ? layoutAssetReference.value
        : this.layoutAssetReference,
    editionId: editionId ?? this.editionId,
  );
  MushafPage copyWithCompanion(MushafPagesCompanion data) {
    return MushafPage(
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      firstAyahId: data.firstAyahId.present
          ? data.firstAyahId.value
          : this.firstAyahId,
      lastAyahId: data.lastAyahId.present
          ? data.lastAyahId.value
          : this.lastAyahId,
      layoutAssetReference: data.layoutAssetReference.present
          ? data.layoutAssetReference.value
          : this.layoutAssetReference,
      editionId: data.editionId.present ? data.editionId.value : this.editionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MushafPage(')
          ..write('pageNumber: $pageNumber, ')
          ..write('firstAyahId: $firstAyahId, ')
          ..write('lastAyahId: $lastAyahId, ')
          ..write('layoutAssetReference: $layoutAssetReference, ')
          ..write('editionId: $editionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    pageNumber,
    firstAyahId,
    lastAyahId,
    layoutAssetReference,
    editionId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MushafPage &&
          other.pageNumber == this.pageNumber &&
          other.firstAyahId == this.firstAyahId &&
          other.lastAyahId == this.lastAyahId &&
          other.layoutAssetReference == this.layoutAssetReference &&
          other.editionId == this.editionId);
}

class MushafPagesCompanion extends UpdateCompanion<MushafPage> {
  final Value<int> pageNumber;
  final Value<int> firstAyahId;
  final Value<int> lastAyahId;
  final Value<String?> layoutAssetReference;
  final Value<String> editionId;
  const MushafPagesCompanion({
    this.pageNumber = const Value.absent(),
    this.firstAyahId = const Value.absent(),
    this.lastAyahId = const Value.absent(),
    this.layoutAssetReference = const Value.absent(),
    this.editionId = const Value.absent(),
  });
  MushafPagesCompanion.insert({
    this.pageNumber = const Value.absent(),
    required int firstAyahId,
    required int lastAyahId,
    this.layoutAssetReference = const Value.absent(),
    required String editionId,
  }) : firstAyahId = Value(firstAyahId),
       lastAyahId = Value(lastAyahId),
       editionId = Value(editionId);
  static Insertable<MushafPage> custom({
    Expression<int>? pageNumber,
    Expression<int>? firstAyahId,
    Expression<int>? lastAyahId,
    Expression<String>? layoutAssetReference,
    Expression<String>? editionId,
  }) {
    return RawValuesInsertable({
      if (pageNumber != null) 'page_number': pageNumber,
      if (firstAyahId != null) 'first_ayah_id': firstAyahId,
      if (lastAyahId != null) 'last_ayah_id': lastAyahId,
      if (layoutAssetReference != null)
        'layout_asset_reference': layoutAssetReference,
      if (editionId != null) 'edition_id': editionId,
    });
  }

  MushafPagesCompanion copyWith({
    Value<int>? pageNumber,
    Value<int>? firstAyahId,
    Value<int>? lastAyahId,
    Value<String?>? layoutAssetReference,
    Value<String>? editionId,
  }) {
    return MushafPagesCompanion(
      pageNumber: pageNumber ?? this.pageNumber,
      firstAyahId: firstAyahId ?? this.firstAyahId,
      lastAyahId: lastAyahId ?? this.lastAyahId,
      layoutAssetReference: layoutAssetReference ?? this.layoutAssetReference,
      editionId: editionId ?? this.editionId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (firstAyahId.present) {
      map['first_ayah_id'] = Variable<int>(firstAyahId.value);
    }
    if (lastAyahId.present) {
      map['last_ayah_id'] = Variable<int>(lastAyahId.value);
    }
    if (layoutAssetReference.present) {
      map['layout_asset_reference'] = Variable<String>(
        layoutAssetReference.value,
      );
    }
    if (editionId.present) {
      map['edition_id'] = Variable<String>(editionId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MushafPagesCompanion(')
          ..write('pageNumber: $pageNumber, ')
          ..write('firstAyahId: $firstAyahId, ')
          ..write('lastAyahId: $lastAyahId, ')
          ..write('layoutAssetReference: $layoutAssetReference, ')
          ..write('editionId: $editionId')
          ..write(')'))
        .toString();
  }
}

class $BasmalaHeadersTable extends BasmalaHeaders
    with TableInfo<$BasmalaHeadersTable, BasmalaHeader> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BasmalaHeadersTable(this.attachedDatabase, [this._alias]);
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
  );
  static const VerificationMeta _headerTextMeta = const VerificationMeta(
    'headerText',
  );
  @override
  late final GeneratedColumn<String> headerText = GeneratedColumn<String>(
    'header_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceVersionMeta = const VerificationMeta(
    'sourceVersion',
  );
  @override
  late final GeneratedColumn<String> sourceVersion = GeneratedColumn<String>(
    'source_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    surahId,
    headerText,
    sourceVersion,
    contentHash,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'basmala_headers';
  @override
  VerificationContext validateIntegrity(
    Insertable<BasmalaHeader> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('surah_id')) {
      context.handle(
        _surahIdMeta,
        surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta),
      );
    }
    if (data.containsKey('header_text')) {
      context.handle(
        _headerTextMeta,
        headerText.isAcceptableOrUnknown(data['header_text']!, _headerTextMeta),
      );
    } else if (isInserting) {
      context.missing(_headerTextMeta);
    }
    if (data.containsKey('source_version')) {
      context.handle(
        _sourceVersionMeta,
        sourceVersion.isAcceptableOrUnknown(
          data['source_version']!,
          _sourceVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceVersionMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {surahId};
  @override
  BasmalaHeader map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BasmalaHeader(
      surahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_id'],
      )!,
      headerText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}header_text'],
      )!,
      sourceVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_version'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
    );
  }

  @override
  $BasmalaHeadersTable createAlias(String alias) {
    return $BasmalaHeadersTable(attachedDatabase, alias);
  }
}

class BasmalaHeader extends DataClass implements Insertable<BasmalaHeader> {
  final int surahId;
  final String headerText;
  final String sourceVersion;
  final String contentHash;
  const BasmalaHeader({
    required this.surahId,
    required this.headerText,
    required this.sourceVersion,
    required this.contentHash,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['surah_id'] = Variable<int>(surahId);
    map['header_text'] = Variable<String>(headerText);
    map['source_version'] = Variable<String>(sourceVersion);
    map['content_hash'] = Variable<String>(contentHash);
    return map;
  }

  BasmalaHeadersCompanion toCompanion(bool nullToAbsent) {
    return BasmalaHeadersCompanion(
      surahId: Value(surahId),
      headerText: Value(headerText),
      sourceVersion: Value(sourceVersion),
      contentHash: Value(contentHash),
    );
  }

  factory BasmalaHeader.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BasmalaHeader(
      surahId: serializer.fromJson<int>(json['surahId']),
      headerText: serializer.fromJson<String>(json['headerText']),
      sourceVersion: serializer.fromJson<String>(json['sourceVersion']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'surahId': serializer.toJson<int>(surahId),
      'headerText': serializer.toJson<String>(headerText),
      'sourceVersion': serializer.toJson<String>(sourceVersion),
      'contentHash': serializer.toJson<String>(contentHash),
    };
  }

  BasmalaHeader copyWith({
    int? surahId,
    String? headerText,
    String? sourceVersion,
    String? contentHash,
  }) => BasmalaHeader(
    surahId: surahId ?? this.surahId,
    headerText: headerText ?? this.headerText,
    sourceVersion: sourceVersion ?? this.sourceVersion,
    contentHash: contentHash ?? this.contentHash,
  );
  BasmalaHeader copyWithCompanion(BasmalaHeadersCompanion data) {
    return BasmalaHeader(
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      headerText: data.headerText.present
          ? data.headerText.value
          : this.headerText,
      sourceVersion: data.sourceVersion.present
          ? data.sourceVersion.value
          : this.sourceVersion,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BasmalaHeader(')
          ..write('surahId: $surahId, ')
          ..write('headerText: $headerText, ')
          ..write('sourceVersion: $sourceVersion, ')
          ..write('contentHash: $contentHash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(surahId, headerText, sourceVersion, contentHash);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BasmalaHeader &&
          other.surahId == this.surahId &&
          other.headerText == this.headerText &&
          other.sourceVersion == this.sourceVersion &&
          other.contentHash == this.contentHash);
}

class BasmalaHeadersCompanion extends UpdateCompanion<BasmalaHeader> {
  final Value<int> surahId;
  final Value<String> headerText;
  final Value<String> sourceVersion;
  final Value<String> contentHash;
  const BasmalaHeadersCompanion({
    this.surahId = const Value.absent(),
    this.headerText = const Value.absent(),
    this.sourceVersion = const Value.absent(),
    this.contentHash = const Value.absent(),
  });
  BasmalaHeadersCompanion.insert({
    this.surahId = const Value.absent(),
    required String headerText,
    required String sourceVersion,
    required String contentHash,
  }) : headerText = Value(headerText),
       sourceVersion = Value(sourceVersion),
       contentHash = Value(contentHash);
  static Insertable<BasmalaHeader> custom({
    Expression<int>? surahId,
    Expression<String>? headerText,
    Expression<String>? sourceVersion,
    Expression<String>? contentHash,
  }) {
    return RawValuesInsertable({
      if (surahId != null) 'surah_id': surahId,
      if (headerText != null) 'header_text': headerText,
      if (sourceVersion != null) 'source_version': sourceVersion,
      if (contentHash != null) 'content_hash': contentHash,
    });
  }

  BasmalaHeadersCompanion copyWith({
    Value<int>? surahId,
    Value<String>? headerText,
    Value<String>? sourceVersion,
    Value<String>? contentHash,
  }) {
    return BasmalaHeadersCompanion(
      surahId: surahId ?? this.surahId,
      headerText: headerText ?? this.headerText,
      sourceVersion: sourceVersion ?? this.sourceVersion,
      contentHash: contentHash ?? this.contentHash,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (headerText.present) {
      map['header_text'] = Variable<String>(headerText.value);
    }
    if (sourceVersion.present) {
      map['source_version'] = Variable<String>(sourceVersion.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BasmalaHeadersCompanion(')
          ..write('surahId: $surahId, ')
          ..write('headerText: $headerText, ')
          ..write('sourceVersion: $sourceVersion, ')
          ..write('contentHash: $contentHash')
          ..write(')'))
        .toString();
  }
}

class $AdhkarTable extends Adhkar with TableInfo<$AdhkarTable, AdhkarData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdhkarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _arabicTextMeta = const VerificationMeta(
    'arabicText',
  );
  @override
  late final GeneratedColumn<String> arabicText = GeneratedColumn<String>(
    'arabic_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _translationMeta = const VerificationMeta(
    'translation',
  );
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceReferenceMeta = const VerificationMeta(
    'sourceReference',
  );
  @override
  late final GeneratedColumn<String> sourceReference = GeneratedColumn<String>(
    'source_reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentVersionMeta = const VerificationMeta(
    'contentVersion',
  );
  @override
  late final GeneratedColumn<String> contentVersion = GeneratedColumn<String>(
    'content_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repeatCountMeta = const VerificationMeta(
    'repeatCount',
  );
  @override
  late final GeneratedColumn<int> repeatCount = GeneratedColumn<int>(
    'repeat_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAyahIdMeta = const VerificationMeta(
    'startAyahId',
  );
  @override
  late final GeneratedColumn<int> startAyahId = GeneratedColumn<int>(
    'start_ayah_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endAyahIdMeta = const VerificationMeta(
    'endAyahId',
  );
  @override
  late final GeneratedColumn<int> endAyahId = GeneratedColumn<int>(
    'end_ayah_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemTypeMeta = const VerificationMeta(
    'itemType',
  );
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
    'item_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('quranic'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    arabicText,
    translation,
    sourceReference,
    contentVersion,
    repeatCount,
    sortOrder,
    startAyahId,
    endAyahId,
    itemType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adhkar';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdhkarData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('arabic_text')) {
      context.handle(
        _arabicTextMeta,
        arabicText.isAcceptableOrUnknown(data['arabic_text']!, _arabicTextMeta),
      );
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(
          data['translation']!,
          _translationMeta,
        ),
      );
    }
    if (data.containsKey('source_reference')) {
      context.handle(
        _sourceReferenceMeta,
        sourceReference.isAcceptableOrUnknown(
          data['source_reference']!,
          _sourceReferenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceReferenceMeta);
    }
    if (data.containsKey('content_version')) {
      context.handle(
        _contentVersionMeta,
        contentVersion.isAcceptableOrUnknown(
          data['content_version']!,
          _contentVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentVersionMeta);
    }
    if (data.containsKey('repeat_count')) {
      context.handle(
        _repeatCountMeta,
        repeatCount.isAcceptableOrUnknown(
          data['repeat_count']!,
          _repeatCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_repeatCountMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('start_ayah_id')) {
      context.handle(
        _startAyahIdMeta,
        startAyahId.isAcceptableOrUnknown(
          data['start_ayah_id']!,
          _startAyahIdMeta,
        ),
      );
    }
    if (data.containsKey('end_ayah_id')) {
      context.handle(
        _endAyahIdMeta,
        endAyahId.isAcceptableOrUnknown(data['end_ayah_id']!, _endAyahIdMeta),
      );
    }
    if (data.containsKey('item_type')) {
      context.handle(
        _itemTypeMeta,
        itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AdhkarData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdhkarData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      arabicText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arabic_text'],
      ),
      translation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation'],
      ),
      sourceReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_reference'],
      )!,
      contentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_version'],
      )!,
      repeatCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_count'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      startAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ayah_id'],
      ),
      endAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ayah_id'],
      ),
      itemType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_type'],
      )!,
    );
  }

  @override
  $AdhkarTable createAlias(String alias) {
    return $AdhkarTable(attachedDatabase, alias);
  }
}

class AdhkarData extends DataClass implements Insertable<AdhkarData> {
  final int id;
  final String category;
  final String? arabicText;
  final String? translation;
  final String sourceReference;
  final String contentVersion;
  final int repeatCount;
  final int sortOrder;
  final int? startAyahId;
  final int? endAyahId;
  final String itemType;
  const AdhkarData({
    required this.id,
    required this.category,
    this.arabicText,
    this.translation,
    required this.sourceReference,
    required this.contentVersion,
    required this.repeatCount,
    required this.sortOrder,
    this.startAyahId,
    this.endAyahId,
    required this.itemType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || arabicText != null) {
      map['arabic_text'] = Variable<String>(arabicText);
    }
    if (!nullToAbsent || translation != null) {
      map['translation'] = Variable<String>(translation);
    }
    map['source_reference'] = Variable<String>(sourceReference);
    map['content_version'] = Variable<String>(contentVersion);
    map['repeat_count'] = Variable<int>(repeatCount);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || startAyahId != null) {
      map['start_ayah_id'] = Variable<int>(startAyahId);
    }
    if (!nullToAbsent || endAyahId != null) {
      map['end_ayah_id'] = Variable<int>(endAyahId);
    }
    map['item_type'] = Variable<String>(itemType);
    return map;
  }

  AdhkarCompanion toCompanion(bool nullToAbsent) {
    return AdhkarCompanion(
      id: Value(id),
      category: Value(category),
      arabicText: arabicText == null && nullToAbsent
          ? const Value.absent()
          : Value(arabicText),
      translation: translation == null && nullToAbsent
          ? const Value.absent()
          : Value(translation),
      sourceReference: Value(sourceReference),
      contentVersion: Value(contentVersion),
      repeatCount: Value(repeatCount),
      sortOrder: Value(sortOrder),
      startAyahId: startAyahId == null && nullToAbsent
          ? const Value.absent()
          : Value(startAyahId),
      endAyahId: endAyahId == null && nullToAbsent
          ? const Value.absent()
          : Value(endAyahId),
      itemType: Value(itemType),
    );
  }

  factory AdhkarData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdhkarData(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      arabicText: serializer.fromJson<String?>(json['arabicText']),
      translation: serializer.fromJson<String?>(json['translation']),
      sourceReference: serializer.fromJson<String>(json['sourceReference']),
      contentVersion: serializer.fromJson<String>(json['contentVersion']),
      repeatCount: serializer.fromJson<int>(json['repeatCount']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      startAyahId: serializer.fromJson<int?>(json['startAyahId']),
      endAyahId: serializer.fromJson<int?>(json['endAyahId']),
      itemType: serializer.fromJson<String>(json['itemType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(category),
      'arabicText': serializer.toJson<String?>(arabicText),
      'translation': serializer.toJson<String?>(translation),
      'sourceReference': serializer.toJson<String>(sourceReference),
      'contentVersion': serializer.toJson<String>(contentVersion),
      'repeatCount': serializer.toJson<int>(repeatCount),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'startAyahId': serializer.toJson<int?>(startAyahId),
      'endAyahId': serializer.toJson<int?>(endAyahId),
      'itemType': serializer.toJson<String>(itemType),
    };
  }

  AdhkarData copyWith({
    int? id,
    String? category,
    Value<String?> arabicText = const Value.absent(),
    Value<String?> translation = const Value.absent(),
    String? sourceReference,
    String? contentVersion,
    int? repeatCount,
    int? sortOrder,
    Value<int?> startAyahId = const Value.absent(),
    Value<int?> endAyahId = const Value.absent(),
    String? itemType,
  }) => AdhkarData(
    id: id ?? this.id,
    category: category ?? this.category,
    arabicText: arabicText.present ? arabicText.value : this.arabicText,
    translation: translation.present ? translation.value : this.translation,
    sourceReference: sourceReference ?? this.sourceReference,
    contentVersion: contentVersion ?? this.contentVersion,
    repeatCount: repeatCount ?? this.repeatCount,
    sortOrder: sortOrder ?? this.sortOrder,
    startAyahId: startAyahId.present ? startAyahId.value : this.startAyahId,
    endAyahId: endAyahId.present ? endAyahId.value : this.endAyahId,
    itemType: itemType ?? this.itemType,
  );
  AdhkarData copyWithCompanion(AdhkarCompanion data) {
    return AdhkarData(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      arabicText: data.arabicText.present
          ? data.arabicText.value
          : this.arabicText,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      sourceReference: data.sourceReference.present
          ? data.sourceReference.value
          : this.sourceReference,
      contentVersion: data.contentVersion.present
          ? data.contentVersion.value
          : this.contentVersion,
      repeatCount: data.repeatCount.present
          ? data.repeatCount.value
          : this.repeatCount,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      startAyahId: data.startAyahId.present
          ? data.startAyahId.value
          : this.startAyahId,
      endAyahId: data.endAyahId.present ? data.endAyahId.value : this.endAyahId,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarData(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('arabicText: $arabicText, ')
          ..write('translation: $translation, ')
          ..write('sourceReference: $sourceReference, ')
          ..write('contentVersion: $contentVersion, ')
          ..write('repeatCount: $repeatCount, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('startAyahId: $startAyahId, ')
          ..write('endAyahId: $endAyahId, ')
          ..write('itemType: $itemType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    category,
    arabicText,
    translation,
    sourceReference,
    contentVersion,
    repeatCount,
    sortOrder,
    startAyahId,
    endAyahId,
    itemType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdhkarData &&
          other.id == this.id &&
          other.category == this.category &&
          other.arabicText == this.arabicText &&
          other.translation == this.translation &&
          other.sourceReference == this.sourceReference &&
          other.contentVersion == this.contentVersion &&
          other.repeatCount == this.repeatCount &&
          other.sortOrder == this.sortOrder &&
          other.startAyahId == this.startAyahId &&
          other.endAyahId == this.endAyahId &&
          other.itemType == this.itemType);
}

class AdhkarCompanion extends UpdateCompanion<AdhkarData> {
  final Value<int> id;
  final Value<String> category;
  final Value<String?> arabicText;
  final Value<String?> translation;
  final Value<String> sourceReference;
  final Value<String> contentVersion;
  final Value<int> repeatCount;
  final Value<int> sortOrder;
  final Value<int?> startAyahId;
  final Value<int?> endAyahId;
  final Value<String> itemType;
  const AdhkarCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.arabicText = const Value.absent(),
    this.translation = const Value.absent(),
    this.sourceReference = const Value.absent(),
    this.contentVersion = const Value.absent(),
    this.repeatCount = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.startAyahId = const Value.absent(),
    this.endAyahId = const Value.absent(),
    this.itemType = const Value.absent(),
  });
  AdhkarCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    this.arabicText = const Value.absent(),
    this.translation = const Value.absent(),
    required String sourceReference,
    required String contentVersion,
    required int repeatCount,
    required int sortOrder,
    this.startAyahId = const Value.absent(),
    this.endAyahId = const Value.absent(),
    this.itemType = const Value.absent(),
  }) : category = Value(category),
       sourceReference = Value(sourceReference),
       contentVersion = Value(contentVersion),
       repeatCount = Value(repeatCount),
       sortOrder = Value(sortOrder);
  static Insertable<AdhkarData> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<String>? arabicText,
    Expression<String>? translation,
    Expression<String>? sourceReference,
    Expression<String>? contentVersion,
    Expression<int>? repeatCount,
    Expression<int>? sortOrder,
    Expression<int>? startAyahId,
    Expression<int>? endAyahId,
    Expression<String>? itemType,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (arabicText != null) 'arabic_text': arabicText,
      if (translation != null) 'translation': translation,
      if (sourceReference != null) 'source_reference': sourceReference,
      if (contentVersion != null) 'content_version': contentVersion,
      if (repeatCount != null) 'repeat_count': repeatCount,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (startAyahId != null) 'start_ayah_id': startAyahId,
      if (endAyahId != null) 'end_ayah_id': endAyahId,
      if (itemType != null) 'item_type': itemType,
    });
  }

  AdhkarCompanion copyWith({
    Value<int>? id,
    Value<String>? category,
    Value<String?>? arabicText,
    Value<String?>? translation,
    Value<String>? sourceReference,
    Value<String>? contentVersion,
    Value<int>? repeatCount,
    Value<int>? sortOrder,
    Value<int?>? startAyahId,
    Value<int?>? endAyahId,
    Value<String>? itemType,
  }) {
    return AdhkarCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      arabicText: arabicText ?? this.arabicText,
      translation: translation ?? this.translation,
      sourceReference: sourceReference ?? this.sourceReference,
      contentVersion: contentVersion ?? this.contentVersion,
      repeatCount: repeatCount ?? this.repeatCount,
      sortOrder: sortOrder ?? this.sortOrder,
      startAyahId: startAyahId ?? this.startAyahId,
      endAyahId: endAyahId ?? this.endAyahId,
      itemType: itemType ?? this.itemType,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (arabicText.present) {
      map['arabic_text'] = Variable<String>(arabicText.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (sourceReference.present) {
      map['source_reference'] = Variable<String>(sourceReference.value);
    }
    if (contentVersion.present) {
      map['content_version'] = Variable<String>(contentVersion.value);
    }
    if (repeatCount.present) {
      map['repeat_count'] = Variable<int>(repeatCount.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (startAyahId.present) {
      map['start_ayah_id'] = Variable<int>(startAyahId.value);
    }
    if (endAyahId.present) {
      map['end_ayah_id'] = Variable<int>(endAyahId.value);
    }
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('arabicText: $arabicText, ')
          ..write('translation: $translation, ')
          ..write('sourceReference: $sourceReference, ')
          ..write('contentVersion: $contentVersion, ')
          ..write('repeatCount: $repeatCount, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('startAyahId: $startAyahId, ')
          ..write('endAyahId: $endAyahId, ')
          ..write('itemType: $itemType')
          ..write(')'))
        .toString();
  }
}

class $TafsirEntriesTable extends TafsirEntries
    with TableInfo<$TafsirEntriesTable, TafsirEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TafsirEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  @override
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentVersionMeta = const VerificationMeta(
    'contentVersion',
  );
  @override
  late final GeneratedColumn<String> contentVersion = GeneratedColumn<String>(
    'content_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ayahId,
    sourceId,
    body,
    contentVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tafsir_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<TafsirEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('content_version')) {
      context.handle(
        _contentVersionMeta,
        contentVersion.isAcceptableOrUnknown(
          data['content_version']!,
          _contentVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TafsirEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TafsirEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      contentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_version'],
      )!,
    );
  }

  @override
  $TafsirEntriesTable createAlias(String alias) {
    return $TafsirEntriesTable(attachedDatabase, alias);
  }
}

class TafsirEntry extends DataClass implements Insertable<TafsirEntry> {
  final int id;
  final int ayahId;
  final String sourceId;
  final String body;
  final String contentVersion;
  const TafsirEntry({
    required this.id,
    required this.ayahId,
    required this.sourceId,
    required this.body,
    required this.contentVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ayah_id'] = Variable<int>(ayahId);
    map['source_id'] = Variable<String>(sourceId);
    map['text'] = Variable<String>(body);
    map['content_version'] = Variable<String>(contentVersion);
    return map;
  }

  TafsirEntriesCompanion toCompanion(bool nullToAbsent) {
    return TafsirEntriesCompanion(
      id: Value(id),
      ayahId: Value(ayahId),
      sourceId: Value(sourceId),
      body: Value(body),
      contentVersion: Value(contentVersion),
    );
  }

  factory TafsirEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TafsirEntry(
      id: serializer.fromJson<int>(json['id']),
      ayahId: serializer.fromJson<int>(json['ayahId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      body: serializer.fromJson<String>(json['body']),
      contentVersion: serializer.fromJson<String>(json['contentVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ayahId': serializer.toJson<int>(ayahId),
      'sourceId': serializer.toJson<String>(sourceId),
      'body': serializer.toJson<String>(body),
      'contentVersion': serializer.toJson<String>(contentVersion),
    };
  }

  TafsirEntry copyWith({
    int? id,
    int? ayahId,
    String? sourceId,
    String? body,
    String? contentVersion,
  }) => TafsirEntry(
    id: id ?? this.id,
    ayahId: ayahId ?? this.ayahId,
    sourceId: sourceId ?? this.sourceId,
    body: body ?? this.body,
    contentVersion: contentVersion ?? this.contentVersion,
  );
  TafsirEntry copyWithCompanion(TafsirEntriesCompanion data) {
    return TafsirEntry(
      id: data.id.present ? data.id.value : this.id,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      body: data.body.present ? data.body.value : this.body,
      contentVersion: data.contentVersion.present
          ? data.contentVersion.value
          : this.contentVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TafsirEntry(')
          ..write('id: $id, ')
          ..write('ayahId: $ayahId, ')
          ..write('sourceId: $sourceId, ')
          ..write('body: $body, ')
          ..write('contentVersion: $contentVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ayahId, sourceId, body, contentVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TafsirEntry &&
          other.id == this.id &&
          other.ayahId == this.ayahId &&
          other.sourceId == this.sourceId &&
          other.body == this.body &&
          other.contentVersion == this.contentVersion);
}

class TafsirEntriesCompanion extends UpdateCompanion<TafsirEntry> {
  final Value<int> id;
  final Value<int> ayahId;
  final Value<String> sourceId;
  final Value<String> body;
  final Value<String> contentVersion;
  const TafsirEntriesCompanion({
    this.id = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.body = const Value.absent(),
    this.contentVersion = const Value.absent(),
  });
  TafsirEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int ayahId,
    required String sourceId,
    required String body,
    required String contentVersion,
  }) : ayahId = Value(ayahId),
       sourceId = Value(sourceId),
       body = Value(body),
       contentVersion = Value(contentVersion);
  static Insertable<TafsirEntry> custom({
    Expression<int>? id,
    Expression<int>? ayahId,
    Expression<String>? sourceId,
    Expression<String>? body,
    Expression<String>? contentVersion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ayahId != null) 'ayah_id': ayahId,
      if (sourceId != null) 'source_id': sourceId,
      if (body != null) 'text': body,
      if (contentVersion != null) 'content_version': contentVersion,
    });
  }

  TafsirEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? ayahId,
    Value<String>? sourceId,
    Value<String>? body,
    Value<String>? contentVersion,
  }) {
    return TafsirEntriesCompanion(
      id: id ?? this.id,
      ayahId: ayahId ?? this.ayahId,
      sourceId: sourceId ?? this.sourceId,
      body: body ?? this.body,
      contentVersion: contentVersion ?? this.contentVersion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (contentVersion.present) {
      map['content_version'] = Variable<String>(contentVersion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TafsirEntriesCompanion(')
          ..write('id: $id, ')
          ..write('ayahId: $ayahId, ')
          ..write('sourceId: $sourceId, ')
          ..write('body: $body, ')
          ..write('contentVersion: $contentVersion')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  @override
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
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
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  @override
  List<GeneratedColumn> get $columns => [id, ayahId, createdAt, label, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;
  final int ayahId;
  final DateTime createdAt;
  final String? label;
  final String? note;
  const Bookmark({
    required this.id,
    required this.ayahId,
    required this.createdAt,
    this.label,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ayah_id'] = Variable<int>(ayahId);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      ayahId: Value(ayahId),
      createdAt: Value(createdAt),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory Bookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      ayahId: serializer.fromJson<int>(json['ayahId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      label: serializer.fromJson<String?>(json['label']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ayahId': serializer.toJson<int>(ayahId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'label': serializer.toJson<String?>(label),
      'note': serializer.toJson<String?>(note),
    };
  }

  Bookmark copyWith({
    int? id,
    int? ayahId,
    DateTime? createdAt,
    Value<String?> label = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => Bookmark(
    id: id ?? this.id,
    ayahId: ayahId ?? this.ayahId,
    createdAt: createdAt ?? this.createdAt,
    label: label.present ? label.value : this.label,
    note: note.present ? note.value : this.note,
  );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      label: data.label.present ? data.label.value : this.label,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('ayahId: $ayahId, ')
          ..write('createdAt: $createdAt, ')
          ..write('label: $label, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ayahId, createdAt, label, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.ayahId == this.ayahId &&
          other.createdAt == this.createdAt &&
          other.label == this.label &&
          other.note == this.note);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<int> ayahId;
  final Value<DateTime> createdAt;
  final Value<String?> label;
  final Value<String?> note;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.label = const Value.absent(),
    this.note = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required int ayahId,
    required DateTime createdAt,
    this.label = const Value.absent(),
    this.note = const Value.absent(),
  }) : ayahId = Value(ayahId),
       createdAt = Value(createdAt);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<int>? ayahId,
    Expression<DateTime>? createdAt,
    Expression<String>? label,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ayahId != null) 'ayah_id': ayahId,
      if (createdAt != null) 'created_at': createdAt,
      if (label != null) 'label': label,
      if (note != null) 'note': note,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<int>? ayahId,
    Value<DateTime>? createdAt,
    Value<String?>? label,
    Value<String?>? note,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      ayahId: ayahId ?? this.ayahId,
      createdAt: createdAt ?? this.createdAt,
      label: label ?? this.label,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('ayahId: $ayahId, ')
          ..write('createdAt: $createdAt, ')
          ..write('label: $label, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $ReadingProgressTable extends ReadingProgress
    with TableInfo<$ReadingProgressTable, ReadingProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastAyahIdMeta = const VerificationMeta(
    'lastAyahId',
  );
  @override
  late final GeneratedColumn<int> lastAyahId = GeneratedColumn<int>(
    'last_ayah_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPageNumberMeta = const VerificationMeta(
    'lastPageNumber',
  );
  @override
  late final GeneratedColumn<int> lastPageNumber = GeneratedColumn<int>(
    'last_page_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    lastAyahId,
    lastPageNumber,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('last_ayah_id')) {
      context.handle(
        _lastAyahIdMeta,
        lastAyahId.isAcceptableOrUnknown(
          data['last_ayah_id']!,
          _lastAyahIdMeta,
        ),
      );
    }
    if (data.containsKey('last_page_number')) {
      context.handle(
        _lastPageNumberMeta,
        lastPageNumber.isAcceptableOrUnknown(
          data['last_page_number']!,
          _lastPageNumberMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingProgressData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_ayah_id'],
      ),
      lastPageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_page_number'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReadingProgressTable createAlias(String alias) {
    return $ReadingProgressTable(attachedDatabase, alias);
  }
}

class ReadingProgressData extends DataClass
    implements Insertable<ReadingProgressData> {
  final int id;
  final int? lastAyahId;
  final int? lastPageNumber;
  final DateTime updatedAt;
  const ReadingProgressData({
    required this.id,
    this.lastAyahId,
    this.lastPageNumber,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || lastAyahId != null) {
      map['last_ayah_id'] = Variable<int>(lastAyahId);
    }
    if (!nullToAbsent || lastPageNumber != null) {
      map['last_page_number'] = Variable<int>(lastPageNumber);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReadingProgressCompanion toCompanion(bool nullToAbsent) {
    return ReadingProgressCompanion(
      id: Value(id),
      lastAyahId: lastAyahId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAyahId),
      lastPageNumber: lastPageNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPageNumber),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingProgressData(
      id: serializer.fromJson<int>(json['id']),
      lastAyahId: serializer.fromJson<int?>(json['lastAyahId']),
      lastPageNumber: serializer.fromJson<int?>(json['lastPageNumber']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastAyahId': serializer.toJson<int?>(lastAyahId),
      'lastPageNumber': serializer.toJson<int?>(lastPageNumber),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReadingProgressData copyWith({
    int? id,
    Value<int?> lastAyahId = const Value.absent(),
    Value<int?> lastPageNumber = const Value.absent(),
    DateTime? updatedAt,
  }) => ReadingProgressData(
    id: id ?? this.id,
    lastAyahId: lastAyahId.present ? lastAyahId.value : this.lastAyahId,
    lastPageNumber: lastPageNumber.present
        ? lastPageNumber.value
        : this.lastPageNumber,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReadingProgressData copyWithCompanion(ReadingProgressCompanion data) {
    return ReadingProgressData(
      id: data.id.present ? data.id.value : this.id,
      lastAyahId: data.lastAyahId.present
          ? data.lastAyahId.value
          : this.lastAyahId,
      lastPageNumber: data.lastPageNumber.present
          ? data.lastPageNumber.value
          : this.lastPageNumber,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressData(')
          ..write('id: $id, ')
          ..write('lastAyahId: $lastAyahId, ')
          ..write('lastPageNumber: $lastPageNumber, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lastAyahId, lastPageNumber, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingProgressData &&
          other.id == this.id &&
          other.lastAyahId == this.lastAyahId &&
          other.lastPageNumber == this.lastPageNumber &&
          other.updatedAt == this.updatedAt);
}

class ReadingProgressCompanion extends UpdateCompanion<ReadingProgressData> {
  final Value<int> id;
  final Value<int?> lastAyahId;
  final Value<int?> lastPageNumber;
  final Value<DateTime> updatedAt;
  const ReadingProgressCompanion({
    this.id = const Value.absent(),
    this.lastAyahId = const Value.absent(),
    this.lastPageNumber = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReadingProgressCompanion.insert({
    this.id = const Value.absent(),
    this.lastAyahId = const Value.absent(),
    this.lastPageNumber = const Value.absent(),
    required DateTime updatedAt,
  }) : updatedAt = Value(updatedAt);
  static Insertable<ReadingProgressData> custom({
    Expression<int>? id,
    Expression<int>? lastAyahId,
    Expression<int>? lastPageNumber,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastAyahId != null) 'last_ayah_id': lastAyahId,
      if (lastPageNumber != null) 'last_page_number': lastPageNumber,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReadingProgressCompanion copyWith({
    Value<int>? id,
    Value<int?>? lastAyahId,
    Value<int?>? lastPageNumber,
    Value<DateTime>? updatedAt,
  }) {
    return ReadingProgressCompanion(
      id: id ?? this.id,
      lastAyahId: lastAyahId ?? this.lastAyahId,
      lastPageNumber: lastPageNumber ?? this.lastPageNumber,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastAyahId.present) {
      map['last_ayah_id'] = Variable<int>(lastAyahId.value);
    }
    if (lastPageNumber.present) {
      map['last_page_number'] = Variable<int>(lastPageNumber.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressCompanion(')
          ..write('id: $id, ')
          ..write('lastAyahId: $lastAyahId, ')
          ..write('lastPageNumber: $lastPageNumber, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ReadingDaysTable extends ReadingDays
    with TableInfo<$ReadingDaysTable, ReadingDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pagesReadMeta = const VerificationMeta(
    'pagesRead',
  );
  @override
  late final GeneratedColumn<int> pagesRead = GeneratedColumn<int>(
    'pages_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ayahsReadMeta = const VerificationMeta(
    'ayahsRead',
  );
  @override
  late final GeneratedColumn<int> ayahsRead = GeneratedColumn<int>(
    'ayahs_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _secondsReadMeta = const VerificationMeta(
    'secondsRead',
  );
  @override
  late final GeneratedColumn<int> secondsRead = GeneratedColumn<int>(
    'seconds_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wirdUnitMeta = const VerificationMeta(
    'wirdUnit',
  );
  @override
  late final GeneratedColumn<String> wirdUnit = GeneratedColumn<String>(
    'wird_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pages'),
  );
  static const VerificationMeta _wirdTargetValueMeta = const VerificationMeta(
    'wirdTargetValue',
  );
  @override
  late final GeneratedColumn<int> wirdTargetValue = GeneratedColumn<int>(
    'wird_target_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _wirdCompletedMeta = const VerificationMeta(
    'wirdCompleted',
  );
  @override
  late final GeneratedColumn<bool> wirdCompleted = GeneratedColumn<bool>(
    'wird_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("wird_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    localDate,
    pagesRead,
    ayahsRead,
    secondsRead,
    wirdUnit,
    wirdTargetValue,
    wirdCompleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('pages_read')) {
      context.handle(
        _pagesReadMeta,
        pagesRead.isAcceptableOrUnknown(data['pages_read']!, _pagesReadMeta),
      );
    }
    if (data.containsKey('ayahs_read')) {
      context.handle(
        _ayahsReadMeta,
        ayahsRead.isAcceptableOrUnknown(data['ayahs_read']!, _ayahsReadMeta),
      );
    }
    if (data.containsKey('seconds_read')) {
      context.handle(
        _secondsReadMeta,
        secondsRead.isAcceptableOrUnknown(
          data['seconds_read']!,
          _secondsReadMeta,
        ),
      );
    }
    if (data.containsKey('wird_unit')) {
      context.handle(
        _wirdUnitMeta,
        wirdUnit.isAcceptableOrUnknown(data['wird_unit']!, _wirdUnitMeta),
      );
    }
    if (data.containsKey('wird_target_value')) {
      context.handle(
        _wirdTargetValueMeta,
        wirdTargetValue.isAcceptableOrUnknown(
          data['wird_target_value']!,
          _wirdTargetValueMeta,
        ),
      );
    }
    if (data.containsKey('wird_completed')) {
      context.handle(
        _wirdCompletedMeta,
        wirdCompleted.isAcceptableOrUnknown(
          data['wird_completed']!,
          _wirdCompletedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localDate};
  @override
  ReadingDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingDay(
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      pagesRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pages_read'],
      )!,
      ayahsRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayahs_read'],
      )!,
      secondsRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds_read'],
      )!,
      wirdUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wird_unit'],
      )!,
      wirdTargetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wird_target_value'],
      )!,
      wirdCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}wird_completed'],
      )!,
    );
  }

  @override
  $ReadingDaysTable createAlias(String alias) {
    return $ReadingDaysTable(attachedDatabase, alias);
  }
}

class ReadingDay extends DataClass implements Insertable<ReadingDay> {
  final String localDate;
  final int pagesRead;
  final int ayahsRead;
  final int secondsRead;
  final String wirdUnit;
  final int wirdTargetValue;
  final bool wirdCompleted;
  const ReadingDay({
    required this.localDate,
    required this.pagesRead,
    required this.ayahsRead,
    required this.secondsRead,
    required this.wirdUnit,
    required this.wirdTargetValue,
    required this.wirdCompleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_date'] = Variable<String>(localDate);
    map['pages_read'] = Variable<int>(pagesRead);
    map['ayahs_read'] = Variable<int>(ayahsRead);
    map['seconds_read'] = Variable<int>(secondsRead);
    map['wird_unit'] = Variable<String>(wirdUnit);
    map['wird_target_value'] = Variable<int>(wirdTargetValue);
    map['wird_completed'] = Variable<bool>(wirdCompleted);
    return map;
  }

  ReadingDaysCompanion toCompanion(bool nullToAbsent) {
    return ReadingDaysCompanion(
      localDate: Value(localDate),
      pagesRead: Value(pagesRead),
      ayahsRead: Value(ayahsRead),
      secondsRead: Value(secondsRead),
      wirdUnit: Value(wirdUnit),
      wirdTargetValue: Value(wirdTargetValue),
      wirdCompleted: Value(wirdCompleted),
    );
  }

  factory ReadingDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingDay(
      localDate: serializer.fromJson<String>(json['localDate']),
      pagesRead: serializer.fromJson<int>(json['pagesRead']),
      ayahsRead: serializer.fromJson<int>(json['ayahsRead']),
      secondsRead: serializer.fromJson<int>(json['secondsRead']),
      wirdUnit: serializer.fromJson<String>(json['wirdUnit']),
      wirdTargetValue: serializer.fromJson<int>(json['wirdTargetValue']),
      wirdCompleted: serializer.fromJson<bool>(json['wirdCompleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localDate': serializer.toJson<String>(localDate),
      'pagesRead': serializer.toJson<int>(pagesRead),
      'ayahsRead': serializer.toJson<int>(ayahsRead),
      'secondsRead': serializer.toJson<int>(secondsRead),
      'wirdUnit': serializer.toJson<String>(wirdUnit),
      'wirdTargetValue': serializer.toJson<int>(wirdTargetValue),
      'wirdCompleted': serializer.toJson<bool>(wirdCompleted),
    };
  }

  ReadingDay copyWith({
    String? localDate,
    int? pagesRead,
    int? ayahsRead,
    int? secondsRead,
    String? wirdUnit,
    int? wirdTargetValue,
    bool? wirdCompleted,
  }) => ReadingDay(
    localDate: localDate ?? this.localDate,
    pagesRead: pagesRead ?? this.pagesRead,
    ayahsRead: ayahsRead ?? this.ayahsRead,
    secondsRead: secondsRead ?? this.secondsRead,
    wirdUnit: wirdUnit ?? this.wirdUnit,
    wirdTargetValue: wirdTargetValue ?? this.wirdTargetValue,
    wirdCompleted: wirdCompleted ?? this.wirdCompleted,
  );
  ReadingDay copyWithCompanion(ReadingDaysCompanion data) {
    return ReadingDay(
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      pagesRead: data.pagesRead.present ? data.pagesRead.value : this.pagesRead,
      ayahsRead: data.ayahsRead.present ? data.ayahsRead.value : this.ayahsRead,
      secondsRead: data.secondsRead.present
          ? data.secondsRead.value
          : this.secondsRead,
      wirdUnit: data.wirdUnit.present ? data.wirdUnit.value : this.wirdUnit,
      wirdTargetValue: data.wirdTargetValue.present
          ? data.wirdTargetValue.value
          : this.wirdTargetValue,
      wirdCompleted: data.wirdCompleted.present
          ? data.wirdCompleted.value
          : this.wirdCompleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingDay(')
          ..write('localDate: $localDate, ')
          ..write('pagesRead: $pagesRead, ')
          ..write('ayahsRead: $ayahsRead, ')
          ..write('secondsRead: $secondsRead, ')
          ..write('wirdUnit: $wirdUnit, ')
          ..write('wirdTargetValue: $wirdTargetValue, ')
          ..write('wirdCompleted: $wirdCompleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    localDate,
    pagesRead,
    ayahsRead,
    secondsRead,
    wirdUnit,
    wirdTargetValue,
    wirdCompleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingDay &&
          other.localDate == this.localDate &&
          other.pagesRead == this.pagesRead &&
          other.ayahsRead == this.ayahsRead &&
          other.secondsRead == this.secondsRead &&
          other.wirdUnit == this.wirdUnit &&
          other.wirdTargetValue == this.wirdTargetValue &&
          other.wirdCompleted == this.wirdCompleted);
}

class ReadingDaysCompanion extends UpdateCompanion<ReadingDay> {
  final Value<String> localDate;
  final Value<int> pagesRead;
  final Value<int> ayahsRead;
  final Value<int> secondsRead;
  final Value<String> wirdUnit;
  final Value<int> wirdTargetValue;
  final Value<bool> wirdCompleted;
  final Value<int> rowid;
  const ReadingDaysCompanion({
    this.localDate = const Value.absent(),
    this.pagesRead = const Value.absent(),
    this.ayahsRead = const Value.absent(),
    this.secondsRead = const Value.absent(),
    this.wirdUnit = const Value.absent(),
    this.wirdTargetValue = const Value.absent(),
    this.wirdCompleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingDaysCompanion.insert({
    required String localDate,
    this.pagesRead = const Value.absent(),
    this.ayahsRead = const Value.absent(),
    this.secondsRead = const Value.absent(),
    this.wirdUnit = const Value.absent(),
    this.wirdTargetValue = const Value.absent(),
    this.wirdCompleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : localDate = Value(localDate);
  static Insertable<ReadingDay> custom({
    Expression<String>? localDate,
    Expression<int>? pagesRead,
    Expression<int>? ayahsRead,
    Expression<int>? secondsRead,
    Expression<String>? wirdUnit,
    Expression<int>? wirdTargetValue,
    Expression<bool>? wirdCompleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (localDate != null) 'local_date': localDate,
      if (pagesRead != null) 'pages_read': pagesRead,
      if (ayahsRead != null) 'ayahs_read': ayahsRead,
      if (secondsRead != null) 'seconds_read': secondsRead,
      if (wirdUnit != null) 'wird_unit': wirdUnit,
      if (wirdTargetValue != null) 'wird_target_value': wirdTargetValue,
      if (wirdCompleted != null) 'wird_completed': wirdCompleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingDaysCompanion copyWith({
    Value<String>? localDate,
    Value<int>? pagesRead,
    Value<int>? ayahsRead,
    Value<int>? secondsRead,
    Value<String>? wirdUnit,
    Value<int>? wirdTargetValue,
    Value<bool>? wirdCompleted,
    Value<int>? rowid,
  }) {
    return ReadingDaysCompanion(
      localDate: localDate ?? this.localDate,
      pagesRead: pagesRead ?? this.pagesRead,
      ayahsRead: ayahsRead ?? this.ayahsRead,
      secondsRead: secondsRead ?? this.secondsRead,
      wirdUnit: wirdUnit ?? this.wirdUnit,
      wirdTargetValue: wirdTargetValue ?? this.wirdTargetValue,
      wirdCompleted: wirdCompleted ?? this.wirdCompleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (pagesRead.present) {
      map['pages_read'] = Variable<int>(pagesRead.value);
    }
    if (ayahsRead.present) {
      map['ayahs_read'] = Variable<int>(ayahsRead.value);
    }
    if (secondsRead.present) {
      map['seconds_read'] = Variable<int>(secondsRead.value);
    }
    if (wirdUnit.present) {
      map['wird_unit'] = Variable<String>(wirdUnit.value);
    }
    if (wirdTargetValue.present) {
      map['wird_target_value'] = Variable<int>(wirdTargetValue.value);
    }
    if (wirdCompleted.present) {
      map['wird_completed'] = Variable<bool>(wirdCompleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingDaysCompanion(')
          ..write('localDate: $localDate, ')
          ..write('pagesRead: $pagesRead, ')
          ..write('ayahsRead: $ayahsRead, ')
          ..write('secondsRead: $secondsRead, ')
          ..write('wirdUnit: $wirdUnit, ')
          ..write('wirdTargetValue: $wirdTargetValue, ')
          ..write('wirdCompleted: $wirdCompleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingEventsTable extends ReadingEvents
    with TableInfo<$ReadingEventsTable, ReadingEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  @override
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ayahId,
    pageNumber,
    localDate,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      ),
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $ReadingEventsTable createAlias(String alias) {
    return $ReadingEventsTable(attachedDatabase, alias);
  }
}

class ReadingEvent extends DataClass implements Insertable<ReadingEvent> {
  final int id;
  final int? ayahId;
  final int pageNumber;
  final String localDate;
  final DateTime recordedAt;
  const ReadingEvent({
    required this.id,
    this.ayahId,
    required this.pageNumber,
    required this.localDate,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || ayahId != null) {
      map['ayah_id'] = Variable<int>(ayahId);
    }
    map['page_number'] = Variable<int>(pageNumber);
    map['local_date'] = Variable<String>(localDate);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  ReadingEventsCompanion toCompanion(bool nullToAbsent) {
    return ReadingEventsCompanion(
      id: Value(id),
      ayahId: ayahId == null && nullToAbsent
          ? const Value.absent()
          : Value(ayahId),
      pageNumber: Value(pageNumber),
      localDate: Value(localDate),
      recordedAt: Value(recordedAt),
    );
  }

  factory ReadingEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingEvent(
      id: serializer.fromJson<int>(json['id']),
      ayahId: serializer.fromJson<int?>(json['ayahId']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      localDate: serializer.fromJson<String>(json['localDate']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ayahId': serializer.toJson<int?>(ayahId),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'localDate': serializer.toJson<String>(localDate),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  ReadingEvent copyWith({
    int? id,
    Value<int?> ayahId = const Value.absent(),
    int? pageNumber,
    String? localDate,
    DateTime? recordedAt,
  }) => ReadingEvent(
    id: id ?? this.id,
    ayahId: ayahId.present ? ayahId.value : this.ayahId,
    pageNumber: pageNumber ?? this.pageNumber,
    localDate: localDate ?? this.localDate,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  ReadingEvent copyWithCompanion(ReadingEventsCompanion data) {
    return ReadingEvent(
      id: data.id.present ? data.id.value : this.id,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingEvent(')
          ..write('id: $id, ')
          ..write('ayahId: $ayahId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('localDate: $localDate, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ayahId, pageNumber, localDate, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingEvent &&
          other.id == this.id &&
          other.ayahId == this.ayahId &&
          other.pageNumber == this.pageNumber &&
          other.localDate == this.localDate &&
          other.recordedAt == this.recordedAt);
}

class ReadingEventsCompanion extends UpdateCompanion<ReadingEvent> {
  final Value<int> id;
  final Value<int?> ayahId;
  final Value<int> pageNumber;
  final Value<String> localDate;
  final Value<DateTime> recordedAt;
  const ReadingEventsCompanion({
    this.id = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.localDate = const Value.absent(),
    this.recordedAt = const Value.absent(),
  });
  ReadingEventsCompanion.insert({
    this.id = const Value.absent(),
    this.ayahId = const Value.absent(),
    required int pageNumber,
    required String localDate,
    required DateTime recordedAt,
  }) : pageNumber = Value(pageNumber),
       localDate = Value(localDate),
       recordedAt = Value(recordedAt);
  static Insertable<ReadingEvent> custom({
    Expression<int>? id,
    Expression<int>? ayahId,
    Expression<int>? pageNumber,
    Expression<String>? localDate,
    Expression<DateTime>? recordedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ayahId != null) 'ayah_id': ayahId,
      if (pageNumber != null) 'page_number': pageNumber,
      if (localDate != null) 'local_date': localDate,
      if (recordedAt != null) 'recorded_at': recordedAt,
    });
  }

  ReadingEventsCompanion copyWith({
    Value<int>? id,
    Value<int?>? ayahId,
    Value<int>? pageNumber,
    Value<String>? localDate,
    Value<DateTime>? recordedAt,
  }) {
    return ReadingEventsCompanion(
      id: id ?? this.id,
      ayahId: ayahId ?? this.ayahId,
      pageNumber: pageNumber ?? this.pageNumber,
      localDate: localDate ?? this.localDate,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingEventsCompanion(')
          ..write('id: $id, ')
          ..write('ayahId: $ayahId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('localDate: $localDate, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }
}

class $KhatmaPlansTable extends KhatmaPlans
    with TableInfo<$KhatmaPlansTable, KhatmaPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatmaPlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _startedOnMeta = const VerificationMeta(
    'startedOn',
  );
  @override
  late final GeneratedColumn<String> startedOn = GeneratedColumn<String>(
    'started_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startPageMeta = const VerificationMeta(
    'startPage',
  );
  @override
  late final GeneratedColumn<int> startPage = GeneratedColumn<int>(
    'start_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetDaysMeta = const VerificationMeta(
    'targetDays',
  );
  @override
  late final GeneratedColumn<int> targetDays = GeneratedColumn<int>(
    'target_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pagesPerDayMeta = const VerificationMeta(
    'pagesPerDay',
  );
  @override
  late final GeneratedColumn<double> pagesPerDay = GeneratedColumn<double>(
    'pages_per_day',
    aliasedName,
    false,
    type: DriftSqlType.double,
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
  static const VerificationMeta _completedOnMeta = const VerificationMeta(
    'completedOn',
  );
  @override
  late final GeneratedColumn<String> completedOn = GeneratedColumn<String>(
    'completed_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedOnMeta = const VerificationMeta(
    'pausedOn',
  );
  @override
  late final GeneratedColumn<String> pausedOn = GeneratedColumn<String>(
    'paused_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedDaysTotalMeta = const VerificationMeta(
    'pausedDaysTotal',
  );
  @override
  late final GeneratedColumn<int> pausedDaysTotal = GeneratedColumn<int>(
    'paused_days_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedOn,
    startPage,
    targetDays,
    pagesPerDay,
    status,
    completedOn,
    pausedOn,
    pausedDaysTotal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatma_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatmaPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_on')) {
      context.handle(
        _startedOnMeta,
        startedOn.isAcceptableOrUnknown(data['started_on']!, _startedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startedOnMeta);
    }
    if (data.containsKey('start_page')) {
      context.handle(
        _startPageMeta,
        startPage.isAcceptableOrUnknown(data['start_page']!, _startPageMeta),
      );
    } else if (isInserting) {
      context.missing(_startPageMeta);
    }
    if (data.containsKey('target_days')) {
      context.handle(
        _targetDaysMeta,
        targetDays.isAcceptableOrUnknown(data['target_days']!, _targetDaysMeta),
      );
    }
    if (data.containsKey('pages_per_day')) {
      context.handle(
        _pagesPerDayMeta,
        pagesPerDay.isAcceptableOrUnknown(
          data['pages_per_day']!,
          _pagesPerDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pagesPerDayMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('completed_on')) {
      context.handle(
        _completedOnMeta,
        completedOn.isAcceptableOrUnknown(
          data['completed_on']!,
          _completedOnMeta,
        ),
      );
    }
    if (data.containsKey('paused_on')) {
      context.handle(
        _pausedOnMeta,
        pausedOn.isAcceptableOrUnknown(data['paused_on']!, _pausedOnMeta),
      );
    }
    if (data.containsKey('paused_days_total')) {
      context.handle(
        _pausedDaysTotalMeta,
        pausedDaysTotal.isAcceptableOrUnknown(
          data['paused_days_total']!,
          _pausedDaysTotalMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KhatmaPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatmaPlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_on'],
      )!,
      startPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_page'],
      )!,
      targetDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_days'],
      ),
      pagesPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pages_per_day'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      completedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_on'],
      ),
      pausedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paused_on'],
      ),
      pausedDaysTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_days_total'],
      )!,
    );
  }

  @override
  $KhatmaPlansTable createAlias(String alias) {
    return $KhatmaPlansTable(attachedDatabase, alias);
  }
}

class KhatmaPlan extends DataClass implements Insertable<KhatmaPlan> {
  final int id;
  final String startedOn;
  final int startPage;
  final int? targetDays;
  final double pagesPerDay;
  final String status;
  final String? completedOn;
  final String? pausedOn;
  final int pausedDaysTotal;
  const KhatmaPlan({
    required this.id,
    required this.startedOn,
    required this.startPage,
    this.targetDays,
    required this.pagesPerDay,
    required this.status,
    this.completedOn,
    this.pausedOn,
    required this.pausedDaysTotal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_on'] = Variable<String>(startedOn);
    map['start_page'] = Variable<int>(startPage);
    if (!nullToAbsent || targetDays != null) {
      map['target_days'] = Variable<int>(targetDays);
    }
    map['pages_per_day'] = Variable<double>(pagesPerDay);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || completedOn != null) {
      map['completed_on'] = Variable<String>(completedOn);
    }
    if (!nullToAbsent || pausedOn != null) {
      map['paused_on'] = Variable<String>(pausedOn);
    }
    map['paused_days_total'] = Variable<int>(pausedDaysTotal);
    return map;
  }

  KhatmaPlansCompanion toCompanion(bool nullToAbsent) {
    return KhatmaPlansCompanion(
      id: Value(id),
      startedOn: Value(startedOn),
      startPage: Value(startPage),
      targetDays: targetDays == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDays),
      pagesPerDay: Value(pagesPerDay),
      status: Value(status),
      completedOn: completedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(completedOn),
      pausedOn: pausedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedOn),
      pausedDaysTotal: Value(pausedDaysTotal),
    );
  }

  factory KhatmaPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatmaPlan(
      id: serializer.fromJson<int>(json['id']),
      startedOn: serializer.fromJson<String>(json['startedOn']),
      startPage: serializer.fromJson<int>(json['startPage']),
      targetDays: serializer.fromJson<int?>(json['targetDays']),
      pagesPerDay: serializer.fromJson<double>(json['pagesPerDay']),
      status: serializer.fromJson<String>(json['status']),
      completedOn: serializer.fromJson<String?>(json['completedOn']),
      pausedOn: serializer.fromJson<String?>(json['pausedOn']),
      pausedDaysTotal: serializer.fromJson<int>(json['pausedDaysTotal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedOn': serializer.toJson<String>(startedOn),
      'startPage': serializer.toJson<int>(startPage),
      'targetDays': serializer.toJson<int?>(targetDays),
      'pagesPerDay': serializer.toJson<double>(pagesPerDay),
      'status': serializer.toJson<String>(status),
      'completedOn': serializer.toJson<String?>(completedOn),
      'pausedOn': serializer.toJson<String?>(pausedOn),
      'pausedDaysTotal': serializer.toJson<int>(pausedDaysTotal),
    };
  }

  KhatmaPlan copyWith({
    int? id,
    String? startedOn,
    int? startPage,
    Value<int?> targetDays = const Value.absent(),
    double? pagesPerDay,
    String? status,
    Value<String?> completedOn = const Value.absent(),
    Value<String?> pausedOn = const Value.absent(),
    int? pausedDaysTotal,
  }) => KhatmaPlan(
    id: id ?? this.id,
    startedOn: startedOn ?? this.startedOn,
    startPage: startPage ?? this.startPage,
    targetDays: targetDays.present ? targetDays.value : this.targetDays,
    pagesPerDay: pagesPerDay ?? this.pagesPerDay,
    status: status ?? this.status,
    completedOn: completedOn.present ? completedOn.value : this.completedOn,
    pausedOn: pausedOn.present ? pausedOn.value : this.pausedOn,
    pausedDaysTotal: pausedDaysTotal ?? this.pausedDaysTotal,
  );
  KhatmaPlan copyWithCompanion(KhatmaPlansCompanion data) {
    return KhatmaPlan(
      id: data.id.present ? data.id.value : this.id,
      startedOn: data.startedOn.present ? data.startedOn.value : this.startedOn,
      startPage: data.startPage.present ? data.startPage.value : this.startPage,
      targetDays: data.targetDays.present
          ? data.targetDays.value
          : this.targetDays,
      pagesPerDay: data.pagesPerDay.present
          ? data.pagesPerDay.value
          : this.pagesPerDay,
      status: data.status.present ? data.status.value : this.status,
      completedOn: data.completedOn.present
          ? data.completedOn.value
          : this.completedOn,
      pausedOn: data.pausedOn.present ? data.pausedOn.value : this.pausedOn,
      pausedDaysTotal: data.pausedDaysTotal.present
          ? data.pausedDaysTotal.value
          : this.pausedDaysTotal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatmaPlan(')
          ..write('id: $id, ')
          ..write('startedOn: $startedOn, ')
          ..write('startPage: $startPage, ')
          ..write('targetDays: $targetDays, ')
          ..write('pagesPerDay: $pagesPerDay, ')
          ..write('status: $status, ')
          ..write('completedOn: $completedOn, ')
          ..write('pausedOn: $pausedOn, ')
          ..write('pausedDaysTotal: $pausedDaysTotal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedOn,
    startPage,
    targetDays,
    pagesPerDay,
    status,
    completedOn,
    pausedOn,
    pausedDaysTotal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatmaPlan &&
          other.id == this.id &&
          other.startedOn == this.startedOn &&
          other.startPage == this.startPage &&
          other.targetDays == this.targetDays &&
          other.pagesPerDay == this.pagesPerDay &&
          other.status == this.status &&
          other.completedOn == this.completedOn &&
          other.pausedOn == this.pausedOn &&
          other.pausedDaysTotal == this.pausedDaysTotal);
}

class KhatmaPlansCompanion extends UpdateCompanion<KhatmaPlan> {
  final Value<int> id;
  final Value<String> startedOn;
  final Value<int> startPage;
  final Value<int?> targetDays;
  final Value<double> pagesPerDay;
  final Value<String> status;
  final Value<String?> completedOn;
  final Value<String?> pausedOn;
  final Value<int> pausedDaysTotal;
  const KhatmaPlansCompanion({
    this.id = const Value.absent(),
    this.startedOn = const Value.absent(),
    this.startPage = const Value.absent(),
    this.targetDays = const Value.absent(),
    this.pagesPerDay = const Value.absent(),
    this.status = const Value.absent(),
    this.completedOn = const Value.absent(),
    this.pausedOn = const Value.absent(),
    this.pausedDaysTotal = const Value.absent(),
  });
  KhatmaPlansCompanion.insert({
    this.id = const Value.absent(),
    required String startedOn,
    required int startPage,
    this.targetDays = const Value.absent(),
    required double pagesPerDay,
    required String status,
    this.completedOn = const Value.absent(),
    this.pausedOn = const Value.absent(),
    this.pausedDaysTotal = const Value.absent(),
  }) : startedOn = Value(startedOn),
       startPage = Value(startPage),
       pagesPerDay = Value(pagesPerDay),
       status = Value(status);
  static Insertable<KhatmaPlan> custom({
    Expression<int>? id,
    Expression<String>? startedOn,
    Expression<int>? startPage,
    Expression<int>? targetDays,
    Expression<double>? pagesPerDay,
    Expression<String>? status,
    Expression<String>? completedOn,
    Expression<String>? pausedOn,
    Expression<int>? pausedDaysTotal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedOn != null) 'started_on': startedOn,
      if (startPage != null) 'start_page': startPage,
      if (targetDays != null) 'target_days': targetDays,
      if (pagesPerDay != null) 'pages_per_day': pagesPerDay,
      if (status != null) 'status': status,
      if (completedOn != null) 'completed_on': completedOn,
      if (pausedOn != null) 'paused_on': pausedOn,
      if (pausedDaysTotal != null) 'paused_days_total': pausedDaysTotal,
    });
  }

  KhatmaPlansCompanion copyWith({
    Value<int>? id,
    Value<String>? startedOn,
    Value<int>? startPage,
    Value<int?>? targetDays,
    Value<double>? pagesPerDay,
    Value<String>? status,
    Value<String?>? completedOn,
    Value<String?>? pausedOn,
    Value<int>? pausedDaysTotal,
  }) {
    return KhatmaPlansCompanion(
      id: id ?? this.id,
      startedOn: startedOn ?? this.startedOn,
      startPage: startPage ?? this.startPage,
      targetDays: targetDays ?? this.targetDays,
      pagesPerDay: pagesPerDay ?? this.pagesPerDay,
      status: status ?? this.status,
      completedOn: completedOn ?? this.completedOn,
      pausedOn: pausedOn ?? this.pausedOn,
      pausedDaysTotal: pausedDaysTotal ?? this.pausedDaysTotal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedOn.present) {
      map['started_on'] = Variable<String>(startedOn.value);
    }
    if (startPage.present) {
      map['start_page'] = Variable<int>(startPage.value);
    }
    if (targetDays.present) {
      map['target_days'] = Variable<int>(targetDays.value);
    }
    if (pagesPerDay.present) {
      map['pages_per_day'] = Variable<double>(pagesPerDay.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedOn.present) {
      map['completed_on'] = Variable<String>(completedOn.value);
    }
    if (pausedOn.present) {
      map['paused_on'] = Variable<String>(pausedOn.value);
    }
    if (pausedDaysTotal.present) {
      map['paused_days_total'] = Variable<int>(pausedDaysTotal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KhatmaPlansCompanion(')
          ..write('id: $id, ')
          ..write('startedOn: $startedOn, ')
          ..write('startPage: $startPage, ')
          ..write('targetDays: $targetDays, ')
          ..write('pagesPerDay: $pagesPerDay, ')
          ..write('status: $status, ')
          ..write('completedOn: $completedOn, ')
          ..write('pausedOn: $pausedOn, ')
          ..write('pausedDaysTotal: $pausedDaysTotal')
          ..write(')'))
        .toString();
  }
}

class $KhatmaReadPagesTable extends KhatmaReadPages
    with TableInfo<$KhatmaReadPagesTable, KhatmaReadPage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatmaReadPagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _khatmaIdMeta = const VerificationMeta(
    'khatmaId',
  );
  @override
  late final GeneratedColumn<int> khatmaId = GeneratedColumn<int>(
    'khatma_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES khatma_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstReadOnMeta = const VerificationMeta(
    'firstReadOn',
  );
  @override
  late final GeneratedColumn<String> firstReadOn = GeneratedColumn<String>(
    'first_read_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [khatmaId, pageNumber, firstReadOn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatma_read_pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatmaReadPage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('khatma_id')) {
      context.handle(
        _khatmaIdMeta,
        khatmaId.isAcceptableOrUnknown(data['khatma_id']!, _khatmaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_khatmaIdMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('first_read_on')) {
      context.handle(
        _firstReadOnMeta,
        firstReadOn.isAcceptableOrUnknown(
          data['first_read_on']!,
          _firstReadOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstReadOnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {khatmaId, pageNumber};
  @override
  KhatmaReadPage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatmaReadPage(
      khatmaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}khatma_id'],
      )!,
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      firstReadOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_read_on'],
      )!,
    );
  }

  @override
  $KhatmaReadPagesTable createAlias(String alias) {
    return $KhatmaReadPagesTable(attachedDatabase, alias);
  }
}

class KhatmaReadPage extends DataClass implements Insertable<KhatmaReadPage> {
  final int khatmaId;
  final int pageNumber;
  final String firstReadOn;
  const KhatmaReadPage({
    required this.khatmaId,
    required this.pageNumber,
    required this.firstReadOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['khatma_id'] = Variable<int>(khatmaId);
    map['page_number'] = Variable<int>(pageNumber);
    map['first_read_on'] = Variable<String>(firstReadOn);
    return map;
  }

  KhatmaReadPagesCompanion toCompanion(bool nullToAbsent) {
    return KhatmaReadPagesCompanion(
      khatmaId: Value(khatmaId),
      pageNumber: Value(pageNumber),
      firstReadOn: Value(firstReadOn),
    );
  }

  factory KhatmaReadPage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatmaReadPage(
      khatmaId: serializer.fromJson<int>(json['khatmaId']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      firstReadOn: serializer.fromJson<String>(json['firstReadOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'khatmaId': serializer.toJson<int>(khatmaId),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'firstReadOn': serializer.toJson<String>(firstReadOn),
    };
  }

  KhatmaReadPage copyWith({
    int? khatmaId,
    int? pageNumber,
    String? firstReadOn,
  }) => KhatmaReadPage(
    khatmaId: khatmaId ?? this.khatmaId,
    pageNumber: pageNumber ?? this.pageNumber,
    firstReadOn: firstReadOn ?? this.firstReadOn,
  );
  KhatmaReadPage copyWithCompanion(KhatmaReadPagesCompanion data) {
    return KhatmaReadPage(
      khatmaId: data.khatmaId.present ? data.khatmaId.value : this.khatmaId,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      firstReadOn: data.firstReadOn.present
          ? data.firstReadOn.value
          : this.firstReadOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatmaReadPage(')
          ..write('khatmaId: $khatmaId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('firstReadOn: $firstReadOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(khatmaId, pageNumber, firstReadOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatmaReadPage &&
          other.khatmaId == this.khatmaId &&
          other.pageNumber == this.pageNumber &&
          other.firstReadOn == this.firstReadOn);
}

class KhatmaReadPagesCompanion extends UpdateCompanion<KhatmaReadPage> {
  final Value<int> khatmaId;
  final Value<int> pageNumber;
  final Value<String> firstReadOn;
  final Value<int> rowid;
  const KhatmaReadPagesCompanion({
    this.khatmaId = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.firstReadOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KhatmaReadPagesCompanion.insert({
    required int khatmaId,
    required int pageNumber,
    required String firstReadOn,
    this.rowid = const Value.absent(),
  }) : khatmaId = Value(khatmaId),
       pageNumber = Value(pageNumber),
       firstReadOn = Value(firstReadOn);
  static Insertable<KhatmaReadPage> custom({
    Expression<int>? khatmaId,
    Expression<int>? pageNumber,
    Expression<String>? firstReadOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (khatmaId != null) 'khatma_id': khatmaId,
      if (pageNumber != null) 'page_number': pageNumber,
      if (firstReadOn != null) 'first_read_on': firstReadOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KhatmaReadPagesCompanion copyWith({
    Value<int>? khatmaId,
    Value<int>? pageNumber,
    Value<String>? firstReadOn,
    Value<int>? rowid,
  }) {
    return KhatmaReadPagesCompanion(
      khatmaId: khatmaId ?? this.khatmaId,
      pageNumber: pageNumber ?? this.pageNumber,
      firstReadOn: firstReadOn ?? this.firstReadOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (khatmaId.present) {
      map['khatma_id'] = Variable<int>(khatmaId.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (firstReadOn.present) {
      map['first_read_on'] = Variable<String>(firstReadOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KhatmaReadPagesCompanion(')
          ..write('khatmaId: $khatmaId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('firstReadOn: $firstReadOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompletedPagesTable extends CompletedPages
    with TableInfo<$CompletedPagesTable, CompletedPage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompletedPagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstReadOnMeta = const VerificationMeta(
    'firstReadOn',
  );
  @override
  late final GeneratedColumn<String> firstReadOn = GeneratedColumn<String>(
    'first_read_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [pageNumber, firstReadOn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'completed_pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompletedPage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    }
    if (data.containsKey('first_read_on')) {
      context.handle(
        _firstReadOnMeta,
        firstReadOn.isAcceptableOrUnknown(
          data['first_read_on']!,
          _firstReadOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstReadOnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pageNumber};
  @override
  CompletedPage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompletedPage(
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      firstReadOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_read_on'],
      )!,
    );
  }

  @override
  $CompletedPagesTable createAlias(String alias) {
    return $CompletedPagesTable(attachedDatabase, alias);
  }
}

class CompletedPage extends DataClass implements Insertable<CompletedPage> {
  final int pageNumber;
  final String firstReadOn;
  const CompletedPage({required this.pageNumber, required this.firstReadOn});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['page_number'] = Variable<int>(pageNumber);
    map['first_read_on'] = Variable<String>(firstReadOn);
    return map;
  }

  CompletedPagesCompanion toCompanion(bool nullToAbsent) {
    return CompletedPagesCompanion(
      pageNumber: Value(pageNumber),
      firstReadOn: Value(firstReadOn),
    );
  }

  factory CompletedPage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompletedPage(
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      firstReadOn: serializer.fromJson<String>(json['firstReadOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pageNumber': serializer.toJson<int>(pageNumber),
      'firstReadOn': serializer.toJson<String>(firstReadOn),
    };
  }

  CompletedPage copyWith({int? pageNumber, String? firstReadOn}) =>
      CompletedPage(
        pageNumber: pageNumber ?? this.pageNumber,
        firstReadOn: firstReadOn ?? this.firstReadOn,
      );
  CompletedPage copyWithCompanion(CompletedPagesCompanion data) {
    return CompletedPage(
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      firstReadOn: data.firstReadOn.present
          ? data.firstReadOn.value
          : this.firstReadOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompletedPage(')
          ..write('pageNumber: $pageNumber, ')
          ..write('firstReadOn: $firstReadOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(pageNumber, firstReadOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompletedPage &&
          other.pageNumber == this.pageNumber &&
          other.firstReadOn == this.firstReadOn);
}

class CompletedPagesCompanion extends UpdateCompanion<CompletedPage> {
  final Value<int> pageNumber;
  final Value<String> firstReadOn;
  const CompletedPagesCompanion({
    this.pageNumber = const Value.absent(),
    this.firstReadOn = const Value.absent(),
  });
  CompletedPagesCompanion.insert({
    this.pageNumber = const Value.absent(),
    required String firstReadOn,
  }) : firstReadOn = Value(firstReadOn);
  static Insertable<CompletedPage> custom({
    Expression<int>? pageNumber,
    Expression<String>? firstReadOn,
  }) {
    return RawValuesInsertable({
      if (pageNumber != null) 'page_number': pageNumber,
      if (firstReadOn != null) 'first_read_on': firstReadOn,
    });
  }

  CompletedPagesCompanion copyWith({
    Value<int>? pageNumber,
    Value<String>? firstReadOn,
  }) {
    return CompletedPagesCompanion(
      pageNumber: pageNumber ?? this.pageNumber,
      firstReadOn: firstReadOn ?? this.firstReadOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (firstReadOn.present) {
      map['first_read_on'] = Variable<String>(firstReadOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompletedPagesCompanion(')
          ..write('pageNumber: $pageNumber, ')
          ..write('firstReadOn: $firstReadOn')
          ..write(')'))
        .toString();
  }
}

class $AchievementsTable extends Achievements
    with TableInfo<$AchievementsTable, Achievement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, unlockedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Achievement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Achievement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Achievement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      )!,
    );
  }

  @override
  $AchievementsTable createAlias(String alias) {
    return $AchievementsTable(attachedDatabase, alias);
  }
}

class Achievement extends DataClass implements Insertable<Achievement> {
  final String id;
  final DateTime unlockedAt;
  const Achievement({required this.id, required this.unlockedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    return map;
  }

  AchievementsCompanion toCompanion(bool nullToAbsent) {
    return AchievementsCompanion(id: Value(id), unlockedAt: Value(unlockedAt));
  }

  factory Achievement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Achievement(
      id: serializer.fromJson<String>(json['id']),
      unlockedAt: serializer.fromJson<DateTime>(json['unlockedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'unlockedAt': serializer.toJson<DateTime>(unlockedAt),
    };
  }

  Achievement copyWith({String? id, DateTime? unlockedAt}) =>
      Achievement(id: id ?? this.id, unlockedAt: unlockedAt ?? this.unlockedAt);
  Achievement copyWithCompanion(AchievementsCompanion data) {
    return Achievement(
      id: data.id.present ? data.id.value : this.id,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Achievement(')
          ..write('id: $id, ')
          ..write('unlockedAt: $unlockedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, unlockedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Achievement &&
          other.id == this.id &&
          other.unlockedAt == this.unlockedAt);
}

class AchievementsCompanion extends UpdateCompanion<Achievement> {
  final Value<String> id;
  final Value<DateTime> unlockedAt;
  final Value<int> rowid;
  const AchievementsCompanion({
    this.id = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementsCompanion.insert({
    required String id,
    required DateTime unlockedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       unlockedAt = Value(unlockedAt);
  static Insertable<Achievement> custom({
    Expression<String>? id,
    Expression<DateTime>? unlockedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? unlockedAt,
    Value<int>? rowid,
  }) {
    return AchievementsCompanion(
      id: id ?? this.id,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementsCompanion(')
          ..write('id: $id, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoriteSurahsTable extends FavoriteSurahs
    with TableInfo<$FavoriteSurahsTable, FavoriteSurah> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoriteSurahsTable(this.attachedDatabase, [this._alias]);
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
  List<GeneratedColumn> get $columns => [surahId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_surahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteSurah> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('surah_id')) {
      context.handle(
        _surahIdMeta,
        surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta),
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
  Set<GeneratedColumn> get $primaryKey => {surahId};
  @override
  FavoriteSurah map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteSurah(
      surahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FavoriteSurahsTable createAlias(String alias) {
    return $FavoriteSurahsTable(attachedDatabase, alias);
  }
}

class FavoriteSurah extends DataClass implements Insertable<FavoriteSurah> {
  final int surahId;
  final DateTime createdAt;
  const FavoriteSurah({required this.surahId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['surah_id'] = Variable<int>(surahId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FavoriteSurahsCompanion toCompanion(bool nullToAbsent) {
    return FavoriteSurahsCompanion(
      surahId: Value(surahId),
      createdAt: Value(createdAt),
    );
  }

  factory FavoriteSurah.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteSurah(
      surahId: serializer.fromJson<int>(json['surahId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'surahId': serializer.toJson<int>(surahId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FavoriteSurah copyWith({int? surahId, DateTime? createdAt}) => FavoriteSurah(
    surahId: surahId ?? this.surahId,
    createdAt: createdAt ?? this.createdAt,
  );
  FavoriteSurah copyWithCompanion(FavoriteSurahsCompanion data) {
    return FavoriteSurah(
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteSurah(')
          ..write('surahId: $surahId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(surahId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteSurah &&
          other.surahId == this.surahId &&
          other.createdAt == this.createdAt);
}

class FavoriteSurahsCompanion extends UpdateCompanion<FavoriteSurah> {
  final Value<int> surahId;
  final Value<DateTime> createdAt;
  const FavoriteSurahsCompanion({
    this.surahId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FavoriteSurahsCompanion.insert({
    this.surahId = const Value.absent(),
    required DateTime createdAt,
  }) : createdAt = Value(createdAt);
  static Insertable<FavoriteSurah> custom({
    Expression<int>? surahId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (surahId != null) 'surah_id': surahId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FavoriteSurahsCompanion copyWith({
    Value<int>? surahId,
    Value<DateTime>? createdAt,
  }) {
    return FavoriteSurahsCompanion(
      surahId: surahId ?? this.surahId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteSurahsCompanion(')
          ..write('surahId: $surahId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MemorizationProgressTable extends MemorizationProgress
    with TableInfo<$MemorizationProgressTable, MemorizationProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemorizationProgressTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _startAyahIdMeta = const VerificationMeta(
    'startAyahId',
  );
  @override
  late final GeneratedColumn<int> startAyahId = GeneratedColumn<int>(
    'start_ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAyahIdMeta = const VerificationMeta(
    'endAyahId',
  );
  @override
  late final GeneratedColumn<int> endAyahId = GeneratedColumn<int>(
    'end_ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>(
        'last_reviewed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextReviewAtMeta = const VerificationMeta(
    'nextReviewAt',
  );
  @override
  late final GeneratedColumn<String> nextReviewAt = GeneratedColumn<String>(
    'next_review_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewCountMeta = const VerificationMeta(
    'reviewCount',
  );
  @override
  late final GeneratedColumn<int> reviewCount = GeneratedColumn<int>(
    'review_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _boxMeta = const VerificationMeta('box');
  @override
  late final GeneratedColumn<int> box = GeneratedColumn<int>(
    'box',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedMeta = const VerificationMeta('paused');
  @override
  late final GeneratedColumn<bool> paused = GeneratedColumn<bool>(
    'paused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("paused" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startAyahId,
    endAyahId,
    status,
    lastReviewedAt,
    nextReviewAt,
    reviewCount,
    notes,
    box,
    paused,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memorization_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemorizationProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('start_ayah_id')) {
      context.handle(
        _startAyahIdMeta,
        startAyahId.isAcceptableOrUnknown(
          data['start_ayah_id']!,
          _startAyahIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startAyahIdMeta);
    }
    if (data.containsKey('end_ayah_id')) {
      context.handle(
        _endAyahIdMeta,
        endAyahId.isAcceptableOrUnknown(data['end_ayah_id']!, _endAyahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_endAyahIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    if (data.containsKey('next_review_at')) {
      context.handle(
        _nextReviewAtMeta,
        nextReviewAt.isAcceptableOrUnknown(
          data['next_review_at']!,
          _nextReviewAtMeta,
        ),
      );
    }
    if (data.containsKey('review_count')) {
      context.handle(
        _reviewCountMeta,
        reviewCount.isAcceptableOrUnknown(
          data['review_count']!,
          _reviewCountMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('box')) {
      context.handle(
        _boxMeta,
        box.isAcceptableOrUnknown(data['box']!, _boxMeta),
      );
    }
    if (data.containsKey('paused')) {
      context.handle(
        _pausedMeta,
        paused.isAcceptableOrUnknown(data['paused']!, _pausedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemorizationProgressData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemorizationProgressData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ayah_id'],
      )!,
      endAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ayah_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      nextReviewAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_review_at'],
      ),
      reviewCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}review_count'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      box: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}box'],
      ),
      paused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}paused'],
      )!,
    );
  }

  @override
  $MemorizationProgressTable createAlias(String alias) {
    return $MemorizationProgressTable(attachedDatabase, alias);
  }
}

class MemorizationProgressData extends DataClass
    implements Insertable<MemorizationProgressData> {
  final int id;
  final int startAyahId;
  final int endAyahId;
  final String status;
  final DateTime? lastReviewedAt;
  final String? nextReviewAt;
  final int reviewCount;
  final String? notes;
  final int? box;
  final bool paused;
  const MemorizationProgressData({
    required this.id,
    required this.startAyahId,
    required this.endAyahId,
    required this.status,
    this.lastReviewedAt,
    this.nextReviewAt,
    required this.reviewCount,
    this.notes,
    this.box,
    required this.paused,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['start_ayah_id'] = Variable<int>(startAyahId);
    map['end_ayah_id'] = Variable<int>(endAyahId);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    if (!nullToAbsent || nextReviewAt != null) {
      map['next_review_at'] = Variable<String>(nextReviewAt);
    }
    map['review_count'] = Variable<int>(reviewCount);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || box != null) {
      map['box'] = Variable<int>(box);
    }
    map['paused'] = Variable<bool>(paused);
    return map;
  }

  MemorizationProgressCompanion toCompanion(bool nullToAbsent) {
    return MemorizationProgressCompanion(
      id: Value(id),
      startAyahId: Value(startAyahId),
      endAyahId: Value(endAyahId),
      status: Value(status),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      nextReviewAt: nextReviewAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReviewAt),
      reviewCount: Value(reviewCount),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      box: box == null && nullToAbsent ? const Value.absent() : Value(box),
      paused: Value(paused),
    );
  }

  factory MemorizationProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemorizationProgressData(
      id: serializer.fromJson<int>(json['id']),
      startAyahId: serializer.fromJson<int>(json['startAyahId']),
      endAyahId: serializer.fromJson<int>(json['endAyahId']),
      status: serializer.fromJson<String>(json['status']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      nextReviewAt: serializer.fromJson<String?>(json['nextReviewAt']),
      reviewCount: serializer.fromJson<int>(json['reviewCount']),
      notes: serializer.fromJson<String?>(json['notes']),
      box: serializer.fromJson<int?>(json['box']),
      paused: serializer.fromJson<bool>(json['paused']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startAyahId': serializer.toJson<int>(startAyahId),
      'endAyahId': serializer.toJson<int>(endAyahId),
      'status': serializer.toJson<String>(status),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'nextReviewAt': serializer.toJson<String?>(nextReviewAt),
      'reviewCount': serializer.toJson<int>(reviewCount),
      'notes': serializer.toJson<String?>(notes),
      'box': serializer.toJson<int?>(box),
      'paused': serializer.toJson<bool>(paused),
    };
  }

  MemorizationProgressData copyWith({
    int? id,
    int? startAyahId,
    int? endAyahId,
    String? status,
    Value<DateTime?> lastReviewedAt = const Value.absent(),
    Value<String?> nextReviewAt = const Value.absent(),
    int? reviewCount,
    Value<String?> notes = const Value.absent(),
    Value<int?> box = const Value.absent(),
    bool? paused,
  }) => MemorizationProgressData(
    id: id ?? this.id,
    startAyahId: startAyahId ?? this.startAyahId,
    endAyahId: endAyahId ?? this.endAyahId,
    status: status ?? this.status,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    nextReviewAt: nextReviewAt.present ? nextReviewAt.value : this.nextReviewAt,
    reviewCount: reviewCount ?? this.reviewCount,
    notes: notes.present ? notes.value : this.notes,
    box: box.present ? box.value : this.box,
    paused: paused ?? this.paused,
  );
  MemorizationProgressData copyWithCompanion(
    MemorizationProgressCompanion data,
  ) {
    return MemorizationProgressData(
      id: data.id.present ? data.id.value : this.id,
      startAyahId: data.startAyahId.present
          ? data.startAyahId.value
          : this.startAyahId,
      endAyahId: data.endAyahId.present ? data.endAyahId.value : this.endAyahId,
      status: data.status.present ? data.status.value : this.status,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      nextReviewAt: data.nextReviewAt.present
          ? data.nextReviewAt.value
          : this.nextReviewAt,
      reviewCount: data.reviewCount.present
          ? data.reviewCount.value
          : this.reviewCount,
      notes: data.notes.present ? data.notes.value : this.notes,
      box: data.box.present ? data.box.value : this.box,
      paused: data.paused.present ? data.paused.value : this.paused,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemorizationProgressData(')
          ..write('id: $id, ')
          ..write('startAyahId: $startAyahId, ')
          ..write('endAyahId: $endAyahId, ')
          ..write('status: $status, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('nextReviewAt: $nextReviewAt, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('notes: $notes, ')
          ..write('box: $box, ')
          ..write('paused: $paused')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startAyahId,
    endAyahId,
    status,
    lastReviewedAt,
    nextReviewAt,
    reviewCount,
    notes,
    box,
    paused,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemorizationProgressData &&
          other.id == this.id &&
          other.startAyahId == this.startAyahId &&
          other.endAyahId == this.endAyahId &&
          other.status == this.status &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.nextReviewAt == this.nextReviewAt &&
          other.reviewCount == this.reviewCount &&
          other.notes == this.notes &&
          other.box == this.box &&
          other.paused == this.paused);
}

class MemorizationProgressCompanion
    extends UpdateCompanion<MemorizationProgressData> {
  final Value<int> id;
  final Value<int> startAyahId;
  final Value<int> endAyahId;
  final Value<String> status;
  final Value<DateTime?> lastReviewedAt;
  final Value<String?> nextReviewAt;
  final Value<int> reviewCount;
  final Value<String?> notes;
  final Value<int?> box;
  final Value<bool> paused;
  const MemorizationProgressCompanion({
    this.id = const Value.absent(),
    this.startAyahId = const Value.absent(),
    this.endAyahId = const Value.absent(),
    this.status = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.notes = const Value.absent(),
    this.box = const Value.absent(),
    this.paused = const Value.absent(),
  });
  MemorizationProgressCompanion.insert({
    this.id = const Value.absent(),
    required int startAyahId,
    required int endAyahId,
    required String status,
    this.lastReviewedAt = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.notes = const Value.absent(),
    this.box = const Value.absent(),
    this.paused = const Value.absent(),
  }) : startAyahId = Value(startAyahId),
       endAyahId = Value(endAyahId),
       status = Value(status);
  static Insertable<MemorizationProgressData> custom({
    Expression<int>? id,
    Expression<int>? startAyahId,
    Expression<int>? endAyahId,
    Expression<String>? status,
    Expression<DateTime>? lastReviewedAt,
    Expression<String>? nextReviewAt,
    Expression<int>? reviewCount,
    Expression<String>? notes,
    Expression<int>? box,
    Expression<bool>? paused,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startAyahId != null) 'start_ayah_id': startAyahId,
      if (endAyahId != null) 'end_ayah_id': endAyahId,
      if (status != null) 'status': status,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (nextReviewAt != null) 'next_review_at': nextReviewAt,
      if (reviewCount != null) 'review_count': reviewCount,
      if (notes != null) 'notes': notes,
      if (box != null) 'box': box,
      if (paused != null) 'paused': paused,
    });
  }

  MemorizationProgressCompanion copyWith({
    Value<int>? id,
    Value<int>? startAyahId,
    Value<int>? endAyahId,
    Value<String>? status,
    Value<DateTime?>? lastReviewedAt,
    Value<String?>? nextReviewAt,
    Value<int>? reviewCount,
    Value<String?>? notes,
    Value<int?>? box,
    Value<bool>? paused,
  }) {
    return MemorizationProgressCompanion(
      id: id ?? this.id,
      startAyahId: startAyahId ?? this.startAyahId,
      endAyahId: endAyahId ?? this.endAyahId,
      status: status ?? this.status,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      reviewCount: reviewCount ?? this.reviewCount,
      notes: notes ?? this.notes,
      box: box ?? this.box,
      paused: paused ?? this.paused,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startAyahId.present) {
      map['start_ayah_id'] = Variable<int>(startAyahId.value);
    }
    if (endAyahId.present) {
      map['end_ayah_id'] = Variable<int>(endAyahId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (nextReviewAt.present) {
      map['next_review_at'] = Variable<String>(nextReviewAt.value);
    }
    if (reviewCount.present) {
      map['review_count'] = Variable<int>(reviewCount.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (box.present) {
      map['box'] = Variable<int>(box.value);
    }
    if (paused.present) {
      map['paused'] = Variable<bool>(paused.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemorizationProgressCompanion(')
          ..write('id: $id, ')
          ..write('startAyahId: $startAyahId, ')
          ..write('endAyahId: $endAyahId, ')
          ..write('status: $status, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('nextReviewAt: $nextReviewAt, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('notes: $notes, ')
          ..write('box: $box, ')
          ..write('paused: $paused')
          ..write(')'))
        .toString();
  }
}

class $MemorizationReviewsTable extends MemorizationReviews
    with TableInfo<$MemorizationReviewsTable, MemorizationReview> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemorizationReviewsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _progressIdMeta = const VerificationMeta(
    'progressId',
  );
  @override
  late final GeneratedColumn<int> progressId = GeneratedColumn<int>(
    'progress_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<String> grade = GeneratedColumn<String>(
    'grade',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _boxBeforeMeta = const VerificationMeta(
    'boxBefore',
  );
  @override
  late final GeneratedColumn<int> boxBefore = GeneratedColumn<int>(
    'box_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextReviewBeforeMeta = const VerificationMeta(
    'nextReviewBefore',
  );
  @override
  late final GeneratedColumn<String> nextReviewBefore = GeneratedColumn<String>(
    'next_review_before',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    progressId,
    reviewedAt,
    localDate,
    grade,
    method,
    boxBefore,
    nextReviewBefore,
    sessionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memorization_reviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemorizationReview> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('progress_id')) {
      context.handle(
        _progressIdMeta,
        progressId.isAcceptableOrUnknown(data['progress_id']!, _progressIdMeta),
      );
    } else if (isInserting) {
      context.missing(_progressIdMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    } else if (isInserting) {
      context.missing(_gradeMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('box_before')) {
      context.handle(
        _boxBeforeMeta,
        boxBefore.isAcceptableOrUnknown(data['box_before']!, _boxBeforeMeta),
      );
    }
    if (data.containsKey('next_review_before')) {
      context.handle(
        _nextReviewBeforeMeta,
        nextReviewBefore.isAcceptableOrUnknown(
          data['next_review_before']!,
          _nextReviewBeforeMeta,
        ),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemorizationReview map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemorizationReview(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      progressId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress_id'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      boxBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}box_before'],
      ),
      nextReviewBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_review_before'],
      ),
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      ),
    );
  }

  @override
  $MemorizationReviewsTable createAlias(String alias) {
    return $MemorizationReviewsTable(attachedDatabase, alias);
  }
}

class MemorizationReview extends DataClass
    implements Insertable<MemorizationReview> {
  final int id;
  final int progressId;
  final DateTime reviewedAt;
  final String localDate;
  final String grade;
  final String method;
  final int? boxBefore;
  final String? nextReviewBefore;
  final int? sessionId;
  const MemorizationReview({
    required this.id,
    required this.progressId,
    required this.reviewedAt,
    required this.localDate,
    required this.grade,
    required this.method,
    this.boxBefore,
    this.nextReviewBefore,
    this.sessionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['progress_id'] = Variable<int>(progressId);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    map['local_date'] = Variable<String>(localDate);
    map['grade'] = Variable<String>(grade);
    map['method'] = Variable<String>(method);
    if (!nullToAbsent || boxBefore != null) {
      map['box_before'] = Variable<int>(boxBefore);
    }
    if (!nullToAbsent || nextReviewBefore != null) {
      map['next_review_before'] = Variable<String>(nextReviewBefore);
    }
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<int>(sessionId);
    }
    return map;
  }

  MemorizationReviewsCompanion toCompanion(bool nullToAbsent) {
    return MemorizationReviewsCompanion(
      id: Value(id),
      progressId: Value(progressId),
      reviewedAt: Value(reviewedAt),
      localDate: Value(localDate),
      grade: Value(grade),
      method: Value(method),
      boxBefore: boxBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(boxBefore),
      nextReviewBefore: nextReviewBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReviewBefore),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
    );
  }

  factory MemorizationReview.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemorizationReview(
      id: serializer.fromJson<int>(json['id']),
      progressId: serializer.fromJson<int>(json['progressId']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
      localDate: serializer.fromJson<String>(json['localDate']),
      grade: serializer.fromJson<String>(json['grade']),
      method: serializer.fromJson<String>(json['method']),
      boxBefore: serializer.fromJson<int?>(json['boxBefore']),
      nextReviewBefore: serializer.fromJson<String?>(json['nextReviewBefore']),
      sessionId: serializer.fromJson<int?>(json['sessionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'progressId': serializer.toJson<int>(progressId),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
      'localDate': serializer.toJson<String>(localDate),
      'grade': serializer.toJson<String>(grade),
      'method': serializer.toJson<String>(method),
      'boxBefore': serializer.toJson<int?>(boxBefore),
      'nextReviewBefore': serializer.toJson<String?>(nextReviewBefore),
      'sessionId': serializer.toJson<int?>(sessionId),
    };
  }

  MemorizationReview copyWith({
    int? id,
    int? progressId,
    DateTime? reviewedAt,
    String? localDate,
    String? grade,
    String? method,
    Value<int?> boxBefore = const Value.absent(),
    Value<String?> nextReviewBefore = const Value.absent(),
    Value<int?> sessionId = const Value.absent(),
  }) => MemorizationReview(
    id: id ?? this.id,
    progressId: progressId ?? this.progressId,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    localDate: localDate ?? this.localDate,
    grade: grade ?? this.grade,
    method: method ?? this.method,
    boxBefore: boxBefore.present ? boxBefore.value : this.boxBefore,
    nextReviewBefore: nextReviewBefore.present
        ? nextReviewBefore.value
        : this.nextReviewBefore,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
  );
  MemorizationReview copyWithCompanion(MemorizationReviewsCompanion data) {
    return MemorizationReview(
      id: data.id.present ? data.id.value : this.id,
      progressId: data.progressId.present
          ? data.progressId.value
          : this.progressId,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      grade: data.grade.present ? data.grade.value : this.grade,
      method: data.method.present ? data.method.value : this.method,
      boxBefore: data.boxBefore.present ? data.boxBefore.value : this.boxBefore,
      nextReviewBefore: data.nextReviewBefore.present
          ? data.nextReviewBefore.value
          : this.nextReviewBefore,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemorizationReview(')
          ..write('id: $id, ')
          ..write('progressId: $progressId, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('localDate: $localDate, ')
          ..write('grade: $grade, ')
          ..write('method: $method, ')
          ..write('boxBefore: $boxBefore, ')
          ..write('nextReviewBefore: $nextReviewBefore, ')
          ..write('sessionId: $sessionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    progressId,
    reviewedAt,
    localDate,
    grade,
    method,
    boxBefore,
    nextReviewBefore,
    sessionId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemorizationReview &&
          other.id == this.id &&
          other.progressId == this.progressId &&
          other.reviewedAt == this.reviewedAt &&
          other.localDate == this.localDate &&
          other.grade == this.grade &&
          other.method == this.method &&
          other.boxBefore == this.boxBefore &&
          other.nextReviewBefore == this.nextReviewBefore &&
          other.sessionId == this.sessionId);
}

class MemorizationReviewsCompanion extends UpdateCompanion<MemorizationReview> {
  final Value<int> id;
  final Value<int> progressId;
  final Value<DateTime> reviewedAt;
  final Value<String> localDate;
  final Value<String> grade;
  final Value<String> method;
  final Value<int?> boxBefore;
  final Value<String?> nextReviewBefore;
  final Value<int?> sessionId;
  const MemorizationReviewsCompanion({
    this.id = const Value.absent(),
    this.progressId = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.localDate = const Value.absent(),
    this.grade = const Value.absent(),
    this.method = const Value.absent(),
    this.boxBefore = const Value.absent(),
    this.nextReviewBefore = const Value.absent(),
    this.sessionId = const Value.absent(),
  });
  MemorizationReviewsCompanion.insert({
    this.id = const Value.absent(),
    required int progressId,
    required DateTime reviewedAt,
    required String localDate,
    required String grade,
    required String method,
    this.boxBefore = const Value.absent(),
    this.nextReviewBefore = const Value.absent(),
    this.sessionId = const Value.absent(),
  }) : progressId = Value(progressId),
       reviewedAt = Value(reviewedAt),
       localDate = Value(localDate),
       grade = Value(grade),
       method = Value(method);
  static Insertable<MemorizationReview> custom({
    Expression<int>? id,
    Expression<int>? progressId,
    Expression<DateTime>? reviewedAt,
    Expression<String>? localDate,
    Expression<String>? grade,
    Expression<String>? method,
    Expression<int>? boxBefore,
    Expression<String>? nextReviewBefore,
    Expression<int>? sessionId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (progressId != null) 'progress_id': progressId,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (localDate != null) 'local_date': localDate,
      if (grade != null) 'grade': grade,
      if (method != null) 'method': method,
      if (boxBefore != null) 'box_before': boxBefore,
      if (nextReviewBefore != null) 'next_review_before': nextReviewBefore,
      if (sessionId != null) 'session_id': sessionId,
    });
  }

  MemorizationReviewsCompanion copyWith({
    Value<int>? id,
    Value<int>? progressId,
    Value<DateTime>? reviewedAt,
    Value<String>? localDate,
    Value<String>? grade,
    Value<String>? method,
    Value<int?>? boxBefore,
    Value<String?>? nextReviewBefore,
    Value<int?>? sessionId,
  }) {
    return MemorizationReviewsCompanion(
      id: id ?? this.id,
      progressId: progressId ?? this.progressId,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      localDate: localDate ?? this.localDate,
      grade: grade ?? this.grade,
      method: method ?? this.method,
      boxBefore: boxBefore ?? this.boxBefore,
      nextReviewBefore: nextReviewBefore ?? this.nextReviewBefore,
      sessionId: sessionId ?? this.sessionId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (progressId.present) {
      map['progress_id'] = Variable<int>(progressId.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (grade.present) {
      map['grade'] = Variable<String>(grade.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (boxBefore.present) {
      map['box_before'] = Variable<int>(boxBefore.value);
    }
    if (nextReviewBefore.present) {
      map['next_review_before'] = Variable<String>(nextReviewBefore.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemorizationReviewsCompanion(')
          ..write('id: $id, ')
          ..write('progressId: $progressId, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('localDate: $localDate, ')
          ..write('grade: $grade, ')
          ..write('method: $method, ')
          ..write('boxBefore: $boxBefore, ')
          ..write('nextReviewBefore: $nextReviewBefore, ')
          ..write('sessionId: $sessionId')
          ..write(')'))
        .toString();
  }
}

class $AdhkarFavoritesTable extends AdhkarFavorites
    with TableInfo<$AdhkarFavoritesTable, AdhkarFavorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdhkarFavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dhikrIdMeta = const VerificationMeta(
    'dhikrId',
  );
  @override
  late final GeneratedColumn<int> dhikrId = GeneratedColumn<int>(
    'dhikr_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  List<GeneratedColumn> get $columns => [dhikrId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adhkar_favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdhkarFavorite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dhikr_id')) {
      context.handle(
        _dhikrIdMeta,
        dhikrId.isAcceptableOrUnknown(data['dhikr_id']!, _dhikrIdMeta),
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
  Set<GeneratedColumn> get $primaryKey => {dhikrId};
  @override
  AdhkarFavorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdhkarFavorite(
      dhikrId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dhikr_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AdhkarFavoritesTable createAlias(String alias) {
    return $AdhkarFavoritesTable(attachedDatabase, alias);
  }
}

class AdhkarFavorite extends DataClass implements Insertable<AdhkarFavorite> {
  final int dhikrId;
  final DateTime createdAt;
  const AdhkarFavorite({required this.dhikrId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dhikr_id'] = Variable<int>(dhikrId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AdhkarFavoritesCompanion toCompanion(bool nullToAbsent) {
    return AdhkarFavoritesCompanion(
      dhikrId: Value(dhikrId),
      createdAt: Value(createdAt),
    );
  }

  factory AdhkarFavorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdhkarFavorite(
      dhikrId: serializer.fromJson<int>(json['dhikrId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dhikrId': serializer.toJson<int>(dhikrId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AdhkarFavorite copyWith({int? dhikrId, DateTime? createdAt}) =>
      AdhkarFavorite(
        dhikrId: dhikrId ?? this.dhikrId,
        createdAt: createdAt ?? this.createdAt,
      );
  AdhkarFavorite copyWithCompanion(AdhkarFavoritesCompanion data) {
    return AdhkarFavorite(
      dhikrId: data.dhikrId.present ? data.dhikrId.value : this.dhikrId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarFavorite(')
          ..write('dhikrId: $dhikrId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dhikrId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdhkarFavorite &&
          other.dhikrId == this.dhikrId &&
          other.createdAt == this.createdAt);
}

class AdhkarFavoritesCompanion extends UpdateCompanion<AdhkarFavorite> {
  final Value<int> dhikrId;
  final Value<DateTime> createdAt;
  const AdhkarFavoritesCompanion({
    this.dhikrId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AdhkarFavoritesCompanion.insert({
    this.dhikrId = const Value.absent(),
    required DateTime createdAt,
  }) : createdAt = Value(createdAt);
  static Insertable<AdhkarFavorite> custom({
    Expression<int>? dhikrId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (dhikrId != null) 'dhikr_id': dhikrId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AdhkarFavoritesCompanion copyWith({
    Value<int>? dhikrId,
    Value<DateTime>? createdAt,
  }) {
    return AdhkarFavoritesCompanion(
      dhikrId: dhikrId ?? this.dhikrId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dhikrId.present) {
      map['dhikr_id'] = Variable<int>(dhikrId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarFavoritesCompanion(')
          ..write('dhikrId: $dhikrId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AdhkarCountersTable extends AdhkarCounters
    with TableInfo<$AdhkarCountersTable, AdhkarCounter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdhkarCountersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dhikrIdMeta = const VerificationMeta(
    'dhikrId',
  );
  @override
  late final GeneratedColumn<int> dhikrId = GeneratedColumn<int>(
    'dhikr_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [dhikrId, localDate, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adhkar_counters';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdhkarCounter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dhikr_id')) {
      context.handle(
        _dhikrIdMeta,
        dhikrId.isAcceptableOrUnknown(data['dhikr_id']!, _dhikrIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dhikrIdMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dhikrId, localDate};
  @override
  AdhkarCounter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdhkarCounter(
      dhikrId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dhikr_id'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $AdhkarCountersTable createAlias(String alias) {
    return $AdhkarCountersTable(attachedDatabase, alias);
  }
}

class AdhkarCounter extends DataClass implements Insertable<AdhkarCounter> {
  final int dhikrId;
  final String localDate;
  final int count;
  const AdhkarCounter({
    required this.dhikrId,
    required this.localDate,
    required this.count,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dhikr_id'] = Variable<int>(dhikrId);
    map['local_date'] = Variable<String>(localDate);
    map['count'] = Variable<int>(count);
    return map;
  }

  AdhkarCountersCompanion toCompanion(bool nullToAbsent) {
    return AdhkarCountersCompanion(
      dhikrId: Value(dhikrId),
      localDate: Value(localDate),
      count: Value(count),
    );
  }

  factory AdhkarCounter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdhkarCounter(
      dhikrId: serializer.fromJson<int>(json['dhikrId']),
      localDate: serializer.fromJson<String>(json['localDate']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dhikrId': serializer.toJson<int>(dhikrId),
      'localDate': serializer.toJson<String>(localDate),
      'count': serializer.toJson<int>(count),
    };
  }

  AdhkarCounter copyWith({int? dhikrId, String? localDate, int? count}) =>
      AdhkarCounter(
        dhikrId: dhikrId ?? this.dhikrId,
        localDate: localDate ?? this.localDate,
        count: count ?? this.count,
      );
  AdhkarCounter copyWithCompanion(AdhkarCountersCompanion data) {
    return AdhkarCounter(
      dhikrId: data.dhikrId.present ? data.dhikrId.value : this.dhikrId,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarCounter(')
          ..write('dhikrId: $dhikrId, ')
          ..write('localDate: $localDate, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dhikrId, localDate, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdhkarCounter &&
          other.dhikrId == this.dhikrId &&
          other.localDate == this.localDate &&
          other.count == this.count);
}

class AdhkarCountersCompanion extends UpdateCompanion<AdhkarCounter> {
  final Value<int> dhikrId;
  final Value<String> localDate;
  final Value<int> count;
  final Value<int> rowid;
  const AdhkarCountersCompanion({
    this.dhikrId = const Value.absent(),
    this.localDate = const Value.absent(),
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdhkarCountersCompanion.insert({
    required int dhikrId,
    required String localDate,
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dhikrId = Value(dhikrId),
       localDate = Value(localDate);
  static Insertable<AdhkarCounter> custom({
    Expression<int>? dhikrId,
    Expression<String>? localDate,
    Expression<int>? count,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dhikrId != null) 'dhikr_id': dhikrId,
      if (localDate != null) 'local_date': localDate,
      if (count != null) 'count': count,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdhkarCountersCompanion copyWith({
    Value<int>? dhikrId,
    Value<String>? localDate,
    Value<int>? count,
    Value<int>? rowid,
  }) {
    return AdhkarCountersCompanion(
      dhikrId: dhikrId ?? this.dhikrId,
      localDate: localDate ?? this.localDate,
      count: count ?? this.count,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dhikrId.present) {
      map['dhikr_id'] = Variable<int>(dhikrId.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarCountersCompanion(')
          ..write('dhikrId: $dhikrId, ')
          ..write('localDate: $localDate, ')
          ..write('count: $count, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdhkarHistoryTable extends AdhkarHistory
    with TableInfo<$AdhkarHistoryTable, AdhkarHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdhkarHistoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dhikrIdMeta = const VerificationMeta(
    'dhikrId',
  );
  @override
  late final GeneratedColumn<int> dhikrId = GeneratedColumn<int>(
    'dhikr_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, dhikrId, completedAt, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adhkar_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdhkarHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dhikr_id')) {
      context.handle(
        _dhikrIdMeta,
        dhikrId.isAcceptableOrUnknown(data['dhikr_id']!, _dhikrIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dhikrIdMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AdhkarHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdhkarHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dhikrId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dhikr_id'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $AdhkarHistoryTable createAlias(String alias) {
    return $AdhkarHistoryTable(attachedDatabase, alias);
  }
}

class AdhkarHistoryData extends DataClass
    implements Insertable<AdhkarHistoryData> {
  final int id;
  final int dhikrId;
  final DateTime completedAt;
  final int count;
  const AdhkarHistoryData({
    required this.id,
    required this.dhikrId,
    required this.completedAt,
    required this.count,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dhikr_id'] = Variable<int>(dhikrId);
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['count'] = Variable<int>(count);
    return map;
  }

  AdhkarHistoryCompanion toCompanion(bool nullToAbsent) {
    return AdhkarHistoryCompanion(
      id: Value(id),
      dhikrId: Value(dhikrId),
      completedAt: Value(completedAt),
      count: Value(count),
    );
  }

  factory AdhkarHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdhkarHistoryData(
      id: serializer.fromJson<int>(json['id']),
      dhikrId: serializer.fromJson<int>(json['dhikrId']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dhikrId': serializer.toJson<int>(dhikrId),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'count': serializer.toJson<int>(count),
    };
  }

  AdhkarHistoryData copyWith({
    int? id,
    int? dhikrId,
    DateTime? completedAt,
    int? count,
  }) => AdhkarHistoryData(
    id: id ?? this.id,
    dhikrId: dhikrId ?? this.dhikrId,
    completedAt: completedAt ?? this.completedAt,
    count: count ?? this.count,
  );
  AdhkarHistoryData copyWithCompanion(AdhkarHistoryCompanion data) {
    return AdhkarHistoryData(
      id: data.id.present ? data.id.value : this.id,
      dhikrId: data.dhikrId.present ? data.dhikrId.value : this.dhikrId,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarHistoryData(')
          ..write('id: $id, ')
          ..write('dhikrId: $dhikrId, ')
          ..write('completedAt: $completedAt, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, dhikrId, completedAt, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdhkarHistoryData &&
          other.id == this.id &&
          other.dhikrId == this.dhikrId &&
          other.completedAt == this.completedAt &&
          other.count == this.count);
}

class AdhkarHistoryCompanion extends UpdateCompanion<AdhkarHistoryData> {
  final Value<int> id;
  final Value<int> dhikrId;
  final Value<DateTime> completedAt;
  final Value<int> count;
  const AdhkarHistoryCompanion({
    this.id = const Value.absent(),
    this.dhikrId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.count = const Value.absent(),
  });
  AdhkarHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int dhikrId,
    required DateTime completedAt,
    required int count,
  }) : dhikrId = Value(dhikrId),
       completedAt = Value(completedAt),
       count = Value(count);
  static Insertable<AdhkarHistoryData> custom({
    Expression<int>? id,
    Expression<int>? dhikrId,
    Expression<DateTime>? completedAt,
    Expression<int>? count,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dhikrId != null) 'dhikr_id': dhikrId,
      if (completedAt != null) 'completed_at': completedAt,
      if (count != null) 'count': count,
    });
  }

  AdhkarHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? dhikrId,
    Value<DateTime>? completedAt,
    Value<int>? count,
  }) {
    return AdhkarHistoryCompanion(
      id: id ?? this.id,
      dhikrId: dhikrId ?? this.dhikrId,
      completedAt: completedAt ?? this.completedAt,
      count: count ?? this.count,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dhikrId.present) {
      map['dhikr_id'] = Variable<int>(dhikrId.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdhkarHistoryCompanion(')
          ..write('id: $id, ')
          ..write('dhikrId: $dhikrId, ')
          ..write('completedAt: $completedAt, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, Reminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeLocalMeta = const VerificationMeta(
    'timeLocal',
  );
  @override
  late final GeneratedColumn<String> timeLocal = GeneratedColumn<String>(
    'time_local',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _daysMaskMeta = const VerificationMeta(
    'daysMask',
  );
  @override
  late final GeneratedColumn<int> daysMask = GeneratedColumn<int>(
    'days_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    timeLocal,
    daysMask,
    enabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('time_local')) {
      context.handle(
        _timeLocalMeta,
        timeLocal.isAcceptableOrUnknown(data['time_local']!, _timeLocalMeta),
      );
    } else if (isInserting) {
      context.missing(_timeLocalMeta);
    }
    if (data.containsKey('days_mask')) {
      context.handle(
        _daysMaskMeta,
        daysMask.isAcceptableOrUnknown(data['days_mask']!, _daysMaskMeta),
      );
    } else if (isInserting) {
      context.missing(_daysMaskMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      timeLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_local'],
      )!,
      daysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days_mask'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class Reminder extends DataClass implements Insertable<Reminder> {
  final int id;
  final String type;
  final String timeLocal;
  final int daysMask;
  final bool enabled;
  const Reminder({
    required this.id,
    required this.type,
    required this.timeLocal,
    required this.daysMask,
    required this.enabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['time_local'] = Variable<String>(timeLocal);
    map['days_mask'] = Variable<int>(daysMask);
    map['enabled'] = Variable<bool>(enabled);
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      type: Value(type),
      timeLocal: Value(timeLocal),
      daysMask: Value(daysMask),
      enabled: Value(enabled),
    );
  }

  factory Reminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reminder(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      timeLocal: serializer.fromJson<String>(json['timeLocal']),
      daysMask: serializer.fromJson<int>(json['daysMask']),
      enabled: serializer.fromJson<bool>(json['enabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'timeLocal': serializer.toJson<String>(timeLocal),
      'daysMask': serializer.toJson<int>(daysMask),
      'enabled': serializer.toJson<bool>(enabled),
    };
  }

  Reminder copyWith({
    int? id,
    String? type,
    String? timeLocal,
    int? daysMask,
    bool? enabled,
  }) => Reminder(
    id: id ?? this.id,
    type: type ?? this.type,
    timeLocal: timeLocal ?? this.timeLocal,
    daysMask: daysMask ?? this.daysMask,
    enabled: enabled ?? this.enabled,
  );
  Reminder copyWithCompanion(RemindersCompanion data) {
    return Reminder(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      timeLocal: data.timeLocal.present ? data.timeLocal.value : this.timeLocal,
      daysMask: data.daysMask.present ? data.daysMask.value : this.daysMask,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reminder(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('timeLocal: $timeLocal, ')
          ..write('daysMask: $daysMask, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, timeLocal, daysMask, enabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reminder &&
          other.id == this.id &&
          other.type == this.type &&
          other.timeLocal == this.timeLocal &&
          other.daysMask == this.daysMask &&
          other.enabled == this.enabled);
}

class RemindersCompanion extends UpdateCompanion<Reminder> {
  final Value<int> id;
  final Value<String> type;
  final Value<String> timeLocal;
  final Value<int> daysMask;
  final Value<bool> enabled;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.timeLocal = const Value.absent(),
    this.daysMask = const Value.absent(),
    this.enabled = const Value.absent(),
  });
  RemindersCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String timeLocal,
    required int daysMask,
    this.enabled = const Value.absent(),
  }) : type = Value(type),
       timeLocal = Value(timeLocal),
       daysMask = Value(daysMask);
  static Insertable<Reminder> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? timeLocal,
    Expression<int>? daysMask,
    Expression<bool>? enabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (timeLocal != null) 'time_local': timeLocal,
      if (daysMask != null) 'days_mask': daysMask,
      if (enabled != null) 'enabled': enabled,
    });
  }

  RemindersCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<String>? timeLocal,
    Value<int>? daysMask,
    Value<bool>? enabled,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      timeLocal: timeLocal ?? this.timeLocal,
      daysMask: daysMask ?? this.daysMask,
      enabled: enabled ?? this.enabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (timeLocal.present) {
      map['time_local'] = Variable<String>(timeLocal.value);
    }
    if (daysMask.present) {
      map['days_mask'] = Variable<int>(daysMask.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('timeLocal: $timeLocal, ')
          ..write('daysMask: $daysMask, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const Setting({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Setting copyWith({String? key, String? value, DateTime? updatedAt}) =>
      Setting(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecitersTable extends Reciters with TableInfo<$RecitersTable, Reciter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecitersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _licenseReferenceMeta = const VerificationMeta(
    'licenseReference',
  );
  @override
  late final GeneratedColumn<String> licenseReference = GeneratedColumn<String>(
    'license_reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metadataMeta = const VerificationMeta(
    'metadata',
  );
  @override
  late final GeneratedColumn<String> metadata = GeneratedColumn<String>(
    'metadata',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    source,
    licenseReference,
    metadata,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reciters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reciter> instance, {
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
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('license_reference')) {
      context.handle(
        _licenseReferenceMeta,
        licenseReference.isAcceptableOrUnknown(
          data['license_reference']!,
          _licenseReferenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_licenseReferenceMeta);
    }
    if (data.containsKey('metadata')) {
      context.handle(
        _metadataMeta,
        metadata.isAcceptableOrUnknown(data['metadata']!, _metadataMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reciter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reciter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      licenseReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license_reference'],
      )!,
      metadata: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata'],
      ),
    );
  }

  @override
  $RecitersTable createAlias(String alias) {
    return $RecitersTable(attachedDatabase, alias);
  }
}

class Reciter extends DataClass implements Insertable<Reciter> {
  final int id;
  final String name;
  final String source;
  final String licenseReference;
  final String? metadata;
  const Reciter({
    required this.id,
    required this.name,
    required this.source,
    required this.licenseReference,
    this.metadata,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['source'] = Variable<String>(source);
    map['license_reference'] = Variable<String>(licenseReference);
    if (!nullToAbsent || metadata != null) {
      map['metadata'] = Variable<String>(metadata);
    }
    return map;
  }

  RecitersCompanion toCompanion(bool nullToAbsent) {
    return RecitersCompanion(
      id: Value(id),
      name: Value(name),
      source: Value(source),
      licenseReference: Value(licenseReference),
      metadata: metadata == null && nullToAbsent
          ? const Value.absent()
          : Value(metadata),
    );
  }

  factory Reciter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reciter(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      source: serializer.fromJson<String>(json['source']),
      licenseReference: serializer.fromJson<String>(json['licenseReference']),
      metadata: serializer.fromJson<String?>(json['metadata']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'source': serializer.toJson<String>(source),
      'licenseReference': serializer.toJson<String>(licenseReference),
      'metadata': serializer.toJson<String?>(metadata),
    };
  }

  Reciter copyWith({
    int? id,
    String? name,
    String? source,
    String? licenseReference,
    Value<String?> metadata = const Value.absent(),
  }) => Reciter(
    id: id ?? this.id,
    name: name ?? this.name,
    source: source ?? this.source,
    licenseReference: licenseReference ?? this.licenseReference,
    metadata: metadata.present ? metadata.value : this.metadata,
  );
  Reciter copyWithCompanion(RecitersCompanion data) {
    return Reciter(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      source: data.source.present ? data.source.value : this.source,
      licenseReference: data.licenseReference.present
          ? data.licenseReference.value
          : this.licenseReference,
      metadata: data.metadata.present ? data.metadata.value : this.metadata,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reciter(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('licenseReference: $licenseReference, ')
          ..write('metadata: $metadata')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, source, licenseReference, metadata);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reciter &&
          other.id == this.id &&
          other.name == this.name &&
          other.source == this.source &&
          other.licenseReference == this.licenseReference &&
          other.metadata == this.metadata);
}

class RecitersCompanion extends UpdateCompanion<Reciter> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> source;
  final Value<String> licenseReference;
  final Value<String?> metadata;
  const RecitersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.source = const Value.absent(),
    this.licenseReference = const Value.absent(),
    this.metadata = const Value.absent(),
  });
  RecitersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String source,
    required String licenseReference,
    this.metadata = const Value.absent(),
  }) : name = Value(name),
       source = Value(source),
       licenseReference = Value(licenseReference);
  static Insertable<Reciter> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? source,
    Expression<String>? licenseReference,
    Expression<String>? metadata,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (source != null) 'source': source,
      if (licenseReference != null) 'license_reference': licenseReference,
      if (metadata != null) 'metadata': metadata,
    });
  }

  RecitersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? source,
    Value<String>? licenseReference,
    Value<String?>? metadata,
  }) {
    return RecitersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      source: source ?? this.source,
      licenseReference: licenseReference ?? this.licenseReference,
      metadata: metadata ?? this.metadata,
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
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (licenseReference.present) {
      map['license_reference'] = Variable<String>(licenseReference.value);
    }
    if (metadata.present) {
      map['metadata'] = Variable<String>(metadata.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecitersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('licenseReference: $licenseReference, ')
          ..write('metadata: $metadata')
          ..write(')'))
        .toString();
  }
}

class $AudioTracksTable extends AudioTracks
    with TableInfo<$AudioTracksTable, AudioTrack> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AudioTracksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _reciterIdMeta = const VerificationMeta(
    'reciterId',
  );
  @override
  late final GeneratedColumn<int> reciterId = GeneratedColumn<int>(
    'reciter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahNumberMeta = const VerificationMeta(
    'ayahNumber',
  );
  @override
  late final GeneratedColumn<int> ayahNumber = GeneratedColumn<int>(
    'ayah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteReferenceMeta = const VerificationMeta(
    'remoteReference',
  );
  @override
  late final GeneratedColumn<String> remoteReference = GeneratedColumn<String>(
    'remote_reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _downloadStatusMeta = const VerificationMeta(
    'downloadStatus',
  );
  @override
  late final GeneratedColumn<String> downloadStatus = GeneratedColumn<String>(
    'download_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bytesDownloadedMeta = const VerificationMeta(
    'bytesDownloaded',
  );
  @override
  late final GeneratedColumn<int> bytesDownloaded = GeneratedColumn<int>(
    'bytes_downloaded',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _checksumMeta = const VerificationMeta(
    'checksum',
  );
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
    'checksum',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timingMetadataReferenceMeta =
      const VerificationMeta('timingMetadataReference');
  @override
  late final GeneratedColumn<String> timingMetadataReference =
      GeneratedColumn<String>(
        'timing_metadata_reference',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reciterId,
    surahId,
    ayahNumber,
    remoteReference,
    localPath,
    downloadStatus,
    fileSize,
    bytesDownloaded,
    checksum,
    durationMs,
    timingMetadataReference,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioTrack> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('reciter_id')) {
      context.handle(
        _reciterIdMeta,
        reciterId.isAcceptableOrUnknown(data['reciter_id']!, _reciterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reciterIdMeta);
    }
    if (data.containsKey('surah_id')) {
      context.handle(
        _surahIdMeta,
        surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('ayah_number')) {
      context.handle(
        _ayahNumberMeta,
        ayahNumber.isAcceptableOrUnknown(data['ayah_number']!, _ayahNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahNumberMeta);
    }
    if (data.containsKey('remote_reference')) {
      context.handle(
        _remoteReferenceMeta,
        remoteReference.isAcceptableOrUnknown(
          data['remote_reference']!,
          _remoteReferenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remoteReferenceMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('download_status')) {
      context.handle(
        _downloadStatusMeta,
        downloadStatus.isAcceptableOrUnknown(
          data['download_status']!,
          _downloadStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadStatusMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('bytes_downloaded')) {
      context.handle(
        _bytesDownloadedMeta,
        bytesDownloaded.isAcceptableOrUnknown(
          data['bytes_downloaded']!,
          _bytesDownloadedMeta,
        ),
      );
    }
    if (data.containsKey('checksum')) {
      context.handle(
        _checksumMeta,
        checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('timing_metadata_reference')) {
      context.handle(
        _timingMetadataReferenceMeta,
        timingMetadataReference.isAcceptableOrUnknown(
          data['timing_metadata_reference']!,
          _timingMetadataReferenceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {reciterId, surahId, ayahNumber},
  ];
  @override
  AudioTrack map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioTrack(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      reciterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reciter_id'],
      )!,
      surahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_id'],
      )!,
      ayahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_number'],
      )!,
      remoteReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_reference'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      ),
      downloadStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}download_status'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      ),
      bytesDownloaded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes_downloaded'],
      )!,
      checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      timingMetadataReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timing_metadata_reference'],
      ),
    );
  }

  @override
  $AudioTracksTable createAlias(String alias) {
    return $AudioTracksTable(attachedDatabase, alias);
  }
}

class AudioTrack extends DataClass implements Insertable<AudioTrack> {
  final int id;
  final int reciterId;
  final int surahId;
  final int ayahNumber;
  final String remoteReference;
  final String? localPath;
  final String downloadStatus;
  final int? fileSize;
  final int bytesDownloaded;
  final String? checksum;
  final int? durationMs;
  final String? timingMetadataReference;
  const AudioTrack({
    required this.id,
    required this.reciterId,
    required this.surahId,
    required this.ayahNumber,
    required this.remoteReference,
    this.localPath,
    required this.downloadStatus,
    this.fileSize,
    required this.bytesDownloaded,
    this.checksum,
    this.durationMs,
    this.timingMetadataReference,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['reciter_id'] = Variable<int>(reciterId);
    map['surah_id'] = Variable<int>(surahId);
    map['ayah_number'] = Variable<int>(ayahNumber);
    map['remote_reference'] = Variable<String>(remoteReference);
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    map['download_status'] = Variable<String>(downloadStatus);
    if (!nullToAbsent || fileSize != null) {
      map['file_size'] = Variable<int>(fileSize);
    }
    map['bytes_downloaded'] = Variable<int>(bytesDownloaded);
    if (!nullToAbsent || checksum != null) {
      map['checksum'] = Variable<String>(checksum);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || timingMetadataReference != null) {
      map['timing_metadata_reference'] = Variable<String>(
        timingMetadataReference,
      );
    }
    return map;
  }

  AudioTracksCompanion toCompanion(bool nullToAbsent) {
    return AudioTracksCompanion(
      id: Value(id),
      reciterId: Value(reciterId),
      surahId: Value(surahId),
      ayahNumber: Value(ayahNumber),
      remoteReference: Value(remoteReference),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      downloadStatus: Value(downloadStatus),
      fileSize: fileSize == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSize),
      bytesDownloaded: Value(bytesDownloaded),
      checksum: checksum == null && nullToAbsent
          ? const Value.absent()
          : Value(checksum),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      timingMetadataReference: timingMetadataReference == null && nullToAbsent
          ? const Value.absent()
          : Value(timingMetadataReference),
    );
  }

  factory AudioTrack.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioTrack(
      id: serializer.fromJson<int>(json['id']),
      reciterId: serializer.fromJson<int>(json['reciterId']),
      surahId: serializer.fromJson<int>(json['surahId']),
      ayahNumber: serializer.fromJson<int>(json['ayahNumber']),
      remoteReference: serializer.fromJson<String>(json['remoteReference']),
      localPath: serializer.fromJson<String?>(json['localPath']),
      downloadStatus: serializer.fromJson<String>(json['downloadStatus']),
      fileSize: serializer.fromJson<int?>(json['fileSize']),
      bytesDownloaded: serializer.fromJson<int>(json['bytesDownloaded']),
      checksum: serializer.fromJson<String?>(json['checksum']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      timingMetadataReference: serializer.fromJson<String?>(
        json['timingMetadataReference'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'reciterId': serializer.toJson<int>(reciterId),
      'surahId': serializer.toJson<int>(surahId),
      'ayahNumber': serializer.toJson<int>(ayahNumber),
      'remoteReference': serializer.toJson<String>(remoteReference),
      'localPath': serializer.toJson<String?>(localPath),
      'downloadStatus': serializer.toJson<String>(downloadStatus),
      'fileSize': serializer.toJson<int?>(fileSize),
      'bytesDownloaded': serializer.toJson<int>(bytesDownloaded),
      'checksum': serializer.toJson<String?>(checksum),
      'durationMs': serializer.toJson<int?>(durationMs),
      'timingMetadataReference': serializer.toJson<String?>(
        timingMetadataReference,
      ),
    };
  }

  AudioTrack copyWith({
    int? id,
    int? reciterId,
    int? surahId,
    int? ayahNumber,
    String? remoteReference,
    Value<String?> localPath = const Value.absent(),
    String? downloadStatus,
    Value<int?> fileSize = const Value.absent(),
    int? bytesDownloaded,
    Value<String?> checksum = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<String?> timingMetadataReference = const Value.absent(),
  }) => AudioTrack(
    id: id ?? this.id,
    reciterId: reciterId ?? this.reciterId,
    surahId: surahId ?? this.surahId,
    ayahNumber: ayahNumber ?? this.ayahNumber,
    remoteReference: remoteReference ?? this.remoteReference,
    localPath: localPath.present ? localPath.value : this.localPath,
    downloadStatus: downloadStatus ?? this.downloadStatus,
    fileSize: fileSize.present ? fileSize.value : this.fileSize,
    bytesDownloaded: bytesDownloaded ?? this.bytesDownloaded,
    checksum: checksum.present ? checksum.value : this.checksum,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    timingMetadataReference: timingMetadataReference.present
        ? timingMetadataReference.value
        : this.timingMetadataReference,
  );
  AudioTrack copyWithCompanion(AudioTracksCompanion data) {
    return AudioTrack(
      id: data.id.present ? data.id.value : this.id,
      reciterId: data.reciterId.present ? data.reciterId.value : this.reciterId,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      ayahNumber: data.ayahNumber.present
          ? data.ayahNumber.value
          : this.ayahNumber,
      remoteReference: data.remoteReference.present
          ? data.remoteReference.value
          : this.remoteReference,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      downloadStatus: data.downloadStatus.present
          ? data.downloadStatus.value
          : this.downloadStatus,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      bytesDownloaded: data.bytesDownloaded.present
          ? data.bytesDownloaded.value
          : this.bytesDownloaded,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      timingMetadataReference: data.timingMetadataReference.present
          ? data.timingMetadataReference.value
          : this.timingMetadataReference,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioTrack(')
          ..write('id: $id, ')
          ..write('reciterId: $reciterId, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('remoteReference: $remoteReference, ')
          ..write('localPath: $localPath, ')
          ..write('downloadStatus: $downloadStatus, ')
          ..write('fileSize: $fileSize, ')
          ..write('bytesDownloaded: $bytesDownloaded, ')
          ..write('checksum: $checksum, ')
          ..write('durationMs: $durationMs, ')
          ..write('timingMetadataReference: $timingMetadataReference')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    reciterId,
    surahId,
    ayahNumber,
    remoteReference,
    localPath,
    downloadStatus,
    fileSize,
    bytesDownloaded,
    checksum,
    durationMs,
    timingMetadataReference,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioTrack &&
          other.id == this.id &&
          other.reciterId == this.reciterId &&
          other.surahId == this.surahId &&
          other.ayahNumber == this.ayahNumber &&
          other.remoteReference == this.remoteReference &&
          other.localPath == this.localPath &&
          other.downloadStatus == this.downloadStatus &&
          other.fileSize == this.fileSize &&
          other.bytesDownloaded == this.bytesDownloaded &&
          other.checksum == this.checksum &&
          other.durationMs == this.durationMs &&
          other.timingMetadataReference == this.timingMetadataReference);
}

class AudioTracksCompanion extends UpdateCompanion<AudioTrack> {
  final Value<int> id;
  final Value<int> reciterId;
  final Value<int> surahId;
  final Value<int> ayahNumber;
  final Value<String> remoteReference;
  final Value<String?> localPath;
  final Value<String> downloadStatus;
  final Value<int?> fileSize;
  final Value<int> bytesDownloaded;
  final Value<String?> checksum;
  final Value<int?> durationMs;
  final Value<String?> timingMetadataReference;
  const AudioTracksCompanion({
    this.id = const Value.absent(),
    this.reciterId = const Value.absent(),
    this.surahId = const Value.absent(),
    this.ayahNumber = const Value.absent(),
    this.remoteReference = const Value.absent(),
    this.localPath = const Value.absent(),
    this.downloadStatus = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.bytesDownloaded = const Value.absent(),
    this.checksum = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.timingMetadataReference = const Value.absent(),
  });
  AudioTracksCompanion.insert({
    this.id = const Value.absent(),
    required int reciterId,
    required int surahId,
    required int ayahNumber,
    required String remoteReference,
    this.localPath = const Value.absent(),
    required String downloadStatus,
    this.fileSize = const Value.absent(),
    this.bytesDownloaded = const Value.absent(),
    this.checksum = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.timingMetadataReference = const Value.absent(),
  }) : reciterId = Value(reciterId),
       surahId = Value(surahId),
       ayahNumber = Value(ayahNumber),
       remoteReference = Value(remoteReference),
       downloadStatus = Value(downloadStatus);
  static Insertable<AudioTrack> custom({
    Expression<int>? id,
    Expression<int>? reciterId,
    Expression<int>? surahId,
    Expression<int>? ayahNumber,
    Expression<String>? remoteReference,
    Expression<String>? localPath,
    Expression<String>? downloadStatus,
    Expression<int>? fileSize,
    Expression<int>? bytesDownloaded,
    Expression<String>? checksum,
    Expression<int>? durationMs,
    Expression<String>? timingMetadataReference,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reciterId != null) 'reciter_id': reciterId,
      if (surahId != null) 'surah_id': surahId,
      if (ayahNumber != null) 'ayah_number': ayahNumber,
      if (remoteReference != null) 'remote_reference': remoteReference,
      if (localPath != null) 'local_path': localPath,
      if (downloadStatus != null) 'download_status': downloadStatus,
      if (fileSize != null) 'file_size': fileSize,
      if (bytesDownloaded != null) 'bytes_downloaded': bytesDownloaded,
      if (checksum != null) 'checksum': checksum,
      if (durationMs != null) 'duration_ms': durationMs,
      if (timingMetadataReference != null)
        'timing_metadata_reference': timingMetadataReference,
    });
  }

  AudioTracksCompanion copyWith({
    Value<int>? id,
    Value<int>? reciterId,
    Value<int>? surahId,
    Value<int>? ayahNumber,
    Value<String>? remoteReference,
    Value<String?>? localPath,
    Value<String>? downloadStatus,
    Value<int?>? fileSize,
    Value<int>? bytesDownloaded,
    Value<String?>? checksum,
    Value<int?>? durationMs,
    Value<String?>? timingMetadataReference,
  }) {
    return AudioTracksCompanion(
      id: id ?? this.id,
      reciterId: reciterId ?? this.reciterId,
      surahId: surahId ?? this.surahId,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      remoteReference: remoteReference ?? this.remoteReference,
      localPath: localPath ?? this.localPath,
      downloadStatus: downloadStatus ?? this.downloadStatus,
      fileSize: fileSize ?? this.fileSize,
      bytesDownloaded: bytesDownloaded ?? this.bytesDownloaded,
      checksum: checksum ?? this.checksum,
      durationMs: durationMs ?? this.durationMs,
      timingMetadataReference:
          timingMetadataReference ?? this.timingMetadataReference,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (reciterId.present) {
      map['reciter_id'] = Variable<int>(reciterId.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (ayahNumber.present) {
      map['ayah_number'] = Variable<int>(ayahNumber.value);
    }
    if (remoteReference.present) {
      map['remote_reference'] = Variable<String>(remoteReference.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (downloadStatus.present) {
      map['download_status'] = Variable<String>(downloadStatus.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (bytesDownloaded.present) {
      map['bytes_downloaded'] = Variable<int>(bytesDownloaded.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (timingMetadataReference.present) {
      map['timing_metadata_reference'] = Variable<String>(
        timingMetadataReference.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioTracksCompanion(')
          ..write('id: $id, ')
          ..write('reciterId: $reciterId, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('remoteReference: $remoteReference, ')
          ..write('localPath: $localPath, ')
          ..write('downloadStatus: $downloadStatus, ')
          ..write('fileSize: $fileSize, ')
          ..write('bytesDownloaded: $bytesDownloaded, ')
          ..write('checksum: $checksum, ')
          ..write('durationMs: $durationMs, ')
          ..write('timingMetadataReference: $timingMetadataReference')
          ..write(')'))
        .toString();
  }
}

class $ModelAssetsTable extends ModelAssets
    with TableInfo<$ModelAssetsTable, ModelAsset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelAssetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _modelNameMeta = const VerificationMeta(
    'modelName',
  );
  @override
  late final GeneratedColumn<String> modelName = GeneratedColumn<String>(
    'model_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelVersionMeta = const VerificationMeta(
    'modelVersion',
  );
  @override
  late final GeneratedColumn<String> modelVersion = GeneratedColumn<String>(
    'model_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checksumMeta = const VerificationMeta(
    'checksum',
  );
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
    'checksum',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _licenseReferenceMeta = const VerificationMeta(
    'licenseReference',
  );
  @override
  late final GeneratedColumn<String> licenseReference = GeneratedColumn<String>(
    'license_reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    modelName,
    modelVersion,
    localPath,
    checksum,
    licenseReference,
    installedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<ModelAsset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('model_name')) {
      context.handle(
        _modelNameMeta,
        modelName.isAcceptableOrUnknown(data['model_name']!, _modelNameMeta),
      );
    } else if (isInserting) {
      context.missing(_modelNameMeta);
    }
    if (data.containsKey('model_version')) {
      context.handle(
        _modelVersionMeta,
        modelVersion.isAcceptableOrUnknown(
          data['model_version']!,
          _modelVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modelVersionMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('checksum')) {
      context.handle(
        _checksumMeta,
        checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta),
      );
    } else if (isInserting) {
      context.missing(_checksumMeta);
    }
    if (data.containsKey('license_reference')) {
      context.handle(
        _licenseReferenceMeta,
        licenseReference.isAcceptableOrUnknown(
          data['license_reference']!,
          _licenseReferenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_licenseReferenceMeta);
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ModelAsset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModelAsset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      modelName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_name'],
      )!,
      modelVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_version'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum'],
      )!,
      licenseReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license_reference'],
      )!,
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  $ModelAssetsTable createAlias(String alias) {
    return $ModelAssetsTable(attachedDatabase, alias);
  }
}

class ModelAsset extends DataClass implements Insertable<ModelAsset> {
  final int id;
  final String modelName;
  final String modelVersion;
  final String localPath;
  final String checksum;
  final String licenseReference;
  final DateTime installedAt;
  const ModelAsset({
    required this.id,
    required this.modelName,
    required this.modelVersion,
    required this.localPath,
    required this.checksum,
    required this.licenseReference,
    required this.installedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['model_name'] = Variable<String>(modelName);
    map['model_version'] = Variable<String>(modelVersion);
    map['local_path'] = Variable<String>(localPath);
    map['checksum'] = Variable<String>(checksum);
    map['license_reference'] = Variable<String>(licenseReference);
    map['installed_at'] = Variable<DateTime>(installedAt);
    return map;
  }

  ModelAssetsCompanion toCompanion(bool nullToAbsent) {
    return ModelAssetsCompanion(
      id: Value(id),
      modelName: Value(modelName),
      modelVersion: Value(modelVersion),
      localPath: Value(localPath),
      checksum: Value(checksum),
      licenseReference: Value(licenseReference),
      installedAt: Value(installedAt),
    );
  }

  factory ModelAsset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModelAsset(
      id: serializer.fromJson<int>(json['id']),
      modelName: serializer.fromJson<String>(json['modelName']),
      modelVersion: serializer.fromJson<String>(json['modelVersion']),
      localPath: serializer.fromJson<String>(json['localPath']),
      checksum: serializer.fromJson<String>(json['checksum']),
      licenseReference: serializer.fromJson<String>(json['licenseReference']),
      installedAt: serializer.fromJson<DateTime>(json['installedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'modelName': serializer.toJson<String>(modelName),
      'modelVersion': serializer.toJson<String>(modelVersion),
      'localPath': serializer.toJson<String>(localPath),
      'checksum': serializer.toJson<String>(checksum),
      'licenseReference': serializer.toJson<String>(licenseReference),
      'installedAt': serializer.toJson<DateTime>(installedAt),
    };
  }

  ModelAsset copyWith({
    int? id,
    String? modelName,
    String? modelVersion,
    String? localPath,
    String? checksum,
    String? licenseReference,
    DateTime? installedAt,
  }) => ModelAsset(
    id: id ?? this.id,
    modelName: modelName ?? this.modelName,
    modelVersion: modelVersion ?? this.modelVersion,
    localPath: localPath ?? this.localPath,
    checksum: checksum ?? this.checksum,
    licenseReference: licenseReference ?? this.licenseReference,
    installedAt: installedAt ?? this.installedAt,
  );
  ModelAsset copyWithCompanion(ModelAssetsCompanion data) {
    return ModelAsset(
      id: data.id.present ? data.id.value : this.id,
      modelName: data.modelName.present ? data.modelName.value : this.modelName,
      modelVersion: data.modelVersion.present
          ? data.modelVersion.value
          : this.modelVersion,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      licenseReference: data.licenseReference.present
          ? data.licenseReference.value
          : this.licenseReference,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModelAsset(')
          ..write('id: $id, ')
          ..write('modelName: $modelName, ')
          ..write('modelVersion: $modelVersion, ')
          ..write('localPath: $localPath, ')
          ..write('checksum: $checksum, ')
          ..write('licenseReference: $licenseReference, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    modelName,
    modelVersion,
    localPath,
    checksum,
    licenseReference,
    installedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModelAsset &&
          other.id == this.id &&
          other.modelName == this.modelName &&
          other.modelVersion == this.modelVersion &&
          other.localPath == this.localPath &&
          other.checksum == this.checksum &&
          other.licenseReference == this.licenseReference &&
          other.installedAt == this.installedAt);
}

class ModelAssetsCompanion extends UpdateCompanion<ModelAsset> {
  final Value<int> id;
  final Value<String> modelName;
  final Value<String> modelVersion;
  final Value<String> localPath;
  final Value<String> checksum;
  final Value<String> licenseReference;
  final Value<DateTime> installedAt;
  const ModelAssetsCompanion({
    this.id = const Value.absent(),
    this.modelName = const Value.absent(),
    this.modelVersion = const Value.absent(),
    this.localPath = const Value.absent(),
    this.checksum = const Value.absent(),
    this.licenseReference = const Value.absent(),
    this.installedAt = const Value.absent(),
  });
  ModelAssetsCompanion.insert({
    this.id = const Value.absent(),
    required String modelName,
    required String modelVersion,
    required String localPath,
    required String checksum,
    required String licenseReference,
    required DateTime installedAt,
  }) : modelName = Value(modelName),
       modelVersion = Value(modelVersion),
       localPath = Value(localPath),
       checksum = Value(checksum),
       licenseReference = Value(licenseReference),
       installedAt = Value(installedAt);
  static Insertable<ModelAsset> custom({
    Expression<int>? id,
    Expression<String>? modelName,
    Expression<String>? modelVersion,
    Expression<String>? localPath,
    Expression<String>? checksum,
    Expression<String>? licenseReference,
    Expression<DateTime>? installedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (modelName != null) 'model_name': modelName,
      if (modelVersion != null) 'model_version': modelVersion,
      if (localPath != null) 'local_path': localPath,
      if (checksum != null) 'checksum': checksum,
      if (licenseReference != null) 'license_reference': licenseReference,
      if (installedAt != null) 'installed_at': installedAt,
    });
  }

  ModelAssetsCompanion copyWith({
    Value<int>? id,
    Value<String>? modelName,
    Value<String>? modelVersion,
    Value<String>? localPath,
    Value<String>? checksum,
    Value<String>? licenseReference,
    Value<DateTime>? installedAt,
  }) {
    return ModelAssetsCompanion(
      id: id ?? this.id,
      modelName: modelName ?? this.modelName,
      modelVersion: modelVersion ?? this.modelVersion,
      localPath: localPath ?? this.localPath,
      checksum: checksum ?? this.checksum,
      licenseReference: licenseReference ?? this.licenseReference,
      installedAt: installedAt ?? this.installedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (modelName.present) {
      map['model_name'] = Variable<String>(modelName.value);
    }
    if (modelVersion.present) {
      map['model_version'] = Variable<String>(modelVersion.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (licenseReference.present) {
      map['license_reference'] = Variable<String>(licenseReference.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelAssetsCompanion(')
          ..write('id: $id, ')
          ..write('modelName: $modelName, ')
          ..write('modelVersion: $modelVersion, ')
          ..write('localPath: $localPath, ')
          ..write('checksum: $checksum, ')
          ..write('licenseReference: $licenseReference, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SurahsTable surahs = $SurahsTable(this);
  late final $AyahsTable ayahs = $AyahsTable(this);
  late final $MushafPagesTable mushafPages = $MushafPagesTable(this);
  late final $BasmalaHeadersTable basmalaHeaders = $BasmalaHeadersTable(this);
  late final $AdhkarTable adhkar = $AdhkarTable(this);
  late final $TafsirEntriesTable tafsirEntries = $TafsirEntriesTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $ReadingProgressTable readingProgress = $ReadingProgressTable(
    this,
  );
  late final $ReadingDaysTable readingDays = $ReadingDaysTable(this);
  late final $ReadingEventsTable readingEvents = $ReadingEventsTable(this);
  late final $KhatmaPlansTable khatmaPlans = $KhatmaPlansTable(this);
  late final $KhatmaReadPagesTable khatmaReadPages = $KhatmaReadPagesTable(
    this,
  );
  late final $CompletedPagesTable completedPages = $CompletedPagesTable(this);
  late final $AchievementsTable achievements = $AchievementsTable(this);
  late final $FavoriteSurahsTable favoriteSurahs = $FavoriteSurahsTable(this);
  late final $MemorizationProgressTable memorizationProgress =
      $MemorizationProgressTable(this);
  late final $MemorizationReviewsTable memorizationReviews =
      $MemorizationReviewsTable(this);
  late final $AdhkarFavoritesTable adhkarFavorites = $AdhkarFavoritesTable(
    this,
  );
  late final $AdhkarCountersTable adhkarCounters = $AdhkarCountersTable(this);
  late final $AdhkarHistoryTable adhkarHistory = $AdhkarHistoryTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $RecitersTable reciters = $RecitersTable(this);
  late final $AudioTracksTable audioTracks = $AudioTracksTable(this);
  late final $ModelAssetsTable modelAssets = $ModelAssetsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    surahs,
    ayahs,
    mushafPages,
    basmalaHeaders,
    adhkar,
    tafsirEntries,
    bookmarks,
    readingProgress,
    readingDays,
    readingEvents,
    khatmaPlans,
    khatmaReadPages,
    completedPages,
    achievements,
    favoriteSurahs,
    memorizationProgress,
    memorizationReviews,
    adhkarFavorites,
    adhkarCounters,
    adhkarHistory,
    reminders,
    settings,
    reciters,
    audioTracks,
    modelAssets,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'khatma_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('khatma_read_pages', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SurahsTableCreateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  required String nameAr,
  required String nameTransliteration,
  required String revelationType,
  required int ayahCount,
  required String sourceVersion,
});
typedef $$SurahsTableUpdateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  Value<String> nameAr,
  Value<String> nameTransliteration,
  Value<String> revelationType,
  Value<int> ayahCount,
  Value<String> sourceVersion,
});

final class $$SurahsTableReferences
    extends BaseReferences<_$AppDatabase, $SurahsTable, Surah> {
  $$SurahsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AyahsTable, List<Ayah>> _ayahsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.ayahs,
    aliasName: 'surahs__id__ayahs__surah_id',
  );

  $$AyahsTableProcessedTableManager get ayahsRefs {
    final manager = $$AyahsTableTableManager(
      $_db,
      $_db.ayahs,
    ).filter((f) => f.surahId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ayahsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SurahsTableFilterComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableFilterComposer({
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

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTransliteration => $composableBuilder(
    column: $table.nameTransliteration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revelationType => $composableBuilder(
    column: $table.revelationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceVersion => $composableBuilder(
    column: $table.sourceVersion,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> ayahsRefs(
    Expression<bool> Function($$AyahsTableFilterComposer f) f,
  ) {
    final $$AyahsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ayahs,
      getReferencedColumn: (t) => t.surahId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AyahsTableFilterComposer(
            $db: $db,
            $table: $db.ayahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SurahsTableOrderingComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableOrderingComposer({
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

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTransliteration => $composableBuilder(
    column: $table.nameTransliteration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revelationType => $composableBuilder(
    column: $table.revelationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceVersion => $composableBuilder(
    column: $table.sourceVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SurahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<String> get nameTransliteration => $composableBuilder(
    column: $table.nameTransliteration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revelationType => $composableBuilder(
    column: $table.revelationType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ayahCount =>
      $composableBuilder(column: $table.ayahCount, builder: (column) => column);

  GeneratedColumn<String> get sourceVersion => $composableBuilder(
    column: $table.sourceVersion,
    builder: (column) => column,
  );

  Expression<T> ayahsRefs<T extends Object>(
    Expression<T> Function($$AyahsTableAnnotationComposer a) f,
  ) {
    final $$AyahsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ayahs,
      getReferencedColumn: (t) => t.surahId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AyahsTableAnnotationComposer(
            $db: $db,
            $table: $db.ayahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SurahsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SurahsTable,
          Surah,
          $$SurahsTableFilterComposer,
          $$SurahsTableOrderingComposer,
          $$SurahsTableAnnotationComposer,
          $$SurahsTableCreateCompanionBuilder,
          $$SurahsTableUpdateCompanionBuilder,
          (Surah, $$SurahsTableReferences),
          Surah,
          PrefetchHooks Function({bool ayahsRefs})
        > {
  $$SurahsTableTableManager(_$AppDatabase db, $SurahsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SurahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SurahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SurahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<String> nameTransliteration = const Value.absent(),
                Value<String> revelationType = const Value.absent(),
                Value<int> ayahCount = const Value.absent(),
                Value<String> sourceVersion = const Value.absent(),
              }) => SurahsCompanion(
                id: id,
                nameAr: nameAr,
                nameTransliteration: nameTransliteration,
                revelationType: revelationType,
                ayahCount: ayahCount,
                sourceVersion: sourceVersion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nameAr,
                required String nameTransliteration,
                required String revelationType,
                required int ayahCount,
                required String sourceVersion,
              }) => SurahsCompanion.insert(
                id: id,
                nameAr: nameAr,
                nameTransliteration: nameTransliteration,
                revelationType: revelationType,
                ayahCount: ayahCount,
                sourceVersion: sourceVersion,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SurahsTable, Surah>(table),
                  $$SurahsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ayahsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (ayahsRefs) db.ayahs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ayahsRefs)
                    await $_getPrefetchedDataByColumns<
                      Surah,
                      $SurahsTable,
                      Ayah,
                      $AyahsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SurahsTableReferences._ayahsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$SurahsTableReferences(db, table, p0).ayahsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'surah_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SurahsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SurahsTable,
      Surah,
      $$SurahsTableFilterComposer,
      $$SurahsTableOrderingComposer,
      $$SurahsTableAnnotationComposer,
      $$SurahsTableCreateCompanionBuilder,
      $$SurahsTableUpdateCompanionBuilder,
      (Surah, $$SurahsTableReferences),
      Surah,
      PrefetchHooks Function({bool ayahsRefs})
    >;
typedef $$AyahsTableCreateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  required int surahId,
  required int ayahNumber,
  required String canonicalText,
  required String searchText,
  required int juzNumber,
  required int hizbNumber,
  required int pageNumber,
  Value<int?> lineStart,
  Value<int?> lineEnd,
  required String contentHash,
});
typedef $$AyahsTableUpdateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  Value<int> surahId,
  Value<int> ayahNumber,
  Value<String> canonicalText,
  Value<String> searchText,
  Value<int> juzNumber,
  Value<int> hizbNumber,
  Value<int> pageNumber,
  Value<int?> lineStart,
  Value<int?> lineEnd,
  Value<String> contentHash,
});

final class $$AyahsTableReferences
    extends BaseReferences<_$AppDatabase, $AyahsTable, Ayah> {
  $$AyahsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SurahsTable _surahIdTable(_$AppDatabase db) =>
      db.surahs.createAlias('ayahs__surah_id__surahs__id');

  $$SurahsTableProcessedTableManager get surahId {
    final $_column = $_itemColumn<int>('surah_id')!;

    final manager = $$SurahsTableTableManager(
      $_db,
      $_db.surahs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_surahIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AyahsTableFilterComposer extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableFilterComposer({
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

  ColumnFilters<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canonicalText => $composableBuilder(
    column: $table.canonicalText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get juzNumber => $composableBuilder(
    column: $table.juzNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineStart => $composableBuilder(
    column: $table.lineStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineEnd => $composableBuilder(
    column: $table.lineEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  $$SurahsTableFilterComposer get surahId {
    final $$SurahsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableFilterComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AyahsTableOrderingComposer
    extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableOrderingComposer({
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

  ColumnOrderings<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canonicalText => $composableBuilder(
    column: $table.canonicalText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get juzNumber => $composableBuilder(
    column: $table.juzNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineStart => $composableBuilder(
    column: $table.lineStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineEnd => $composableBuilder(
    column: $table.lineEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  $$SurahsTableOrderingComposer get surahId {
    final $$SurahsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableOrderingComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AyahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get canonicalText => $composableBuilder(
    column: $table.canonicalText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get juzNumber =>
      $composableBuilder(column: $table.juzNumber, builder: (column) => column);

  GeneratedColumn<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lineStart =>
      $composableBuilder(column: $table.lineStart, builder: (column) => column);

  GeneratedColumn<int> get lineEnd =>
      $composableBuilder(column: $table.lineEnd, builder: (column) => column);

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  $$SurahsTableAnnotationComposer get surahId {
    final $$SurahsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableAnnotationComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AyahsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AyahsTable,
          Ayah,
          $$AyahsTableFilterComposer,
          $$AyahsTableOrderingComposer,
          $$AyahsTableAnnotationComposer,
          $$AyahsTableCreateCompanionBuilder,
          $$AyahsTableUpdateCompanionBuilder,
          (Ayah, $$AyahsTableReferences),
          Ayah,
          PrefetchHooks Function({bool surahId})
        > {
  $$AyahsTableTableManager(_$AppDatabase db, $AyahsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> surahId = const Value.absent(),
                Value<int> ayahNumber = const Value.absent(),
                Value<String> canonicalText = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<int> juzNumber = const Value.absent(),
                Value<int> hizbNumber = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<int?> lineStart = const Value.absent(),
                Value<int?> lineEnd = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
              }) => AyahsCompanion(
                id: id,
                surahId: surahId,
                ayahNumber: ayahNumber,
                canonicalText: canonicalText,
                searchText: searchText,
                juzNumber: juzNumber,
                hizbNumber: hizbNumber,
                pageNumber: pageNumber,
                lineStart: lineStart,
                lineEnd: lineEnd,
                contentHash: contentHash,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int surahId,
                required int ayahNumber,
                required String canonicalText,
                required String searchText,
                required int juzNumber,
                required int hizbNumber,
                required int pageNumber,
                Value<int?> lineStart = const Value.absent(),
                Value<int?> lineEnd = const Value.absent(),
                required String contentHash,
              }) => AyahsCompanion.insert(
                id: id,
                surahId: surahId,
                ayahNumber: ayahNumber,
                canonicalText: canonicalText,
                searchText: searchText,
                juzNumber: juzNumber,
                hizbNumber: hizbNumber,
                pageNumber: pageNumber,
                lineStart: lineStart,
                lineEnd: lineEnd,
                contentHash: contentHash,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AyahsTable, Ayah>(table),
                  $$AyahsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({surahId = false}) {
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
                    if (surahId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.surahId,
                        referencedTable: $$AyahsTableReferences._surahIdTable(
                          db,
                        ),
                        referencedColumn: $$AyahsTableReferences
                            ._surahIdTable(db)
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

typedef $$AyahsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AyahsTable,
      Ayah,
      $$AyahsTableFilterComposer,
      $$AyahsTableOrderingComposer,
      $$AyahsTableAnnotationComposer,
      $$AyahsTableCreateCompanionBuilder,
      $$AyahsTableUpdateCompanionBuilder,
      (Ayah, $$AyahsTableReferences),
      Ayah,
      PrefetchHooks Function({bool surahId})
    >;
typedef $$MushafPagesTableCreateCompanionBuilder =
    MushafPagesCompanion Function({
      Value<int> pageNumber,
      required int firstAyahId,
      required int lastAyahId,
      Value<String?> layoutAssetReference,
      required String editionId,
    });
typedef $$MushafPagesTableUpdateCompanionBuilder =
    MushafPagesCompanion Function({
      Value<int> pageNumber,
      Value<int> firstAyahId,
      Value<int> lastAyahId,
      Value<String?> layoutAssetReference,
      Value<String> editionId,
    });

class $$MushafPagesTableFilterComposer
    extends Composer<_$AppDatabase, $MushafPagesTable> {
  $$MushafPagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstAyahId => $composableBuilder(
    column: $table.firstAyahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastAyahId => $composableBuilder(
    column: $table.lastAyahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get layoutAssetReference => $composableBuilder(
    column: $table.layoutAssetReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editionId => $composableBuilder(
    column: $table.editionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MushafPagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MushafPagesTable> {
  $$MushafPagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstAyahId => $composableBuilder(
    column: $table.firstAyahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastAyahId => $composableBuilder(
    column: $table.lastAyahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get layoutAssetReference => $composableBuilder(
    column: $table.layoutAssetReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editionId => $composableBuilder(
    column: $table.editionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MushafPagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MushafPagesTable> {
  $$MushafPagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstAyahId => $composableBuilder(
    column: $table.firstAyahId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastAyahId => $composableBuilder(
    column: $table.lastAyahId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get layoutAssetReference => $composableBuilder(
    column: $table.layoutAssetReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get editionId =>
      $composableBuilder(column: $table.editionId, builder: (column) => column);
}

class $$MushafPagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MushafPagesTable,
          MushafPage,
          $$MushafPagesTableFilterComposer,
          $$MushafPagesTableOrderingComposer,
          $$MushafPagesTableAnnotationComposer,
          $$MushafPagesTableCreateCompanionBuilder,
          $$MushafPagesTableUpdateCompanionBuilder,
          (
            MushafPage,
            BaseReferences<_$AppDatabase, $MushafPagesTable, MushafPage>,
          ),
          MushafPage,
          PrefetchHooks Function()
        > {
  $$MushafPagesTableTableManager(_$AppDatabase db, $MushafPagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MushafPagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MushafPagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MushafPagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> pageNumber = const Value.absent(),
                Value<int> firstAyahId = const Value.absent(),
                Value<int> lastAyahId = const Value.absent(),
                Value<String?> layoutAssetReference = const Value.absent(),
                Value<String> editionId = const Value.absent(),
              }) => MushafPagesCompanion(
                pageNumber: pageNumber,
                firstAyahId: firstAyahId,
                lastAyahId: lastAyahId,
                layoutAssetReference: layoutAssetReference,
                editionId: editionId,
              ),
          createCompanionCallback:
              ({
                Value<int> pageNumber = const Value.absent(),
                required int firstAyahId,
                required int lastAyahId,
                Value<String?> layoutAssetReference = const Value.absent(),
                required String editionId,
              }) => MushafPagesCompanion.insert(
                pageNumber: pageNumber,
                firstAyahId: firstAyahId,
                lastAyahId: lastAyahId,
                layoutAssetReference: layoutAssetReference,
                editionId: editionId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MushafPagesTable, MushafPage>(table),
                  BaseReferences<_$AppDatabase, $MushafPagesTable, MushafPage>(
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

typedef $$MushafPagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MushafPagesTable,
      MushafPage,
      $$MushafPagesTableFilterComposer,
      $$MushafPagesTableOrderingComposer,
      $$MushafPagesTableAnnotationComposer,
      $$MushafPagesTableCreateCompanionBuilder,
      $$MushafPagesTableUpdateCompanionBuilder,
      (
        MushafPage,
        BaseReferences<_$AppDatabase, $MushafPagesTable, MushafPage>,
      ),
      MushafPage,
      PrefetchHooks Function()
    >;
typedef $$BasmalaHeadersTableCreateCompanionBuilder =
    BasmalaHeadersCompanion Function({
      Value<int> surahId,
      required String headerText,
      required String sourceVersion,
      required String contentHash,
    });
typedef $$BasmalaHeadersTableUpdateCompanionBuilder =
    BasmalaHeadersCompanion Function({
      Value<int> surahId,
      Value<String> headerText,
      Value<String> sourceVersion,
      Value<String> contentHash,
    });

class $$BasmalaHeadersTableFilterComposer
    extends Composer<_$AppDatabase, $BasmalaHeadersTable> {
  $$BasmalaHeadersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headerText => $composableBuilder(
    column: $table.headerText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceVersion => $composableBuilder(
    column: $table.sourceVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BasmalaHeadersTableOrderingComposer
    extends Composer<_$AppDatabase, $BasmalaHeadersTable> {
  $$BasmalaHeadersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headerText => $composableBuilder(
    column: $table.headerText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceVersion => $composableBuilder(
    column: $table.sourceVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BasmalaHeadersTableAnnotationComposer
    extends Composer<_$AppDatabase, $BasmalaHeadersTable> {
  $$BasmalaHeadersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get surahId =>
      $composableBuilder(column: $table.surahId, builder: (column) => column);

  GeneratedColumn<String> get headerText => $composableBuilder(
    column: $table.headerText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceVersion => $composableBuilder(
    column: $table.sourceVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );
}

class $$BasmalaHeadersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BasmalaHeadersTable,
          BasmalaHeader,
          $$BasmalaHeadersTableFilterComposer,
          $$BasmalaHeadersTableOrderingComposer,
          $$BasmalaHeadersTableAnnotationComposer,
          $$BasmalaHeadersTableCreateCompanionBuilder,
          $$BasmalaHeadersTableUpdateCompanionBuilder,
          (
            BasmalaHeader,
            BaseReferences<_$AppDatabase, $BasmalaHeadersTable, BasmalaHeader>,
          ),
          BasmalaHeader,
          PrefetchHooks Function()
        > {
  $$BasmalaHeadersTableTableManager(
    _$AppDatabase db,
    $BasmalaHeadersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BasmalaHeadersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BasmalaHeadersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BasmalaHeadersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> surahId = const Value.absent(),
                Value<String> headerText = const Value.absent(),
                Value<String> sourceVersion = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
              }) => BasmalaHeadersCompanion(
                surahId: surahId,
                headerText: headerText,
                sourceVersion: sourceVersion,
                contentHash: contentHash,
              ),
          createCompanionCallback:
              ({
                Value<int> surahId = const Value.absent(),
                required String headerText,
                required String sourceVersion,
                required String contentHash,
              }) => BasmalaHeadersCompanion.insert(
                surahId: surahId,
                headerText: headerText,
                sourceVersion: sourceVersion,
                contentHash: contentHash,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BasmalaHeadersTable, BasmalaHeader>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BasmalaHeadersTable,
                    BasmalaHeader
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BasmalaHeadersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BasmalaHeadersTable,
      BasmalaHeader,
      $$BasmalaHeadersTableFilterComposer,
      $$BasmalaHeadersTableOrderingComposer,
      $$BasmalaHeadersTableAnnotationComposer,
      $$BasmalaHeadersTableCreateCompanionBuilder,
      $$BasmalaHeadersTableUpdateCompanionBuilder,
      (
        BasmalaHeader,
        BaseReferences<_$AppDatabase, $BasmalaHeadersTable, BasmalaHeader>,
      ),
      BasmalaHeader,
      PrefetchHooks Function()
    >;
typedef $$AdhkarTableCreateCompanionBuilder = AdhkarCompanion Function({
  Value<int> id,
  required String category,
  Value<String?> arabicText,
  Value<String?> translation,
  required String sourceReference,
  required String contentVersion,
  required int repeatCount,
  required int sortOrder,
  Value<int?> startAyahId,
  Value<int?> endAyahId,
  Value<String> itemType,
});
typedef $$AdhkarTableUpdateCompanionBuilder = AdhkarCompanion Function({
  Value<int> id,
  Value<String> category,
  Value<String?> arabicText,
  Value<String?> translation,
  Value<String> sourceReference,
  Value<String> contentVersion,
  Value<int> repeatCount,
  Value<int> sortOrder,
  Value<int?> startAyahId,
  Value<int?> endAyahId,
  Value<String> itemType,
});

class $$AdhkarTableFilterComposer
    extends Composer<_$AppDatabase, $AdhkarTable> {
  $$AdhkarTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arabicText => $composableBuilder(
    column: $table.arabicText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceReference => $composableBuilder(
    column: $table.sourceReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startAyahId => $composableBuilder(
    column: $table.startAyahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAyahId => $composableBuilder(
    column: $table.endAyahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AdhkarTableOrderingComposer
    extends Composer<_$AppDatabase, $AdhkarTable> {
  $$AdhkarTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arabicText => $composableBuilder(
    column: $table.arabicText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceReference => $composableBuilder(
    column: $table.sourceReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startAyahId => $composableBuilder(
    column: $table.startAyahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAyahId => $composableBuilder(
    column: $table.endAyahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AdhkarTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdhkarTable> {
  $$AdhkarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get arabicText => $composableBuilder(
    column: $table.arabicText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceReference => $composableBuilder(
    column: $table.sourceReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get startAyahId => $composableBuilder(
    column: $table.startAyahId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endAyahId =>
      $composableBuilder(column: $table.endAyahId, builder: (column) => column);

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);
}

class $$AdhkarTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdhkarTable,
          AdhkarData,
          $$AdhkarTableFilterComposer,
          $$AdhkarTableOrderingComposer,
          $$AdhkarTableAnnotationComposer,
          $$AdhkarTableCreateCompanionBuilder,
          $$AdhkarTableUpdateCompanionBuilder,
          (AdhkarData, BaseReferences<_$AppDatabase, $AdhkarTable, AdhkarData>),
          AdhkarData,
          PrefetchHooks Function()
        > {
  $$AdhkarTableTableManager(_$AppDatabase db, $AdhkarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdhkarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdhkarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdhkarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> arabicText = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                Value<String> sourceReference = const Value.absent(),
                Value<String> contentVersion = const Value.absent(),
                Value<int> repeatCount = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int?> startAyahId = const Value.absent(),
                Value<int?> endAyahId = const Value.absent(),
                Value<String> itemType = const Value.absent(),
              }) => AdhkarCompanion(
                id: id,
                category: category,
                arabicText: arabicText,
                translation: translation,
                sourceReference: sourceReference,
                contentVersion: contentVersion,
                repeatCount: repeatCount,
                sortOrder: sortOrder,
                startAyahId: startAyahId,
                endAyahId: endAyahId,
                itemType: itemType,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String category,
                Value<String?> arabicText = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                required String sourceReference,
                required String contentVersion,
                required int repeatCount,
                required int sortOrder,
                Value<int?> startAyahId = const Value.absent(),
                Value<int?> endAyahId = const Value.absent(),
                Value<String> itemType = const Value.absent(),
              }) => AdhkarCompanion.insert(
                id: id,
                category: category,
                arabicText: arabicText,
                translation: translation,
                sourceReference: sourceReference,
                contentVersion: contentVersion,
                repeatCount: repeatCount,
                sortOrder: sortOrder,
                startAyahId: startAyahId,
                endAyahId: endAyahId,
                itemType: itemType,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdhkarTable, AdhkarData>(table),
                  BaseReferences<_$AppDatabase, $AdhkarTable, AdhkarData>(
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

typedef $$AdhkarTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdhkarTable,
      AdhkarData,
      $$AdhkarTableFilterComposer,
      $$AdhkarTableOrderingComposer,
      $$AdhkarTableAnnotationComposer,
      $$AdhkarTableCreateCompanionBuilder,
      $$AdhkarTableUpdateCompanionBuilder,
      (AdhkarData, BaseReferences<_$AppDatabase, $AdhkarTable, AdhkarData>),
      AdhkarData,
      PrefetchHooks Function()
    >;
typedef $$TafsirEntriesTableCreateCompanionBuilder =
    TafsirEntriesCompanion Function({
      Value<int> id,
      required int ayahId,
      required String sourceId,
      required String body,
      required String contentVersion,
    });
typedef $$TafsirEntriesTableUpdateCompanionBuilder =
    TafsirEntriesCompanion Function({
      Value<int> id,
      Value<int> ayahId,
      Value<String> sourceId,
      Value<String> body,
      Value<String> contentVersion,
    });

class $$TafsirEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $TafsirEntriesTable> {
  $$TafsirEntriesTableFilterComposer({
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

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TafsirEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $TafsirEntriesTable> {
  $$TafsirEntriesTableOrderingComposer({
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

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TafsirEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TafsirEntriesTable> {
  $$TafsirEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => column,
  );
}

class $$TafsirEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TafsirEntriesTable,
          TafsirEntry,
          $$TafsirEntriesTableFilterComposer,
          $$TafsirEntriesTableOrderingComposer,
          $$TafsirEntriesTableAnnotationComposer,
          $$TafsirEntriesTableCreateCompanionBuilder,
          $$TafsirEntriesTableUpdateCompanionBuilder,
          (
            TafsirEntry,
            BaseReferences<_$AppDatabase, $TafsirEntriesTable, TafsirEntry>,
          ),
          TafsirEntry,
          PrefetchHooks Function()
        > {
  $$TafsirEntriesTableTableManager(_$AppDatabase db, $TafsirEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TafsirEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TafsirEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TafsirEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> contentVersion = const Value.absent(),
              }) => TafsirEntriesCompanion(
                id: id,
                ayahId: ayahId,
                sourceId: sourceId,
                body: body,
                contentVersion: contentVersion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ayahId,
                required String sourceId,
                required String body,
                required String contentVersion,
              }) => TafsirEntriesCompanion.insert(
                id: id,
                ayahId: ayahId,
                sourceId: sourceId,
                body: body,
                contentVersion: contentVersion,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TafsirEntriesTable, TafsirEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TafsirEntriesTable,
                    TafsirEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TafsirEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TafsirEntriesTable,
      TafsirEntry,
      $$TafsirEntriesTableFilterComposer,
      $$TafsirEntriesTableOrderingComposer,
      $$TafsirEntriesTableAnnotationComposer,
      $$TafsirEntriesTableCreateCompanionBuilder,
      $$TafsirEntriesTableUpdateCompanionBuilder,
      (
        TafsirEntry,
        BaseReferences<_$AppDatabase, $TafsirEntriesTable, TafsirEntry>,
      ),
      TafsirEntry,
      PrefetchHooks Function()
    >;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  required int ayahId,
  required DateTime createdAt,
  Value<String?> label,
  Value<String?> note,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<int> ayahId,
  Value<DateTime> createdAt,
  Value<String?> label,
  Value<String?> note,
});

class $$BookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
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

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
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

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Bookmark, BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>),
          Bookmark,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                ayahId: ayahId,
                createdAt: createdAt,
                label: label,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ayahId,
                required DateTime createdAt,
                Value<String?> label = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => BookmarksCompanion.insert(
                id: id,
                ayahId: ayahId,
                createdAt: createdAt,
                label: label,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, Bookmark>(table),
                  BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>(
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

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>),
      Bookmark,
      PrefetchHooks Function()
    >;
typedef $$ReadingProgressTableCreateCompanionBuilder =
    ReadingProgressCompanion Function({
      Value<int> id,
      Value<int?> lastAyahId,
      Value<int?> lastPageNumber,
      required DateTime updatedAt,
    });
typedef $$ReadingProgressTableUpdateCompanionBuilder =
    ReadingProgressCompanion Function({
      Value<int> id,
      Value<int?> lastAyahId,
      Value<int?> lastPageNumber,
      Value<DateTime> updatedAt,
    });

class $$ReadingProgressTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableFilterComposer({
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

  ColumnFilters<int> get lastAyahId => $composableBuilder(
    column: $table.lastAyahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPageNumber => $composableBuilder(
    column: $table.lastPageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableOrderingComposer({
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

  ColumnOrderings<int> get lastAyahId => $composableBuilder(
    column: $table.lastAyahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPageNumber => $composableBuilder(
    column: $table.lastPageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lastAyahId => $composableBuilder(
    column: $table.lastAyahId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPageNumber => $composableBuilder(
    column: $table.lastPageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReadingProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingProgressTable,
          ReadingProgressData,
          $$ReadingProgressTableFilterComposer,
          $$ReadingProgressTableOrderingComposer,
          $$ReadingProgressTableAnnotationComposer,
          $$ReadingProgressTableCreateCompanionBuilder,
          $$ReadingProgressTableUpdateCompanionBuilder,
          (
            ReadingProgressData,
            BaseReferences<
              _$AppDatabase,
              $ReadingProgressTable,
              ReadingProgressData
            >,
          ),
          ReadingProgressData,
          PrefetchHooks Function()
        > {
  $$ReadingProgressTableTableManager(
    _$AppDatabase db,
    $ReadingProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> lastAyahId = const Value.absent(),
                Value<int?> lastPageNumber = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ReadingProgressCompanion(
                id: id,
                lastAyahId: lastAyahId,
                lastPageNumber: lastPageNumber,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> lastAyahId = const Value.absent(),
                Value<int?> lastPageNumber = const Value.absent(),
                required DateTime updatedAt,
              }) => ReadingProgressCompanion.insert(
                id: id,
                lastAyahId: lastAyahId,
                lastPageNumber: lastPageNumber,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingProgressTable, ReadingProgressData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ReadingProgressTable,
                    ReadingProgressData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingProgressTable,
      ReadingProgressData,
      $$ReadingProgressTableFilterComposer,
      $$ReadingProgressTableOrderingComposer,
      $$ReadingProgressTableAnnotationComposer,
      $$ReadingProgressTableCreateCompanionBuilder,
      $$ReadingProgressTableUpdateCompanionBuilder,
      (
        ReadingProgressData,
        BaseReferences<
          _$AppDatabase,
          $ReadingProgressTable,
          ReadingProgressData
        >,
      ),
      ReadingProgressData,
      PrefetchHooks Function()
    >;
typedef $$ReadingDaysTableCreateCompanionBuilder =
    ReadingDaysCompanion Function({
      required String localDate,
      Value<int> pagesRead,
      Value<int> ayahsRead,
      Value<int> secondsRead,
      Value<String> wirdUnit,
      Value<int> wirdTargetValue,
      Value<bool> wirdCompleted,
      Value<int> rowid,
    });
typedef $$ReadingDaysTableUpdateCompanionBuilder =
    ReadingDaysCompanion Function({
      Value<String> localDate,
      Value<int> pagesRead,
      Value<int> ayahsRead,
      Value<int> secondsRead,
      Value<String> wirdUnit,
      Value<int> wirdTargetValue,
      Value<bool> wirdCompleted,
      Value<int> rowid,
    });

class $$ReadingDaysTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingDaysTable> {
  $$ReadingDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pagesRead => $composableBuilder(
    column: $table.pagesRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahsRead => $composableBuilder(
    column: $table.ayahsRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secondsRead => $composableBuilder(
    column: $table.secondsRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wirdUnit => $composableBuilder(
    column: $table.wirdUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wirdTargetValue => $composableBuilder(
    column: $table.wirdTargetValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wirdCompleted => $composableBuilder(
    column: $table.wirdCompleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingDaysTable> {
  $$ReadingDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pagesRead => $composableBuilder(
    column: $table.pagesRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahsRead => $composableBuilder(
    column: $table.ayahsRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secondsRead => $composableBuilder(
    column: $table.secondsRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wirdUnit => $composableBuilder(
    column: $table.wirdUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wirdTargetValue => $composableBuilder(
    column: $table.wirdTargetValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wirdCompleted => $composableBuilder(
    column: $table.wirdCompleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingDaysTable> {
  $$ReadingDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get pagesRead =>
      $composableBuilder(column: $table.pagesRead, builder: (column) => column);

  GeneratedColumn<int> get ayahsRead =>
      $composableBuilder(column: $table.ayahsRead, builder: (column) => column);

  GeneratedColumn<int> get secondsRead => $composableBuilder(
    column: $table.secondsRead,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wirdUnit =>
      $composableBuilder(column: $table.wirdUnit, builder: (column) => column);

  GeneratedColumn<int> get wirdTargetValue => $composableBuilder(
    column: $table.wirdTargetValue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wirdCompleted => $composableBuilder(
    column: $table.wirdCompleted,
    builder: (column) => column,
  );
}

class $$ReadingDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingDaysTable,
          ReadingDay,
          $$ReadingDaysTableFilterComposer,
          $$ReadingDaysTableOrderingComposer,
          $$ReadingDaysTableAnnotationComposer,
          $$ReadingDaysTableCreateCompanionBuilder,
          $$ReadingDaysTableUpdateCompanionBuilder,
          (
            ReadingDay,
            BaseReferences<_$AppDatabase, $ReadingDaysTable, ReadingDay>,
          ),
          ReadingDay,
          PrefetchHooks Function()
        > {
  $$ReadingDaysTableTableManager(_$AppDatabase db, $ReadingDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> localDate = const Value.absent(),
                Value<int> pagesRead = const Value.absent(),
                Value<int> ayahsRead = const Value.absent(),
                Value<int> secondsRead = const Value.absent(),
                Value<String> wirdUnit = const Value.absent(),
                Value<int> wirdTargetValue = const Value.absent(),
                Value<bool> wirdCompleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingDaysCompanion(
                localDate: localDate,
                pagesRead: pagesRead,
                ayahsRead: ayahsRead,
                secondsRead: secondsRead,
                wirdUnit: wirdUnit,
                wirdTargetValue: wirdTargetValue,
                wirdCompleted: wirdCompleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String localDate,
                Value<int> pagesRead = const Value.absent(),
                Value<int> ayahsRead = const Value.absent(),
                Value<int> secondsRead = const Value.absent(),
                Value<String> wirdUnit = const Value.absent(),
                Value<int> wirdTargetValue = const Value.absent(),
                Value<bool> wirdCompleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingDaysCompanion.insert(
                localDate: localDate,
                pagesRead: pagesRead,
                ayahsRead: ayahsRead,
                secondsRead: secondsRead,
                wirdUnit: wirdUnit,
                wirdTargetValue: wirdTargetValue,
                wirdCompleted: wirdCompleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingDaysTable, ReadingDay>(table),
                  BaseReferences<_$AppDatabase, $ReadingDaysTable, ReadingDay>(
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

typedef $$ReadingDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingDaysTable,
      ReadingDay,
      $$ReadingDaysTableFilterComposer,
      $$ReadingDaysTableOrderingComposer,
      $$ReadingDaysTableAnnotationComposer,
      $$ReadingDaysTableCreateCompanionBuilder,
      $$ReadingDaysTableUpdateCompanionBuilder,
      (
        ReadingDay,
        BaseReferences<_$AppDatabase, $ReadingDaysTable, ReadingDay>,
      ),
      ReadingDay,
      PrefetchHooks Function()
    >;
typedef $$ReadingEventsTableCreateCompanionBuilder =
    ReadingEventsCompanion Function({
      Value<int> id,
      Value<int?> ayahId,
      required int pageNumber,
      required String localDate,
      required DateTime recordedAt,
    });
typedef $$ReadingEventsTableUpdateCompanionBuilder =
    ReadingEventsCompanion Function({
      Value<int> id,
      Value<int?> ayahId,
      Value<int> pageNumber,
      Value<String> localDate,
      Value<DateTime> recordedAt,
    });

class $$ReadingEventsTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingEventsTable> {
  $$ReadingEventsTableFilterComposer({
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

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingEventsTable> {
  $$ReadingEventsTableOrderingComposer({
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

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingEventsTable> {
  $$ReadingEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );
}

class $$ReadingEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingEventsTable,
          ReadingEvent,
          $$ReadingEventsTableFilterComposer,
          $$ReadingEventsTableOrderingComposer,
          $$ReadingEventsTableAnnotationComposer,
          $$ReadingEventsTableCreateCompanionBuilder,
          $$ReadingEventsTableUpdateCompanionBuilder,
          (
            ReadingEvent,
            BaseReferences<_$AppDatabase, $ReadingEventsTable, ReadingEvent>,
          ),
          ReadingEvent,
          PrefetchHooks Function()
        > {
  $$ReadingEventsTableTableManager(_$AppDatabase db, $ReadingEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> ayahId = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
              }) => ReadingEventsCompanion(
                id: id,
                ayahId: ayahId,
                pageNumber: pageNumber,
                localDate: localDate,
                recordedAt: recordedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> ayahId = const Value.absent(),
                required int pageNumber,
                required String localDate,
                required DateTime recordedAt,
              }) => ReadingEventsCompanion.insert(
                id: id,
                ayahId: ayahId,
                pageNumber: pageNumber,
                localDate: localDate,
                recordedAt: recordedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingEventsTable, ReadingEvent>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReadingEventsTable,
                    ReadingEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingEventsTable,
      ReadingEvent,
      $$ReadingEventsTableFilterComposer,
      $$ReadingEventsTableOrderingComposer,
      $$ReadingEventsTableAnnotationComposer,
      $$ReadingEventsTableCreateCompanionBuilder,
      $$ReadingEventsTableUpdateCompanionBuilder,
      (
        ReadingEvent,
        BaseReferences<_$AppDatabase, $ReadingEventsTable, ReadingEvent>,
      ),
      ReadingEvent,
      PrefetchHooks Function()
    >;
typedef $$KhatmaPlansTableCreateCompanionBuilder =
    KhatmaPlansCompanion Function({
      Value<int> id,
      required String startedOn,
      required int startPage,
      Value<int?> targetDays,
      required double pagesPerDay,
      required String status,
      Value<String?> completedOn,
      Value<String?> pausedOn,
      Value<int> pausedDaysTotal,
    });
typedef $$KhatmaPlansTableUpdateCompanionBuilder =
    KhatmaPlansCompanion Function({
      Value<int> id,
      Value<String> startedOn,
      Value<int> startPage,
      Value<int?> targetDays,
      Value<double> pagesPerDay,
      Value<String> status,
      Value<String?> completedOn,
      Value<String?> pausedOn,
      Value<int> pausedDaysTotal,
    });

final class $$KhatmaPlansTableReferences
    extends BaseReferences<_$AppDatabase, $KhatmaPlansTable, KhatmaPlan> {
  $$KhatmaPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$KhatmaReadPagesTable, List<KhatmaReadPage>>
  _khatmaReadPagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.khatmaReadPages,
    aliasName: 'khatma_plans__id__khatma_read_pages__khatma_id',
  );

  $$KhatmaReadPagesTableProcessedTableManager get khatmaReadPagesRefs {
    final manager = $$KhatmaReadPagesTableTableManager(
      $_db,
      $_db.khatmaReadPages,
    ).filter((f) => f.khatmaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _khatmaReadPagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$KhatmaPlansTableFilterComposer
    extends Composer<_$AppDatabase, $KhatmaPlansTable> {
  $$KhatmaPlansTableFilterComposer({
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

  ColumnFilters<String> get startedOn => $composableBuilder(
    column: $table.startedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startPage => $composableBuilder(
    column: $table.startPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetDays => $composableBuilder(
    column: $table.targetDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pagesPerDay => $composableBuilder(
    column: $table.pagesPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedOn => $composableBuilder(
    column: $table.completedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pausedOn => $composableBuilder(
    column: $table.pausedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedDaysTotal => $composableBuilder(
    column: $table.pausedDaysTotal,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> khatmaReadPagesRefs(
    Expression<bool> Function($$KhatmaReadPagesTableFilterComposer f) f,
  ) {
    final $$KhatmaReadPagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.khatmaReadPages,
      getReferencedColumn: (t) => t.khatmaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KhatmaReadPagesTableFilterComposer(
            $db: $db,
            $table: $db.khatmaReadPages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KhatmaPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $KhatmaPlansTable> {
  $$KhatmaPlansTableOrderingComposer({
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

  ColumnOrderings<String> get startedOn => $composableBuilder(
    column: $table.startedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startPage => $composableBuilder(
    column: $table.startPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetDays => $composableBuilder(
    column: $table.targetDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pagesPerDay => $composableBuilder(
    column: $table.pagesPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedOn => $composableBuilder(
    column: $table.completedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pausedOn => $composableBuilder(
    column: $table.pausedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedDaysTotal => $composableBuilder(
    column: $table.pausedDaysTotal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KhatmaPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $KhatmaPlansTable> {
  $$KhatmaPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get startedOn =>
      $composableBuilder(column: $table.startedOn, builder: (column) => column);

  GeneratedColumn<int> get startPage =>
      $composableBuilder(column: $table.startPage, builder: (column) => column);

  GeneratedColumn<int> get targetDays => $composableBuilder(
    column: $table.targetDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pagesPerDay => $composableBuilder(
    column: $table.pagesPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get completedOn => $composableBuilder(
    column: $table.completedOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pausedOn =>
      $composableBuilder(column: $table.pausedOn, builder: (column) => column);

  GeneratedColumn<int> get pausedDaysTotal => $composableBuilder(
    column: $table.pausedDaysTotal,
    builder: (column) => column,
  );

  Expression<T> khatmaReadPagesRefs<T extends Object>(
    Expression<T> Function($$KhatmaReadPagesTableAnnotationComposer a) f,
  ) {
    final $$KhatmaReadPagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.khatmaReadPages,
      getReferencedColumn: (t) => t.khatmaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KhatmaReadPagesTableAnnotationComposer(
            $db: $db,
            $table: $db.khatmaReadPages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KhatmaPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KhatmaPlansTable,
          KhatmaPlan,
          $$KhatmaPlansTableFilterComposer,
          $$KhatmaPlansTableOrderingComposer,
          $$KhatmaPlansTableAnnotationComposer,
          $$KhatmaPlansTableCreateCompanionBuilder,
          $$KhatmaPlansTableUpdateCompanionBuilder,
          (KhatmaPlan, $$KhatmaPlansTableReferences),
          KhatmaPlan,
          PrefetchHooks Function({bool khatmaReadPagesRefs})
        > {
  $$KhatmaPlansTableTableManager(_$AppDatabase db, $KhatmaPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatmaPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatmaPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatmaPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> startedOn = const Value.absent(),
                Value<int> startPage = const Value.absent(),
                Value<int?> targetDays = const Value.absent(),
                Value<double> pagesPerDay = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> completedOn = const Value.absent(),
                Value<String?> pausedOn = const Value.absent(),
                Value<int> pausedDaysTotal = const Value.absent(),
              }) => KhatmaPlansCompanion(
                id: id,
                startedOn: startedOn,
                startPage: startPage,
                targetDays: targetDays,
                pagesPerDay: pagesPerDay,
                status: status,
                completedOn: completedOn,
                pausedOn: pausedOn,
                pausedDaysTotal: pausedDaysTotal,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String startedOn,
                required int startPage,
                Value<int?> targetDays = const Value.absent(),
                required double pagesPerDay,
                required String status,
                Value<String?> completedOn = const Value.absent(),
                Value<String?> pausedOn = const Value.absent(),
                Value<int> pausedDaysTotal = const Value.absent(),
              }) => KhatmaPlansCompanion.insert(
                id: id,
                startedOn: startedOn,
                startPage: startPage,
                targetDays: targetDays,
                pagesPerDay: pagesPerDay,
                status: status,
                completedOn: completedOn,
                pausedOn: pausedOn,
                pausedDaysTotal: pausedDaysTotal,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KhatmaPlansTable, KhatmaPlan>(table),
                  $$KhatmaPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({khatmaReadPagesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (khatmaReadPagesRefs) db.khatmaReadPages,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (khatmaReadPagesRefs)
                    await $_getPrefetchedDataByColumns<
                      KhatmaPlan,
                      $KhatmaPlansTable,
                      KhatmaReadPage,
                      $KhatmaReadPagesTable
                    >(
                      currentTable: table,
                      referencedTable: $$KhatmaPlansTableReferences
                          ._khatmaReadPagesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$KhatmaPlansTableReferences(
                            db,
                            table,
                            p0,
                          ).khatmaReadPagesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'khatma_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$KhatmaPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KhatmaPlansTable,
      KhatmaPlan,
      $$KhatmaPlansTableFilterComposer,
      $$KhatmaPlansTableOrderingComposer,
      $$KhatmaPlansTableAnnotationComposer,
      $$KhatmaPlansTableCreateCompanionBuilder,
      $$KhatmaPlansTableUpdateCompanionBuilder,
      (KhatmaPlan, $$KhatmaPlansTableReferences),
      KhatmaPlan,
      PrefetchHooks Function({bool khatmaReadPagesRefs})
    >;
typedef $$KhatmaReadPagesTableCreateCompanionBuilder =
    KhatmaReadPagesCompanion Function({
      required int khatmaId,
      required int pageNumber,
      required String firstReadOn,
      Value<int> rowid,
    });
typedef $$KhatmaReadPagesTableUpdateCompanionBuilder =
    KhatmaReadPagesCompanion Function({
      Value<int> khatmaId,
      Value<int> pageNumber,
      Value<String> firstReadOn,
      Value<int> rowid,
    });

final class $$KhatmaReadPagesTableReferences
    extends
        BaseReferences<_$AppDatabase, $KhatmaReadPagesTable, KhatmaReadPage> {
  $$KhatmaReadPagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $KhatmaPlansTable _khatmaIdTable(_$AppDatabase db) => db.khatmaPlans
      .createAlias('khatma_read_pages__khatma_id__khatma_plans__id');

  $$KhatmaPlansTableProcessedTableManager get khatmaId {
    final $_column = $_itemColumn<int>('khatma_id')!;

    final manager = $$KhatmaPlansTableTableManager(
      $_db,
      $_db.khatmaPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_khatmaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$KhatmaReadPagesTableFilterComposer
    extends Composer<_$AppDatabase, $KhatmaReadPagesTable> {
  $$KhatmaReadPagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstReadOn => $composableBuilder(
    column: $table.firstReadOn,
    builder: (column) => ColumnFilters(column),
  );

  $$KhatmaPlansTableFilterComposer get khatmaId {
    final $$KhatmaPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.khatmaId,
      referencedTable: $db.khatmaPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KhatmaPlansTableFilterComposer(
            $db: $db,
            $table: $db.khatmaPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KhatmaReadPagesTableOrderingComposer
    extends Composer<_$AppDatabase, $KhatmaReadPagesTable> {
  $$KhatmaReadPagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstReadOn => $composableBuilder(
    column: $table.firstReadOn,
    builder: (column) => ColumnOrderings(column),
  );

  $$KhatmaPlansTableOrderingComposer get khatmaId {
    final $$KhatmaPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.khatmaId,
      referencedTable: $db.khatmaPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KhatmaPlansTableOrderingComposer(
            $db: $db,
            $table: $db.khatmaPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KhatmaReadPagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $KhatmaReadPagesTable> {
  $$KhatmaReadPagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firstReadOn => $composableBuilder(
    column: $table.firstReadOn,
    builder: (column) => column,
  );

  $$KhatmaPlansTableAnnotationComposer get khatmaId {
    final $$KhatmaPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.khatmaId,
      referencedTable: $db.khatmaPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KhatmaPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.khatmaPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KhatmaReadPagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KhatmaReadPagesTable,
          KhatmaReadPage,
          $$KhatmaReadPagesTableFilterComposer,
          $$KhatmaReadPagesTableOrderingComposer,
          $$KhatmaReadPagesTableAnnotationComposer,
          $$KhatmaReadPagesTableCreateCompanionBuilder,
          $$KhatmaReadPagesTableUpdateCompanionBuilder,
          (KhatmaReadPage, $$KhatmaReadPagesTableReferences),
          KhatmaReadPage,
          PrefetchHooks Function({bool khatmaId})
        > {
  $$KhatmaReadPagesTableTableManager(
    _$AppDatabase db,
    $KhatmaReadPagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatmaReadPagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatmaReadPagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatmaReadPagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> khatmaId = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<String> firstReadOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KhatmaReadPagesCompanion(
                khatmaId: khatmaId,
                pageNumber: pageNumber,
                firstReadOn: firstReadOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int khatmaId,
                required int pageNumber,
                required String firstReadOn,
                Value<int> rowid = const Value.absent(),
              }) => KhatmaReadPagesCompanion.insert(
                khatmaId: khatmaId,
                pageNumber: pageNumber,
                firstReadOn: firstReadOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KhatmaReadPagesTable, KhatmaReadPage>(table),
                  $$KhatmaReadPagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({khatmaId = false}) {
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
                    if (khatmaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.khatmaId,
                        referencedTable: $$KhatmaReadPagesTableReferences
                            ._khatmaIdTable(db),
                        referencedColumn: $$KhatmaReadPagesTableReferences
                            ._khatmaIdTable(db)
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

typedef $$KhatmaReadPagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KhatmaReadPagesTable,
      KhatmaReadPage,
      $$KhatmaReadPagesTableFilterComposer,
      $$KhatmaReadPagesTableOrderingComposer,
      $$KhatmaReadPagesTableAnnotationComposer,
      $$KhatmaReadPagesTableCreateCompanionBuilder,
      $$KhatmaReadPagesTableUpdateCompanionBuilder,
      (KhatmaReadPage, $$KhatmaReadPagesTableReferences),
      KhatmaReadPage,
      PrefetchHooks Function({bool khatmaId})
    >;
typedef $$CompletedPagesTableCreateCompanionBuilder =
    CompletedPagesCompanion Function({
      Value<int> pageNumber,
      required String firstReadOn,
    });
typedef $$CompletedPagesTableUpdateCompanionBuilder =
    CompletedPagesCompanion Function({
      Value<int> pageNumber,
      Value<String> firstReadOn,
    });

class $$CompletedPagesTableFilterComposer
    extends Composer<_$AppDatabase, $CompletedPagesTable> {
  $$CompletedPagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstReadOn => $composableBuilder(
    column: $table.firstReadOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CompletedPagesTableOrderingComposer
    extends Composer<_$AppDatabase, $CompletedPagesTable> {
  $$CompletedPagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstReadOn => $composableBuilder(
    column: $table.firstReadOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CompletedPagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompletedPagesTable> {
  $$CompletedPagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firstReadOn => $composableBuilder(
    column: $table.firstReadOn,
    builder: (column) => column,
  );
}

class $$CompletedPagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompletedPagesTable,
          CompletedPage,
          $$CompletedPagesTableFilterComposer,
          $$CompletedPagesTableOrderingComposer,
          $$CompletedPagesTableAnnotationComposer,
          $$CompletedPagesTableCreateCompanionBuilder,
          $$CompletedPagesTableUpdateCompanionBuilder,
          (
            CompletedPage,
            BaseReferences<_$AppDatabase, $CompletedPagesTable, CompletedPage>,
          ),
          CompletedPage,
          PrefetchHooks Function()
        > {
  $$CompletedPagesTableTableManager(
    _$AppDatabase db,
    $CompletedPagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompletedPagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompletedPagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompletedPagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> pageNumber = const Value.absent(),
                Value<String> firstReadOn = const Value.absent(),
              }) => CompletedPagesCompanion(
                pageNumber: pageNumber,
                firstReadOn: firstReadOn,
              ),
          createCompanionCallback:
              ({
                Value<int> pageNumber = const Value.absent(),
                required String firstReadOn,
              }) => CompletedPagesCompanion.insert(
                pageNumber: pageNumber,
                firstReadOn: firstReadOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CompletedPagesTable, CompletedPage>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CompletedPagesTable,
                    CompletedPage
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CompletedPagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompletedPagesTable,
      CompletedPage,
      $$CompletedPagesTableFilterComposer,
      $$CompletedPagesTableOrderingComposer,
      $$CompletedPagesTableAnnotationComposer,
      $$CompletedPagesTableCreateCompanionBuilder,
      $$CompletedPagesTableUpdateCompanionBuilder,
      (
        CompletedPage,
        BaseReferences<_$AppDatabase, $CompletedPagesTable, CompletedPage>,
      ),
      CompletedPage,
      PrefetchHooks Function()
    >;
typedef $$AchievementsTableCreateCompanionBuilder =
    AchievementsCompanion Function({
      required String id,
      required DateTime unlockedAt,
      Value<int> rowid,
    });
typedef $$AchievementsTableUpdateCompanionBuilder =
    AchievementsCompanion Function({
      Value<String> id,
      Value<DateTime> unlockedAt,
      Value<int> rowid,
    });

class $$AchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableFilterComposer({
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

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );
}

class $$AchievementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementsTable,
          Achievement,
          $$AchievementsTableFilterComposer,
          $$AchievementsTableOrderingComposer,
          $$AchievementsTableAnnotationComposer,
          $$AchievementsTableCreateCompanionBuilder,
          $$AchievementsTableUpdateCompanionBuilder,
          (
            Achievement,
            BaseReferences<_$AppDatabase, $AchievementsTable, Achievement>,
          ),
          Achievement,
          PrefetchHooks Function()
        > {
  $$AchievementsTableTableManager(_$AppDatabase db, $AchievementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchievementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> unlockedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementsCompanion(
                id: id,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime unlockedAt,
                Value<int> rowid = const Value.absent(),
              }) => AchievementsCompanion.insert(
                id: id,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AchievementsTable, Achievement>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AchievementsTable,
                    Achievement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementsTable,
      Achievement,
      $$AchievementsTableFilterComposer,
      $$AchievementsTableOrderingComposer,
      $$AchievementsTableAnnotationComposer,
      $$AchievementsTableCreateCompanionBuilder,
      $$AchievementsTableUpdateCompanionBuilder,
      (
        Achievement,
        BaseReferences<_$AppDatabase, $AchievementsTable, Achievement>,
      ),
      Achievement,
      PrefetchHooks Function()
    >;
typedef $$FavoriteSurahsTableCreateCompanionBuilder =
    FavoriteSurahsCompanion Function({
      Value<int> surahId,
      required DateTime createdAt,
    });
typedef $$FavoriteSurahsTableUpdateCompanionBuilder =
    FavoriteSurahsCompanion Function({
      Value<int> surahId,
      Value<DateTime> createdAt,
    });

class $$FavoriteSurahsTableFilterComposer
    extends Composer<_$AppDatabase, $FavoriteSurahsTable> {
  $$FavoriteSurahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoriteSurahsTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoriteSurahsTable> {
  $$FavoriteSurahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoriteSurahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoriteSurahsTable> {
  $$FavoriteSurahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get surahId =>
      $composableBuilder(column: $table.surahId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FavoriteSurahsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoriteSurahsTable,
          FavoriteSurah,
          $$FavoriteSurahsTableFilterComposer,
          $$FavoriteSurahsTableOrderingComposer,
          $$FavoriteSurahsTableAnnotationComposer,
          $$FavoriteSurahsTableCreateCompanionBuilder,
          $$FavoriteSurahsTableUpdateCompanionBuilder,
          (
            FavoriteSurah,
            BaseReferences<_$AppDatabase, $FavoriteSurahsTable, FavoriteSurah>,
          ),
          FavoriteSurah,
          PrefetchHooks Function()
        > {
  $$FavoriteSurahsTableTableManager(
    _$AppDatabase db,
    $FavoriteSurahsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoriteSurahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoriteSurahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoriteSurahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> surahId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) => FavoriteSurahsCompanion(surahId: surahId, createdAt: createdAt),
          createCompanionCallback:
              ({
                Value<int> surahId = const Value.absent(),
                required DateTime createdAt,
              }) => FavoriteSurahsCompanion.insert(
                surahId: surahId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoriteSurahsTable, FavoriteSurah>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FavoriteSurahsTable,
                    FavoriteSurah
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoriteSurahsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoriteSurahsTable,
      FavoriteSurah,
      $$FavoriteSurahsTableFilterComposer,
      $$FavoriteSurahsTableOrderingComposer,
      $$FavoriteSurahsTableAnnotationComposer,
      $$FavoriteSurahsTableCreateCompanionBuilder,
      $$FavoriteSurahsTableUpdateCompanionBuilder,
      (
        FavoriteSurah,
        BaseReferences<_$AppDatabase, $FavoriteSurahsTable, FavoriteSurah>,
      ),
      FavoriteSurah,
      PrefetchHooks Function()
    >;
typedef $$MemorizationProgressTableCreateCompanionBuilder =
    MemorizationProgressCompanion Function({
      Value<int> id,
      required int startAyahId,
      required int endAyahId,
      required String status,
      Value<DateTime?> lastReviewedAt,
      Value<String?> nextReviewAt,
      Value<int> reviewCount,
      Value<String?> notes,
      Value<int?> box,
      Value<bool> paused,
    });
typedef $$MemorizationProgressTableUpdateCompanionBuilder =
    MemorizationProgressCompanion Function({
      Value<int> id,
      Value<int> startAyahId,
      Value<int> endAyahId,
      Value<String> status,
      Value<DateTime?> lastReviewedAt,
      Value<String?> nextReviewAt,
      Value<int> reviewCount,
      Value<String?> notes,
      Value<int?> box,
      Value<bool> paused,
    });

class $$MemorizationProgressTableFilterComposer
    extends Composer<_$AppDatabase, $MemorizationProgressTable> {
  $$MemorizationProgressTableFilterComposer({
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

  ColumnFilters<int> get startAyahId => $composableBuilder(
    column: $table.startAyahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAyahId => $composableBuilder(
    column: $table.endAyahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get box => $composableBuilder(
    column: $table.box,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemorizationProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $MemorizationProgressTable> {
  $$MemorizationProgressTableOrderingComposer({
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

  ColumnOrderings<int> get startAyahId => $composableBuilder(
    column: $table.startAyahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAyahId => $composableBuilder(
    column: $table.endAyahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get box => $composableBuilder(
    column: $table.box,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemorizationProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemorizationProgressTable> {
  $$MemorizationProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startAyahId => $composableBuilder(
    column: $table.startAyahId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endAyahId =>
      $composableBuilder(column: $table.endAyahId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get box =>
      $composableBuilder(column: $table.box, builder: (column) => column);

  GeneratedColumn<bool> get paused =>
      $composableBuilder(column: $table.paused, builder: (column) => column);
}

class $$MemorizationProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemorizationProgressTable,
          MemorizationProgressData,
          $$MemorizationProgressTableFilterComposer,
          $$MemorizationProgressTableOrderingComposer,
          $$MemorizationProgressTableAnnotationComposer,
          $$MemorizationProgressTableCreateCompanionBuilder,
          $$MemorizationProgressTableUpdateCompanionBuilder,
          (
            MemorizationProgressData,
            BaseReferences<
              _$AppDatabase,
              $MemorizationProgressTable,
              MemorizationProgressData
            >,
          ),
          MemorizationProgressData,
          PrefetchHooks Function()
        > {
  $$MemorizationProgressTableTableManager(
    _$AppDatabase db,
    $MemorizationProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemorizationProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemorizationProgressTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MemorizationProgressTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> startAyahId = const Value.absent(),
                Value<int> endAyahId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<String?> nextReviewAt = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> box = const Value.absent(),
                Value<bool> paused = const Value.absent(),
              }) => MemorizationProgressCompanion(
                id: id,
                startAyahId: startAyahId,
                endAyahId: endAyahId,
                status: status,
                lastReviewedAt: lastReviewedAt,
                nextReviewAt: nextReviewAt,
                reviewCount: reviewCount,
                notes: notes,
                box: box,
                paused: paused,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int startAyahId,
                required int endAyahId,
                required String status,
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<String?> nextReviewAt = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> box = const Value.absent(),
                Value<bool> paused = const Value.absent(),
              }) => MemorizationProgressCompanion.insert(
                id: id,
                startAyahId: startAyahId,
                endAyahId: endAyahId,
                status: status,
                lastReviewedAt: lastReviewedAt,
                nextReviewAt: nextReviewAt,
                reviewCount: reviewCount,
                notes: notes,
                box: box,
                paused: paused,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MemorizationProgressTable,
                    MemorizationProgressData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MemorizationProgressTable,
                    MemorizationProgressData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemorizationProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemorizationProgressTable,
      MemorizationProgressData,
      $$MemorizationProgressTableFilterComposer,
      $$MemorizationProgressTableOrderingComposer,
      $$MemorizationProgressTableAnnotationComposer,
      $$MemorizationProgressTableCreateCompanionBuilder,
      $$MemorizationProgressTableUpdateCompanionBuilder,
      (
        MemorizationProgressData,
        BaseReferences<
          _$AppDatabase,
          $MemorizationProgressTable,
          MemorizationProgressData
        >,
      ),
      MemorizationProgressData,
      PrefetchHooks Function()
    >;
typedef $$MemorizationReviewsTableCreateCompanionBuilder =
    MemorizationReviewsCompanion Function({
      Value<int> id,
      required int progressId,
      required DateTime reviewedAt,
      required String localDate,
      required String grade,
      required String method,
      Value<int?> boxBefore,
      Value<String?> nextReviewBefore,
      Value<int?> sessionId,
    });
typedef $$MemorizationReviewsTableUpdateCompanionBuilder =
    MemorizationReviewsCompanion Function({
      Value<int> id,
      Value<int> progressId,
      Value<DateTime> reviewedAt,
      Value<String> localDate,
      Value<String> grade,
      Value<String> method,
      Value<int?> boxBefore,
      Value<String?> nextReviewBefore,
      Value<int?> sessionId,
    });

class $$MemorizationReviewsTableFilterComposer
    extends Composer<_$AppDatabase, $MemorizationReviewsTable> {
  $$MemorizationReviewsTableFilterComposer({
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

  ColumnFilters<int> get progressId => $composableBuilder(
    column: $table.progressId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get boxBefore => $composableBuilder(
    column: $table.boxBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextReviewBefore => $composableBuilder(
    column: $table.nextReviewBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemorizationReviewsTableOrderingComposer
    extends Composer<_$AppDatabase, $MemorizationReviewsTable> {
  $$MemorizationReviewsTableOrderingComposer({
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

  ColumnOrderings<int> get progressId => $composableBuilder(
    column: $table.progressId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get boxBefore => $composableBuilder(
    column: $table.boxBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextReviewBefore => $composableBuilder(
    column: $table.nextReviewBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemorizationReviewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemorizationReviewsTable> {
  $$MemorizationReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get progressId => $composableBuilder(
    column: $table.progressId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get boxBefore =>
      $composableBuilder(column: $table.boxBefore, builder: (column) => column);

  GeneratedColumn<String> get nextReviewBefore => $composableBuilder(
    column: $table.nextReviewBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);
}

class $$MemorizationReviewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemorizationReviewsTable,
          MemorizationReview,
          $$MemorizationReviewsTableFilterComposer,
          $$MemorizationReviewsTableOrderingComposer,
          $$MemorizationReviewsTableAnnotationComposer,
          $$MemorizationReviewsTableCreateCompanionBuilder,
          $$MemorizationReviewsTableUpdateCompanionBuilder,
          (
            MemorizationReview,
            BaseReferences<
              _$AppDatabase,
              $MemorizationReviewsTable,
              MemorizationReview
            >,
          ),
          MemorizationReview,
          PrefetchHooks Function()
        > {
  $$MemorizationReviewsTableTableManager(
    _$AppDatabase db,
    $MemorizationReviewsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemorizationReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemorizationReviewsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MemorizationReviewsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> progressId = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> grade = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<int?> boxBefore = const Value.absent(),
                Value<String?> nextReviewBefore = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
              }) => MemorizationReviewsCompanion(
                id: id,
                progressId: progressId,
                reviewedAt: reviewedAt,
                localDate: localDate,
                grade: grade,
                method: method,
                boxBefore: boxBefore,
                nextReviewBefore: nextReviewBefore,
                sessionId: sessionId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int progressId,
                required DateTime reviewedAt,
                required String localDate,
                required String grade,
                required String method,
                Value<int?> boxBefore = const Value.absent(),
                Value<String?> nextReviewBefore = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
              }) => MemorizationReviewsCompanion.insert(
                id: id,
                progressId: progressId,
                reviewedAt: reviewedAt,
                localDate: localDate,
                grade: grade,
                method: method,
                boxBefore: boxBefore,
                nextReviewBefore: nextReviewBefore,
                sessionId: sessionId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MemorizationReviewsTable, MemorizationReview>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $MemorizationReviewsTable,
                    MemorizationReview
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemorizationReviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemorizationReviewsTable,
      MemorizationReview,
      $$MemorizationReviewsTableFilterComposer,
      $$MemorizationReviewsTableOrderingComposer,
      $$MemorizationReviewsTableAnnotationComposer,
      $$MemorizationReviewsTableCreateCompanionBuilder,
      $$MemorizationReviewsTableUpdateCompanionBuilder,
      (
        MemorizationReview,
        BaseReferences<
          _$AppDatabase,
          $MemorizationReviewsTable,
          MemorizationReview
        >,
      ),
      MemorizationReview,
      PrefetchHooks Function()
    >;
typedef $$AdhkarFavoritesTableCreateCompanionBuilder =
    AdhkarFavoritesCompanion Function({
      Value<int> dhikrId,
      required DateTime createdAt,
    });
typedef $$AdhkarFavoritesTableUpdateCompanionBuilder =
    AdhkarFavoritesCompanion Function({
      Value<int> dhikrId,
      Value<DateTime> createdAt,
    });

class $$AdhkarFavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $AdhkarFavoritesTable> {
  $$AdhkarFavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get dhikrId => $composableBuilder(
    column: $table.dhikrId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AdhkarFavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $AdhkarFavoritesTable> {
  $$AdhkarFavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get dhikrId => $composableBuilder(
    column: $table.dhikrId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AdhkarFavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdhkarFavoritesTable> {
  $$AdhkarFavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get dhikrId =>
      $composableBuilder(column: $table.dhikrId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AdhkarFavoritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdhkarFavoritesTable,
          AdhkarFavorite,
          $$AdhkarFavoritesTableFilterComposer,
          $$AdhkarFavoritesTableOrderingComposer,
          $$AdhkarFavoritesTableAnnotationComposer,
          $$AdhkarFavoritesTableCreateCompanionBuilder,
          $$AdhkarFavoritesTableUpdateCompanionBuilder,
          (
            AdhkarFavorite,
            BaseReferences<
              _$AppDatabase,
              $AdhkarFavoritesTable,
              AdhkarFavorite
            >,
          ),
          AdhkarFavorite,
          PrefetchHooks Function()
        > {
  $$AdhkarFavoritesTableTableManager(
    _$AppDatabase db,
    $AdhkarFavoritesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdhkarFavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdhkarFavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdhkarFavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> dhikrId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AdhkarFavoritesCompanion(
                dhikrId: dhikrId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> dhikrId = const Value.absent(),
                required DateTime createdAt,
              }) => AdhkarFavoritesCompanion.insert(
                dhikrId: dhikrId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdhkarFavoritesTable, AdhkarFavorite>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AdhkarFavoritesTable,
                    AdhkarFavorite
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AdhkarFavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdhkarFavoritesTable,
      AdhkarFavorite,
      $$AdhkarFavoritesTableFilterComposer,
      $$AdhkarFavoritesTableOrderingComposer,
      $$AdhkarFavoritesTableAnnotationComposer,
      $$AdhkarFavoritesTableCreateCompanionBuilder,
      $$AdhkarFavoritesTableUpdateCompanionBuilder,
      (
        AdhkarFavorite,
        BaseReferences<_$AppDatabase, $AdhkarFavoritesTable, AdhkarFavorite>,
      ),
      AdhkarFavorite,
      PrefetchHooks Function()
    >;
typedef $$AdhkarCountersTableCreateCompanionBuilder =
    AdhkarCountersCompanion Function({
      required int dhikrId,
      required String localDate,
      Value<int> count,
      Value<int> rowid,
    });
typedef $$AdhkarCountersTableUpdateCompanionBuilder =
    AdhkarCountersCompanion Function({
      Value<int> dhikrId,
      Value<String> localDate,
      Value<int> count,
      Value<int> rowid,
    });

class $$AdhkarCountersTableFilterComposer
    extends Composer<_$AppDatabase, $AdhkarCountersTable> {
  $$AdhkarCountersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get dhikrId => $composableBuilder(
    column: $table.dhikrId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AdhkarCountersTableOrderingComposer
    extends Composer<_$AppDatabase, $AdhkarCountersTable> {
  $$AdhkarCountersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get dhikrId => $composableBuilder(
    column: $table.dhikrId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AdhkarCountersTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdhkarCountersTable> {
  $$AdhkarCountersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get dhikrId =>
      $composableBuilder(column: $table.dhikrId, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);
}

class $$AdhkarCountersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdhkarCountersTable,
          AdhkarCounter,
          $$AdhkarCountersTableFilterComposer,
          $$AdhkarCountersTableOrderingComposer,
          $$AdhkarCountersTableAnnotationComposer,
          $$AdhkarCountersTableCreateCompanionBuilder,
          $$AdhkarCountersTableUpdateCompanionBuilder,
          (
            AdhkarCounter,
            BaseReferences<_$AppDatabase, $AdhkarCountersTable, AdhkarCounter>,
          ),
          AdhkarCounter,
          PrefetchHooks Function()
        > {
  $$AdhkarCountersTableTableManager(
    _$AppDatabase db,
    $AdhkarCountersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdhkarCountersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdhkarCountersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdhkarCountersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> dhikrId = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdhkarCountersCompanion(
                dhikrId: dhikrId,
                localDate: localDate,
                count: count,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int dhikrId,
                required String localDate,
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdhkarCountersCompanion.insert(
                dhikrId: dhikrId,
                localDate: localDate,
                count: count,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdhkarCountersTable, AdhkarCounter>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AdhkarCountersTable,
                    AdhkarCounter
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AdhkarCountersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdhkarCountersTable,
      AdhkarCounter,
      $$AdhkarCountersTableFilterComposer,
      $$AdhkarCountersTableOrderingComposer,
      $$AdhkarCountersTableAnnotationComposer,
      $$AdhkarCountersTableCreateCompanionBuilder,
      $$AdhkarCountersTableUpdateCompanionBuilder,
      (
        AdhkarCounter,
        BaseReferences<_$AppDatabase, $AdhkarCountersTable, AdhkarCounter>,
      ),
      AdhkarCounter,
      PrefetchHooks Function()
    >;
typedef $$AdhkarHistoryTableCreateCompanionBuilder =
    AdhkarHistoryCompanion Function({
      Value<int> id,
      required int dhikrId,
      required DateTime completedAt,
      required int count,
    });
typedef $$AdhkarHistoryTableUpdateCompanionBuilder =
    AdhkarHistoryCompanion Function({
      Value<int> id,
      Value<int> dhikrId,
      Value<DateTime> completedAt,
      Value<int> count,
    });

class $$AdhkarHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $AdhkarHistoryTable> {
  $$AdhkarHistoryTableFilterComposer({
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

  ColumnFilters<int> get dhikrId => $composableBuilder(
    column: $table.dhikrId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AdhkarHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $AdhkarHistoryTable> {
  $$AdhkarHistoryTableOrderingComposer({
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

  ColumnOrderings<int> get dhikrId => $composableBuilder(
    column: $table.dhikrId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AdhkarHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdhkarHistoryTable> {
  $$AdhkarHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dhikrId =>
      $composableBuilder(column: $table.dhikrId, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);
}

class $$AdhkarHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdhkarHistoryTable,
          AdhkarHistoryData,
          $$AdhkarHistoryTableFilterComposer,
          $$AdhkarHistoryTableOrderingComposer,
          $$AdhkarHistoryTableAnnotationComposer,
          $$AdhkarHistoryTableCreateCompanionBuilder,
          $$AdhkarHistoryTableUpdateCompanionBuilder,
          (
            AdhkarHistoryData,
            BaseReferences<
              _$AppDatabase,
              $AdhkarHistoryTable,
              AdhkarHistoryData
            >,
          ),
          AdhkarHistoryData,
          PrefetchHooks Function()
        > {
  $$AdhkarHistoryTableTableManager(_$AppDatabase db, $AdhkarHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdhkarHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdhkarHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdhkarHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dhikrId = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<int> count = const Value.absent(),
              }) => AdhkarHistoryCompanion(
                id: id,
                dhikrId: dhikrId,
                completedAt: completedAt,
                count: count,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int dhikrId,
                required DateTime completedAt,
                required int count,
              }) => AdhkarHistoryCompanion.insert(
                id: id,
                dhikrId: dhikrId,
                completedAt: completedAt,
                count: count,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdhkarHistoryTable, AdhkarHistoryData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AdhkarHistoryTable,
                    AdhkarHistoryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AdhkarHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdhkarHistoryTable,
      AdhkarHistoryData,
      $$AdhkarHistoryTableFilterComposer,
      $$AdhkarHistoryTableOrderingComposer,
      $$AdhkarHistoryTableAnnotationComposer,
      $$AdhkarHistoryTableCreateCompanionBuilder,
      $$AdhkarHistoryTableUpdateCompanionBuilder,
      (
        AdhkarHistoryData,
        BaseReferences<_$AppDatabase, $AdhkarHistoryTable, AdhkarHistoryData>,
      ),
      AdhkarHistoryData,
      PrefetchHooks Function()
    >;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  Value<int> id,
  required String type,
  required String timeLocal,
  required int daysMask,
  Value<bool> enabled,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<int> id,
  Value<String> type,
  Value<String> timeLocal,
  Value<int> daysMask,
  Value<bool> enabled,
});

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeLocal => $composableBuilder(
    column: $table.timeLocal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get daysMask => $composableBuilder(
    column: $table.daysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeLocal => $composableBuilder(
    column: $table.timeLocal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get daysMask => $composableBuilder(
    column: $table.daysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get timeLocal =>
      $composableBuilder(column: $table.timeLocal, builder: (column) => column);

  GeneratedColumn<int> get daysMask =>
      $composableBuilder(column: $table.daysMask, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          Reminder,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (Reminder, BaseReferences<_$AppDatabase, $RemindersTable, Reminder>),
          Reminder,
          PrefetchHooks Function()
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> timeLocal = const Value.absent(),
                Value<int> daysMask = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                type: type,
                timeLocal: timeLocal,
                daysMask: daysMask,
                enabled: enabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required String timeLocal,
                required int daysMask,
                Value<bool> enabled = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                type: type,
                timeLocal: timeLocal,
                daysMask: daysMask,
                enabled: enabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, Reminder>(table),
                  BaseReferences<_$AppDatabase, $RemindersTable, Reminder>(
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

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      Reminder,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (Reminder, BaseReferences<_$AppDatabase, $RemindersTable, Reminder>),
      Reminder,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$RecitersTableCreateCompanionBuilder = RecitersCompanion Function({
  Value<int> id,
  required String name,
  required String source,
  required String licenseReference,
  Value<String?> metadata,
});
typedef $$RecitersTableUpdateCompanionBuilder = RecitersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> source,
  Value<String> licenseReference,
  Value<String?> metadata,
});

class $$RecitersTableFilterComposer
    extends Composer<_$AppDatabase, $RecitersTable> {
  $$RecitersTableFilterComposer({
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

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licenseReference => $composableBuilder(
    column: $table.licenseReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadata => $composableBuilder(
    column: $table.metadata,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecitersTableOrderingComposer
    extends Composer<_$AppDatabase, $RecitersTable> {
  $$RecitersTableOrderingComposer({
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

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licenseReference => $composableBuilder(
    column: $table.licenseReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadata => $composableBuilder(
    column: $table.metadata,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecitersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecitersTable> {
  $$RecitersTableAnnotationComposer({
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

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get licenseReference => $composableBuilder(
    column: $table.licenseReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metadata =>
      $composableBuilder(column: $table.metadata, builder: (column) => column);
}

class $$RecitersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecitersTable,
          Reciter,
          $$RecitersTableFilterComposer,
          $$RecitersTableOrderingComposer,
          $$RecitersTableAnnotationComposer,
          $$RecitersTableCreateCompanionBuilder,
          $$RecitersTableUpdateCompanionBuilder,
          (Reciter, BaseReferences<_$AppDatabase, $RecitersTable, Reciter>),
          Reciter,
          PrefetchHooks Function()
        > {
  $$RecitersTableTableManager(_$AppDatabase db, $RecitersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecitersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecitersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecitersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> licenseReference = const Value.absent(),
                Value<String?> metadata = const Value.absent(),
              }) => RecitersCompanion(
                id: id,
                name: name,
                source: source,
                licenseReference: licenseReference,
                metadata: metadata,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String source,
                required String licenseReference,
                Value<String?> metadata = const Value.absent(),
              }) => RecitersCompanion.insert(
                id: id,
                name: name,
                source: source,
                licenseReference: licenseReference,
                metadata: metadata,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecitersTable, Reciter>(table),
                  BaseReferences<_$AppDatabase, $RecitersTable, Reciter>(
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

typedef $$RecitersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecitersTable,
      Reciter,
      $$RecitersTableFilterComposer,
      $$RecitersTableOrderingComposer,
      $$RecitersTableAnnotationComposer,
      $$RecitersTableCreateCompanionBuilder,
      $$RecitersTableUpdateCompanionBuilder,
      (Reciter, BaseReferences<_$AppDatabase, $RecitersTable, Reciter>),
      Reciter,
      PrefetchHooks Function()
    >;
typedef $$AudioTracksTableCreateCompanionBuilder =
    AudioTracksCompanion Function({
      Value<int> id,
      required int reciterId,
      required int surahId,
      required int ayahNumber,
      required String remoteReference,
      Value<String?> localPath,
      required String downloadStatus,
      Value<int?> fileSize,
      Value<int> bytesDownloaded,
      Value<String?> checksum,
      Value<int?> durationMs,
      Value<String?> timingMetadataReference,
    });
typedef $$AudioTracksTableUpdateCompanionBuilder =
    AudioTracksCompanion Function({
      Value<int> id,
      Value<int> reciterId,
      Value<int> surahId,
      Value<int> ayahNumber,
      Value<String> remoteReference,
      Value<String?> localPath,
      Value<String> downloadStatus,
      Value<int?> fileSize,
      Value<int> bytesDownloaded,
      Value<String?> checksum,
      Value<int?> durationMs,
      Value<String?> timingMetadataReference,
    });

class $$AudioTracksTableFilterComposer
    extends Composer<_$AppDatabase, $AudioTracksTable> {
  $$AudioTracksTableFilterComposer({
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

  ColumnFilters<int> get reciterId => $composableBuilder(
    column: $table.reciterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteReference => $composableBuilder(
    column: $table.remoteReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytesDownloaded => $composableBuilder(
    column: $table.bytesDownloaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timingMetadataReference => $composableBuilder(
    column: $table.timingMetadataReference,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AudioTracksTableOrderingComposer
    extends Composer<_$AppDatabase, $AudioTracksTable> {
  $$AudioTracksTableOrderingComposer({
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

  ColumnOrderings<int> get reciterId => $composableBuilder(
    column: $table.reciterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteReference => $composableBuilder(
    column: $table.remoteReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytesDownloaded => $composableBuilder(
    column: $table.bytesDownloaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timingMetadataReference => $composableBuilder(
    column: $table.timingMetadataReference,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AudioTracksTableAnnotationComposer
    extends Composer<_$AppDatabase, $AudioTracksTable> {
  $$AudioTracksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get reciterId =>
      $composableBuilder(column: $table.reciterId, builder: (column) => column);

  GeneratedColumn<int> get surahId =>
      $composableBuilder(column: $table.surahId, builder: (column) => column);

  GeneratedColumn<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteReference => $composableBuilder(
    column: $table.remoteReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<int> get bytesDownloaded => $composableBuilder(
    column: $table.bytesDownloaded,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timingMetadataReference => $composableBuilder(
    column: $table.timingMetadataReference,
    builder: (column) => column,
  );
}

class $$AudioTracksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AudioTracksTable,
          AudioTrack,
          $$AudioTracksTableFilterComposer,
          $$AudioTracksTableOrderingComposer,
          $$AudioTracksTableAnnotationComposer,
          $$AudioTracksTableCreateCompanionBuilder,
          $$AudioTracksTableUpdateCompanionBuilder,
          (
            AudioTrack,
            BaseReferences<_$AppDatabase, $AudioTracksTable, AudioTrack>,
          ),
          AudioTrack,
          PrefetchHooks Function()
        > {
  $$AudioTracksTableTableManager(_$AppDatabase db, $AudioTracksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AudioTracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AudioTracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AudioTracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> reciterId = const Value.absent(),
                Value<int> surahId = const Value.absent(),
                Value<int> ayahNumber = const Value.absent(),
                Value<String> remoteReference = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<String> downloadStatus = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<int> bytesDownloaded = const Value.absent(),
                Value<String?> checksum = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String?> timingMetadataReference = const Value.absent(),
              }) => AudioTracksCompanion(
                id: id,
                reciterId: reciterId,
                surahId: surahId,
                ayahNumber: ayahNumber,
                remoteReference: remoteReference,
                localPath: localPath,
                downloadStatus: downloadStatus,
                fileSize: fileSize,
                bytesDownloaded: bytesDownloaded,
                checksum: checksum,
                durationMs: durationMs,
                timingMetadataReference: timingMetadataReference,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int reciterId,
                required int surahId,
                required int ayahNumber,
                required String remoteReference,
                Value<String?> localPath = const Value.absent(),
                required String downloadStatus,
                Value<int?> fileSize = const Value.absent(),
                Value<int> bytesDownloaded = const Value.absent(),
                Value<String?> checksum = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String?> timingMetadataReference = const Value.absent(),
              }) => AudioTracksCompanion.insert(
                id: id,
                reciterId: reciterId,
                surahId: surahId,
                ayahNumber: ayahNumber,
                remoteReference: remoteReference,
                localPath: localPath,
                downloadStatus: downloadStatus,
                fileSize: fileSize,
                bytesDownloaded: bytesDownloaded,
                checksum: checksum,
                durationMs: durationMs,
                timingMetadataReference: timingMetadataReference,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AudioTracksTable, AudioTrack>(table),
                  BaseReferences<_$AppDatabase, $AudioTracksTable, AudioTrack>(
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

typedef $$AudioTracksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AudioTracksTable,
      AudioTrack,
      $$AudioTracksTableFilterComposer,
      $$AudioTracksTableOrderingComposer,
      $$AudioTracksTableAnnotationComposer,
      $$AudioTracksTableCreateCompanionBuilder,
      $$AudioTracksTableUpdateCompanionBuilder,
      (
        AudioTrack,
        BaseReferences<_$AppDatabase, $AudioTracksTable, AudioTrack>,
      ),
      AudioTrack,
      PrefetchHooks Function()
    >;
typedef $$ModelAssetsTableCreateCompanionBuilder =
    ModelAssetsCompanion Function({
      Value<int> id,
      required String modelName,
      required String modelVersion,
      required String localPath,
      required String checksum,
      required String licenseReference,
      required DateTime installedAt,
    });
typedef $$ModelAssetsTableUpdateCompanionBuilder =
    ModelAssetsCompanion Function({
      Value<int> id,
      Value<String> modelName,
      Value<String> modelVersion,
      Value<String> localPath,
      Value<String> checksum,
      Value<String> licenseReference,
      Value<DateTime> installedAt,
    });

class $$ModelAssetsTableFilterComposer
    extends Composer<_$AppDatabase, $ModelAssetsTable> {
  $$ModelAssetsTableFilterComposer({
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

  ColumnFilters<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licenseReference => $composableBuilder(
    column: $table.licenseReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ModelAssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelAssetsTable> {
  $$ModelAssetsTableOrderingComposer({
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

  ColumnOrderings<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licenseReference => $composableBuilder(
    column: $table.licenseReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ModelAssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelAssetsTable> {
  $$ModelAssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get modelName =>
      $composableBuilder(column: $table.modelName, builder: (column) => column);

  GeneratedColumn<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<String> get licenseReference => $composableBuilder(
    column: $table.licenseReference,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );
}

class $$ModelAssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ModelAssetsTable,
          ModelAsset,
          $$ModelAssetsTableFilterComposer,
          $$ModelAssetsTableOrderingComposer,
          $$ModelAssetsTableAnnotationComposer,
          $$ModelAssetsTableCreateCompanionBuilder,
          $$ModelAssetsTableUpdateCompanionBuilder,
          (
            ModelAsset,
            BaseReferences<_$AppDatabase, $ModelAssetsTable, ModelAsset>,
          ),
          ModelAsset,
          PrefetchHooks Function()
        > {
  $$ModelAssetsTableTableManager(_$AppDatabase db, $ModelAssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> modelName = const Value.absent(),
                Value<String> modelVersion = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<String> checksum = const Value.absent(),
                Value<String> licenseReference = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
              }) => ModelAssetsCompanion(
                id: id,
                modelName: modelName,
                modelVersion: modelVersion,
                localPath: localPath,
                checksum: checksum,
                licenseReference: licenseReference,
                installedAt: installedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String modelName,
                required String modelVersion,
                required String localPath,
                required String checksum,
                required String licenseReference,
                required DateTime installedAt,
              }) => ModelAssetsCompanion.insert(
                id: id,
                modelName: modelName,
                modelVersion: modelVersion,
                localPath: localPath,
                checksum: checksum,
                licenseReference: licenseReference,
                installedAt: installedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ModelAssetsTable, ModelAsset>(table),
                  BaseReferences<_$AppDatabase, $ModelAssetsTable, ModelAsset>(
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

typedef $$ModelAssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ModelAssetsTable,
      ModelAsset,
      $$ModelAssetsTableFilterComposer,
      $$ModelAssetsTableOrderingComposer,
      $$ModelAssetsTableAnnotationComposer,
      $$ModelAssetsTableCreateCompanionBuilder,
      $$ModelAssetsTableUpdateCompanionBuilder,
      (
        ModelAsset,
        BaseReferences<_$AppDatabase, $ModelAssetsTable, ModelAsset>,
      ),
      ModelAsset,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SurahsTableTableManager get surahs =>
      $$SurahsTableTableManager(_db, _db.surahs);
  $$AyahsTableTableManager get ayahs =>
      $$AyahsTableTableManager(_db, _db.ayahs);
  $$MushafPagesTableTableManager get mushafPages =>
      $$MushafPagesTableTableManager(_db, _db.mushafPages);
  $$BasmalaHeadersTableTableManager get basmalaHeaders =>
      $$BasmalaHeadersTableTableManager(_db, _db.basmalaHeaders);
  $$AdhkarTableTableManager get adhkar =>
      $$AdhkarTableTableManager(_db, _db.adhkar);
  $$TafsirEntriesTableTableManager get tafsirEntries =>
      $$TafsirEntriesTableTableManager(_db, _db.tafsirEntries);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$ReadingProgressTableTableManager get readingProgress =>
      $$ReadingProgressTableTableManager(_db, _db.readingProgress);
  $$ReadingDaysTableTableManager get readingDays =>
      $$ReadingDaysTableTableManager(_db, _db.readingDays);
  $$ReadingEventsTableTableManager get readingEvents =>
      $$ReadingEventsTableTableManager(_db, _db.readingEvents);
  $$KhatmaPlansTableTableManager get khatmaPlans =>
      $$KhatmaPlansTableTableManager(_db, _db.khatmaPlans);
  $$KhatmaReadPagesTableTableManager get khatmaReadPages =>
      $$KhatmaReadPagesTableTableManager(_db, _db.khatmaReadPages);
  $$CompletedPagesTableTableManager get completedPages =>
      $$CompletedPagesTableTableManager(_db, _db.completedPages);
  $$AchievementsTableTableManager get achievements =>
      $$AchievementsTableTableManager(_db, _db.achievements);
  $$FavoriteSurahsTableTableManager get favoriteSurahs =>
      $$FavoriteSurahsTableTableManager(_db, _db.favoriteSurahs);
  $$MemorizationProgressTableTableManager get memorizationProgress =>
      $$MemorizationProgressTableTableManager(_db, _db.memorizationProgress);
  $$MemorizationReviewsTableTableManager get memorizationReviews =>
      $$MemorizationReviewsTableTableManager(_db, _db.memorizationReviews);
  $$AdhkarFavoritesTableTableManager get adhkarFavorites =>
      $$AdhkarFavoritesTableTableManager(_db, _db.adhkarFavorites);
  $$AdhkarCountersTableTableManager get adhkarCounters =>
      $$AdhkarCountersTableTableManager(_db, _db.adhkarCounters);
  $$AdhkarHistoryTableTableManager get adhkarHistory =>
      $$AdhkarHistoryTableTableManager(_db, _db.adhkarHistory);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$RecitersTableTableManager get reciters =>
      $$RecitersTableTableManager(_db, _db.reciters);
  $$AudioTracksTableTableManager get audioTracks =>
      $$AudioTracksTableTableManager(_db, _db.audioTracks);
  $$ModelAssetsTableTableManager get modelAssets =>
      $$ModelAssetsTableTableManager(_db, _db.modelAssets);
}
