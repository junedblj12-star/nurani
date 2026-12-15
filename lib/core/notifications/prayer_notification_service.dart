import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:nurani/core/location/city_model.dart';
import 'package:nurani/core/notifications/notification_models.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_models.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_notification_planner.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Handler aksi notifikasi saat aplikasi di background (mis. tombol Stop adzan).
@pragma('vm:entry-point')
Future<void> onBackgroundNotificationResponse(
  NotificationResponse response,
) async {
  if (response.actionId == PrayerNotificationChannels.stopActionId &&
      response.id != null) {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.cancel(id: response.id!);
  }
}

class NotificationPermissionSnapshot {
  const NotificationPermissionSnapshot({
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
  });

  static const NotificationPermissionSnapshot unknown =
      NotificationPermissionSnapshot(
    notificationsGranted: true,
    exactAlarmsGranted: true,
  );

  final bool notificationsGranted;
  final bool exactAlarmsGranted;

  @override
  bool operator ==(Object other) {
    return other is NotificationPermissionSnapshot &&
        other.notificationsGranted == notificationsGranted &&
        other.exactAlarmsGranted == exactAlarmsGranted;
  }

  @override
  int get hashCode => Object.hash(notificationsGranted, exactAlarmsGranted);
}

class RescheduleSummary {
  const RescheduleSummary({
    required this.scheduledCount,
    required this.usedExactAlarm,
    required this.items,
  });

  final int scheduledCount;
  final bool usedExactAlarm;
  final List<ScheduledPrayerNotification> items;
}

/// Kontrak lapisan OS notifikasi agar penjadwalan mudah diuji tanpa emulator.
abstract class PrayerNotificationBackend {
  Future<void> initialize();

  Future<NotificationPermissionSnapshot> checkPermissions();

  Future<bool> requestNotificationsPermission();

  Future<bool> requestExactAlarmsPermission();

  Future<void> cancelNotification(int id);

  Future<void> scheduleNotification(
    ScheduledPrayerNotification notification, {
    required bool useExactAlarm,
  });
}

/// Implementasi nyata memakai `flutter_local_notifications`, `timezone`, dan `flutter_timezone`.
class FlutterLocalNotificationsBackend implements PrayerNotificationBackend {
  FlutterLocalNotificationsBackend({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    try {
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _handleResponse,
        onDidReceiveBackgroundNotificationResponse:
            onBackgroundNotificationResponse,
      );
    } on MissingPluginException {
      _initialized = true;
      return;
    }

    final android = _android;
    if (android != null) {
      await android.createNotificationChannel(
        const AndroidNotificationChannel(
          PrayerNotificationChannels.silent,
          'Pengingat Sholat (Senyap)',
          description: 'Notifikasi masuk waktu sholat tanpa suara.',
          importance: Importance.defaultImportance,
          playSound: false,
          enableVibration: false,
        ),
      );
      await android.createNotificationChannel(
        const AndroidNotificationChannel(
          PrayerNotificationChannels.defaultSound,
          'Pengingat Sholat (Bunyi Biasa)',
          description: 'Notifikasi masuk waktu sholat dengan bunyi bawaan.',
          importance: Importance.high,
          playSound: true,
        ),
      );
      await android.createNotificationChannel(
        const AndroidNotificationChannel(
          PrayerNotificationChannels.adzan,
          'Adzan Sholat',
          description: 'Suara adzan saat masuk waktu sholat.',
          importance: Importance.max,
          playSound: true,
          sound: PrayerNotificationChannels.hasBundledAdzanRawAudio
              ? RawResourceAndroidNotificationSound('adzan')
              : null,
        ),
      );
      await android.createNotificationChannel(
        const AndroidNotificationChannel(
          PrayerNotificationChannels.adzanSubuh,
          'Adzan Subuh',
          description: 'Suara adzan khusus waktu Subuh.',
          importance: Importance.max,
          playSound: true,
          sound: PrayerNotificationChannels.hasBundledAdzanRawAudio
              ? RawResourceAndroidNotificationSound('adzan_subuh')
              : null,
        ),
      );
    }

    _initialized = true;
  }

