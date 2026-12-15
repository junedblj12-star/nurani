import 'package:drift/drift.dart';
import 'package:nurani/core/db/user_database.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';

/// Repository data pengguna Al-Quran (terakhir dibaca & bookmark) di `user.db`.
class UserQuranRepository {
  UserQuranRepository(this._db);

  final UserDatabase _db;

  static const int _lastReadRowId = 1;

  Future<LastReadPosition?> getLastRead() async {
    final row = await (_db.select(_db.lastReads)
          ..where((t) => t.id.equals(_lastReadRowId)))
        .getSingleOrNull();
    return row == null ? null : _mapLastRead(row);
  }

  Stream<LastReadPosition?> watchLastRead() {
    return (_db.select(_db.lastReads)
          ..where((t) => t.id.equals(_lastReadRowId)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _mapLastRead(row));
  }

  Future<void> saveLastRead({
    required int surahId,
    required int ayahNumber,
    DateTime? updatedAt,
  }) async {
    await _db.into(_db.lastReads).insertOnConflictUpdate(
          LastReadsCompanion(
            id: const Value(_lastReadRowId),
            surahId: Value(surahId),
            ayahNumber: Value(ayahNumber),
            updatedAt: Value(updatedAt ?? DateTime.now().toUtc()),
          ),
        );
  }

  Stream<Set<int>> watchBookmarkedAyahNumbers(int surahId) {
    return (_db.select(_db.bookmarks)..where((t) => t.surahId.equals(surahId)))
        .watch()
        .map((rows) => rows.map((r) => r.ayahNumber).toSet());
  }

  /// Mengamati seluruh bookmark dengan urutan terbaru dulu (Q-06).
  Stream<List<BookmarkRecord>> watchAllBookmarks() {
    return (_db.select(_db.bookmarks)
          ..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .watch()
        .map(
          (rows) => rows
              .map(
                (r) => BookmarkRecord(
                  surahId: r.surahId,
                  ayahNumber: r.ayahNumber,
                  createdAt: r.createdAt,
                ),
              )
              .toList(growable: false),
        );
  }

  Future<List<BookmarkRecord>> getAllBookmarks() async {
    final rows = await (_db.select(_db.bookmarks)
          ..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .get();
    return rows
        .map(
          (r) => BookmarkRecord(
            surahId: r.surahId,
            ayahNumber: r.ayahNumber,
            createdAt: r.createdAt,
          ),
        )
        .toList(growable: false);
  }

  Future<void> addBookmark({
    required int surahId,
    required int ayahNumber,
    DateTime? createdAt,
  }) async {
    await _db.into(_db.bookmarks).insert(
          BookmarksCompanion.insert(
            surahId: surahId,
            ayahNumber: ayahNumber,
            createdAt: Value(createdAt ?? DateTime.now().toUtc()),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> removeBookmark({
    required int surahId,
    required int ayahNumber,
  }) async {
    await (_db.delete(_db.bookmarks)
          ..where(
            (t) =>
                t.surahId.equals(surahId) & t.ayahNumber.equals(ayahNumber),
          ))
        .go();
  }

  Future<bool> toggleBookmark({
    required int surahId,
    required int ayahNumber,
  }) async {
    final existing = await (_db.select(_db.bookmarks)
          ..where(
            (t) =>
                t.surahId.equals(surahId) & t.ayahNumber.equals(ayahNumber),
          ))
        .getSingleOrNull();
    if (existing != null) {
      await (_db.delete(_db.bookmarks)..where((t) => t.id.equals(existing.id)))
          .go();
      return false;
    }
    await addBookmark(surahId: surahId, ayahNumber: ayahNumber);
    return true;
  }

  Future<void> clearAllBookmarks() async {
    await _db.delete(_db.bookmarks).go();
  }

  Stream<Set<String>> watchFavoriteDoaIds() {
    return _db
        .select(_db.favoriteDoas)
        .watch()
        .map((rows) => rows.map((r) => r.doaId).toSet());
  }

  Future<Set<String>> getFavoriteDoaIds() async {
    final rows = await _db.select(_db.favoriteDoas).get();
    return rows.map((r) => r.doaId).toSet();
  }

  Future<bool> toggleFavoriteDoa(String doaId) async {
    final existing = await (_db.select(_db.favoriteDoas)
          ..where((t) => t.doaId.equals(doaId)))
        .getSingleOrNull();
    if (existing != null) {
      await (_db.delete(_db.favoriteDoas)..where((t) => t.doaId.equals(doaId)))
          .go();
      return false;
    }
    await _db.into(_db.favoriteDoas).insert(
          FavoriteDoasCompanion.insert(doaId: doaId),
          mode: InsertMode.insertOrReplace,
        );
    return true;
  }

  Future<void> clearAllFavoriteDoas() async {
    await _db.delete(_db.favoriteDoas).go();
  }

  LastReadPosition _mapLastRead(LastReadRow row) {
    return LastReadPosition(
      surahId: row.surahId,
      ayahNumber: row.ayahNumber,
      updatedAt: row.updatedAt,
    );
  }
}
