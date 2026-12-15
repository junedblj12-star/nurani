import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/theme.dart';
import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/features/quran/data/quran_repository.dart';
import 'package:nurani/features/quran/domain/quran_models.dart';
import 'package:nurani/features/quran/presentation/widgets/ayah_tile.dart';
import 'package:nurani/features/quran/presentation/widgets/surah_header_card.dart';

Future<void> _loadAmiriQuranFont() async {
  final fontBytes = await File('assets/fonts/AmiriQuran-Regular.ttf').readAsBytes();
  final loader = FontLoader('AmiriQuran')
    ..addFont(Future.value(ByteData.sublistView(fontBytes)));
  await loader.load();
}

Widget _wrapForGolden({
  required Widget child,
  required ThemeData theme,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    locale: const Locale('id'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: Scaffold(body: child),
  );
}

void main() {
  late QuranDatabase db;
  late QuranRepository repo;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadAmiriQuranFont();
  });

  setUp(() {
    db = QuranDatabase.openFile(File('assets/data/quran.db'));
    repo = QuranRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('M2 Golden Tests — Teks Arab Uthmani (AmiriQuran)', () {
    testWidgets('Al-Fatihah (Surah 1, 7 ayat) tampil rapi tanpa terpotong',
        (tester) async {
      tester.view.physicalSize = const Size(412, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final surah = (await repo.getSurahById(1))!;
      final ayahs = await repo.getAyahsBySurah(1);
      const prefs = ReadingPreferences();

      await tester.pumpWidget(
        _wrapForGolden(
          theme: NuraniTheme.light(),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SurahHeaderCard(surah: surah, readingPreferences: prefs),
                for (final ayah in ayahs) ...[
                  AyahTile(ayah: ayah, readingPreferences: prefs),
                  const Divider(height: 1, indent: 20, endIndent: 20),
                ],
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/al_fatihah_light.png'),
      );
    });

    testWidgets('Ayat Kursi (2:255) mode terang tampil rapi dengan harakat utuh',
        (tester) async {
      tester.view.physicalSize = const Size(412, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ayatKursi = (await repo.getAyah(2, 255))!;
      const prefs = ReadingPreferences();

      await tester.pumpWidget(
        _wrapForGolden(
          theme: NuraniTheme.light(),
          child: SingleChildScrollView(
            child: AyahTile(ayah: ayatKursi, readingPreferences: prefs),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/ayat_kursi_2_255_light.png'),
      );
    });

    testWidgets('Ayat Kursi (2:255) mode gelap memakai abu gelap dan kontras jelas',
        (tester) async {
      tester.view.physicalSize = const Size(412, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ayatKursi = (await repo.getAyah(2, 255))!;
      const prefs = ReadingPreferences();

      await tester.pumpWidget(
        _wrapForGolden(
          theme: NuraniTheme.dark(),
          child: SingleChildScrollView(
            child: AyahTile(ayah: ayatKursi, readingPreferences: prefs),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/ayat_kursi_2_255_dark.png'),
      );
    });

    testWidgets('Ayat dengan tanda sajdah dan waqaf (7:206) tampil dengan lencana Sajdah',
        (tester) async {
      tester.view.physicalSize = const Size(412, 460);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final sajdaAyah = (await repo.getAyah(7, 206))!;
      const prefs = ReadingPreferences();

      await tester.pumpWidget(
        _wrapForGolden(
          theme: NuraniTheme.light(),
          child: SingleChildScrollView(
            child: AyahTile(ayah: sajdaAyah, readingPreferences: prefs),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/sajdah_7_206_light.png'),
      );
    });
  });
}