  Future<void> _handleResponse(NotificationResponse response) async {
    if (response.actionId == PrayerNotificationChannels.stopActionId &&
        response.id != null) {
      await _plugin.cancel(id: response.id!);
    }
  }

  @override
  Future<NotificationPermissionSnapshot> checkPermissions() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return NotificationPermissionSnapshot.unknown;
    }
    final android = _android;
    if (android == null) return NotificationPermissionSnapshot.unknown;
    final notifGranted = await android.areNotificationsEnabled() ?? true;
    final exactGranted = await android.canScheduleExactNotifications() ?? true;
    return NotificationPermissionSnapshot(
      notificationsGranted: notifGranted,
      exactAlarmsGranted: exactGranted,
    );
  }

  @override
  Future<bool> requestNotificationsPermission() async {
    final android = _android;
    if (android == null) return true;
    return await android.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> requestExactAlarmsPermission() async {
    final android = _android;
    if (android == null) return true;
    return await android.requestExactAlarmsPermission() ?? false;
  }

  @override
  Future<void> cancelNotification(int id) async {
    try {
      await _plugin.cancel(id: id);
    } on MissingPluginException {
      // Aman di lingkungan uji headless tanpa plugin platform.
    }
  }

  @override
  Future<void> scheduleNotification(
    ScheduledPrayerNotification notification, {
    required bool useExactAlarm,
  }) async {
    await initialize();

    final isSilent = notification.mode == PrayerNotificationMode.silent;
    final isAdzan = notification.mode == PrayerNotificationMode.adzan;

    final channelName = switch (notification.channelId) {
      PrayerNotificationChannels.silent => 'Pengingat Sholat (Senyap)',
      PrayerNotificationChannels.adzan => 'Adzan Sholat',
      PrayerNotificationChannels.adzanSubuh => 'Adzan Subuh',
      _ => 'Pengingat Sholat (Bunyi Biasa)',
    };

    final androidDetails = AndroidNotificationDetails(
      notification.channelId,
      channelName,
      importance: isSilent
          ? Importance.defaultImportance
          : (isAdzan ? Importance.max : Importance.high),
      priority: isSilent ? Priority.defaultPriority : Priority.high,
      playSound: !isSilent,
      enableVibration: !isSilent,
      category: AndroidNotificationCategory.alarm,
      actions: const [
        AndroidNotificationAction(
          PrayerNotificationChannels.stopActionId,
          'Stop',
          cancelNotification: true,
        ),
      ],
    );

    final scheduledTz = tz.TZDateTime.from(notification.scheduledUtc, tz.local);

    await _plugin.zonedSchedule(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      scheduledDate: scheduledTz,
      notificationDetails: NotificationDetails(android: androidDetails),
      androidScheduleMode: useExactAlarm
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: notification.isTest
          ? 'test'
          : 'prayer:${notification.slot.name}',
    );
  }
}

/// Layanan orkestrasi penjadwalan notifikasi sholat 7 hari ke depan (S-04).
class PrayerNotificationService {
  PrayerNotificationService(this._backend);

  final PrayerNotificationBackend _backend;

  Future<void> initialize() => _backend.initialize();

  Future<NotificationPermissionSnapshot> checkPermissions() =>
      _backend.checkPermissions();

  Future<bool> requestNotificationsPermission() =>
      _backend.requestNotificationsPermission();

  Future<bool> requestExactAlarmsPermission() =>
      _backend.requestExactAlarmsPermission();

  Future<void> stopNotification(int id) => _backend.cancelNotification(id);

