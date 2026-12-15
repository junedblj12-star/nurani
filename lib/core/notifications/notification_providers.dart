import 'dart:async';

import 'package:nurani/core/notifications/notification_models.dart';
import 'package:nurani/core/notifications/prayer_notification_service.dart';
import 'package:nurani/features/audio/presentation/audio_providers.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/ramadhan/presentation/ramadhan_providers.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_providers.g.dart';

@Riverpod(keepAlive: true)
PrayerNotificationBackend prayerNotificationBackend(Ref ref) {
  return FlutterLocalNotificationsBackend();
}

@Riverpod(keepAlive: true)
PrayerNotificationService prayerNotificationService(Ref ref) {
  return PrayerNotificationService(ref.watch(prayerNotificationBackendProvider));
}

@Riverpod(keepAlive: true)
class NotificationPermissionsController
    extends _$NotificationPermissionsController {
  @override
  NotificationPermissionSnapshot build() {
    return NotificationPermissionSnapshot.unknown;
  }

  Future<NotificationPermissionSnapshot> refresh() async {
    final service = ref.read(prayerNotificationServiceProvider);
    final snapshot = await service.checkPermissions();
    state = snapshot;
    return snapshot;
  }

  Future<NotificationPermissionSnapshot> requestNotifications() async {
    final service = ref.read(prayerNotificationServiceProvider);
    await service.requestNotificationsPermission();
    return refresh();
  }

  Future<NotificationPermissionSnapshot> requestExactAlarms() async {
    final service = ref.read(prayerNotificationServiceProvider);
    await service.requestExactAlarmsPermission();
    return refresh();
  }
}

@Riverpod(keepAlive: true)
class PrayerNotificationSettingsController
    extends _$PrayerNotificationSettingsController {
  @override
  PrayerNotificationSettings build() {
    final repo = ref.watch(preferencesRepositoryProvider);
    return repo?.loadPrayerNotificationSettings() ??
        const PrayerNotificationSettings();
  }

  Future<RescheduleSummary> _saveAndReschedule(
    PrayerNotificationSettings next,
  ) async {
    state = next;
    await ref
        .read(preferencesRepositoryProvider)
        ?.savePrayerNotificationSettings(next);
    return rescheduleNow();
  }

  Future<RescheduleSummary> setSlotMode(
    PrayerTimeSlot slot,
    PrayerNotificationMode mode,
  ) {
    return _saveAndReschedule(state.withSlotMode(slot, mode));
  }

  Future<RescheduleSummary> setLeadMinutes(int minutes) {
    return _saveAndReschedule(state.copyWith(leadMinutes: minutes));
  }

  Future<RescheduleSummary> enableAllDefault() {
    return _saveAndReschedule(
      state.copyWith(
        subuh: PrayerNotificationMode.defaultSound,
        dzuhur: PrayerNotificationMode.defaultSound,
        ashar: PrayerNotificationMode.defaultSound,
        maghrib: PrayerNotificationMode.defaultSound,
        isya: PrayerNotificationMode.defaultSound,
      ),
    );
  }

  Future<RescheduleSummary> rescheduleNow({DateTime? nowUtc}) async {
    final service = ref.read(prayerNotificationServiceProvider);
    final location = ref.read(activeLocationControllerProvider).location;
    final calcSettings = ref.read(prayerSettingsControllerProvider);
    final notifSettings = state;

    await ref.read(notificationPermissionsControllerProvider.notifier).refresh();
    return service.rescheduleNext7Days(
      nowUtc: nowUtc ?? DateTime.now().toUtc(),
      location: location,
      calcSettings: calcSettings,
      notifSettings: notifSettings,
    );
  }

  Future<ScheduledPrayerNotification> sendTestNotification10Seconds({
    DateTime? nowUtc,
  }) async {
    final service = ref.read(prayerNotificationServiceProvider);
    return service.scheduleTestNotification10Seconds(
      nowUtc: nowUtc ?? DateTime.now().toUtc(),
      mode: state.hasAnyEnabled
          ? PrayerNotificationMode.defaultSound
          : PrayerNotificationMode.defaultSound,
    );
  }
}

/// Pemantau perubahan lokasi, pengaturan sholat, dan zona waktu perangkat
/// untuk menjadwalkan ulang notifikasi 7 hari ke depan secara otomatis (S-04).
@Riverpod(keepAlive: true)
class PrayerNotificationCoordinator extends _$PrayerNotificationCoordinator {
  String _lastTimeZoneKey = _currentTimeZoneKey();

  static String _currentTimeZoneKey() {
    final now = DateTime.now();
    return '${now.timeZoneName}:${now.timeZoneOffset.inMinutes}';
  }

  @override
  void build() {
    ref.listen(activeLocationControllerProvider, (prev, next) {
      if (prev?.location != next.location) {
        unawaited(_rescheduleSafely());
      }
    });
    ref.listen(prayerSettingsControllerProvider, (prev, next) {
      if (prev != next) {
        unawaited(_rescheduleSafely());
      }
    });
  }

  Future<void> onAppStarted() => _rescheduleSafely();

  Future<void> onAppResumed() async {
    final currentKey = _currentTimeZoneKey();
    if (currentKey != _lastTimeZoneKey) {
      _lastTimeZoneKey = currentKey;
      await _rescheduleSafely();
    } else {
      await ref.read(notificationPermissionsControllerProvider.notifier).refresh();
    }
  }

  /// Dipanggil saat zona waktu perangkat berubah (atau dari test simulasi zona waktu).
  Future<void> onTimezoneChanged({
    String? newTimeZoneKey,
    DateTime? nowUtc,
  }) async {
    _lastTimeZoneKey = newTimeZoneKey ?? _currentTimeZoneKey();
    await _rescheduleSafely(nowUtc: nowUtc);
  }

  /// Menjeda audio murottal yang sedang berjalan ketika notifikasi adzan aktif (Q-08).
  Future<void> onAdzanNotificationTriggered() async {
    await ref.read(audioPlayerControllerProvider.notifier).pauseForAdzan();
  }

  Future<void> _rescheduleSafely({DateTime? nowUtc}) async {
    try {
      await ref
          .read(prayerNotificationSettingsControllerProvider.notifier)
          .rescheduleNow(nowUtc: nowUtc);
      await ref
          .read(ramadhanReminderSettingsControllerProvider.notifier)
          .rescheduleNow(nowUtc: nowUtc);
    } catch (_) {
      // Jangan pernah crash aplikasi bila plugin platform belum tersedia.
    }
  }
}
