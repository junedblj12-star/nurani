import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/app.dart';
import 'package:nurani/core/db/database_providers.dart';
import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/core/db/user_database.dart';
import 'package:nurani/features/quran/data/quran_repository.dart';
import 'package:nurani/features/quran/data/user_quran_repository.dart';
import 'package:nurani/features/quran/domain/quran_search_query.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('M3 Domain — Parser kueri FTS5 & sorotan teks (Q-05)', () {
    test('menangani tanda baca, operator FTS5, dan teks Arab tanpa crash', () {
      final latin = parseQuranSearchQuery('Al-Baqara OR "kursi":255*');
      expect(latin.isEmpty, isFalse);
      expect(latin.isArabic, isFalse);
      expect(latin.ftsExpression, contains('"Al"*'));
      expect(latin.ftsExpression, contains('"Baqara"*'));
      expect(latin.ftsExpression, contains('"kursi"*'));

      final arabic = parseQuranSearchQuery('ٱلْحَمْدُ لِلَّهِ');
      expect(arabic.isArabic, isTrue);
      expect(arabic.terms, equals(['الحمد', 'لله']));
      expect(
        arabic.ftsExpression,
        equals('text_arabic_normalized:"الحمد"* AND text_arabic_normalized:"لله"*'),
      );
    });

    test('menyorot kata cocok Latin (case-insensitive) dan Arab tanpa harakat',
        () {
      final latinSpans = buildHighlightedSnippet(
        text: 'Tunjukilah kami jalan yang lurus',
        terms: const ['JALAN'],
        isArabic: false,
      );
      expect(
        latinSpans.any((s) => s.isHighlighted && s.text == 'jalan'),
        isTrue,
      );

      final arabicSpans = buildHighlightedSnippet(
        text: 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ',
        terms: const ['الحمد'],
        isArabic: true,
      );
      expect(
        arabicSpans.any((s) => s.isHighlighted && s.text.contains('حَمْد')),
        isTrue,
      );
    });
  });

  group('M3 Repository — FTS5 < 300ms, batas 200 hasil, & persistensi restart',
      () {
    late QuranDatabase quranDb;
    late QuranRepository quranRepo;

    setUp(() {
      quranDb = QuranDatabase.openFile(File('assets/data/quran.db'));
      quranRepo = QuranRepository(quranDb);
    });

    tearDown(() async {
      await quranDb.close();
    });

    test('pencarian FTS5 selesai < 300 ms, cap 200 hasil + total, dan normalisasi Arab',
        () async {
      // Pemanasan koneksi SQLite (bukan waktu dlopen library saat isolat paralel)
      await quranDb.countTotalAyahs();

      // 1. Kata umum ("Allah") -> total > 200 tetapi hasil dibatasi 200
      final swCommon = Stopwatch()..start();
      final allahPage = await quranRepo.search('Allah');
      swCommon.stop();

      expect(swCommon.elapsedMilliseconds, lessThan(300));
      expect(allahPage.totalCount, greaterThan(200));
      expect(allahPage.items.length, equals(200));
      expect(allahPage.isTruncated, isTrue);

      // 2. Pencarian tidak peka huruf besar/kecil di terjemahan Indonesia
      final swKursi = Stopwatch()..start();
      final kursiPage = await quranRepo.search('KURSI');
      swKursi.stop();

      expect(swKursi.elapsedMilliseconds, lessThan(300));
      expect(
        kursiPage.items.any((h) => h.surahId == 2 && h.ayahNumber == 255),
        isTrue,
      );

      // 3. Pencarian nama surah
      final surahPage = await quranRepo.search('Al-Faatiha');
      expect(surahPage.totalCount, equals(7));

      // 4. Pencarian teks Arab tanpa harakat tetap ketemu
      final swArabic = Stopwatch()..start();
      final arabicPage = await quranRepo.search('الحمد لله');
      swArabic.stop();

      expect(swArabic.elapsedMilliseconds, lessThan(300));
      expect(arabicPage.isArabic, isTrue);
      expect(
        arabicPage.items.any((h) => h.surahId == 1 && h.ayahNumber == 2),
        isTrue,
      );
    });

    test('bookmark dan terakhir dibaca bertahan setelah DB ditutup & dibuka lagi (simulasi restart)',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('nurani_m3_restart_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File(p.join(tempDir.path, 'user.db'));

      // Sesi 1: simpan 2 bookmark (dengan urutan waktu jelas) & terakhir dibaca
      final dbSession1 = UserDatabase(NativeDatabase(dbFile));
      final repo1 = UserQuranRepository(dbSession1);
      await repo1.addBookmark(
        surahId: 1,
        ayahNumber: 1,
        createdAt: DateTime.utc(2026, 12, 14, 10, 0),
      );
      await repo1.addBookmark(
        surahId: 2,
        ayahNumber: 255,
        createdAt: DateTime.utc(2026, 12, 14, 11, 0),
      );
      await repo1.saveLastRead(surahId: 18, ayahNumber: 10);
      await dbSession1.close();

      // Sesi 2 (setelah restart): buka ulang file DB yang sama
      final dbSession2 = UserDatabase(NativeDatabase(dbFile));
      addTearDown(dbSession2.close);
      final repo2 = UserQuranRepository(dbSession2);

      final bookmarks = await repo2.getAllBookmarks();
      expect(bookmarks.length, equals(2));
      // Urutan terbaru dulu: 2:255 sebelum 1:1
      expect(bookmarks[0].surahId, equals(2));
      expect(bookmarks[0].ayahNumber, equals(255));
      expect(bookmarks[1].surahId, equals(1));
      expect(bookmarks[1].ayahNumber, equals(1));

      final lastRead = await repo2.getLastRead();
      expect(lastRead, isNotNull);
      expect(lastRead!.surahId, equals(18));
      expect(lastRead.ayahNumber, equals(10));
    });
  });

  group('M3 Widget — Pencarian, Bookmark geser-hapus + Batal, & Kartu Lanjut baca',
      () {
    late QuranDatabase quranDb;
    late UserDatabase userDb;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      quranDb = QuranDatabase.openFile(File('assets/data/quran.db'));
      userDb = UserDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await quranDb.close();
      await userDb.close();
    });

    Widget buildTestApp() {
      return ProviderScope(
        overrides: [
          quranDatabaseProvider.overrideWith((ref) async => quranDb),
          userDatabaseProvider.overrideWith((ref) async => userDb),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const NuraniApp(),
      );
    }

    Future<void> disposeTree(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    }

    testWidgets(
      'Q-05: cari kata di kolom cari menampilkan total hasil, rujukan, dan membuka ayat saat di-tap',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Quran'));
        await tester.pumpAndSettle();

        // Ketik "kursi" di kolom pencarian
        await tester.enterText(find.byType(TextField), 'kursi');
        await tester.pump(const Duration(milliseconds: 180));
        await tester.pumpAndSettle();

        expect(find.text('Al-Baqara:255'), findsOneWidget);

        // Tap hasil Al-Baqara:255 -> membuka layar baca Al-Baqara
        await tester.tap(find.text('Al-Baqara:255'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        expect(find.text('Al-Baqara'), findsWidgets);

        await disposeTree(tester);
      },
    );

    testWidgets(
      'Q-06: tab Bookmark menampilkan urutan terbaru dulu, geser-hapus dengan Batal memulihkan bookmark',
      (tester) async {
        final userRepo = UserQuranRepository(userDb);
        await userRepo.addBookmark(
          surahId: 1,
          ayahNumber: 1,
          createdAt: DateTime.utc(2026, 12, 14, 9, 0),
        );
        await userRepo.addBookmark(
          surahId: 2,
          ayahNumber: 255,
          createdAt: DateTime.utc(2026, 12, 14, 10, 0),
        );

        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Quran'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bookmark'));
        await tester.pumpAndSettle();

        expect(find.text('Al-Baqara:255'), findsOneWidget);
        expect(find.text('Al-Faatiha:1'), findsOneWidget);

        // Pastikan Al-Baqara:255 berada di atas Al-Faatiha:1 (terbaru dulu)
        final posKursi = tester.getTopLeft(find.text('Al-Baqara:255')).dy;
        final posFatihah = tester.getTopLeft(find.text('Al-Faatiha:1')).dy;
        expect(posKursi, lessThan(posFatihah));

        // Geser Al-Baqara:255 ke kiri untuk menghapus
        await tester.drag(find.text('Al-Baqara:255'), const Offset(-500, 0));
        await tester.pumpAndSettle();

        expect(find.text('Al-Baqara:255'), findsNothing);
        expect(find.text('Batal'), findsOneWidget);

        // Tekan Batal -> bookmark muncul lagi
        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();

        expect(find.text('Al-Baqara:255'), findsOneWidget);

        await disposeTree(tester);
      },
    );

    testWidgets(
      'Kartu Lanjut baca di Beranda tersembunyi sebelum membaca dan tampil setelah ada terakhir dibaca',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        // Belum pernah baca -> kartu Lanjut baca tersembunyi
        expect(find.text('Lanjut baca'), findsNothing);

        // Simpan posisi terakhir dibaca (simulasi selesai baca 18:10)
        final userRepo = UserQuranRepository(userDb);
        await userRepo.saveLastRead(surahId: 18, ayahNumber: 10);
        await tester.pumpAndSettle();

        // Kartu Lanjut baca langsung muncul di Beranda
        expect(find.text('Lanjut baca'), findsOneWidget);
        expect(find.text('Al-Kahf · Ayat 10'), findsOneWidget);

        // Tap Lanjut baca -> membuka surah Al-Kahf
        await tester.tap(find.text('Lanjutkan'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        expect(find.text('Al-Kahf'), findsWidgets);

        await disposeTree(tester);
      },
    );
  });
}