  /// Membatalkan slot jadwal sholat lama (7 hari × 5 waktu) lalu menjadwalkan ulang.
  Future<RescheduleSummary> rescheduleNext7Days({
    required DateTime nowUtc,
    required SavedLocation location,
    required PrayerCalculationSettings calcSettings,
    required PrayerNotificationSettings notifSettings,
  }) async {
    await _backend.initialize();

    for (var day = 0; day < kPrayerNotificationDaysAhead; day++) {
      for (var slot = 0;
          slot < PrayerNotificationSettings.obligatorySlots.length;
          slot++) {
        final id = kPrayerNotificationIdBase + (day * 10) + slot;
        await _backend.cancelNotification(id);
      }
    }

    if (!notifSettings.hasAnyEnabled) {
      return const RescheduleSummary(
        scheduledCount: 0,
        usedExactAlarm: true,
        items: [],
      );
    }

    final perms = await _backend.checkPermissions();
    if (!perms.notificationsGranted) {
      return const RescheduleSummary(
        scheduledCount: 0,
        usedExactAlarm: false,
        items: [],
      );
    }

    final planned = PrayerNotificationPlanner.planNext7Days(
      nowUtc: nowUtc,
      location: location,
      calcSettings: calcSettings,
      notifSettings: notifSettings,
    );

    for (final item in planned) {
      await _backend.scheduleNotification(
        item,
        useExactAlarm: perms.exactAlarmsGranted,
      );
    }

    return RescheduleSummary(
      scheduledCount: planned.length,
      usedExactAlarm: perms.exactAlarmsGranted,
      items: planned,
    );
  }

  /// Menjadwalkan ulang pengingat Sahur & Berbuka Ramadhan 7 hari ke depan (ID 200..269).
  Future<RescheduleSummary> rescheduleRamadhanNext7Days({
    required DateTime nowUtc,
    required SavedLocation location,
    required PrayerCalculationSettings calcSettings,
    required RamadhanReminderSettings ramadhanSettings,
  }) async {
    await _backend.initialize();

    for (var day = 0; day < kPrayerNotificationDaysAhead; day++) {
      await _backend.cancelNotification(
        kRamadhanNotificationIdBase + (day * 10),
      );
      await _backend.cancelNotification(
        kRamadhanNotificationIdBase + (day * 10) + 1,
      );
    }

    if (!ramadhanSettings.hasAnyEnabled) {
      return const RescheduleSummary(
        scheduledCount: 0,
        usedExactAlarm: true,
        items: [],
      );
    }

    final perms = await _backend.checkPermissions();
    if (!perms.notificationsGranted) {
      return const RescheduleSummary(
        scheduledCount: 0,
        usedExactAlarm: false,
        items: [],
      );
    }

    final planned = RamadhanNotificationPlanner.planNext7Days(
      nowUtc: nowUtc,
      location: location,
      calcSettings: calcSettings,
      ramadhanSettings: ramadhanSettings,
    );

    for (final item in planned) {
      await _backend.scheduleNotification(
        item,
        useExactAlarm: perms.exactAlarmsGranted,
      );
    }

    return RescheduleSummary(
      scheduledCount: planned.length,
      usedExactAlarm: perms.exactAlarmsGranted,
      items: planned,
    );
  }

  /// Menjadwalkan "Tes notifikasi" 10 detik dari sekarang (S-04).
  Future<ScheduledPrayerNotification> scheduleTestNotification10Seconds({
    required DateTime nowUtc,
    PrayerNotificationMode mode = PrayerNotificationMode.defaultSound,
  }) async {
    await _backend.initialize();
    final perms = await _backend.checkPermissions();
    final testNotif = PrayerNotificationPlanner.planTestNotification(
      nowUtc: nowUtc,
      mode: mode,
    );
    await _backend.cancelNotification(kTestNotificationId);
    await _backend.scheduleNotification(
      testNotif,
      useExactAlarm: perms.exactAlarmsGranted,
    );
    return testNotif;
  }
}
