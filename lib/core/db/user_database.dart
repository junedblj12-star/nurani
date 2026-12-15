import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'user_database.g.dart';

@DataClassName('BookmarkRow')
class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surahId => integer().named('surah_id')();
  IntColumn get ayahNumber => integer().named('ayah_number')();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {surahId, ayahNumber},
      ];
}

@DataClassName('LastReadRow')
class LastReads extends Table {
  /// Baris tunggal (`id = 1`) untuk posisi terakhir dibaca Al-Quran.
  IntColumn get id => integer()();
  IntColumn get surahId => integer().named('surah_id')();
  IntColumn get ayahNumber => integer().named('ayah_number')();
  DateTimeColumn get updatedAt =>
      dateTime().named('updated_at').withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FavoriteDoaRow')
class FavoriteDoas extends Table {
  TextColumn get doaId => text().named('doa_id')();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {doaId};
}

/// Database terpisah (read-write) untuk data pengguna: bookmark, terakhir dibaca,
/// dan favorit doa. Terpisah dari `quran.db` yang read-only.
@DriftDatabase(tables: [Bookmarks, LastReads, FavoriteDoas])
class UserDatabase extends _$UserDatabase {
  UserDatabase(super.e);

  factory UserDatabase.openFile(File file) {
    return UserDatabase(NativeDatabase.createInBackground(file));
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // Migrasi masa depan ditambahkan di sini secara bertahap.
        },
      );
}
