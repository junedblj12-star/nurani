import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/app.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/core/db/database_providers.dart';
import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/core/db/user_database.dart';
import 'package:nurani/features/doa/data/doa_repository.dart';
import 'package:nurani/features/doa/presentation/doa_providers.dart';
import 'package:nurani/features/quran/data/quran_repository.dart';
import 'package:nurani/features/settings/presentation/theme_mode_provider.dart';
import 'package:nurani/features/tahlil/data/tahlil_repository.dart';
import 'package:nurani/features/tahlil/presentation/tahlil_providers.dart';

void main() {
  late QuranDatabase quranDb;
  late UserDatabase userDb;

  setUp(() {
    quranDb = QuranDatabase.openFile(File('assets/data/quran.db'));
    userDb = UserDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await quranDb.close();
    await userDb.close();
  });

  group('M0 Fondasi — Navigasi 5 tab & l10n Indonesia', () {
    testWidgets('membuka Beranda dan berpindah ke semua 5 tab dengan lancar',
        (tester) async {
      final quranRepo = QuranRepository(quranDb);
      final tahlilData = await tester.runAsync(
        () => parseAndResolveTahlilJson(
          rawJson: File('assets/data/tahlil.json').readAsStringSync(),
          quranRepository: quranRepo,
        ),
      );
      final doaData = await tester.runAsync(
        () => parseAndResolveDoaJson(
          rawJson: File('assets/data/doa.json').readAsStringSync(),
          quranRepository: quranRepo,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            quranDatabaseProvider.overrideWith((ref) async => quranDb),
            userDatabaseProvider.overrideWith((ref) async => userDb),
            tahlilDatasetProvider.overrideWith((ref) async => tahlilData!),
            doaDatasetProvider.overrideWith((ref) async => doaData!),
          ],
          child: const NuraniApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Pastikan NavigationBar menampilkan 5 tab sesuai PRD
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(5));

      // Tab awal: Beranda (B-01 aktif sejak M4)
      expect(find.text('Beranda'), findsWidgets);
      expect(find.text('Sholat berikutnya'), findsOneWidget);

      // Pindah ke tab Quran (kini memuat daftar surah dari quran.db)
      await tester.tap(find.text('Quran'));
      await tester.pumpAndSettle();
      expect(find.text('Al-Quran'), findsWidgets);
      expect(find.text('Al-Faatiha'), findsOneWidget);

      // Pindah ke tab Sholat
      await tester.tap(find.text('Sholat'));
      await tester.pumpAndSettle();
      expect(find.text('Jadwal Sholat'), findsWidgets);

      // Pindah ke tab Tahlil (kini menampilkan layar M7 T-01 berisi 44 bagian tahlil)
      await tester.tap(find.text('Tahlil'));
      await tester.pumpAndSettle();
      expect(find.text('Tahlil'), findsWidgets);
      expect(find.text('Mode baca bersama'), findsOneWidget);
      expect(find.text('Pengantar Al-Fatihah'), findsOneWidget);

      // Pindah ke tab Doa (kini menampilkan layar M7 D-01 + Ziarah Kubur)
      await tester.tap(find.text('Doa'));
      await tester.pumpAndSettle();
      expect(find.text('Doa Harian'), findsWidgets);
      expect(find.text('Kategori'), findsOneWidget);

      // Kembali ke tab Beranda
      await tester.tap(find.text('Beranda').last);
      await tester.pumpAndSettle();
      expect(find.text('Sholat berikutnya'), findsOneWidget);

      // Kuras Timer.zero milik Drift StreamQueryStore sebelum teardown
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets('membuka Pengaturan dari AppBar Beranda dan mengganti tema',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          quranDatabaseProvider.overrideWith((ref) async => quranDb),
          userDatabaseProvider.overrideWith((ref) async => userDb),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const NuraniApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Tombol Pengaturan memiliki tooltip aksesibel dan target sentuh >= 48dp
      final settingsButton = find.byTooltip('Buka Pengaturan');
      expect(settingsButton, findsOneWidget);
      final buttonSize = tester.getSize(settingsButton);
      expect(buttonSize.width, greaterThanOrEqualTo(48));
      expect(buttonSize.height, greaterThanOrEqualTo(48));

      // Buka Pengaturan
      await tester.tap(settingsButton);
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(container.read(themeModeControllerProvider), ThemeMode.system);

      // Ganti ke tema Gelap
      await tester.tap(find.text('Gelap'));
      await tester.pumpAndSettle();
      expect(container.read(themeModeControllerProvider), ThemeMode.dark);

      // Ganti ke tema Terang
      await tester.tap(find.text('Terang'));
      await tester.pumpAndSettle();
      expect(container.read(themeModeControllerProvider), ThemeMode.light);

      // Kuras Timer.zero milik Drift StreamQueryStore sebelum teardown
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });

  group('M0 Fondasi — Tema Terang & Gelap', () {
    test('tema terang dan gelap memakai Material 3 dan aksen emas lembut', () {
      final light = NuraniTheme.light();
      final dark = NuraniTheme.dark();

      expect(light.useMaterial3, isTrue);
      expect(dark.useMaterial3, isTrue);
      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);

      // Mode gelap memakai abu gelap, bukan hitam murni (#000000)
      expect(dark.scaffoldBackgroundColor, isNot(Colors.black));
      expect(dark.colorScheme.surface, isNot(Colors.black));

      // Ekstensi warna emas lembut tersedia di kedua tema
      expect(light.extension<NuraniAccentColors>(), isNotNull);
      expect(dark.extension<NuraniAccentColors>(), isNotNull);
    });
  });
}
