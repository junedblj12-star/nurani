import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/core/db/user_database.dart';
import 'package:nurani/features/doa/data/doa_repository.dart';
import 'package:nurani/features/doa/domain/doa_models.dart';
import 'package:nurani/features/doa/presentation/doa_providers.dart';
import 'package:nurani/features/doa/presentation/doa_screen.dart';
import 'package:nurani/features/quran/data/quran_repository.dart';
import 'package:nurani/features/quran/data/user_quran_repository.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/presentation/quran_providers.dart';
import 'package:nurani/features/settings/data/audio_storage_cleaner.dart';
import 'package:nurani/features/settings/data/preferences_repository.dart';
import 'package:nurani/features/settings/presentation/about_providers.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:nurani/features/settings/presentation/settings_screen.dart';
import 'package:nurani/features/tahlil/data/tahlil_repository.dart';
import 'package:nurani/features/tahlil/data/wakelock_service.dart';
import 'package:nurani/features/tahlil/domain/tahlil_models.dart';
import 'package:nurani/features/tahlil/presentation/tahlil_providers.dart';
import 'package:nurani/features/tahlil/presentation/tahlil_screen.dart';
import 'package:nurani/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeWakelockService implements WakelockService {
  bool enabled = false;
  int enableCalls = 0;
  int disableCalls = 0;

  @override
  Future<void> setEnabled(bool value) async {
    enabled = value;
    if (value) {
      enableCalls++;
    } else {
      disableCalls++;
    }
  }
}

class _FakeAudioStorageCleaner extends AudioStorageCleaner {
  int clearCalls = 0;

  @override
  Future<int> clearDownloadedAudio() async {
    clearCalls++;
    return 1;
  }
}

Widget _wrapApp(
  Widget home, {
  required List<dynamic> overrides,
}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      locale: const Locale('id'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: NuraniTheme.light(),
      home: home,
    ),
  );
}

