import 'package:nurani/core/db/database_providers.dart';
import 'package:nurani/features/quran/data/quran_repository.dart';
import 'package:nurani/features/quran/data/user_quran_repository.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'quran_providers.g.dart';

class SurahDetailData {
  const SurahDetailData({
    required this.surah,
    required this.ayahs,
  });

  final Surah surah;
  final List<Ayah> ayahs;
}

@Riverpod(keepAlive: true)
Future<QuranRepository> quranRepository(Ref ref) async {
  final db = await ref.watch(quranDatabaseProvider.future);
  return QuranRepository(db);
}

@Riverpod(keepAlive: true)
Future<UserQuranRepository> userQuranRepository(Ref ref) async {
  final db = await ref.watch(userDatabaseProvider.future);
  return UserQuranRepository(db);
}

@Riverpod(keepAlive: true)
Future<List<Surah>> surahList(Ref ref) async {
  final repo = await ref.watch(quranRepositoryProvider.future);
  return repo.getAllSurahs();
}

@Riverpod(keepAlive: true)
Future<List<JuzSummary>> juzList(Ref ref) async {
  final repo = await ref.watch(quranRepositoryProvider.future);
  return repo.getAllJuzSummaries();
}

@riverpod
Future<SurahDetailData?> surahDetail(Ref ref, int surahId) async {
  final repo = await ref.watch(quranRepositoryProvider.future);
  final surah = await repo.getSurahById(surahId);
  if (surah == null) return null;
  final ayahs = await repo.getAyahsBySurah(surahId);
  return SurahDetailData(surah: surah, ayahs: ayahs);
}

@riverpod
Stream<LastReadPosition?> lastReadPosition(Ref ref) async* {
  final userRepo = await ref.watch(userQuranRepositoryProvider.future);
  final quranRepo = await ref.watch(quranRepositoryProvider.future);
  final surahs = await quranRepo.getAllSurahs();
  final surahNames = {for (final s in surahs) s.id: s.nameLatin};

  await for (final pos in userRepo.watchLastRead()) {
    if (pos == null) {
      yield null;
    } else {
      yield LastReadPosition(
        surahId: pos.surahId,
        ayahNumber: pos.ayahNumber,
        updatedAt: pos.updatedAt,
        surahNameLatin: surahNames[pos.surahId],
      );
    }
  }
}

@riverpod
Stream<Set<int>> surahBookmarks(Ref ref, int surahId) async* {
  final userRepo = await ref.watch(userQuranRepositoryProvider.future);
  yield* userRepo.watchBookmarkedAyahNumbers(surahId);
}

@riverpod
Stream<List<BookmarkDisplayItem>> bookmarkDisplayList(Ref ref) async* {
  final userRepo = await ref.watch(userQuranRepositoryProvider.future);
  final quranRepo = await ref.watch(quranRepositoryProvider.future);
  final surahs = await quranRepo.getAllSurahs();
  final surahMap = {for (final s in surahs) s.id: s};

  await for (final records in userRepo.watchAllBookmarks()) {
    final items = <BookmarkDisplayItem>[];
    for (final rec in records) {
      final surah = surahMap[rec.surahId];
      final ayah = await quranRepo.getAyah(rec.surahId, rec.ayahNumber);
      if (surah == null || ayah == null) continue;
      items.add(
        BookmarkDisplayItem(
          surahId: rec.surahId,
          ayahNumber: rec.ayahNumber,
          surahNameLatin: surah.nameLatin,
          surahNameArabic: surah.nameArabic,
          textArabic: ayah.textArabic,
          textTranslationId: ayah.textTranslationId,
          createdAt: rec.createdAt,
        ),
      );
    }
    yield items;
  }
}

@riverpod
Future<QuranSearchResultPage> quranSearchResults(
  Ref ref,
  String rawQuery,
) async {
  final repo = await ref.watch(quranRepositoryProvider.future);
  return repo.search(rawQuery);
}
