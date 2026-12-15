// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quran_database.dart';

// ignore_for_file: type=lint
class $MetaEntriesTable extends MetaEntries
    with TableInfo<$MetaEntriesTable, MetaEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetaEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetaEntryRow> instance, {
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
  MetaEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaEntryRow(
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
  $MetaEntriesTable createAlias(String alias) {
    return $MetaEntriesTable(attachedDatabase, alias);
  }
}

class MetaEntryRow extends DataClass implements Insertable<MetaEntryRow> {
  final String key;
  final String value;
  const MetaEntryRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  MetaEntriesCompanion toCompanion(bool nullToAbsent) {
    return MetaEntriesCompanion(key: Value(key), value: Value(value));
  }

  factory MetaEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaEntryRow(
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

  MetaEntryRow copyWith({String? key, String? value}) =>
      MetaEntryRow(key: key ?? this.key, value: value ?? this.value);
  MetaEntryRow copyWithCompanion(MetaEntriesCompanion data) {
    return MetaEntryRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaEntryRow(')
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
      (other is MetaEntryRow &&
          other.key == this.key &&
          other.value == this.value);
}

class MetaEntriesCompanion extends UpdateCompanion<MetaEntryRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const MetaEntriesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetaEntriesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<MetaEntryRow> custom({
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

  MetaEntriesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return MetaEntriesCompanion(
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
    return (StringBuffer('MetaEntriesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SurahsTable extends Surahs with TableInfo<$SurahsTable, SurahRow> {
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
  static const VerificationMeta _nameArabicMeta = const VerificationMeta(
    'nameArabic',
  );
  @override
  late final GeneratedColumn<String> nameArabic = GeneratedColumn<String>(
    'name_arabic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameLatinMeta = const VerificationMeta(
    'nameLatin',
  );
  @override
  late final GeneratedColumn<String> nameLatin = GeneratedColumn<String>(
    'name_latin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningEnMeta = const VerificationMeta(
    'meaningEn',
  );
  @override
  late final GeneratedColumn<String> meaningEn = GeneratedColumn<String>(
    'meaning_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningIdMeta = const VerificationMeta(
    'meaningId',
  );
  @override
  late final GeneratedColumn<String> meaningId = GeneratedColumn<String>(
    'meaning_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _revelationOrderMeta = const VerificationMeta(
    'revelationOrder',
  );
  @override
  late final GeneratedColumn<int> revelationOrder = GeneratedColumn<int>(
    'revelation_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bismillahMeta = const VerificationMeta(
    'bismillah',
  );
  @override
  late final GeneratedColumn<String> bismillah = GeneratedColumn<String>(
    'bismillah',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nameArabic,
    nameLatin,
    meaningEn,
    meaningId,
    revelationType,
    ayahCount,
    revelationOrder,
    bismillah,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'surahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SurahRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_arabic')) {
      context.handle(
        _nameArabicMeta,
        nameArabic.isAcceptableOrUnknown(data['name_arabic']!, _nameArabicMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArabicMeta);
    }
    if (data.containsKey('name_latin')) {
      context.handle(
        _nameLatinMeta,
        nameLatin.isAcceptableOrUnknown(data['name_latin']!, _nameLatinMeta),
      );
    } else if (isInserting) {
      context.missing(_nameLatinMeta);
    }
    if (data.containsKey('meaning_en')) {
      context.handle(
        _meaningEnMeta,
        meaningEn.isAcceptableOrUnknown(data['meaning_en']!, _meaningEnMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningEnMeta);
    }
    if (data.containsKey('meaning_id')) {
      context.handle(
        _meaningIdMeta,
        meaningId.isAcceptableOrUnknown(data['meaning_id']!, _meaningIdMeta),
      );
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
    if (data.containsKey('revelation_order')) {
      context.handle(
        _revelationOrderMeta,
        revelationOrder.isAcceptableOrUnknown(
          data['revelation_order']!,
          _revelationOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revelationOrderMeta);
    }
    if (data.containsKey('bismillah')) {
      context.handle(
        _bismillahMeta,
        bismillah.isAcceptableOrUnknown(data['bismillah']!, _bismillahMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SurahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SurahRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nameArabic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_arabic'],
      )!,
      nameLatin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_latin'],
      )!,
      meaningEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning_en'],
      )!,
      meaningId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning_id'],
      ),
      revelationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revelation_type'],
      )!,
      ayahCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_count'],
      )!,
      revelationOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revelation_order'],
      )!,
      bismillah: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bismillah'],
      ),
    );
  }

  @override
  $SurahsTable createAlias(String alias) {
    return $SurahsTable(attachedDatabase, alias);
  }
}

class SurahRow extends DataClass implements Insertable<SurahRow> {
  final int id;
  final String nameArabic;
  final String nameLatin;
  final String meaningEn;
  final String? meaningId;
  final String revelationType;
  final int ayahCount;
  final int revelationOrder;
  final String? bismillah;
  const SurahRow({
    required this.id,
    required this.nameArabic,
    required this.nameLatin,
    required this.meaningEn,
    this.meaningId,
    required this.revelationType,
    required this.ayahCount,
    required this.revelationOrder,
    this.bismillah,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name_arabic'] = Variable<String>(nameArabic);
    map['name_latin'] = Variable<String>(nameLatin);
    map['meaning_en'] = Variable<String>(meaningEn);
    if (!nullToAbsent || meaningId != null) {
      map['meaning_id'] = Variable<String>(meaningId);
    }
    map['revelation_type'] = Variable<String>(revelationType);
    map['ayah_count'] = Variable<int>(ayahCount);
    map['revelation_order'] = Variable<int>(revelationOrder);
    if (!nullToAbsent || bismillah != null) {
      map['bismillah'] = Variable<String>(bismillah);
    }
    return map;
  }

  SurahsCompanion toCompanion(bool nullToAbsent) {
    return SurahsCompanion(
      id: Value(id),
      nameArabic: Value(nameArabic),
      nameLatin: Value(nameLatin),
      meaningEn: Value(meaningEn),
      meaningId: meaningId == null && nullToAbsent
          ? const Value.absent()
          : Value(meaningId),
      revelationType: Value(revelationType),
      ayahCount: Value(ayahCount),
      revelationOrder: Value(revelationOrder),
      bismillah: bismillah == null && nullToAbsent
          ? const Value.absent()
          : Value(bismillah),
    );
  }

  factory SurahRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SurahRow(
      id: serializer.fromJson<int>(json['id']),
      nameArabic: serializer.fromJson<String>(json['nameArabic']),
      nameLatin: serializer.fromJson<String>(json['nameLatin']),
      meaningEn: serializer.fromJson<String>(json['meaningEn']),
      meaningId: serializer.fromJson<String?>(json['meaningId']),
      revelationType: serializer.fromJson<String>(json['revelationType']),
      ayahCount: serializer.fromJson<int>(json['ayahCount']),
      revelationOrder: serializer.fromJson<int>(json['revelationOrder']),
      bismillah: serializer.fromJson<String?>(json['bismillah']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nameArabic': serializer.toJson<String>(nameArabic),
      'nameLatin': serializer.toJson<String>(nameLatin),
      'meaningEn': serializer.toJson<String>(meaningEn),
      'meaningId': serializer.toJson<String?>(meaningId),
      'revelationType': serializer.toJson<String>(revelationType),
      'ayahCount': serializer.toJson<int>(ayahCount),
      'revelationOrder': serializer.toJson<int>(revelationOrder),
      'bismillah': serializer.toJson<String?>(bismillah),
    };
  }

  SurahRow copyWith({
    int? id,
    String? nameArabic,
    String? nameLatin,
    String? meaningEn,
    Value<String?> meaningId = const Value.absent(),
    String? revelationType,
    int? ayahCount,
    int? revelationOrder,
    Value<String?> bismillah = const Value.absent(),
  }) => SurahRow(
    id: id ?? this.id,
    nameArabic: nameArabic ?? this.nameArabic,
    nameLatin: nameLatin ?? this.nameLatin,
    meaningEn: meaningEn ?? this.meaningEn,
    meaningId: meaningId.present ? meaningId.value : this.meaningId,
    revelationType: revelationType ?? this.revelationType,
    ayahCount: ayahCount ?? this.ayahCount,
    revelationOrder: revelationOrder ?? this.revelationOrder,
    bismillah: bismillah.present ? bismillah.value : this.bismillah,
  );
  SurahRow copyWithCompanion(SurahsCompanion data) {
    return SurahRow(
      id: data.id.present ? data.id.value : this.id,
      nameArabic: data.nameArabic.present
          ? data.nameArabic.value
          : this.nameArabic,
      nameLatin: data.nameLatin.present ? data.nameLatin.value : this.nameLatin,
      meaningEn: data.meaningEn.present ? data.meaningEn.value : this.meaningEn,
      meaningId: data.meaningId.present ? data.meaningId.value : this.meaningId,
      revelationType: data.revelationType.present
          ? data.revelationType.value
          : this.revelationType,
      ayahCount: data.ayahCount.present ? data.ayahCount.value : this.ayahCount,
      revelationOrder: data.revelationOrder.present
          ? data.revelationOrder.value
          : this.revelationOrder,
      bismillah: data.bismillah.present ? data.bismillah.value : this.bismillah,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SurahRow(')
          ..write('id: $id, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('nameLatin: $nameLatin, ')
          ..write('meaningEn: $meaningEn, ')
          ..write('meaningId: $meaningId, ')
          ..write('revelationType: $revelationType, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('revelationOrder: $revelationOrder, ')
          ..write('bismillah: $bismillah')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nameArabic,
    nameLatin,
    meaningEn,
    meaningId,
    revelationType,
    ayahCount,
    revelationOrder,
    bismillah,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SurahRow &&
          other.id == this.id &&
          other.nameArabic == this.nameArabic &&
          other.nameLatin == this.nameLatin &&
          other.meaningEn == this.meaningEn &&
          other.meaningId == this.meaningId &&
          other.revelationType == this.revelationType &&
          other.ayahCount == this.ayahCount &&
          other.revelationOrder == this.revelationOrder &&
          other.bismillah == this.bismillah);
}

class SurahsCompanion extends UpdateCompanion<SurahRow> {
  final Value<int> id;
  final Value<String> nameArabic;
  final Value<String> nameLatin;
  final Value<String> meaningEn;
  final Value<String?> meaningId;
  final Value<String> revelationType;
  final Value<int> ayahCount;
  final Value<int> revelationOrder;
  final Value<String?> bismillah;
  const SurahsCompanion({
    this.id = const Value.absent(),
    this.nameArabic = const Value.absent(),
    this.nameLatin = const Value.absent(),
    this.meaningEn = const Value.absent(),
    this.meaningId = const Value.absent(),
    this.revelationType = const Value.absent(),
    this.ayahCount = const Value.absent(),
    this.revelationOrder = const Value.absent(),
    this.bismillah = const Value.absent(),
  });
  SurahsCompanion.insert({
    this.id = const Value.absent(),
    required String nameArabic,
    required String nameLatin,
    required String meaningEn,
    this.meaningId = const Value.absent(),
    required String revelationType,
    required int ayahCount,
    required int revelationOrder,
    this.bismillah = const Value.absent(),
  }) : nameArabic = Value(nameArabic),
       nameLatin = Value(nameLatin),
       meaningEn = Value(meaningEn),
       revelationType = Value(revelationType),
       ayahCount = Value(ayahCount),
       revelationOrder = Value(revelationOrder);
  static Insertable<SurahRow> custom({
    Expression<int>? id,
    Expression<String>? nameArabic,
    Expression<String>? nameLatin,
    Expression<String>? meaningEn,
    Expression<String>? meaningId,
    Expression<String>? revelationType,
    Expression<int>? ayahCount,
    Expression<int>? revelationOrder,
    Expression<String>? bismillah,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameArabic != null) 'name_arabic': nameArabic,
      if (nameLatin != null) 'name_latin': nameLatin,
      if (meaningEn != null) 'meaning_en': meaningEn,
      if (meaningId != null) 'meaning_id': meaningId,
      if (revelationType != null) 'revelation_type': revelationType,
      if (ayahCount != null) 'ayah_count': ayahCount,
      if (revelationOrder != null) 'revelation_order': revelationOrder,
      if (bismillah != null) 'bismillah': bismillah,
    });
  }

  SurahsCompanion copyWith({
    Value<int>? id,
    Value<String>? nameArabic,
    Value<String>? nameLatin,
    Value<String>? meaningEn,
    Value<String?>? meaningId,
    Value<String>? revelationType,
    Value<int>? ayahCount,
    Value<int>? revelationOrder,
    Value<String?>? bismillah,
  }) {
    return SurahsCompanion(
      id: id ?? this.id,
      nameArabic: nameArabic ?? this.nameArabic,
      nameLatin: nameLatin ?? this.nameLatin,
      meaningEn: meaningEn ?? this.meaningEn,
      meaningId: meaningId ?? this.meaningId,
      revelationType: revelationType ?? this.revelationType,
      ayahCount: ayahCount ?? this.ayahCount,
      revelationOrder: revelationOrder ?? this.revelationOrder,
      bismillah: bismillah ?? this.bismillah,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameArabic.present) {
      map['name_arabic'] = Variable<String>(nameArabic.value);
    }
    if (nameLatin.present) {
      map['name_latin'] = Variable<String>(nameLatin.value);
    }
    if (meaningEn.present) {
      map['meaning_en'] = Variable<String>(meaningEn.value);
    }
    if (meaningId.present) {
      map['meaning_id'] = Variable<String>(meaningId.value);
    }
    if (revelationType.present) {
      map['revelation_type'] = Variable<String>(revelationType.value);
    }
    if (ayahCount.present) {
      map['ayah_count'] = Variable<int>(ayahCount.value);
    }
    if (revelationOrder.present) {
      map['revelation_order'] = Variable<int>(revelationOrder.value);
    }
    if (bismillah.present) {
      map['bismillah'] = Variable<String>(bismillah.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurahsCompanion(')
          ..write('id: $id, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('nameLatin: $nameLatin, ')
          ..write('meaningEn: $meaningEn, ')
          ..write('meaningId: $meaningId, ')
          ..write('revelationType: $revelationType, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('revelationOrder: $revelationOrder, ')
          ..write('bismillah: $bismillah')
          ..write(')'))
        .toString();
  }
}

class $JuzsTable extends Juzs with TableInfo<$JuzsTable, JuzRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JuzsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startSurahIdMeta = const VerificationMeta(
    'startSurahId',
  );
  @override
  late final GeneratedColumn<int> startSurahId = GeneratedColumn<int>(
    'start_surah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAyahNumberMeta = const VerificationMeta(
    'startAyahNumber',
  );
  @override
  late final GeneratedColumn<int> startAyahNumber = GeneratedColumn<int>(
    'start_ayah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endSurahIdMeta = const VerificationMeta(
    'endSurahId',
  );
  @override
  late final GeneratedColumn<int> endSurahId = GeneratedColumn<int>(
    'end_surah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAyahNumberMeta = const VerificationMeta(
    'endAyahNumber',
  );
  @override
  late final GeneratedColumn<int> endAyahNumber = GeneratedColumn<int>(
    'end_ayah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startSurahId,
    startAyahNumber,
    endSurahId,
    endAyahNumber,
    ayahCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'juzs';
  @override
  VerificationContext validateIntegrity(
    Insertable<JuzRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('start_surah_id')) {
      context.handle(
        _startSurahIdMeta,
        startSurahId.isAcceptableOrUnknown(
          data['start_surah_id']!,
          _startSurahIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startSurahIdMeta);
    }
    if (data.containsKey('start_ayah_number')) {
      context.handle(
        _startAyahNumberMeta,
        startAyahNumber.isAcceptableOrUnknown(
          data['start_ayah_number']!,
          _startAyahNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startAyahNumberMeta);
    }
    if (data.containsKey('end_surah_id')) {
      context.handle(
        _endSurahIdMeta,
        endSurahId.isAcceptableOrUnknown(
          data['end_surah_id']!,
          _endSurahIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endSurahIdMeta);
    }
    if (data.containsKey('end_ayah_number')) {
      context.handle(
        _endAyahNumberMeta,
        endAyahNumber.isAcceptableOrUnknown(
          data['end_ayah_number']!,
          _endAyahNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endAyahNumberMeta);
    }
    if (data.containsKey('ayah_count')) {
      context.handle(
        _ayahCountMeta,
        ayahCount.isAcceptableOrUnknown(data['ayah_count']!, _ayahCountMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JuzRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JuzRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startSurahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_surah_id'],
      )!,
      startAyahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ayah_number'],
      )!,
      endSurahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_surah_id'],
      )!,
      endAyahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ayah_number'],
      )!,
      ayahCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_count'],
      )!,
    );
  }

  @override
  $JuzsTable createAlias(String alias) {
    return $JuzsTable(attachedDatabase, alias);
  }
}

class JuzRow extends DataClass implements Insertable<JuzRow> {
  final int id;
  final int startSurahId;
  final int startAyahNumber;
  final int endSurahId;
  final int endAyahNumber;
  final int ayahCount;
  const JuzRow({
    required this.id,
    required this.startSurahId,
    required this.startAyahNumber,
    required this.endSurahId,
    required this.endAyahNumber,
    required this.ayahCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['start_surah_id'] = Variable<int>(startSurahId);
    map['start_ayah_number'] = Variable<int>(startAyahNumber);
    map['end_surah_id'] = Variable<int>(endSurahId);
    map['end_ayah_number'] = Variable<int>(endAyahNumber);
    map['ayah_count'] = Variable<int>(ayahCount);
    return map;
  }

  JuzsCompanion toCompanion(bool nullToAbsent) {
    return JuzsCompanion(
      id: Value(id),
      startSurahId: Value(startSurahId),
      startAyahNumber: Value(startAyahNumber),
      endSurahId: Value(endSurahId),
      endAyahNumber: Value(endAyahNumber),
      ayahCount: Value(ayahCount),
    );
  }

  factory JuzRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JuzRow(
      id: serializer.fromJson<int>(json['id']),
      startSurahId: serializer.fromJson<int>(json['startSurahId']),
      startAyahNumber: serializer.fromJson<int>(json['startAyahNumber']),
      endSurahId: serializer.fromJson<int>(json['endSurahId']),
      endAyahNumber: serializer.fromJson<int>(json['endAyahNumber']),
      ayahCount: serializer.fromJson<int>(json['ayahCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startSurahId': serializer.toJson<int>(startSurahId),
      'startAyahNumber': serializer.toJson<int>(startAyahNumber),
      'endSurahId': serializer.toJson<int>(endSurahId),
      'endAyahNumber': serializer.toJson<int>(endAyahNumber),
      'ayahCount': serializer.toJson<int>(ayahCount),
    };
  }

  JuzRow copyWith({
    int? id,
    int? startSurahId,
    int? startAyahNumber,
    int? endSurahId,
    int? endAyahNumber,
    int? ayahCount,
  }) => JuzRow(
    id: id ?? this.id,
    startSurahId: startSurahId ?? this.startSurahId,
    startAyahNumber: startAyahNumber ?? this.startAyahNumber,
    endSurahId: endSurahId ?? this.endSurahId,
    endAyahNumber: endAyahNumber ?? this.endAyahNumber,
    ayahCount: ayahCount ?? this.ayahCount,
  );
  JuzRow copyWithCompanion(JuzsCompanion data) {
    return JuzRow(
      id: data.id.present ? data.id.value : this.id,
      startSurahId: data.startSurahId.present
          ? data.startSurahId.value
          : this.startSurahId,
      startAyahNumber: data.startAyahNumber.present
          ? data.startAyahNumber.value
          : this.startAyahNumber,
      endSurahId: data.endSurahId.present
          ? data.endSurahId.value
          : this.endSurahId,
      endAyahNumber: data.endAyahNumber.present
          ? data.endAyahNumber.value
          : this.endAyahNumber,
      ayahCount: data.ayahCount.present ? data.ayahCount.value : this.ayahCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JuzRow(')
          ..write('id: $id, ')
          ..write('startSurahId: $startSurahId, ')
          ..write('startAyahNumber: $startAyahNumber, ')
          ..write('endSurahId: $endSurahId, ')
          ..write('endAyahNumber: $endAyahNumber, ')
          ..write('ayahCount: $ayahCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startSurahId,
    startAyahNumber,
    endSurahId,
    endAyahNumber,
    ayahCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JuzRow &&
          other.id == this.id &&
          other.startSurahId == this.startSurahId &&
          other.startAyahNumber == this.startAyahNumber &&
          other.endSurahId == this.endSurahId &&
          other.endAyahNumber == this.endAyahNumber &&
          other.ayahCount == this.ayahCount);
}

class JuzsCompanion extends UpdateCompanion<JuzRow> {
  final Value<int> id;
  final Value<int> startSurahId;
  final Value<int> startAyahNumber;
  final Value<int> endSurahId;
  final Value<int> endAyahNumber;
  final Value<int> ayahCount;
  const JuzsCompanion({
    this.id = const Value.absent(),
    this.startSurahId = const Value.absent(),
    this.startAyahNumber = const Value.absent(),
    this.endSurahId = const Value.absent(),
    this.endAyahNumber = const Value.absent(),
    this.ayahCount = const Value.absent(),
  });
  JuzsCompanion.insert({
    this.id = const Value.absent(),
    required int startSurahId,
    required int startAyahNumber,
    required int endSurahId,
    required int endAyahNumber,
    required int ayahCount,
  }) : startSurahId = Value(startSurahId),
       startAyahNumber = Value(startAyahNumber),
       endSurahId = Value(endSurahId),
       endAyahNumber = Value(endAyahNumber),
       ayahCount = Value(ayahCount);
  static Insertable<JuzRow> custom({
    Expression<int>? id,
    Expression<int>? startSurahId,
    Expression<int>? startAyahNumber,
    Expression<int>? endSurahId,
    Expression<int>? endAyahNumber,
    Expression<int>? ayahCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startSurahId != null) 'start_surah_id': startSurahId,
      if (startAyahNumber != null) 'start_ayah_number': startAyahNumber,
      if (endSurahId != null) 'end_surah_id': endSurahId,
      if (endAyahNumber != null) 'end_ayah_number': endAyahNumber,
      if (ayahCount != null) 'ayah_count': ayahCount,
    });
  }

  JuzsCompanion copyWith({
    Value<int>? id,
    Value<int>? startSurahId,
    Value<int>? startAyahNumber,
    Value<int>? endSurahId,
    Value<int>? endAyahNumber,
    Value<int>? ayahCount,
  }) {
    return JuzsCompanion(
      id: id ?? this.id,
      startSurahId: startSurahId ?? this.startSurahId,
      startAyahNumber: startAyahNumber ?? this.startAyahNumber,
      endSurahId: endSurahId ?? this.endSurahId,
      endAyahNumber: endAyahNumber ?? this.endAyahNumber,
      ayahCount: ayahCount ?? this.ayahCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startSurahId.present) {
      map['start_surah_id'] = Variable<int>(startSurahId.value);
    }
    if (startAyahNumber.present) {
      map['start_ayah_number'] = Variable<int>(startAyahNumber.value);
    }
    if (endSurahId.present) {
      map['end_surah_id'] = Variable<int>(endSurahId.value);
    }
    if (endAyahNumber.present) {
      map['end_ayah_number'] = Variable<int>(endAyahNumber.value);
    }
    if (ayahCount.present) {
      map['ayah_count'] = Variable<int>(ayahCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JuzsCompanion(')
          ..write('id: $id, ')
          ..write('startSurahId: $startSurahId, ')
          ..write('startAyahNumber: $startAyahNumber, ')
          ..write('endSurahId: $endSurahId, ')
          ..write('endAyahNumber: $endAyahNumber, ')
          ..write('ayahCount: $ayahCount')
          ..write(')'))
        .toString();
  }
}

class $AyahsTable extends Ayahs with TableInfo<$AyahsTable, AyahRow> {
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
  static const VerificationMeta _textArabicMeta = const VerificationMeta(
    'textArabic',
  );
  @override
  late final GeneratedColumn<String> textArabic = GeneratedColumn<String>(
    'text_arabic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textTranslationIdMeta = const VerificationMeta(
    'textTranslationId',
  );
  @override
  late final GeneratedColumn<String> textTranslationId =
      GeneratedColumn<String>(
        'text_translation_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _textTransliterationMeta =
      const VerificationMeta('textTransliteration');
  @override
  late final GeneratedColumn<String> textTransliteration =
      GeneratedColumn<String>(
        'text_transliteration',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sajdaTypeMeta = const VerificationMeta(
    'sajdaType',
  );
  @override
  late final GeneratedColumn<String> sajdaType = GeneratedColumn<String>(
    'sajda_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    surahId,
    ayahNumber,
    juzNumber,
    pageNumber,
    textArabic,
    textTranslationId,
    textTransliteration,
    sajdaType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahRow> instance, {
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
    if (data.containsKey('juz_number')) {
      context.handle(
        _juzNumberMeta,
        juzNumber.isAcceptableOrUnknown(data['juz_number']!, _juzNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_juzNumberMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('text_arabic')) {
      context.handle(
        _textArabicMeta,
        textArabic.isAcceptableOrUnknown(data['text_arabic']!, _textArabicMeta),
      );
    } else if (isInserting) {
      context.missing(_textArabicMeta);
    }
    if (data.containsKey('text_translation_id')) {
      context.handle(
        _textTranslationIdMeta,
        textTranslationId.isAcceptableOrUnknown(
          data['text_translation_id']!,
          _textTranslationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textTranslationIdMeta);
    }
    if (data.containsKey('text_transliteration')) {
      context.handle(
        _textTransliterationMeta,
        textTransliteration.isAcceptableOrUnknown(
          data['text_transliteration']!,
          _textTransliterationMeta,
        ),
      );
    }
    if (data.containsKey('sajda_type')) {
      context.handle(
        _sajdaTypeMeta,
        sajdaType.isAcceptableOrUnknown(data['sajda_type']!, _sajdaTypeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AyahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahRow(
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
      juzNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}juz_number'],
      )!,
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      textArabic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_arabic'],
      )!,
      textTranslationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_translation_id'],
      )!,
      textTransliteration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_transliteration'],
      ),
      sajdaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sajda_type'],
      ),
    );
  }

  @override
  $AyahsTable createAlias(String alias) {
    return $AyahsTable(attachedDatabase, alias);
  }
}

class AyahRow extends DataClass implements Insertable<AyahRow> {
  final int id;
  final int surahId;
  final int ayahNumber;
  final int juzNumber;
  final int pageNumber;
  final String textArabic;
  final String textTranslationId;
  final String? textTransliteration;
  final String? sajdaType;
  const AyahRow({
    required this.id,
    required this.surahId,
    required this.ayahNumber,
    required this.juzNumber,
    required this.pageNumber,
    required this.textArabic,
    required this.textTranslationId,
    this.textTransliteration,
    this.sajdaType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_id'] = Variable<int>(surahId);
    map['ayah_number'] = Variable<int>(ayahNumber);
    map['juz_number'] = Variable<int>(juzNumber);
    map['page_number'] = Variable<int>(pageNumber);
    map['text_arabic'] = Variable<String>(textArabic);
    map['text_translation_id'] = Variable<String>(textTranslationId);
    if (!nullToAbsent || textTransliteration != null) {
      map['text_transliteration'] = Variable<String>(textTransliteration);
    }
    if (!nullToAbsent || sajdaType != null) {
      map['sajda_type'] = Variable<String>(sajdaType);
    }
    return map;
  }

  AyahsCompanion toCompanion(bool nullToAbsent) {
    return AyahsCompanion(
      id: Value(id),
      surahId: Value(surahId),
      ayahNumber: Value(ayahNumber),
      juzNumber: Value(juzNumber),
      pageNumber: Value(pageNumber),
      textArabic: Value(textArabic),
      textTranslationId: Value(textTranslationId),
      textTransliteration: textTransliteration == null && nullToAbsent
          ? const Value.absent()
          : Value(textTransliteration),
      sajdaType: sajdaType == null && nullToAbsent
          ? const Value.absent()
          : Value(sajdaType),
    );
  }

  factory AyahRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahRow(
      id: serializer.fromJson<int>(json['id']),
      surahId: serializer.fromJson<int>(json['surahId']),
      ayahNumber: serializer.fromJson<int>(json['ayahNumber']),
      juzNumber: serializer.fromJson<int>(json['juzNumber']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      textArabic: serializer.fromJson<String>(json['textArabic']),
      textTranslationId: serializer.fromJson<String>(json['textTranslationId']),
      textTransliteration: serializer.fromJson<String?>(
        json['textTransliteration'],
      ),
      sajdaType: serializer.fromJson<String?>(json['sajdaType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahId': serializer.toJson<int>(surahId),
      'ayahNumber': serializer.toJson<int>(ayahNumber),
      'juzNumber': serializer.toJson<int>(juzNumber),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'textArabic': serializer.toJson<String>(textArabic),
      'textTranslationId': serializer.toJson<String>(textTranslationId),
      'textTransliteration': serializer.toJson<String?>(textTransliteration),
      'sajdaType': serializer.toJson<String?>(sajdaType),
    };
  }

  AyahRow copyWith({
    int? id,
    int? surahId,
    int? ayahNumber,
    int? juzNumber,
    int? pageNumber,
    String? textArabic,
    String? textTranslationId,
    Value<String?> textTransliteration = const Value.absent(),
    Value<String?> sajdaType = const Value.absent(),
  }) => AyahRow(
    id: id ?? this.id,
    surahId: surahId ?? this.surahId,
    ayahNumber: ayahNumber ?? this.ayahNumber,
    juzNumber: juzNumber ?? this.juzNumber,
    pageNumber: pageNumber ?? this.pageNumber,
    textArabic: textArabic ?? this.textArabic,
    textTranslationId: textTranslationId ?? this.textTranslationId,
    textTransliteration: textTransliteration.present
        ? textTransliteration.value
        : this.textTransliteration,
    sajdaType: sajdaType.present ? sajdaType.value : this.sajdaType,
  );
  AyahRow copyWithCompanion(AyahsCompanion data) {
    return AyahRow(
      id: data.id.present ? data.id.value : this.id,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      ayahNumber: data.ayahNumber.present
          ? data.ayahNumber.value
          : this.ayahNumber,
      juzNumber: data.juzNumber.present ? data.juzNumber.value : this.juzNumber,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      textArabic: data.textArabic.present
          ? data.textArabic.value
          : this.textArabic,
      textTranslationId: data.textTranslationId.present
          ? data.textTranslationId.value
          : this.textTranslationId,
      textTransliteration: data.textTransliteration.present
          ? data.textTransliteration.value
          : this.textTransliteration,
      sajdaType: data.sajdaType.present ? data.sajdaType.value : this.sajdaType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahRow(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('textArabic: $textArabic, ')
          ..write('textTranslationId: $textTranslationId, ')
          ..write('textTransliteration: $textTransliteration, ')
          ..write('sajdaType: $sajdaType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    surahId,
    ayahNumber,
    juzNumber,
    pageNumber,
    textArabic,
    textTranslationId,
    textTransliteration,
    sajdaType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahRow &&
          other.id == this.id &&
          other.surahId == this.surahId &&
          other.ayahNumber == this.ayahNumber &&
          other.juzNumber == this.juzNumber &&
          other.pageNumber == this.pageNumber &&
          other.textArabic == this.textArabic &&
          other.textTranslationId == this.textTranslationId &&
          other.textTransliteration == this.textTransliteration &&
          other.sajdaType == this.sajdaType);
}

class AyahsCompanion extends UpdateCompanion<AyahRow> {
  final Value<int> id;
  final Value<int> surahId;
  final Value<int> ayahNumber;
  final Value<int> juzNumber;
  final Value<int> pageNumber;
  final Value<String> textArabic;
  final Value<String> textTranslationId;
  final Value<String?> textTransliteration;
  final Value<String?> sajdaType;
  const AyahsCompanion({
    this.id = const Value.absent(),
    this.surahId = const Value.absent(),
    this.ayahNumber = const Value.absent(),
    this.juzNumber = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.textArabic = const Value.absent(),
    this.textTranslationId = const Value.absent(),
    this.textTransliteration = const Value.absent(),
    this.sajdaType = const Value.absent(),
  });
  AyahsCompanion.insert({
    this.id = const Value.absent(),
    required int surahId,
    required int ayahNumber,
    required int juzNumber,
    required int pageNumber,
    required String textArabic,
    required String textTranslationId,
    this.textTransliteration = const Value.absent(),
    this.sajdaType = const Value.absent(),
  }) : surahId = Value(surahId),
       ayahNumber = Value(ayahNumber),
       juzNumber = Value(juzNumber),
       pageNumber = Value(pageNumber),
       textArabic = Value(textArabic),
       textTranslationId = Value(textTranslationId);
  static Insertable<AyahRow> custom({
    Expression<int>? id,
    Expression<int>? surahId,
    Expression<int>? ayahNumber,
    Expression<int>? juzNumber,
    Expression<int>? pageNumber,
    Expression<String>? textArabic,
    Expression<String>? textTranslationId,
    Expression<String>? textTransliteration,
    Expression<String>? sajdaType,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahId != null) 'surah_id': surahId,
      if (ayahNumber != null) 'ayah_number': ayahNumber,
      if (juzNumber != null) 'juz_number': juzNumber,
      if (pageNumber != null) 'page_number': pageNumber,
      if (textArabic != null) 'text_arabic': textArabic,
      if (textTranslationId != null) 'text_translation_id': textTranslationId,
      if (textTransliteration != null)
        'text_transliteration': textTransliteration,
      if (sajdaType != null) 'sajda_type': sajdaType,
    });
  }

  AyahsCompanion copyWith({
    Value<int>? id,
    Value<int>? surahId,
    Value<int>? ayahNumber,
    Value<int>? juzNumber,
    Value<int>? pageNumber,
    Value<String>? textArabic,
    Value<String>? textTranslationId,
    Value<String?>? textTransliteration,
    Value<String?>? sajdaType,
  }) {
    return AyahsCompanion(
      id: id ?? this.id,
      surahId: surahId ?? this.surahId,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      juzNumber: juzNumber ?? this.juzNumber,
      pageNumber: pageNumber ?? this.pageNumber,
      textArabic: textArabic ?? this.textArabic,
      textTranslationId: textTranslationId ?? this.textTranslationId,
      textTransliteration: textTransliteration ?? this.textTransliteration,
      sajdaType: sajdaType ?? this.sajdaType,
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
    if (juzNumber.present) {
      map['juz_number'] = Variable<int>(juzNumber.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (textArabic.present) {
      map['text_arabic'] = Variable<String>(textArabic.value);
    }
    if (textTranslationId.present) {
      map['text_translation_id'] = Variable<String>(textTranslationId.value);
    }
    if (textTransliteration.present) {
      map['text_transliteration'] = Variable<String>(textTransliteration.value);
    }
    if (sajdaType.present) {
      map['sajda_type'] = Variable<String>(sajdaType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahsCompanion(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('textArabic: $textArabic, ')
          ..write('textTranslationId: $textTranslationId, ')
          ..write('textTransliteration: $textTransliteration, ')
          ..write('sajdaType: $sajdaType')
          ..write(')'))
        .toString();
  }
}

abstract class _$QuranDatabase extends GeneratedDatabase {
  _$QuranDatabase(QueryExecutor e) : super(e);
  $QuranDatabaseManager get managers => $QuranDatabaseManager(this);
  late final $MetaEntriesTable metaEntries = $MetaEntriesTable(this);
  late final $SurahsTable surahs = $SurahsTable(this);
  late final $JuzsTable juzs = $JuzsTable(this);
  late final $AyahsTable ayahs = $AyahsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    metaEntries,
    surahs,
    juzs,
    ayahs,
  ];
}

typedef $$MetaEntriesTableCreateCompanionBuilder =
    MetaEntriesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$MetaEntriesTableUpdateCompanionBuilder =
    MetaEntriesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$MetaEntriesTableFilterComposer
    extends Composer<_$QuranDatabase, $MetaEntriesTable> {
  $$MetaEntriesTableFilterComposer({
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

class $$MetaEntriesTableOrderingComposer
    extends Composer<_$QuranDatabase, $MetaEntriesTable> {
  $$MetaEntriesTableOrderingComposer({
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

class $$MetaEntriesTableAnnotationComposer
    extends Composer<_$QuranDatabase, $MetaEntriesTable> {
  $$MetaEntriesTableAnnotationComposer({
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

class $$MetaEntriesTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $MetaEntriesTable,
          MetaEntryRow,
          $$MetaEntriesTableFilterComposer,
          $$MetaEntriesTableOrderingComposer,
          $$MetaEntriesTableAnnotationComposer,
          $$MetaEntriesTableCreateCompanionBuilder,
          $$MetaEntriesTableUpdateCompanionBuilder,
          (
            MetaEntryRow,
            BaseReferences<_$QuranDatabase, $MetaEntriesTable, MetaEntryRow>,
          ),
          MetaEntryRow,
          PrefetchHooks Function()
        > {
  $$MetaEntriesTableTableManager(_$QuranDatabase db, $MetaEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetaEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetaEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetaEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => MetaEntriesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => MetaEntriesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetaEntriesTable, MetaEntryRow>(table),
                  BaseReferences<
                    _$QuranDatabase,
                    $MetaEntriesTable,
                    MetaEntryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MetaEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $MetaEntriesTable,
      MetaEntryRow,
      $$MetaEntriesTableFilterComposer,
      $$MetaEntriesTableOrderingComposer,
      $$MetaEntriesTableAnnotationComposer,
      $$MetaEntriesTableCreateCompanionBuilder,
      $$MetaEntriesTableUpdateCompanionBuilder,
      (
        MetaEntryRow,
        BaseReferences<_$QuranDatabase, $MetaEntriesTable, MetaEntryRow>,
      ),
      MetaEntryRow,
      PrefetchHooks Function()
    >;
typedef $$SurahsTableCreateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  required String nameArabic,
  required String nameLatin,
  required String meaningEn,
  Value<String?> meaningId,
  required String revelationType,
  required int ayahCount,
  required int revelationOrder,
  Value<String?> bismillah,
});
typedef $$SurahsTableUpdateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  Value<String> nameArabic,
  Value<String> nameLatin,
  Value<String> meaningEn,
  Value<String?> meaningId,
  Value<String> revelationType,
  Value<int> ayahCount,
  Value<int> revelationOrder,
  Value<String?> bismillah,
});

class $$SurahsTableFilterComposer
    extends Composer<_$QuranDatabase, $SurahsTable> {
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

  ColumnFilters<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameLatin => $composableBuilder(
    column: $table.nameLatin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaningEn => $composableBuilder(
    column: $table.meaningEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaningId => $composableBuilder(
    column: $table.meaningId,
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

  ColumnFilters<int> get revelationOrder => $composableBuilder(
    column: $table.revelationOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bismillah => $composableBuilder(
    column: $table.bismillah,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SurahsTableOrderingComposer
    extends Composer<_$QuranDatabase, $SurahsTable> {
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

  ColumnOrderings<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameLatin => $composableBuilder(
    column: $table.nameLatin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaningEn => $composableBuilder(
    column: $table.meaningEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaningId => $composableBuilder(
    column: $table.meaningId,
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

  ColumnOrderings<int> get revelationOrder => $composableBuilder(
    column: $table.revelationOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bismillah => $composableBuilder(
    column: $table.bismillah,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SurahsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $SurahsTable> {
  $$SurahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameLatin =>
      $composableBuilder(column: $table.nameLatin, builder: (column) => column);

  GeneratedColumn<String> get meaningEn =>
      $composableBuilder(column: $table.meaningEn, builder: (column) => column);

  GeneratedColumn<String> get meaningId =>
      $composableBuilder(column: $table.meaningId, builder: (column) => column);

  GeneratedColumn<String> get revelationType => $composableBuilder(
    column: $table.revelationType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ayahCount =>
      $composableBuilder(column: $table.ayahCount, builder: (column) => column);

  GeneratedColumn<int> get revelationOrder => $composableBuilder(
    column: $table.revelationOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bismillah =>
      $composableBuilder(column: $table.bismillah, builder: (column) => column);
}

class $$SurahsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $SurahsTable,
          SurahRow,
          $$SurahsTableFilterComposer,
          $$SurahsTableOrderingComposer,
          $$SurahsTableAnnotationComposer,
          $$SurahsTableCreateCompanionBuilder,
          $$SurahsTableUpdateCompanionBuilder,
          (SurahRow, BaseReferences<_$QuranDatabase, $SurahsTable, SurahRow>),
          SurahRow,
          PrefetchHooks Function()
        > {
  $$SurahsTableTableManager(_$QuranDatabase db, $SurahsTable table)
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
                Value<String> nameArabic = const Value.absent(),
                Value<String> nameLatin = const Value.absent(),
                Value<String> meaningEn = const Value.absent(),
                Value<String?> meaningId = const Value.absent(),
                Value<String> revelationType = const Value.absent(),
                Value<int> ayahCount = const Value.absent(),
                Value<int> revelationOrder = const Value.absent(),
                Value<String?> bismillah = const Value.absent(),
              }) => SurahsCompanion(
                id: id,
                nameArabic: nameArabic,
                nameLatin: nameLatin,
                meaningEn: meaningEn,
                meaningId: meaningId,
                revelationType: revelationType,
                ayahCount: ayahCount,
                revelationOrder: revelationOrder,
                bismillah: bismillah,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nameArabic,
                required String nameLatin,
                required String meaningEn,
                Value<String?> meaningId = const Value.absent(),
                required String revelationType,
                required int ayahCount,
                required int revelationOrder,
                Value<String?> bismillah = const Value.absent(),
              }) => SurahsCompanion.insert(
                id: id,
                nameArabic: nameArabic,
                nameLatin: nameLatin,
                meaningEn: meaningEn,
                meaningId: meaningId,
                revelationType: revelationType,
                ayahCount: ayahCount,
                revelationOrder: revelationOrder,
                bismillah: bismillah,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SurahsTable, SurahRow>(table),
                  BaseReferences<_$QuranDatabase, $SurahsTable, SurahRow>(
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

typedef $$SurahsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $SurahsTable,
      SurahRow,
      $$SurahsTableFilterComposer,
      $$SurahsTableOrderingComposer,
      $$SurahsTableAnnotationComposer,
      $$SurahsTableCreateCompanionBuilder,
      $$SurahsTableUpdateCompanionBuilder,
      (SurahRow, BaseReferences<_$QuranDatabase, $SurahsTable, SurahRow>),
      SurahRow,
      PrefetchHooks Function()
    >;
typedef $$JuzsTableCreateCompanionBuilder = JuzsCompanion Function({
  Value<int> id,
  required int startSurahId,
  required int startAyahNumber,
  required int endSurahId,
  required int endAyahNumber,
  required int ayahCount,
});
typedef $$JuzsTableUpdateCompanionBuilder = JuzsCompanion Function({
  Value<int> id,
  Value<int> startSurahId,
  Value<int> startAyahNumber,
  Value<int> endSurahId,
  Value<int> endAyahNumber,
  Value<int> ayahCount,
});

class $$JuzsTableFilterComposer extends Composer<_$QuranDatabase, $JuzsTable> {
  $$JuzsTableFilterComposer({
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

  ColumnFilters<int> get startSurahId => $composableBuilder(
    column: $table.startSurahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startAyahNumber => $composableBuilder(
    column: $table.startAyahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endSurahId => $composableBuilder(
    column: $table.endSurahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAyahNumber => $composableBuilder(
    column: $table.endAyahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JuzsTableOrderingComposer
    extends Composer<_$QuranDatabase, $JuzsTable> {
  $$JuzsTableOrderingComposer({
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

  ColumnOrderings<int> get startSurahId => $composableBuilder(
    column: $table.startSurahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startAyahNumber => $composableBuilder(
    column: $table.startAyahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endSurahId => $composableBuilder(
    column: $table.endSurahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAyahNumber => $composableBuilder(
    column: $table.endAyahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JuzsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $JuzsTable> {
  $$JuzsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startSurahId => $composableBuilder(
    column: $table.startSurahId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startAyahNumber => $composableBuilder(
    column: $table.startAyahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endSurahId => $composableBuilder(
    column: $table.endSurahId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endAyahNumber => $composableBuilder(
    column: $table.endAyahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ayahCount =>
      $composableBuilder(column: $table.ayahCount, builder: (column) => column);
}

class $$JuzsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $JuzsTable,
          JuzRow,
          $$JuzsTableFilterComposer,
          $$JuzsTableOrderingComposer,
          $$JuzsTableAnnotationComposer,
          $$JuzsTableCreateCompanionBuilder,
          $$JuzsTableUpdateCompanionBuilder,
          (JuzRow, BaseReferences<_$QuranDatabase, $JuzsTable, JuzRow>),
          JuzRow,
          PrefetchHooks Function()
        > {
  $$JuzsTableTableManager(_$QuranDatabase db, $JuzsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JuzsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JuzsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JuzsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> startSurahId = const Value.absent(),
                Value<int> startAyahNumber = const Value.absent(),
                Value<int> endSurahId = const Value.absent(),
                Value<int> endAyahNumber = const Value.absent(),
                Value<int> ayahCount = const Value.absent(),
              }) => JuzsCompanion(
                id: id,
                startSurahId: startSurahId,
                startAyahNumber: startAyahNumber,
                endSurahId: endSurahId,
                endAyahNumber: endAyahNumber,
                ayahCount: ayahCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int startSurahId,
                required int startAyahNumber,
                required int endSurahId,
                required int endAyahNumber,
                required int ayahCount,
              }) => JuzsCompanion.insert(
                id: id,
                startSurahId: startSurahId,
                startAyahNumber: startAyahNumber,
                endSurahId: endSurahId,
                endAyahNumber: endAyahNumber,
                ayahCount: ayahCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JuzsTable, JuzRow>(table),
                  BaseReferences<_$QuranDatabase, $JuzsTable, JuzRow>(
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

typedef $$JuzsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $JuzsTable,
      JuzRow,
      $$JuzsTableFilterComposer,
      $$JuzsTableOrderingComposer,
      $$JuzsTableAnnotationComposer,
      $$JuzsTableCreateCompanionBuilder,
      $$JuzsTableUpdateCompanionBuilder,
      (JuzRow, BaseReferences<_$QuranDatabase, $JuzsTable, JuzRow>),
      JuzRow,
      PrefetchHooks Function()
    >;
typedef $$AyahsTableCreateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  required int surahId,
  required int ayahNumber,
  required int juzNumber,
  required int pageNumber,
  required String textArabic,
  required String textTranslationId,
  Value<String?> textTransliteration,
  Value<String?> sajdaType,
});
typedef $$AyahsTableUpdateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  Value<int> surahId,
  Value<int> ayahNumber,
  Value<int> juzNumber,
  Value<int> pageNumber,
  Value<String> textArabic,
  Value<String> textTranslationId,
  Value<String?> textTransliteration,
  Value<String?> sajdaType,
});

class $$AyahsTableFilterComposer
    extends Composer<_$QuranDatabase, $AyahsTable> {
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

  ColumnFilters<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get juzNumber => $composableBuilder(
    column: $table.juzNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textArabic => $composableBuilder(
    column: $table.textArabic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textTranslationId => $composableBuilder(
    column: $table.textTranslationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textTransliteration => $composableBuilder(
    column: $table.textTransliteration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sajdaType => $composableBuilder(
    column: $table.sajdaType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AyahsTableOrderingComposer
    extends Composer<_$QuranDatabase, $AyahsTable> {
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

  ColumnOrderings<int> get surahId => $composableBuilder(
    column: $table.surahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get juzNumber => $composableBuilder(
    column: $table.juzNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textArabic => $composableBuilder(
    column: $table.textArabic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textTranslationId => $composableBuilder(
    column: $table.textTranslationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textTransliteration => $composableBuilder(
    column: $table.textTransliteration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sajdaType => $composableBuilder(
    column: $table.sajdaType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AyahsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $AyahsTable> {
  $$AyahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get surahId =>
      $composableBuilder(column: $table.surahId, builder: (column) => column);

  GeneratedColumn<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get juzNumber =>
      $composableBuilder(column: $table.juzNumber, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textArabic => $composableBuilder(
    column: $table.textArabic,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textTranslationId => $composableBuilder(
    column: $table.textTranslationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textTransliteration => $composableBuilder(
    column: $table.textTransliteration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sajdaType =>
      $composableBuilder(column: $table.sajdaType, builder: (column) => column);
}

class $$AyahsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $AyahsTable,
          AyahRow,
          $$AyahsTableFilterComposer,
          $$AyahsTableOrderingComposer,
          $$AyahsTableAnnotationComposer,
          $$AyahsTableCreateCompanionBuilder,
          $$AyahsTableUpdateCompanionBuilder,
          (AyahRow, BaseReferences<_$QuranDatabase, $AyahsTable, AyahRow>),
          AyahRow,
          PrefetchHooks Function()
        > {
  $$AyahsTableTableManager(_$QuranDatabase db, $AyahsTable table)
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
                Value<int> juzNumber = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<String> textArabic = const Value.absent(),
                Value<String> textTranslationId = const Value.absent(),
                Value<String?> textTransliteration = const Value.absent(),
                Value<String?> sajdaType = const Value.absent(),
              }) => AyahsCompanion(
                id: id,
                surahId: surahId,
                ayahNumber: ayahNumber,
                juzNumber: juzNumber,
                pageNumber: pageNumber,
                textArabic: textArabic,
                textTranslationId: textTranslationId,
                textTransliteration: textTransliteration,
                sajdaType: sajdaType,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int surahId,
                required int ayahNumber,
                required int juzNumber,
                required int pageNumber,
                required String textArabic,
                required String textTranslationId,
                Value<String?> textTransliteration = const Value.absent(),
                Value<String?> sajdaType = const Value.absent(),
              }) => AyahsCompanion.insert(
                id: id,
                surahId: surahId,
                ayahNumber: ayahNumber,
                juzNumber: juzNumber,
                pageNumber: pageNumber,
                textArabic: textArabic,
                textTranslationId: textTranslationId,
                textTransliteration: textTransliteration,
                sajdaType: sajdaType,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AyahsTable, AyahRow>(table),
                  BaseReferences<_$QuranDatabase, $AyahsTable, AyahRow>(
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

typedef $$AyahsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $AyahsTable,
      AyahRow,
      $$AyahsTableFilterComposer,
      $$AyahsTableOrderingComposer,
      $$AyahsTableAnnotationComposer,
      $$AyahsTableCreateCompanionBuilder,
      $$AyahsTableUpdateCompanionBuilder,
      (AyahRow, BaseReferences<_$QuranDatabase, $AyahsTable, AyahRow>),
      AyahRow,
      PrefetchHooks Function()
    >;

class $QuranDatabaseManager {
  final _$QuranDatabase _db;
  $QuranDatabaseManager(this._db);
  $$MetaEntriesTableTableManager get metaEntries =>
      $$MetaEntriesTableTableManager(_db, _db.metaEntries);
  $$SurahsTableTableManager get surahs =>
      $$SurahsTableTableManager(_db, _db.surahs);
  $$JuzsTableTableManager get juzs => $$JuzsTableTableManager(_db, _db.juzs);
  $$AyahsTableTableManager get ayahs =>
      $$AyahsTableTableManager(_db, _db.ayahs);
}
