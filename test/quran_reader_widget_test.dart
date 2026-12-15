import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/app.dart';
import 'package:nurani/core/db/database_providers.dart';
import 'package:nurani/core/db/quran_database.dart';
import 'package:nurani/core/db/user_database.dart';
import 'package:nurani/features/quran/presentation/widgets/ayah_tile.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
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

  /// Melepas widget tree & menguras Timer.zero milik Drift StreamQueryStore.
  Future<void> disposeWidgetTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  }

  group('M2 Baca Quran — Widget tests (Q-01, Q-02, Q-03, Q-04, Q-07)', () {
    testWidgets(
      'Q-01 & Q-03: buka daftar surah, baca Al-Fatihah, salin ayat identik, dan simpan terakhir dibaca (Q-07)',
      (tester) async {
        String? copiedClipboardText;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copiedClipboardText =
                  (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
            }
            return null;
          },
        );
        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          );
        });

        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        // Buka tab Quran
        await tester.tap(find.text('Quran'));
        await tester.pumpAndSettle();

        expect(find.text('Al-Faatiha'), findsOneWidget);
        expect(find.text('Al-Baqara'), findsOneWidget);

        // Tap Al-Faatiha -> masuk layar baca di ayat 1
        await tester.tap(find.text('Al-Faatiha'));
        await tester.pumpAndSettle();

        expect(find.byType(AyahTile), findsWidgets);

        // Long-press ayat pertama -> menu salin ayat
        await tester.longPress(find.byType(AyahTile).first);
        await tester.pumpAndSettle();

        expect(find.text('QS. Al-Faatiha:1'), findsOneWidget);
        expect(find.text('Salin ayat'), findsOneWidget);

        await tester.tap(find.text('Salin ayat'));
        await tester.pumpAndSettle();

        final ayah1 = (await quranDb.getAyah(1, 1))!;
        expect(
          copiedClipboardText,
          equals(
            '${ayah1.textArabic}\n\n${ayah1.textTranslationId}\n\n(QS. Al-Faatiha:1)',
          ),
        );

        // Kembali ke daftar surah -> posisi terakhir dibaca otomatis tersimpan (Q-07)
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        expect(find.text('Terakhir dibaca'), findsOneWidget);
        expect(find.text('Al-Faatiha · Ayat 1'), findsOneWidget);

        await disposeWidgetTree(tester);
      },
    );

    testWidgets(
      'Q-02: tab Juz dimuat dari data dan tap Juz 2 membuka Al-Baqara ayat 142',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Quran'));
        await tester.pumpAndSettle();

        // Pindah ke tab Juz
        await tester.tap(find.text('Juz'));
        await tester.pumpAndSettle();

        expect(find.text('Juz 1'), findsOneWidget);
        expect(find.text('Juz 2'), findsOneWidget);
        expect(find.text('Mulai Al-Baqara ayat 142'), findsOneWidget);

        // Tap Juz 2 -> buka layar baca Al-Baqara
        await tester.tap(find.text('Juz 2'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        expect(find.text('Al-Baqara'), findsWidgets);

        await disposeWidgetTree(tester);
      },
    );

    testWidgets(
      'Q-04: dialog Lompat ke ayat menolak nomor di luar rentang dan membuka ayat valid dengan sorotan 2 detik',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Quran'));
        await tester.pumpAndSettle();

        // Buka dialog Lompat ke ayat
        await tester.tap(find.byTooltip('Lompat ke ayat'));
        await tester.pumpAndSettle();

        expect(find.text('Lompat ke ayat'), findsOneWidget);

        // Masukkan ayat di luar rentang Al-Fatihah (1..7)
        final dialogAyahField = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        );
        await tester.enterText(dialogAyahField, '99');
        await tester.tap(find.text('Buka'));
        await tester.pumpAndSettle();

        expect(
          find.text('Nomor ayat harus antara 1 sampai 7.'),
          findsOneWidget,
        );

        // Masukkan ayat valid (7)
        await tester.enterText(dialogAyahField, '7');
        await tester.tap(find.text('Buka'));
        await tester.pumpAndSettle();

        expect(find.text('Al-Faatiha'), findsWidgets);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        await disposeWidgetTree(tester);
      },
    );

    testWidgets(
      'Q-03: tombol ukuran huruf di layar baca mengubah tampilan langsung dan tersimpan',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Quran'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Al-Faatiha'));
        await tester.pumpAndSettle();

        // Buka lembar ukuran huruf
        await tester.tap(find.byTooltip('Atur ukuran huruf'));
        await tester.pumpAndSettle();

        expect(find.text('Tampilan baca'), findsOneWidget);
        expect(find.text('Tingkat 3 dari 5'), findsNWidgets(2));

        // Geser slider huruf Arab ke kanan
        final firstSlider = find.byType(Slider).first;
        await tester.drag(firstSlider, const Offset(200, 0));
        await tester.pumpAndSettle();

        expect(prefs.getInt('arabic_font_level'), greaterThan(3));

        await disposeWidgetTree(tester);
      },
    );
  });
}
