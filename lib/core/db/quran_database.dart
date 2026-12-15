import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'quran_database.g.dart';

@DataClassName('MetaEntryRow')
class MetaEntries extends Table {
  @override
  String get tableName => 'meta';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('SurahRow')
class Surahs extends Table {
  @override
  String get tableName => 'surahs';

  IntColumn get id => integer()();
  TextColumn get nameArabic => text().named('name_arabic')();
  TextColumn get nameLatin => text().named('name_latin')();
  TextColumn get meaningEn => text().named('meaning_en')();
  TextColumn get meaningId => text().named('meaning_id').nullable()();
  TextColumn get revelationType => text().named('revelation_type')();
  IntColumn get ayahCount => integer().named('ayah_count')();
  IntColumn get revelationOrder => integer().named('revelation_order')();
  TextColumn get bismillah => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('JuzRow')
class Juzs extends Table {
  @override
  String get tableName => 'juzs';

  IntColumn get id => integer()();
  IntColumn get startSurahId => integer().named('start_surah_id')();
  IntColumn get startAyahNumber => integer().named('start_ayah_number')();
  IntColumn get endSurahId => integer().named('end_surah_id')();
  IntColumn get endAyahNumber => integer().named('end_ayah_number')();
  IntColumn get ayahCount => integer().named('ayah_count')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AyahRow')
class Ayahs extends Table {
  @override
  String get tableName => 'ayahs';

  IntColumn get id => integer()();
  IntColumn get surahId => integer().named('surah_id')();
  IntColumn get ayahNumber => integer().named('ayah_number')();
  IntColumn get juzNumber => integer().named('juz_number')();
  IntColumn get pageNumber => integer().named('page_number')();
  TextColumn get textArabic => text().named('text_arabic')();
  TextColumn get textTranslationId => text().named('text_translation_id')();
  TextColumn get textTransliteration =>
      text().named('text_transliteration').nullable()();
  TextColumn get sajdaType => text().named('sajda_type').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Hasil pencarian FTS5 untuk satu ayat.
class QuranSearchHit {
  const QuranSearchHit({
    required this.ayahId,
    required this.surahId,
    required this.ayahNumber,
    required this.surahNameLatin,
    required this.textArabic,
    required this.textTranslationId,
  });

  final int ayahId;
  final int surahId;
  final int ayahNumber;
  final String surahNameLatin;
  final String textArabic;
  final String textTranslationId;
}

/// Database Al-Quran read-only bawaan (`assets/data/quran.db`).
@DriftDatabase(tables: [MetaEntries, Surahs, Juzs, Ayahs])
class QuranDatabase extends _$QuranDatabase {
  QuranDatabase(super.e);

  /// Membuka file `quran.db` lokal dalam mode read-only (`PRAGMA query_only`).
  factory QuranDatabase.openFile(File file) {
    return QuranDatabase(
      NativeDatabase(
        file,
        setup: (rawDb) {
          rawDb.execute('PRAGMA query_only = ON;');
        },
      ),
    );
  }

  @override
  int get schemaVersion => 1;

  /// Database ini dibundel siap pakai (read-only); tidak pernah memodifikasi skema.
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (_) async {},
        onUpgrade: (_, _, _) async {},
      );

  Future<Map<String, String>> getMetaMap() async {
    final rows = await select(metaEntries).get();
    return {for (final row in rows) row.key: row.value};
  }

  Future<List<SurahRow>> getAllSurahs() {
    return (select(surahs)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  }

  Future<SurahRow?> getSurahById(int surahId) {
    return (select(surahs)..where((t) => t.id.equals(surahId)))
        .getSingleOrNull();
  }

  Future<List<JuzRow>> getAllJuzs() {
    return (select(juzs)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  }

  Future<List<AyahRow>> getAyahsBySurah(int surahId) {
    return (select(ayahs)
          ..where((t) => t.surahId.equals(surahId))
          ..orderBy([(t) => OrderingTerm.asc(t.ayahNumber)]))
        .get();
  }

  Future<AyahRow?> getAyah(int surahId, int ayahNumber) {
    return (select(ayahs)
          ..where(
            (t) =>
                t.surahId.equals(surahId) & t.ayahNumber.equals(ayahNumber),
          ))
        .getSingleOrNull();
  }

  Future<int> countTotalAyahs() async {
    final countExp = ayahs.id.count();
    final query = selectOnly(ayahs)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  /// Pencarian cepat menggunakan indeks virtual FTS5 (`ayahs_fts`).
  Future<List<QuranSearchHit>> searchFts(
    String ftsQuery, {
    int limit = 200,
  }) async {
    final result = await searchFtsWithTotal(ftsQuery, limit: limit);
    return result.hits;
  }

  /// Pencarian FTS5 yang mengembalikan hasil terbatas (`limit`, default 200)
  /// beserta jumlah total kecocokan di seluruh Al-Quran (Q-05).
  Future<({int totalCount, List<QuranSearchHit> hits})> searchFtsWithTotal(
    String ftsQuery, {
    int limit = 200,
  }) async {
    final trimmed = ftsQuery.trim();
    if (trimmed.isEmpty) {
      return (totalCount: 0, hits: const <QuranSearchHit>[]);
    }

    final countRow = await customSelect(
      'SELECT COUNT(*) AS total FROM ayahs_fts WHERE ayahs_fts MATCH ?',
      variables: [Variable.withString(trimmed)],
    ).getSingle();
    final totalCount = countRow.read<int>('total');
    if (totalCount == 0) {
      return (totalCount: 0, hits: const <QuranSearchHit>[]);
    }

    final rows = await customSelect(
      '''
      SELECT
        a.id AS ayah_id,
        a.surah_id AS surah_id,
        a.ayah_number AS ayah_number,
        s.name_latin AS surah_name_latin,
        a.text_arabic AS text_arabic,
        a.text_translation_id AS text_translation_id
      FROM ayahs_fts f
      INNER JOIN ayahs a ON a.id = f.rowid
      INNER JOIN surahs s ON s.id = a.surah_id
      WHERE ayahs_fts MATCH ?
      ORDER BY bm25(ayahs_fts), a.id
      LIMIT ?
      ''',
      variables: [
        Variable.withString(trimmed),
        Variable.withInt(limit),
      ],
      readsFrom: {ayahs, surahs},
    ).get();

    final hits = rows
        .map(
          (row) => QuranSearchHit(
            ayahId: row.read<int>('ayah_id'),
            surahId: row.read<int>('surah_id'),
            ayahNumber: row.read<int>('ayah_number'),
            surahNameLatin: row.read<String>('surah_name_latin'),
            textArabic: row.read<String>('text_arabic'),
            textTranslationId: row.read<String>('text_translation_id'),
          ),
        )
        .toList(growable: false);

    return (totalCount: totalCount, hits: hits);
  }
}
