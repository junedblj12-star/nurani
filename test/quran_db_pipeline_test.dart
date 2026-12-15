import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/core/db/quran_db_asset_copier.dart';
import 'package:nurani/core/db/user_database.dart';
import 'package:nurani/features/quran/domain/arabic_search_normalizer.dart';

class _DiskAssetBundle extends CachingAssetBundle {
  _DiskAssetBundle(this._overrides);

  final Map<String, Uint8List> _overrides;

  @override
  Future<ByteData> load(String key) async {
    final override = _overrides[key];
    if (override != null) {
      return ByteData.sublistView(override);
    }
    final file = File(key);
    final bytes = await file.readAsBytes();
    return ByteData.sublistView(bytes);
  }
}

void main() {
  final dbFile = File('assets/data/quran.db');
  final markerFile = File('assets/data/quran.db.sha256');
  final sourcesMdFile = File('assets/data/SOURCES.md');

  group('M1 Pipeline data Quran — Checksum & SOURCES.md', () {
    test('checksum SHA-256 quran.db cocok dengan SOURCES.md dan marker file',
        () async {
      expect(await dbFile.exists(), isTrue,
          reason: 'assets/data/quran.db harus sudah dibangun oleh tool/');
      expect(await markerFile.exists(), isTrue);
      expect(await sourcesMdFile.exists(), isTrue);

      final actualHash = sha256.convert(await dbFile.readAsBytes()).toString();
      final markerHash = (await markerFile.readAsString()).trim();
      expect(actualHash, equals(markerHash),
          reason: 'Marker assets/data/quran.db.sha256 harus cocok');

      final sourcesContent = await sourcesMdFile.readAsString();
      final match = RegExp(
        r'^\|\s*`assets/data/quran\.db`\s*\|.*\|\s*`([0-9a-f]{64})`\s*\|$',
        multiLine: true,
      ).firstMatch(sourcesContent);
      expect(match, isNotNull,
          reason: 'Checksum assets/data/quran.db wajib tercatat di SOURCES.md');
      expect(
        actualHash,
        equals(match!.group(1)),
        reason: 'Checksum quran.db berubah tanpa pembaruan di SOURCES.md',
      );
    });
  });

  group('M1 Pipeline data Quran — Validasi Drift & FTS5', () {
    late QuranDatabase db;

    setUp(() {
      db = QuranDatabase.openFile(dbFile);
    });

    tearDown(() async {
      await db.close();
    });

    test('validasi 114 surah, 6.236 ayat, jumlah ayat per surah, dan 30 juz',
        () async {
      final surahs = await db.getAllSurahs();
      final juzs = await db.getAllJuzs();
      final totalAyahs = await db.countTotalAyahs();
      final meta = await db.getMetaMap();

      expect(surahs.length, equals(114));
      expect(totalAyahs, equals(6236));
      expect(juzs.length, equals(30));
      expect(meta['total_surahs'], equals('114'));
      expect(meta['total_ayahs'], equals('6236'));
      expect(meta['total_juzs'], equals('30'));

      // Cocokkan jumlah ayat tiap surah dengan metadata
      var sumSurahAyahs = 0;
      for (final surah in surahs) {
        final ayahs = await db.getAyahsBySurah(surah.id);
        expect(
          ayahs.length,
          equals(surah.ayahCount),
          reason: 'Jumlah ayat surah ${surah.id} tidak cocok dengan metadata',
        );
        expect(ayahs.first.ayahNumber, equals(1));
        expect(ayahs.last.ayahNumber, equals(surah.ayahCount));
        sumSurahAyahs += ayahs.length;
      }
      expect(sumSurahAyahs, equals(6236));

      // Cek 30 juz: awal Juz 1 = 1:1, akhir Juz 30 = 114:6, total = 6.236
      expect(juzs.first.id, equals(1));
      expect(juzs.first.startSurahId, equals(1));
      expect(juzs.first.startAyahNumber, equals(1));
      expect(juzs.last.id, equals(30));
      expect(juzs.last.endSurahId, equals(114));
      expect(juzs.last.endAyahNumber, equals(6));
      final sumJuzAyahs = juzs.fold<int>(0, (acc, j) => acc + j.ayahCount);
      expect(sumJuzAyahs, equals(6236));

      // Cek aturan basmalah: surah 1 dan 9 null, 112 surah lainnya non-null
      final withBismillah = surahs.where((s) => s.bismillah != null).length;
      expect(withBismillah, equals(112));
      expect(surahs[0].bismillah, isNull); // Al-Fatihah
      expect(surahs[8].bismillah, isNull); // At-Taubah
      expect(surahs[1].bismillah, isNotNull); // Al-Baqarah
    });

    test('indeks FTS5 mencari terjemahan Indonesia, nama surah, dan Arab tanpa harakat',
        () async {
      // 1. Terjemahan Indonesia (case-insensitive)
      final kursiHits = await db.searchFts('text_translation_id:kursi');
      expect(
        kursiHits.any((h) => h.surahId == 2 && h.ayahNumber == 255),
        isTrue,
      );

      // 2. Nama surah Latin
      final fatihahHits = await db.searchFts('surah_name_latin:Faatiha');
      expect(fatihahHits.length, equals(7));

      // 3. Teks Arab tanpa harakat (normalisasi di kolom indeks terpisah)
      final queryNoHarakat = normalizeArabicForSearch('الحمد لله');
      final arabicHits = await db.searchFts(
        'text_arabic_normalized:"$queryNoHarakat"',
      );
      expect(
        arabicHits.any((h) => h.surahId == 1 && h.ayahNumber == 2),
        isTrue,
      );

      // Pastikan teks tampilan di tabel ayahs tetap utuh berharakat (tidak dinormalisasi)
      final fatihah2 = await db.getAyah(1, 2);
      expect(fatihah2, isNotNull);
      expect(fatihah2!.textArabic, isNot(equals(normalizeArabicForSearch(fatihah2.textArabic))));
    });

    test('quran.db dibuka read-only (PRAGMA query_only menolak penulisan)',
        () async {
      await expectLater(
        () => db.customStatement(
          "INSERT INTO meta (key, value) VALUES ('test_write', 'blocked')",
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('M1 Pipeline data Quran — Copy DB saat install pertama', () {
    test('menyalin aset quran.db saat install pertama dan melewati salin ulang',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('nurani_m1_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final copier = QuranDbAssetCopier(
        assetBundle: _DiskAssetBundle(const {}),
        directoryProvider: () async => tempDir,
      );

      // Install pertama: harus menyalin DB
      final firstCopy = await copier.ensureCopied();
      expect(firstCopy.copied, isTrue);
      expect(await firstCopy.file.exists(), isTrue);
      expect(await firstCopy.file.length(), equals(await dbFile.length()));

      // Pastikan file hasil salinan bisa dibuka langsung oleh Drift
      final copiedDb = QuranDatabase.openFile(firstCopy.file);
      addTearDown(copiedDb.close);
      expect((await copiedDb.getAllSurahs()).length, equals(114));
      expect(await copiedDb.countTotalAyahs(), equals(6236));

      // Buka ulang: tidak perlu menyalin lagi selama checksum sama
      final secondCopy = await copier.ensureCopied();
      expect(secondCopy.copied, isFalse);
      expect(secondCopy.file.path, equals(firstCopy.file.path));

      // Simulasi pembaruan aset DB (checksum berubah): harus menyalin ulang
      final updatedCopier = QuranDbAssetCopier(
        assetBundle: _DiskAssetBundle({
          kQuranDbChecksumAssetPath:
              Uint8List.fromList(utf8.encode('simulated-new-checksum\n')),
        }),
        directoryProvider: () async => tempDir,
      );
      final updatedCopy = await updatedCopier.ensureCopied();
      expect(updatedCopy.copied, isTrue);
      expect(updatedCopy.sha256, equals('simulated-new-checksum'));
    });
  });

  group('M1 — Database pengguna terpisah (UserDatabase)', () {
    test('mendukung simpan bookmark dan terakhir dibaca di DB terpisah',
        () async {
      final userDb = UserDatabase(NativeDatabase.memory());
      addTearDown(userDb.close);

      await userDb.into(userDb.bookmarks).insert(
            BookmarksCompanion.insert(surahId: 2, ayahNumber: 255),
          );
      final bookmarks = await userDb.select(userDb.bookmarks).get();
      expect(bookmarks.length, equals(1));
      expect(bookmarks.first.surahId, equals(2));
      expect(bookmarks.first.ayahNumber, equals(255));

      await userDb.into(userDb.lastReads).insertOnConflictUpdate(
            const LastReadsCompanion(
              id: Value(1),
              surahId: Value(18),
              ayahNumber: Value(10),
            ),
          );
      final lastRead = await userDb.select(userDb.lastReads).getSingle();
      expect(lastRead.surahId, equals(18));
      expect(lastRead.ayahNumber, equals(10));
    });
  });
}
