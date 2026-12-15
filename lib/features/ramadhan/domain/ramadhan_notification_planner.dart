import 'package:nurani/core/location/city_model.dart';
import 'package:nurani/core/notifications/notification_models.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_models.dart';

/// Perencana notifikasi Pengingat Sahur & Berbuka 7 hari ke depan (pure Dart).
/// Memakai ID `200..269` agar tidak bertabrakan dengan jadwal sholat (`100..169`).
abstract final class RamadhanNotificationPlanner {
  static List<ScheduledPrayerNotification> planNext7Days({
    required DateTime nowUtc,
    required SavedLocation location,
    required PrayerCalculationSettings calcSettings,
    required RamadhanReminderSettings ramadhanSettings,
    int daysAhead = kPrayerNotificationDaysAhead,
  }) {
    if (!ramadhanSettings.hasAnyEnabled) return const [];

    final wallNow = KemenagPrayerCalculator.wallClockNow(
      nowUtc,
      location.utcOffsetHours,
    );
    final planned = <ScheduledPrayerNotification>[];

    for (var dayOffset = 0; dayOffset < daysAhead; dayOffset++) {
      final date = DateTime.utc(wallNow.year, wallNow.month, wallNow.day)
          .add(Duration(days: dayOffset));
      final schedule = KemenagPrayerCalculator.calculateDay(
        latitude: location.latitude,
        longitude: location.longitude,
        year: date.year,
        month: date.month,
        day: date.day,
        utcOffsetHours: location.utcOffsetHours,
        settings: calcSettings,
      );

      if (ramadhanSettings.sahurEnabled) {
        final imsakUtc = schedule.imsak
            .subtract(Duration(hours: location.utcOffsetHours));
        final triggerUtc = imsakUtc.subtract(
          Duration(minutes: ramadhanSettings.sahurMinutesBeforeImsak),
        );
        if (triggerUtc.isAfter(nowUtc)) {
          final imsakText = DailyPrayerSchedule.formatHHmm(schedule.imsak);
          planned.add(
            ScheduledPrayerNotification(
              id: kRamadhanNotificationIdBase + (dayOffset * 10),
              slot: PrayerTimeSlot.imsak,
              mode: PrayerNotificationMode.defaultSound,
              channelId: PrayerNotificationChannels.defaultSound,
              scheduledUtc: triggerUtc,
              prayerWallTime: schedule.imsak,
              leadMinutes: ramadhanSettings.sahurMinutesBeforeImsak,
              title: 'Pengingat Sahur',
              body:
                  'Imsak pukul $imsakText ${location.tzLabel} (${ramadhanSettings.sahurMinutesBeforeImsak} menit lagi) · ${location.name}',
            ),
          );
        }
      }

      if (ramadhanSettings.iftarEnabled) {
        final maghribUtc = schedule.maghrib
            .subtract(Duration(hours: location.utcOffsetHours));
        final triggerUtc = maghribUtc.subtract(
          Duration(minutes: ramadhanSettings.iftarMinutesBeforeMaghrib),
        );
        if (triggerUtc.isAfter(nowUtc)) {
          final maghribText = DailyPrayerSchedule.formatHHmm(schedule.maghrib);
          final lead = ramadhanSettings.iftarMinutesBeforeMaghrib;
          planned.add(
            ScheduledPrayerNotification(
              id: kRamadhanNotificationIdBase + (dayOffset * 10) + 1,
              slot: PrayerTimeSlot.maghrib,
              mode: PrayerNotificationMode.defaultSound,
              channelId: PrayerNotificationChannels.defaultSound,
              scheduledUtc: triggerUtc,
              prayerWallTime: schedule.maghrib,
              leadMinutes: lead,
              title: lead == 0
                  ? 'Waktunya Berbuka Puasa'
                  : 'Berbuka Puasa dalam $lead menit',
              body:
                  'Maghrib pukul $maghribText ${location.tzLabel} · ${location.name}',
            ),
          );
        }
      }
    }

    planned.sort((a, b) => a.scheduledUtc.compareTo(b.scheduledUtc));
    return planned;
  }
}
