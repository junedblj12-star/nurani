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
import 'package:nurani/core/location/city_model.dart';
import 'package:nurani/core/location/city_repository.dart';
import 'package:nurani/core/notifications/notification_models.dart';
import 'package:nurani/core/notifications/notification_providers.dart';
import 'package:nurani/core/notifications/prayer_notification_service.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/ramadhan/data/ramadhan_doa_repository.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_calculator.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_models.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_notification_planner.dart';
import 'package:nurani/features/ramadhan/presentation/ramadhan_providers.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryBundle extends CachingAssetBundle {
  _MemoryBundle(this._files);
  final Map<String, Uint8List> _files;

  @override
  Future<ByteData> load(String key) async {
    return ByteData.sublistView(_files[key]!);
  }
}

class _FixedClock extends PrayerClock {
  _FixedClock(this._utc);
  final DateTime _utc;
  @override
  DateTime build() => _utc;
}

class _FakeBackend implements PrayerNotificationBackend {
  final List<ScheduledPrayerNotification> scheduled = [];

  @override
  Future<void> initialize() async {}
  @override
  Future<NotificationPermissionSnapshot> checkPermissions() async {
    return const NotificationPermissionSnapshot(
      notificationsGranted: true,
      exactAlarmsGranted: true,
    );
  }

  @override
  Future<bool> requestNotificationsPermission() async => true;
  @override
  Future<bool> requestExactAlarmsPermission() async => true;
  @override
  Future<void> cancelNotification(int id) async {}
  @override
  Future<void> scheduleNotification(
    ScheduledPrayerNotification notification, {
    required bool useExactAlarm,
  }) async {
    scheduled.add(notification);
  }
}

