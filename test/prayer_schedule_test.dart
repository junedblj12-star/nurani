import 'dart:convert';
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
import 'package:nurani/core/location/city_repository.dart';
import 'package:nurani/core/utils/indonesian_date_formatter.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryCitiesBundle extends CachingAssetBundle {
  _MemoryCitiesBundle(this._citiesBytes);

  final Uint8List _citiesBytes;

  @override
  Future<ByteData> load(String key) async {
    return ByteData.sublistView(_citiesBytes);
  }
}

class _FixedPrayerClock extends PrayerClock {
  _FixedPrayerClock(this._fixedUtc);

  final DateTime _fixedUtc;

  @override
  DateTime build() => _fixedUtc;
}

int _minutesFromHHmm(String hhmm) {
  final parts = hhmm.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

int _minuteDiff(DateTime calculated, String expectedHHmm) {
  final calcMin = calculated.hour * 60 + calculated.minute;
  final expMin = _minutesFromHHmm(expectedHHmm);
  return (calcMin - expMin).abs();
}

void main() {
  final citiesBytes = File('assets/data/cities.json').readAsBytesSync();

  group('M4 Domain — Kalkulator Kemenag RI & Fixture 10 Kota × 4 Tanggal', () {
    test(
      'fixture kemenag_jadwal.json mencakup 10 kota uji × 4 tanggal, seluruh jadwal valid kronologis, dan selisih <= 2 menit untuk entri terverifikasi',
      () async {
        final fixtureFile = File('test/fixtures/kemenag_jadwal.json');
        expect(await fixtureFile.exists(), isTrue);

        final data = jsonDecode(await fixtureFile.readAsString())
            as Map<String, dynamic>;
        final maxTol = (data['maxToleranceMinutes'] as num).toInt();
        expect(maxTol, equals(2));

        final cities = (data['cities'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
        final cityIds = cities.map((c) => c['cityId'] as String).toSet();

        expect(
          cityIds,
          containsAll(const [
            'banda-aceh',
            'medan',
            'jakarta',
            'bandung',
            'malang',
            'surabaya',
            'denpasar',
            'makassar',
            'ambon',
            'jayapura',
          ]),
        );

        for (final city in cities) {
          final lat = (city['latitude'] as num).toDouble();
          final lng = (city['longitude'] as num).toDouble();
          final offset = (city['utcOffsetHours'] as num).toInt();
          final entries = (city['entries'] as List<dynamic>)
              .cast<Map<String, dynamic>>();
          expect(entries.length, equals(4));

          for (final entry in entries) {
            final dateParts = (entry['date'] as String).split('-');
            final schedule = KemenagPrayerCalculator.calculateDay(
              latitude: lat,
              longitude: lng,
              year: int.parse(dateParts[0]),
              month: int.parse(dateParts[1]),
              day: int.parse(dateParts[2]),
              utcOffsetHours: offset,
            );

            // Invarian kronologis ketat untuk seluruh 10 kota × 4 tanggal
            expect(schedule.imsak.isBefore(schedule.subuh), isTrue);
            expect(schedule.subuh.isBefore(schedule.terbit), isTrue);
            expect(schedule.terbit.isBefore(schedule.dhuha), isTrue);
            expect(schedule.dhuha.isBefore(schedule.dzuhur), isTrue);
            expect(schedule.dzuhur.isBefore(schedule.ashar), isTrue);
            expect(schedule.ashar.isBefore(schedule.maghrib), isTrue);
            expect(schedule.maghrib.isBefore(schedule.isya), isTrue);

            // Rumus Imsak = Subuh - 10m dan Dhuha = Terbit + 15m
            expect(
              schedule.subuh.difference(schedule.imsak).inMinutes,
              equals(10),
            );
            expect(
              schedule.dhuha.difference(schedule.terbit).inMinutes,
              equals(15),
            );

            // Rentang waktu wajar di wilayah Indonesia (WIB/WITA/WIT)
            expect(schedule.subuh.hour, inInclusiveRange(3, 6));
            expect(schedule.dzuhur.hour, inInclusiveRange(11, 13));
            expect(schedule.maghrib.hour, inInclusiveRange(17, 19));

            // Bandingkan terhadap jadwal resmi Kemenag begitu diisi manusia
            if (entry['verified'] == true) {
              for (final pair in <(String, DateTime)>[
                ('imsak', schedule.imsak),
                ('subuh', schedule.subuh),
                ('terbit', schedule.terbit),
                ('dhuha', schedule.dhuha),
                ('dzuhur', schedule.dzuhur),
                ('ashar', schedule.ashar),
                ('maghrib', schedule.maghrib),
                ('isya', schedule.isya),
              ]) {
                final expected = entry[pair.$1] as String?;
                if (expected == null) continue;
                expect(
                  _minuteDiff(pair.$2, expected),
                  lessThanOrEqualTo(maxTol),
                  reason:
                      '${city['name']} ${entry['date']} ${pair.$1}: hitung=${DailyPrayerSchedule.formatHHmm(pair.$2)} vs Kemenag=$expected',
                );
              }
            }
          }
        }
      },
    );

    test('pembanding toleransi <= 2 menit mendeteksi selisih > 2 menit', () {
      final dt = DateTime.utc(2026, 6, 21, 4, 42);
      expect(_minuteDiff(dt, '04:40'), lessThanOrEqualTo(2));
      expect(_minuteDiff(dt, '04:44'), lessThanOrEqualTo(2));
      expect(_minuteDiff(dt, '04:45'), greaterThan(2));
    });

    test('S-06: koreksi manual -10..+10 menit, madzhab Hanafi, dan reset bawaan',
        () {
      final syafii = KemenagPrayerCalculator.calculateDay(
        latitude: -6.2088,
        longitude: 106.8456,
        year: 2026,
        month: 6,
        day: 21,
        utcOffsetHours: 7,
      );
      final hanafi = KemenagPrayerCalculator.calculateDay(
        latitude: -6.2088,
        longitude: 106.8456,
        year: 2026,
        month: 6,
        day: 21,
        utcOffsetHours: 7,
        settings: const PrayerCalculationSettings(
          madhab: AsrMadhabOption.hanafi,
        ),
      );
      expect(
        hanafi.ashar.difference(syafii.ashar).inMinutes,
        greaterThan(30),
      );

      final adjusted = KemenagPrayerCalculator.calculateDay(
        latitude: -6.2088,
        longitude: 106.8456,
        year: 2026,
        month: 6,
        day: 21,
        utcOffsetHours: 7,
        settings: const PrayerCalculationSettings(
          subuhOffset: 3,
          maghribOffset: -2,
        ),
      );
      expect(adjusted.subuh.difference(syafii.subuh).inMinutes, equals(3));
      expect(adjusted.imsak.difference(syafii.imsak).inMinutes, equals(3));
      expect(
        adjusted.maghrib.difference(syafii.maghrib).inMinutes,
        equals(-2),
      );

      // Clamp batas -10..+10 & reset mempertahankan koreksi Hijriah
      final clamped = const PrayerCalculationSettings(hijriDayOffset: 1)
          .copyWith(subuhOffset: 99, isyaOffset: -50);
      expect(clamped.subuhOffset, equals(10));
      expect(clamped.isyaOffset, equals(-10));
      final reset = clamped.resetPrayerToKemenagDefault();
      expect(reset.hasManualPrayerAdjustments, isFalse);
      expect(reset.hijriDayOffset, equals(1));
    });

    test('S-03 jadwal bulanan & rollover sholat berikutnya melewati tengah malam',
        () {
      final feb2026 = KemenagPrayerCalculator.calculateMonth(
        latitude: -6.2088,
        longitude: 106.8456,
        year: 2026,
        month: 2,
        utcOffsetHours: 7,
      );
      expect(feb2026.length, equals(28));

      final today = KemenagPrayerCalculator.calculateDay(
        latitude: -6.2088,
        longitude: 106.8456,
        year: 2026,
        month: 12,
        day: 14,
        utcOffsetHours: 7,
      );
      final tomorrow = KemenagPrayerCalculator.calculateDay(
        latitude: -6.2088,
        longitude: 106.8456,
        year: 2026,
        month: 12,
        day: 15,
        utcOffsetHours: 7,
      );

      // 23:00 WIB (16:00 UTC) -> sudah lewat Isya -> sholat berikutnya Subuh besok
      final afterIsya = KemenagPrayerCalculator.findNextPrayer(
        nowUtc: DateTime.utc(2026, 12, 14, 16, 0),
        today: today,
        tomorrow: tomorrow,
      );
      expect(afterIsya.slot, equals(PrayerTimeSlot.subuh));
      expect(afterIsya.isTomorrow, isTrue);
      expect(afterIsya.remaining.inHours, inInclusiveRange(4, 7));
    });

    test('tanggal Masehi & Hijriah mendukung koreksi -2..+2 hari', () {
      final d = DateTime(2026, 12, 14);
      expect(
        IndonesianDateFormatter.formatGregorian(d),
        equals('Senin, 14 Desember 2026'),
      );
      final baseHijri = IndonesianDateFormatter.formatHijri(d);
      final plusOneHijri = IndonesianDateFormatter.formatHijri(d, dayOffset: 1);
      expect(baseHijri, endsWith('H'));
      expect(plusOneHijri, isNot(equals(baseHijri)));
    });

    test('daftar kota offline memuat 10 kota uji dan pencarian terdekat offline akurat',
        () async {
      final repo = CityRepository(assetBundle: _MemoryCitiesBundle(citiesBytes));
      final cities = await repo.getAllCities();
      expect(cities.length, greaterThanOrEqualTo(50));

      final nearJakarta = await repo.findNearestCity(-6.21, 106.85);
      expect(nearJakarta.id, equals('jakarta'));

      final nearJayapura = await repo.findNearestCity(-2.59, 140.67);
      expect(nearJayapura.id, equals('jayapura'));
    });
  });

  group('M4 Widget — Beranda B-01, Lokasi offline S-01, Bulanan S-03, & Koreksi S-06',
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
      // 2026-12-14 09:00 UTC = 16:00 WIB (sebelum Maghrib Jakarta)
      final fixedUtc = DateTime.utc(2026, 12, 14, 9, 0);
      return ProviderScope(
        overrides: [
          quranDatabaseProvider.overrideWith((ref) async => quranDb),
          userDatabaseProvider.overrideWith((ref) async => userDb),
          sharedPreferencesProvider.overrideWithValue(prefs),
          cityRepositoryProvider.overrideWithValue(
            CityRepository(assetBundle: _MemoryCitiesBundle(citiesBytes)),
          ),
          prayerClockProvider.overrideWith(() => _FixedPrayerClock(fixedUtc)),
        ],
        child: const NuraniApp(),
      );
    }

    Future<void> disposeTree(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    }

    testWidgets(
      'B-01 Beranda menampilkan sholat berikutnya, hitung mundur, lokasi, Masehi+Hijriah, dan 5 pintasan offline',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        expect(find.text('Sholat berikutnya'), findsOneWidget);
        expect(find.text('Maghrib'), findsOneWidget);
        expect(find.text('Kota Jakarta · WIB'), findsOneWidget);
        expect(find.textContaining('Senin, 14 Desember 2026'), findsOneWidget);
        expect(find.textContaining('Dalam '), findsOneWidget);

        // 5 pintasan utama
        expect(find.text('Al-Quran'), findsOneWidget);
        expect(find.text('Jadwal Sholat'), findsOneWidget);
        expect(find.text('Kiblat'), findsOneWidget);
        expect(find.text('Tahlil'), findsWidgets);
        expect(find.text('Doa'), findsWidgets);

        await disposeTree(tester);
      },
    );

    testWidgets(
      'S-01, S-02, S-03, S-06: pilih kota manual offline, buka jadwal bulanan, dan atur koreksi manual',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        // Buka tab Sholat
        await tester.tap(find.text('Sholat'));
        await tester.pumpAndSettle();

        // Penjelasan privasi lokasi tampil saat pertama kali buka (S-01)
        expect(find.text('Atur lokasi jadwal sholat'), findsOneWidget);
        // 8 waktu sholat tampil (S-02)
        expect(find.text('Imsak'), findsOneWidget);
        expect(find.text('Subuh'), findsOneWidget);
        expect(find.text('Terbit'), findsOneWidget);
        expect(find.text('Dhuha'), findsOneWidget);
        expect(find.text('Dzuhur'), findsOneWidget);
        expect(find.text('Ashar'), findsOneWidget);
        expect(find.text('Maghrib'), findsOneWidget);
        expect(find.text('Isya'), findsOneWidget);

        // Pilih kota manual offline -> Jayapura (WIT)
        await tester.tap(find.text('Pilih kota manual').first);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Jayapura');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kota Jayapura'));
        await tester.pumpAndSettle();

        expect(find.text('Kota Jayapura · WIT'), findsOneWidget);
        expect(prefs.getString('saved_location_json'), contains('jayapura'));

        // Buka Jadwal Bulanan (S-03) dan geser ke bulan berikutnya
        await tester.tap(find.text('Jadwal bulanan'));
        await tester.pumpAndSettle();
        expect(find.text('Jadwal Sholat Bulanan'), findsOneWidget);
        expect(find.text('Desember 2026'), findsOneWidget);

        await tester.tap(find.byTooltip('Bulan berikutnya'));
        await tester.pumpAndSettle();
        expect(find.text('Januari 2027'), findsOneWidget);

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Buka Koreksi Manual (S-06), ganti Hanafi & kembalikan bawaan Kemenag
        await tester.tap(find.byTooltip('Koreksi manual'));
        await tester.pumpAndSettle();
        expect(find.text('Koreksi Jadwal Sholat'), findsOneWidget);

        await tester.tap(find.text('Hanafi'));
        await tester.pumpAndSettle();
        expect(prefs.getString('prayer_settings_json'), contains('hanafi'));

        final resetButton = find.text('Kembalikan ke bawaan Kemenag');
        await tester.ensureVisible(resetButton);
        await tester.pumpAndSettle();
        await tester.tap(resetButton);
        await tester.pumpAndSettle();
        expect(prefs.getString('prayer_settings_json'), contains('syafii'));

        await disposeTree(tester);
      },
    );
  });
}