void main() {
  late QuranDatabase quranDb;
  late QuranRepository quranRepo;
  late UserDatabase userDb;
  late UserQuranRepository userRepo;

  setUpAll(() {
    final dbFile = File('assets/data/quran.db');
    expect(dbFile.existsSync(), isTrue, reason: 'assets/data/quran.db wajib ada');
    quranDb = QuranDatabase.openFile(dbFile);
    quranRepo = QuranRepository(quranDb);
  });

  tearDownAll(() async {
    await quranDb.close();
  });

  setUp(() {
    userDb = UserDatabase(NativeDatabase.memory());
    userRepo = UserQuranRepository(userDb);
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await userDb.close();
  });

  group('Validasi ketat tahlil.json & doa.json (wajib source & reviewed_by)', () {
    test('aset tahlil.json dan doa.json valid, terisi lengkap, termasuk kategori Ziarah Kubur', () async {
      final tahlilRaw = await File('assets/data/tahlil.json').readAsString();
      final tahlilDataset = await parseAndResolveTahlilJson(
        rawJson: tahlilRaw,
        quranRepository: quranRepo,
      );
      expect(tahlilDataset.status, 'VERIFIED_PUBLIC_SOURCE');
      expect(tahlilDataset.sections.length, 44);
      // Bagian Al-Ikhlas di tahlil memuat 4 ayat langsung dari quran.db
      final ikhlasSection = tahlilDataset.sections.firstWhere(
        (s) => s.id == 'tahlil_03',
      );
      expect(ikhlasSection.resolvedAyahs.length, 4);
      expect(ikhlasSection.repeatCount, 3);

      final doaRaw = await File('assets/data/doa.json').readAsString();
      final doaDataset = await parseAndResolveDoaJson(
        rawJson: doaRaw,
        quranRepository: quranRepo,
      );
      expect(doaDataset.status, 'VERIFIED_PUBLIC_SOURCE');
      expect(doaDataset.categories.length, 18);
      expect(doaDataset.items.length, greaterThanOrEqualTo(240));
      expect(
        doaDataset.categories.any(
          (c) => c.id == 'ziarah_kubur' && c.name == 'Ziarah Kubur',
        ),
        isTrue,
      );
      expect(
        doaDataset.items.any(
          (d) => d.categoryId == 'ziarah_kubur' && d.title == 'Doa Ziarah Kubur',
        ),
        isTrue,
      );
      // Setiap kategori memiliki minimal 3 doa
      for (final cat in doaDataset.categories) {
        final count =
            doaDataset.items.where((d) => d.categoryId == cat.id).length;
        expect(count, greaterThanOrEqualTo(3), reason: 'Kategori ${cat.id} terisi');
      }
    });

    test('TahlilRepository menolak entri tanpa source atau reviewed_by', () async {
      final missingSource = jsonEncode({
        'status': 'VERIFIED',
        'sections': [
          {
            'id': 's1',
            'title': 'Uji',
            'arabic': 'contoh',
            'translation_id': 'contoh',
            'source': '',
            'reviewed_by': 'Ustadz Uji',
          },
        ],
      });
      await expectLater(
        () => parseAndResolveTahlilJson(
          rawJson: missingSource,
          quranRepository: quranRepo,
        ),
        throwsA(isA<FormatException>()),
      );

      final missingReviewer = jsonEncode({
        'status': 'VERIFIED',
        'sections': [
          {
            'id': 's2',
            'title': 'Uji',
            'arabic': 'contoh',
            'translation_id': 'contoh',
            'source': 'Kitab Uji',
            'reviewed_by': '   ',
          },
        ],
      });
      await expectLater(
        () => parseAndResolveTahlilJson(
          rawJson: missingReviewer,
          quranRepository: quranRepo,
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('DoaRepository menolak entri tanpa source atau reviewed_by', () async {
      final missingSource = jsonEncode({
        'status': 'VERIFIED',
        'categories': [
          {'id': 'ziarah_kubur', 'name': 'Ziarah Kubur', 'icon': 'park'},
        ],
        'items': [
          {
            'id': 'd1',
            'category_id': 'ziarah_kubur',
            'title': 'Salam Ziarah',
            'arabic': 'contoh',
            'translation_id': 'contoh',
            'reviewed_by': 'Pemeriksa',
          },
        ],
      });
      await expectLater(
        () => parseAndResolveDoaJson(
          rawJson: missingSource,
          quranRepository: quranRepo,
        ),
        throwsA(isA<FormatException>()),
      );

      final missingReviewer = jsonEncode({
        'status': 'VERIFIED',
        'categories': [
          {'id': 'ziarah_kubur', 'name': 'Ziarah Kubur', 'icon': 'park'},
        ],
        'items': [
          {
            'id': 'd2',
            'category_id': 'ziarah_kubur',
            'title': 'Salam Ziarah',
            'arabic': 'contoh',
            'translation_id': 'contoh',
            'source': 'HR. Muslim',
          },
        ],
      });
      await expectLater(
        () => parseAndResolveDoaJson(
          rawJson: missingReviewer,
          quranRepository: quranRepo,
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('Tahlil T-01: quran_refs, {almarhum}, TOC, dan Mode Baca Bersama', () {
    test('quran_refs memuat Al-Ikhlas (112:1-4) & Ayat Kursi (2:255) langsung dari quran.db', () async {
      final ikhlasFromDb = await quranRepo.getAyahsBySurah(112);
      final kursiFromDb = await quranRepo.getAyah(2, 255);
      expect(kursiFromDb, isNotNull);

      final raw = jsonEncode({
        'status': 'VERIFIED_TEST',
        'sections': [
          {
            'id': 'ikhlas',
            'title': 'Surah Al-Ikhlas',
            'repeat_count': 3,
            'quran_refs': [
              {'surah': 112, 'start_ayah': 1, 'end_ayah': 4},
            ],
            'source': 'QS. Al-Ikhlas: 1-4 (Tanzil)',
            'reviewed_by': 'Tim Uji',
          },
          {
            'id': 'kursi',
            'title': 'Ayat Kursi',
            'repeat_count': 1,
            'quran_refs': [
              {'surah': 2, 'start_ayah': 255, 'end_ayah': 255},
            ],
            'source': 'QS. Al-Baqarah: 255 (Tanzil)',
            'reviewed_by': 'Tim Uji',
          },
        ],
      });

      final dataset = await parseAndResolveTahlilJson(
        rawJson: raw,
        quranRepository: quranRepo,
      );
      expect(dataset.sections.length, 2);
      expect(dataset.sections[0].repeatCount, 3);
      expect(dataset.sections[0].resolvedAyahs.length, 4);
      for (var i = 0; i < 4; i++) {
        expect(
          dataset.sections[0].resolvedAyahs[i].textArabic,
          ikhlasFromDb[i].textArabic,
        );
      }
      expect(
        dataset.sections[1].resolvedAyahs.single.textArabic,
        kursiFromDb!.textArabic,
      );
    });

    test('applyAlmarhumPlaceholder menyisipkan nama lokal dan fallback titik-titik', () {
      expect(
        applyAlmarhumPlaceholder('Khusus untuk {almarhum}', 'Ahmad bin Abdullah'),
        'Khusus untuk Ahmad bin Abdullah',
      );
      expect(
        applyAlmarhumPlaceholder('Khusus untuk {almarhum}', '   '),
        'Khusus untuk ...',
      );
    });

    testWidgets('TahlilScreen mendukung Mode Baca Bersama (wakelock + 42pt), input almarhum, dan TOC', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final prefsRepo = PreferencesRepository(prefs);
      final fakeWakelock = _FakeWakelockService();
      final ikhlasAyahs = await quranRepo.getAyahsBySurah(112);

      final dataset = TahlilDataset(
        status: 'VERIFIED_TEST',
        sections: [
          TahlilSection(
            id: 'ikhlas',
            title: 'Surah Al-Ikhlas',
            repeatCount: 3,
            arabic: '',
            latin: '',
            translationId: '',
            resolvedAyahs: ikhlasAyahs,
            source: 'QS. Al-Ikhlas: 1-4 (Tanzil)',
            reviewedBy: 'Tim Uji',
          ),
          const TahlilSection(
            id: 'doa_arwah',
            title: 'Doa Khusus Arwah',
            arabic: 'Teks doa uji',
            latin: 'Latin untuk {almarhum}',
            translationId: 'Semoga rahmat tercurah kepada {almarhum}.',
            source: 'Kitab Uji',
            reviewedBy: 'Tim Uji',
          ),
        ],
      );

      await tester.pumpWidget(
        _wrapApp(
          const TahlilScreen(),
          overrides: [
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            wakelockServiceProvider.overrideWithValue(fakeWakelock),
            tahlilDatasetProvider.overrideWith((ref) async => dataset),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Surah Al-Ikhlas'), findsOneWidget);
      expect(find.text('3×'), findsOneWidget);
      expect(find.text(ikhlasAyahs.first.textArabic), findsOneWidget);

      // Masukkan nama almarhum lokal
      await tester.enterText(find.byType(TextField), 'Budi bin Hasan');
      await tester.pumpAndSettle();
      expect(
        find.text('Semoga rahmat tercurah kepada Budi bin Hasan.'),
        findsOneWidget,
      );
      expect(prefsRepo.loadTahlilAlmarhumName(), 'Budi bin Hasan');

      // Aktifkan Mode baca bersama -> wakelock aktif & huruf Arab 42pt
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(fakeWakelock.enabled, isTrue);
      expect(
        find.text('Huruf Arab ekstra besar aktif · layar tetap menyala'),
        findsOneWidget,
      );
      final arabicText = tester.widget<Text>(
        find.text(ikhlasAyahs.first.textArabic),
      );
      expect(arabicText.style?.fontSize, ReadingPreferences.arabicFontSizes.last);

      // Buka Daftar Isi Tahlil (TOC)
      await tester.tap(find.byIcon(Icons.toc));
      await tester.pumpAndSettle();
      expect(find.text('Daftar Isi Tahlil'), findsOneWidget);
      await tester.tap(find.text('Doa Khusus Arwah').last);
      await tester.pumpAndSettle();

      // Unmount untuk memastikan wakelock dimatikan saat dispose
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
      expect(fakeWakelock.enabled, isFalse);
    });
  });

  group('Doa D-01 + Ziarah Kubur: 12 kategori, pencarian, favorit, salin/sumber', () {
    test('formatDoaForCopyOrShare menyertakan judul, Arab, arti, dan sumber', () {
      const entry = DoaEntry(
        id: 'zk_1',
        categoryId: 'ziarah_kubur',
        title: 'Salam Ziarah Kubur (Uji)',
        arabic: 'السَّلَامُ',
        latin: 'Assalamu...',
        translationId: 'Semoga keselamatan tercurah.',
        source: 'HR. Muslim no. 975',
        reviewedBy: 'Tim Uji',
      );
      final text = formatDoaForCopyOrShare(entry);
      expect(text, contains('Salam Ziarah Kubur (Uji)'));
      expect(text, contains('(Sumber: HR. Muslim no. 975)'));
    });

    testWidgets('DoaScreen menampilkan 12 kategori termasuk Ziarah Kubur, pencarian, dan Favorit persisten', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final prefsRepo = PreferencesRepository(prefs);
      final rawCategories = (jsonDecode(
        File('assets/data/doa.json').readAsStringSync(),
      ) as Map<String, dynamic>)['categories'] as List<dynamic>;
      final categories = rawCategories
          .map((e) => DoaCategory.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);

      final dataset = DoaDataset(
        status: 'VERIFIED_TEST',
        categories: categories,
        items: const [
          DoaEntry(
            id: 'zk_salam',
            categoryId: 'ziarah_kubur',
            title: 'Salam Masuk Pemakaman (Uji)',
            arabic: 'تجرِبة',
            latin: 'Uji latin ziarah',
            translationId: 'Semoga keselamatan bagi penghuni kubur.',
            source: 'HR. Muslim no. 975',
            reviewedBy: 'Tim Uji',
          ),
          DoaEntry(
            id: 'ortu_1',
            categoryId: 'orang_tua',
            title: 'Doa untuk Orang Tua (Uji)',
            arabic: 'تجربة ٢',
            latin: 'Uji latin orang tua',
            translationId: 'Ya Allah ampunilah kedua orang tuaku.',
            source: 'QS. Al-Isra: 24',
            reviewedBy: 'Tim Uji',
          ),
        ],
      );

      await tester.pumpWidget(
        _wrapApp(
          const DoaScreen(),
          overrides: [
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            userQuranRepositoryProvider.overrideWith((ref) async => userRepo),
            doaDatasetProvider.overrideWith((ref) async => dataset),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Scroll ke bawah pada CustomScrollView agar kategori ke-11 (Ziarah Kubur) terlihat dan ketuk
      final doaGridScrollable = find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Ziarah Kubur'),
        200,
        scrollable: doaGridScrollable,
      );
      await tester.ensureVisible(find.text('Ziarah Kubur'));
      await tester.pumpAndSettle();
      expect(find.text('Ziarah Kubur'), findsOneWidget);
      await tester.tap(find.text('Ziarah Kubur'));
      await tester.pumpAndSettle();

      expect(find.text('Salam Masuk Pemakaman (Uji)'), findsOneWidget);
      expect(find.text('Sumber: HR. Muslim no. 975'), findsOneWidget);

      // Tandai favorit -> tersimpan di UserDatabase
      await tester.tap(find.byIcon(Icons.star_border));
      await tester.pumpAndSettle();
      expect(
        (await userRepo.getFavoriteDoaIds()).contains('zk_salam'),
        isTrue,
      );

      // Pindah ke tab Favorit -> doa favorit tampil
      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();
      expect(find.text('Salam Masuk Pemakaman (Uji)'), findsOneWidget);

      // Pencarian offline kata kunci arti
      await tester.tap(find.text('Kategori'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'orang tua');
      await tester.pumpAndSettle();
      // Kembali ke semua kategori saat cari -> harus ketemu di pencarian global bila tidak difilter
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Semua kategori'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'orang tua');
      await tester.pumpAndSettle();
      expect(find.text('Doa untuk Orang Tua (Uji)'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });

  group('Pengaturan P-01..P-04: pratinjau langsung, hapus data lokal, dan Tentang', () {
    test('AudioStorageCleaner menghapus direktori audio_downloads secara nyata', () async {
      final tempDir = await Directory.systemTemp.createTemp('nurani_audio_test_');
      addTearDown(() async {
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      });
      final audioDir = Directory('${tempDir.path}/audio_downloads')
        ..createSync(recursive: true);
      final dummyMp3 = File('${audioDir.path}/001001.mp3')
        ..writeAsBytesSync([1, 2, 3, 4]);
      final cleaner = AudioStorageCleaner(
        directoryProvider: () async => tempDir,
      );
      expect(dummyMp3.existsSync(), isTrue);
      final deleted = await cleaner.clearDownloadedAudio();
      expect(deleted, 1);
      expect(dummyMp3.existsSync(), isFalse);
    });

    testWidgets('P-01 pratinjau langsung, P-03 konfirmasi hapus data, P-04 atribusi & privasi', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final prefsRepo = PreferencesRepository(prefs);

      // Isi data awal bookmark dan favorit doa
      await userRepo.addBookmark(surahId: 1, ayahNumber: 1);
      await userRepo.toggleFavoriteDoa('zk_salam');
      final cleaner = _FakeAudioStorageCleaner();

      await tester.pumpWidget(
        _wrapApp(
          const SettingsScreen(),
          overrides: [
            preferencesRepositoryProvider.overrideWithValue(prefsRepo),
            quranRepositoryProvider.overrideWith((ref) async => quranRepo),
            userQuranRepositoryProvider.overrideWith((ref) async => userRepo),
            audioStorageCleanerProvider.overrideWithValue(cleaner),
            appVersionLabelProvider.overrideWith((ref) async => '1.0.0 (1)'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // P-01: Pratinjau langsung memuat Al-Fatihah 1:1 dan berubah seketika saat level berubah
      final previewFinder = find.byKey(const ValueKey('settings-preview-arabic'));
      expect(previewFinder, findsOneWidget);
      final beforeSize = tester.widget<Text>(previewFinder).style?.fontSize;
      expect(beforeSize, ReadingPreferences.arabicFontSizes[2]); // level 3 default

      // Geser slider huruf Arab ke kanan (tingkat 5)
      final firstSlider = find.byType(Slider).first;
      await tester.drag(firstSlider, const Offset(300, 0));
      await tester.pumpAndSettle();
      final afterSize = tester.widget<Text>(previewFinder).style?.fontSize;
      expect(afterSize, greaterThan(beforeSize!));

      // P-03: Hapus semua bookmark dengan konfirmasi
      final settingsScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Hapus semua bookmark'),
        200,
        scrollable: settingsScrollable,
      );
      await tester.ensureVisible(find.text('Hapus semua bookmark'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus semua bookmark'));
      await tester.pumpAndSettle();
      expect(find.text('Konfirmasi hapus data'), findsOneWidget);
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(await userRepo.getAllBookmarks(), isEmpty);

      // P-03: Hapus semua favorit doa dengan konfirmasi
      await tester.scrollUntilVisible(
        find.text('Hapus semua favorit doa'),
        200,
        scrollable: settingsScrollable,
      );
      await tester.ensureVisible(find.text('Hapus semua favorit doa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus semua favorit doa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(await userRepo.getFavoriteDoaIds(), isEmpty);

      // P-03: Hapus semua unduhan audio dengan konfirmasi
      await tester.scrollUntilVisible(
        find.text('Hapus semua unduhan audio'),
        200,
        scrollable: settingsScrollable,
      );
      await tester.ensureVisible(find.text('Hapus semua unduhan audio'));
      await tester.pumpAndSettle();
      expect(cleaner.clearCalls, 0);
      await tester.tap(find.text('Hapus semua unduhan audio'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(cleaner.clearCalls, 1);

      // P-04: Tentang — versi, Tanzil, Kemenag, Amiri Quran, tashih, privasi
      await tester.scrollUntilVisible(
        find.text('Kebijakan privasi'),
        200,
        scrollable: settingsScrollable,
      );
      await tester.ensureVisible(find.text('Kebijakan privasi'));
      await tester.pumpAndSettle();
      expect(find.text('1.0.0 (1)'), findsOneWidget);
      expect(
        find.textContaining('Tanzil Project (tanzil.net)'),
        findsOneWidget,
      );
      expect(find.textContaining('Kementerian Agama RI'), findsOneWidget);
      expect(find.textContaining('Amiri Quran'), findsOneWidget);
      expect(find.text('Keterangan tashih LPMQ'), findsOneWidget);
      expect(find.text('Kebijakan privasi'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
