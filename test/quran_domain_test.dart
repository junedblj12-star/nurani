import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/features/quran/data/quran_repository.dart';
import 'package:nurani/features/quran/domain/ayah_share_formatter.dart';
import 'package:nurani/features/quran/domain/jump_to_ayah_validator.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';

void main() {
  group('M2 Domain — Validasi lompat ke ayat (Q-04)', () {
    const sampleSurah = Surah(
      id: 1,
      nameArabic: 'الفاتحة',
      nameLatin: 'Al-Faatiha',
      meaningEn: 'The Opening',
      revelationType: RevelationType.makkiyah,
      ayahCount: 7,
      revelationOrder: 5,
    );

    test('menolak input kosong, bukan angka, nol, negatif, dan melebihi rentang',
        () {
      expect(
        validateJumpToAyah(surah: sampleSurah, rawAyahInput: '   ').error,
        equals(JumpValidationError.empty),
      );
      expect(
        validateJumpToAyah(surah: sampleSurah, rawAyahInput: 'abc').error,
        equals(JumpValidationError.invalidNumber),
      );
      expect(
        validateJumpToAyah(surah: sampleSurah, rawAyahInput: '0').error,
        equals(JumpValidationError.outOfRange),
      );
      expect(
        validateJumpToAyah(surah: sampleSurah, rawAyahInput: '-3').error,
        equals(JumpValidationError.outOfRange),
      );
      expect(
        validateJumpToAyah(surah: sampleSurah, rawAyahInput: '8').error,
        equals(JumpValidationError.outOfRange),
      );
    });

    test('menerima nomor ayat pada batas bawah dan batas atas surah', () {
      final first = validateJumpToAyah(surah: sampleSurah, rawAyahInput: '1');
      final last = validateJumpToAyah(surah: sampleSurah, rawAyahInput: '7');

      expect(first.isValid, isTrue);
      expect(first.ayahNumber, equals(1));
      expect(last.isValid, isTrue);
      expect(last.ayahNumber, equals(7));
    });
  });

  group('M2 Domain — Format salin/bagikan identik byte-for-byte (Q-03)', () {
    late QuranDatabase db;
    late QuranRepository repo;

    setUp(() {
      db = QuranDatabase.openFile(File('assets/data/quran.db'));
      repo = QuranRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('salin ayat 1:1 dan 2:255 mempertahankan byte Arab & terjemahan utuh',
        () async {
      final alFatihah = (await repo.getSurahById(1))!;
      final ayah1 = (await repo.getAyah(1, 1))!;
      final formatted1 = formatAyahForCopyOrShare(
        surah: alFatihah,
        ayah: ayah1,
      );

      final parts1 = formatted1.split('\n\n');
      expect(parts1.length, equals(3));
      expect(
        utf8.encode(parts1[0]),
        equals(utf8.encode(ayah1.textArabic)),
        reason: 'Teks Arab hasil salin harus identik byte-for-byte',
      );
      expect(
        utf8.encode(parts1[1]),
        equals(utf8.encode(ayah1.textTranslationId)),
        reason: 'Terjemahan hasil salin harus identik byte-for-byte',
      );
      expect(parts1[2], equals('(QS. Al-Faatiha:1)'));

      final alBaqarah = (await repo.getSurahById(2))!;
      final ayatKursi = (await repo.getAyah(2, 255))!;
      final formatted255 = formatAyahForCopyOrShare(
        surah: alBaqarah,
        ayah: ayatKursi,
      );
      final parts255 = formatted255.split('\n\n');
      expect(
        utf8.encode(parts255[0]),
        equals(utf8.encode(ayatKursi.textArabic)),
      );
      expect(
        utf8.encode(parts255[1]),
        equals(utf8.encode(ayatKursi.textTranslationId)),
      );
      expect(parts255[2], equals('(QS. Al-Baqara:255)'));
    });
  });

  group('M2 Domain — Preferensi baca (5 tingkat huruf & tinggi baris >= 1.8x)',
      () {
    test('memiliki 5 tingkat ukuran huruf dan clamp rentang 1..5', () {
      expect(ReadingPreferences.arabicFontSizes.length, equals(5));
      expect(ReadingPreferences.translationFontSizes.length, equals(5));
      expect(ReadingPreferences.arabicLineHeight, greaterThanOrEqualTo(1.8));

      const base = ReadingPreferences();
      expect(base.copyWith(arabicFontLevel: 99).arabicFontLevel, equals(5));
      expect(base.copyWith(arabicFontLevel: -5).arabicFontLevel, equals(1));
      expect(
        base.copyWith(arabicFontLevel: 5).arabicFontSize,
        greaterThan(base.copyWith(arabicFontLevel: 1).arabicFontSize),
      );
    });
  });
}
