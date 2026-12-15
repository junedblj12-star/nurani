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
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNotificationBackend implements PrayerNotificationBackend {
  _FakeNotificationBackend({
    this.permissions = const NotificationPermissionSnapshot(
      notificationsGranted: true,
      exactAlarmsGranted: true,
    ),
  });

  NotificationPermissionSnapshot permissions;
  final List<({ScheduledPrayerNotification item, bool useExactAlarm})>
      scheduled = [];
  final List<int> cancelledIds = [];
  int initCount = 0;

  @override
  Future<void> initialize() async {
    initCount++;
  }

  @override
  Future<NotificationPermissionSnapshot> checkPermissions() async => permissions;

  @override
  Future<bool> requestNotificationsPermission() async {
    permissions = NotificationPermissionSnapshot(
      notificationsGranted: true,
      exactAlarmsGranted: permissions.exactAlarmsGranted,
    );
    return true;
  }

  @override
  Future<bool> requestExactAlarmsPermission() async {
    permissions = NotificationPermissionSnapshot(
      notificationsGranted: permissions.notificationsGranted,
      exactAlarmsGranted: true,
    );
    return true;
  }

  @override
  Future<void> cancelNotification(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> scheduleNotification(
    ScheduledPrayerNotification notification, {
    required bool useExactAlarm,
  }) async {
    scheduled.add((item: notification, useExactAlarm: useExactAlarm));
  }
}

class _FixedClock extends PrayerClock {
  _FixedClock(this._utc);
  final DateTime _utc;
  @override
  DateTime build() => _utc;
}

class _MemoryBundle extends CachingAssetBundle {
  _MemoryBundle(this._bytes);
  final Uint8List _bytes;
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(_bytes);
}

void main() {
  final citiesBytes = File('assets/data/cities.json').readAsBytesSync();

  group('M5 Domain — Perencana notifikasi 7 hari, channel, & AndroidManifest',
      () {
    test(
      'merencanakan jadwal 7 hari ke depan, pakai channel terpisah (termasuk adzan Subuh) & pengingat 0/5/10/15 mnt',
      () {
        // 2026-12-14 00:00 WIB (2026-12-13 17:00 UTC) -> semua 5 waktu hari ini di masa depan
        final nowUtc = DateTime.utc(2026, 12, 13, 17, 0);
        const settings = PrayerNotificationSettings(
          subuh: PrayerNotificationMode.adzan,
          dzuhur: PrayerNotificationMode.defaultSound,
          ashar: PrayerNotificationMode.silent,
          maghrib: PrayerNotificationMode.adzan,
          isya: PrayerNotificationMode.off,
          leadMinutes: 10,
        );

        final planned = PrayerNotificationPlanner.planNext7Days(
          nowUtc: nowUtc,
          location: SavedLocation.defaultJakarta,
          calcSettings: PrayerCalculationSettings.kemenagDefault,
          notifSettings: settings,
        );

        // 7 hari × 4 waktu aktif (Isya mati) = 28 notifikasi
        expect(planned.length, equals(28));

        final firstSubuh =
            planned.firstWhere((n) => n.slot == PrayerTimeSlot.subuh);
        final firstDzuhur =
            planned.firstWhere((n) => n.slot == PrayerTimeSlot.dzuhur);
        final firstAshar =
            planned.firstWhere((n) => n.slot == PrayerTimeSlot.ashar);
        final firstMaghrib =
            planned.firstWhere((n) => n.slot == PrayerTimeSlot.maghrib);

        // Channel terpisah sesuai jenis suara & Subuh pakai adzan_subuh
        expect(firstSubuh.channelId, equals(PrayerNotificationChannels.adzanSubuh));
        expect(firstMaghrib.channelId, equals(PrayerNotificationChannels.adzan));
        expect(
          firstDzuhur.channelId,
          equals(PrayerNotificationChannels.defaultSound),
        );
        expect(firstAshar.channelId, equals(PrayerNotificationChannels.silent));

        // Lead time 10 menit sebelum waktu sholat
        final expectedSubuhTriggerUtc = firstSubuh.prayerWallTime
            .subtract(const Duration(hours: 7, minutes: 10));
        expect(firstSubuh.scheduledUtc, equals(expectedSubuhTriggerUtc));
        expect(firstSubuh.title, contains('10 menit'));
      },
    );

    test(
      'fallback alarm tidak-tepat saat izin SCHEDULE_EXACT_ALARM ditolak & tombol Stop membatalkan notifikasi',
      () async {
        final backend = _FakeNotificationBackend(
          permissions: const NotificationPermissionSnapshot(
            notificationsGranted: true,
            exactAlarmsGranted: false,
          ),
        );
        final service = PrayerNotificationService(backend);
        final nowUtc = DateTime.utc(2026, 12, 13, 17, 0);

        final summary = await service.rescheduleNext7Days(
          nowUtc: nowUtc,
          location: SavedLocation.defaultJakarta,
          calcSettings: PrayerCalculationSettings.kemenagDefault,
          notifSettings: const PrayerNotificationSettings(
            subuh: PrayerNotificationMode.adzan,
            maghrib: PrayerNotificationMode.adzan,
          ),
        );

        expect(summary.scheduledCount, equals(14));
        expect(summary.usedExactAlarm, isFalse);
        expect(backend.scheduled.every((s) => !s.useExactAlarm), isTrue);

        // Tes notifikasi 10 detik & tombol Stop
        final testNotif =
            await service.scheduleTestNotification10Seconds(nowUtc: nowUtc);
        expect(testNotif.id, equals(kTestNotificationId));
        expect(
          testNotif.scheduledUtc.difference(nowUtc),
          equals(const Duration(seconds: 10)),
        );

        await service.stopNotification(kTestNotificationId);
        expect(backend.cancelledIds, contains(kTestNotificationId));
      },
    );

    test('jadwal ulang otomatis dipicu saat zona waktu perangkat berubah',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final backend = _FakeNotificationBackend();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          prayerNotificationBackendProvider.overrideWithValue(backend),
        ],
      );
      addTearDown(container.dispose);

      // Aktifkan pengingat Subuh
      await container
          .read(prayerNotificationSettingsControllerProvider.notifier)
          .setSlotMode(PrayerTimeSlot.subuh, PrayerNotificationMode.adzan);
      final countBefore = backend.scheduled.length;
      expect(countBefore, greaterThanOrEqualTo(6));

      // Simulasikan perubahan zona waktu (mis. WIB -> WITA)
      await container
          .read(prayerNotificationCoordinatorProvider.notifier)
          .onTimezoneChanged(
            newTimeZoneKey: 'WITA:480',
            nowUtc: DateTime.utc(2026, 12, 13, 17, 0),
          );

      expect(backend.scheduled.length, greaterThan(countBefore));
    });

    test(
      'AndroidManifest memuat izin resmi S-04 & boot receiver serta TIDAK memakai USE_EXACT_ALARM atau ACCESS_BACKGROUND_LOCATION',
      () {
        final manifest =
            File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

        expect(manifest, contains('android.permission.POST_NOTIFICATIONS'));
        expect(manifest, contains('android.permission.SCHEDULE_EXACT_ALARM'));
        expect(manifest, contains('android.permission.RECEIVE_BOOT_COMPLETED'));
        expect(manifest, contains('android.permission.VIBRATE'));
        expect(manifest, contains('android.permission.WAKE_LOCK'));
        expect(manifest, contains('ScheduledNotificationBootReceiver'));
        expect(manifest, contains('ActionBroadcastReceiver'));

        // Wajib dilarang sesuai kebijakan Play & PRD halaman 10
        expect(manifest, isNot(contains('USE_EXACT_ALARM')));
        expect(manifest, isNot(contains('ACCESS_BACKGROUND_LOCATION')));
      },
    );
  });

  group('M5 Widget — Ikon lonceng, banner izin Android 12+/13+, & Tes notifikasi',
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

    Widget buildApp(_FakeNotificationBackend backend) {
      return ProviderScope(
        overrides: [
          quranDatabaseProvider.overrideWith((ref) async => quranDb),
          userDatabaseProvider.overrideWith((ref) async => userDb),
          sharedPreferencesProvider.overrideWithValue(prefs),
          cityRepositoryProvider.overrideWithValue(
            CityRepository(assetBundle: _MemoryBundle(citiesBytes)),
          ),
          prayerClockProvider.overrideWith(
            () => _FixedClock(DateTime.utc(2026, 12, 14, 9, 0)),
          ),
          prayerNotificationBackendProvider.overrideWithValue(backend),
        ],
        child: const NuraniApp(),
      );
    }

    Future<void> disposeTree(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    }

    testWidgets(
      'menampilkan banner izin Android 13+ saat notifikasi ditolak',
      (tester) async {
        final backend = _FakeNotificationBackend(
          permissions: const NotificationPermissionSnapshot(
            notificationsGranted: false,
            exactAlarmsGranted: true,
          ),
        );

        await tester.pumpWidget(buildApp(backend));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sholat'));
        await tester.pumpAndSettle();

        expect(find.text('Izin notifikasi belum aktif'), findsOneWidget);
        expect(find.text('Buka Pengaturan'), findsOneWidget);

        await disposeTree(tester);
      },
    );

    testWidgets(
      'tap ikon lonceng membuka lembar S-04, aktifkan adzan, tampilkan peringatan alarm tidak-tepat (Android 12+), dan Tes notifikasi 10 detik',
      (tester) async {
        final backend = _FakeNotificationBackend(
          permissions: const NotificationPermissionSnapshot(
            notificationsGranted: true,
            exactAlarmsGranted: false,
          ),
        );

        await tester.pumpWidget(buildApp(backend));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sholat'));
        await tester.pumpAndSettle();

        // Tap ikon lonceng pada Subuh
        final subuhBell = find.byTooltip('Atur pengingat Subuh');
        expect(subuhBell, findsOneWidget);
        await tester.ensureVisible(subuhBell);
        await tester.pumpAndSettle();
        await tester.tap(subuhBell);
        await tester.pumpAndSettle();

        expect(find.text('Pengingat & Adzan'), findsOneWidget);

        // Pilih lead time 10 mnt sebelumnya dan mode Suara adzan untuk Subuh
        await tester.tap(find.text('10 mnt sebelumnya'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Suara adzan').first);
        await tester.pumpAndSettle();

        // Peringatan alarm tidak-tepat tampil karena exactAlarmsGranted == false
        expect(find.text('Alarm tepat waktu belum diizinkan'), findsOneWidget);

        // Tekan tombol Tes notifikasi (10 detik)
        final testButton = find.text('Tes notifikasi (10 detik)');
        await tester.ensureVisible(testButton);
        await tester.pumpAndSettle();
        await tester.tap(testButton);
        await tester.pumpAndSettle();

        expect(
          backend.scheduled.any((s) => s.item.id == kTestNotificationId),
          isTrue,
        );
        expect(
          find.text('Tes notifikasi akan berbunyi 10 detik dari sekarang.'),
          findsOneWidget,
        );

        await disposeTree(tester);
      },
    );
  });
}