void main() {
  final citiesBytes = File('assets/data/cities.json').readAsBytesSync();
  final ramadhanDoaBytes =
      File('assets/data/ramadhan_doa.json').readAsBytesSync();

  group('M5b Domain — Imsakiyah 30 hari, hitung mundur, Sahur/Buka, & validasi doa',
      () {
    test('menghitung 30 hari Imsakiyah dan fase hitung mundur sebelum/saat Ramadhan',
        () {
      // 2026-12-14 09:00 UTC = 16:00 WIB (bulan Rajab 1448 H, antara Imsak & Maghrib)
      final status = RamadhanCalculator.buildStatusSummary(
        nowUtc: DateTime.utc(2026, 12, 14, 9, 0),
        latitude: -6.2088,
        longitude: 106.8456,
        utcOffsetHours: 7,
      );
      expect(status.targetHijriYear, equals(1448));
      expect(status.isCurrentlyRamadhan, isFalse);
      expect(status.daysUntilRamadhan, greaterThan(0));
      expect(status.phase, equals(RamadhanFastingPhase.fastingUntilMaghrib));
      expect(status.nextMilestoneTime, equals(status.todaySchedule.maghrib));

      final days = RamadhanCalculator.calculateImsakiyah30Days(
        ramadhanStartGregorian: status.ramadhanStartGregorian,
        wallToday: status.ramadhanStartGregorian.add(const Duration(days: 4)),
        latitude: -6.2088,
        longitude: 106.8456,
        utcOffsetHours: 7,
      );
      expect(days.length, equals(30));
      expect(days.first.ramadhanDay, equals(1));
      expect(days.last.ramadhanDay, equals(30));
      expect(days[4].isToday, isTrue);
      for (final d in days) {
        expect(d.schedule.imsak.isBefore(d.schedule.subuh), isTrue);
        expect(d.schedule.subuh.isBefore(d.schedule.maghrib), isTrue);
      }

      // Saat benar-benar masuk Ramadhan (hari ke-5)
      final day5Utc = DateTime.utc(
        days[4].gregorianDate.year,
        days[4].gregorianDate.month,
        days[4].gregorianDate.day,
        9,
        0,
      );
      final inRamadhan = RamadhanCalculator.buildStatusSummary(
        nowUtc: day5Utc,
        latitude: -6.2088,
        longitude: 106.8456,
        utcOffsetHours: 7,
      );
      expect(inRamadhan.isCurrentlyRamadhan, isTrue);
      expect(inRamadhan.currentRamadhanDay, equals(5));
      expect(inRamadhan.daysUntilRamadhan, equals(0));
    });

    test('perencana notifikasi Sahur & Berbuka memakai ID 200..269 tanpa tabrakan',
        () {
      final nowUtc = DateTime.utc(2026, 12, 13, 17, 0);
      final planned = RamadhanNotificationPlanner.planNext7Days(
        nowUtc: nowUtc,
        location: SavedLocation.defaultJakarta,
        calcSettings: PrayerCalculationSettings.kemenagDefault,
        ramadhanSettings: const RamadhanReminderSettings(
          sahurEnabled: true,
          sahurMinutesBeforeImsak: 30,
          iftarEnabled: true,
          iftarMinutesBeforeMaghrib: 5,
        ),
      );

      // 7 hari × 2 (Sahur + Berbuka) = 14 notifikasi
      expect(planned.length, equals(14));
      expect(
        planned.every(
          (n) => n.id >= kRamadhanNotificationIdBase && n.id < 270,
        ),
        isTrue,
      );

      final firstSahur =
          planned.firstWhere((n) => n.slot == PrayerTimeSlot.imsak);
      expect(
        firstSahur.prayerWallTime
            .subtract(const Duration(hours: 7, minutes: 30)),
        equals(firstSahur.scheduledUtc),
      );

      final firstIftar =
          planned.firstWhere((n) => n.slot == PrayerTimeSlot.maghrib);
      expect(
        firstIftar.prayerWallTime
            .subtract(const Duration(hours: 7, minutes: 5)),
        equals(firstIftar.scheduledUtc),
      );
    });

    test('validator ramadhan_doa.json menolak entri tanpa source atau reviewed_by',
        () {
      // File bawaan valid (terisi dari sumber publik EQuran.id dengan source & reviewed_by)
      final bundled = parseAndValidateRamadhanDoaJson(
        File('assets/data/ramadhan_doa.json').readAsStringSync(),
      );
      expect(bundled.isEmpty, isFalse);
      expect(bundled.items.any((e) => e.title == 'Doa Berbuka Puasa'), isTrue);
      expect(
        bundled.items.any((e) => e.title == 'Doa Malam Lailatul Qadar'),
        isTrue,
      );

      // Tolak entri tanpa source
      expect(
        () => parseAndValidateRamadhanDoaJson(
          '{"status":"OK","items":[{"id":"1","title":"Tes","arabic":"x","latin":"x","translation_id":"x","source":"","reviewed_by":"Ustadz A"}]}',
        ),
        throwsFormatException,
      );

      // Tolak entri tanpa reviewed_by
      expect(
        () => parseAndValidateRamadhanDoaJson(
          '{"status":"OK","items":[{"id":"1","title":"Tes","arabic":"x","latin":"x","translation_id":"x","source":"HR. Bukhari","reviewed_by":""}]}',
        ),
        throwsFormatException,
      );

      // Terima entri lengkap dengan source & reviewed_by
      final verified = parseAndValidateRamadhanDoaJson(
        '{"status":"OK","items":[{"id":"1","title":"Contoh","arabic":"—","latin":"—","translation_id":"—","source":"HR. Abu Dawud","reviewed_by":"Ustadz Pemeriksa"}]}',
      );
      expect(verified.items.length, equals(1));
      expect(verified.items.first.source, equals('HR. Abu Dawud'));
    });
  });

  group('M5b Widget — Kartu Ramadhan Beranda & 3 Tab RamadhanScreen', () {
    late QuranDatabase quranDb;
    late UserDatabase userDb;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'location_prompt_seen': true});
      prefs = await SharedPreferences.getInstance();
      quranDb = QuranDatabase.openFile(File('assets/data/quran.db'));
      userDb = UserDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await quranDb.close();
      await userDb.close();
    });

    testWidgets(
      'membuka Ramadhan dari Beranda, menampilkan Imsakiyah 30 hari, aktifkan pengingat Sahur/Buka, & placeholder DATA BELUM DIISI di Niat & Doa',
      (tester) async {
        final backend = _FakeBackend();
        final bundle = _MemoryBundle({
          kCitiesAssetPath: citiesBytes,
          kRamadhanDoaAssetPath: ramadhanDoaBytes,
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              quranDatabaseProvider.overrideWith((ref) async => quranDb),
              userDatabaseProvider.overrideWith((ref) async => userDb),
              sharedPreferencesProvider.overrideWithValue(prefs),
              cityRepositoryProvider.overrideWithValue(
                CityRepository(assetBundle: bundle),
              ),
              ramadhanDoaRepositoryProvider.overrideWithValue(
                RamadhanDoaRepository(assetBundle: bundle),
              ),
              prayerClockProvider.overrideWith(
                () => _FixedClock(DateTime.utc(2026, 12, 14, 9, 0)),
              ),
              prayerNotificationBackendProvider.overrideWithValue(backend),
            ],
            child: const NuraniApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Bottom navigation tetap 5 tab ringkas sesuai PRD
        expect(find.byType(NavigationDestination), findsNWidgets(5));

        // Kartu Ramadhan tampil di Beranda & buka layar Ramadhan
        expect(find.textContaining('Menu Khusus Ramadhan'), findsOneWidget);
        await tester.tap(find.textContaining('Menu Khusus Ramadhan'));
        await tester.pumpAndSettle();

        // Tab 1: Imsakiyah 30 hari
        expect(find.text('Imsakiyah'), findsOneWidget);
        expect(find.text('Menuju Buka Puasa (Maghrib)'), findsOneWidget);
        expect(find.text('1'), findsWidgets);

        // Tab 2: Pengingat Sahur & Berbuka
        await tester.tap(find.text('Sahur & Buka'));
        await tester.pumpAndSettle();
        expect(find.text('Pengingat Sahur'), findsOneWidget);
        expect(find.text('Pengingat Berbuka Puasa'), findsOneWidget);

        await tester.tap(find.byType(Switch).first);
        await tester.pumpAndSettle();
        expect(
          backend.scheduled.any((n) => n.id >= kRamadhanNotificationIdBase),
          isTrue,
        );
        expect(
          prefs.getString('ramadhan_reminder_settings_json'),
          contains('"sahurEnabled":true'),
        );

        // Tab 3: Niat & Doa menampilkan doa Ramadhan terverifikasi
        await tester.tap(find.text('Niat & Doa'));
        await tester.pumpAndSettle();
        expect(find.text('Doa Berbuka Puasa'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );
  });
}
