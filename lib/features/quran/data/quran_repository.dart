import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/domain/quran_search_query.dart';

class QuranRepository {
  QuranRepository(this._db);

  final QuranDatabase _db;

  Future<List<Surah>> getAllSurahs() async {
    final rows = await _db.getAllSurahs();
    return rows.map(_mapSurah).toList(growable: false);
  }

  Future<Surah?> getSurahById(int surahId) async {
    final row = await _db.getSurahById(surahId);
    return row == null ? null : _mapSurah(row);
  }

  Future<List<JuzSummary>> getAllJuzSummaries() async {
    final juzRows = await _db.getAllJuzs();
    final surahRows = await _db.getAllSurahs();
    final surahMap = {for (final s in surahRows) s.id: s};

    return juzRows.map((j) {
      final startSurah = surahMap[j.startSurahId]!;
      final endSurah = surahMap[j.endSurahId]!;
      return JuzSummary(
        id: j.id,
        startSurahId: j.startSurahId,
        startSurahNameLatin: startSurah.nameLatin,
        startSurahNameArabic: startSurah.nameArabic,
        startAyahNumber: j.startAyahNumber,
        endSurahId: j.endSurahId,
        endSurahNameLatin: endSurah.nameLatin,
        endAyahNumber: j.endAyahNumber,
        ayahCount: j.ayahCount,
      );
    }).toList(growable: false);
  }

  Future<List<Ayah>> getAyahsBySurah(int surahId) async {
    final rows = await _db.getAyahsBySurah(surahId);
    return rows.map(_mapAyah).toList(growable: false);
  }

  Future<Ayah?> getAyah(int surahId, int ayahNumber) async {
    final row = await _db.getAyah(surahId, ayahNumber);
    return row == null ? null : _mapAyah(row);
  }

  /// Pencarian offline Al-Quran lewat FTS5 (terjemahan Indonesia, nama surah,
  /// dan teks Arab ternormalisasi harakat), maksimal 200 hasil + jumlah total.
  Future<QuranSearchResultPage> search(
    String rawQuery, {
    int limit = QuranSearchResultPage.defaultLimit,
  }) async {
    final parsed = parseQuranSearchQuery(rawQuery);
    if (parsed.isEmpty) {
      return QuranSearchResultPage(
        query: parsed.rawQuery,
        terms: const [],
        isArabic: parsed.isArabic,
        totalCount: 0,
        items: const [],
      );
    }

    final result = await _db.searchFtsWithTotal(
      parsed.ftsExpression,
      limit: limit,
    );

    return QuranSearchResultPage(
      query: parsed.rawQuery,
      terms: parsed.terms,
      isArabic: parsed.isArabic,
      totalCount: result.totalCount,
      items: result.hits
          .map(
            (hit) => QuranSearchResultItem(
              ayahId: hit.ayahId,
              surahId: hit.surahId,
              ayahNumber: hit.ayahNumber,
              surahNameLatin: hit.surahNameLatin,
              textArabic: hit.textArabic,
              textTranslationId: hit.textTranslationId,
            ),
          )
          .toList(growable: false),
    );
  }

  Surah _mapSurah(SurahRow row) {
    return Surah(
      id: row.id,
      nameArabic: row.nameArabic,
      nameLatin: row.nameLatin,
      meaningEn: row.meaningEn,
      meaningId: row.meaningId,
      revelationType: RevelationType.fromRaw(row.revelationType),
      ayahCount: row.ayahCount,
      revelationOrder: row.revelationOrder,
      bismillah: row.bismillah,
    );
  }

  Ayah _mapAyah(AyahRow row) {
    return Ayah(
      id: row.id,
      surahId: row.surahId,
      ayahNumber: row.ayahNumber,
      juzNumber: row.juzNumber,
      pageNumber: row.pageNumber,
      textArabic: row.textArabic,
      textTranslationId: row.textTranslationId,
      textTransliteration: row.textTransliteration,
      sajdaType: row.sajdaType,
    );
  }
}
