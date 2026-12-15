import 'package:hijri/hijri_calendar.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_models.dart';

/// Kalkulator jadwal Imsakiyah 30 hari & hitung mundur Imsak/Buka Puasa (pure Dart).
abstract final class RamadhanCalculator {
  static const int ramadhanMonthNumber = 9;
  static const int totalImsakiyahDays = 30;

  /// Menentukan tahun Hijriah Ramadhan target (yang sedang berjalan atau
  /// terdekat berikutnya) beserta tanggal Masehi 1 Ramadhan.
  static ({
    int hijriYear,
    bool isCurrentlyRamadhan,
    int? currentRamadhanDay,
    DateTime startGregorian,
    int daysUntilRamadhan,
  }) resolveTargetRamadhan({
    required DateTime wallDate,
    int hijriDayOffset = 0,
  }) {
    final clampedOffset = hijriDayOffset.clamp(-2, 2);
    final wallDay = DateTime.utc(wallDate.year, wallDate.month, wallDate.day);
    final adjustedForHijri = DateTime(wallDay.year, wallDay.month, wallDay.day)
        .add(Duration(days: clampedOffset));
    final hijriNow = HijriCalendar.fromDate(adjustedForHijri);

    if (hijriNow.hMonth == ramadhanMonthNumber) {
      final startGreg = wallDay.subtract(Duration(days: hijriNow.hDay - 1));
      return (
        hijriYear: hijriNow.hYear,
        isCurrentlyRamadhan: true,
        currentRamadhanDay: hijriNow.hDay,
        startGregorian: startGreg,
        daysUntilRamadhan: 0,
      );
    }

    final targetYear = hijriNow.hMonth < ramadhanMonthNumber
        ? hijriNow.hYear
        : hijriNow.hYear + 1;

    final rawStart = HijriCalendar().hijriToGregorian(
      targetYear,
      ramadhanMonthNumber,
      1,
    );
    final startGreg = DateTime.utc(rawStart.year, rawStart.month, rawStart.day)
        .subtract(Duration(days: clampedOffset));
    final diffDays = startGreg.difference(wallDay).inDays;

    return (
      hijriYear: targetYear,
      isCurrentlyRamadhan: false,
      currentRamadhanDay: null,
      startGregorian: startGreg,
      daysUntilRamadhan: diffDays < 0 ? 0 : diffDays,
    );
  }

  /// Menghitung ringkasan status Ramadhan & hitung mundur Imsak / Buka Puasa (Maghrib).
  static RamadhanStatusSummary buildStatusSummary({
    required DateTime nowUtc,
    required double latitude,
    required double longitude,
    required int utcOffsetHours,
    PrayerCalculationSettings settings = PrayerCalculationSettings.kemenagDefault,
  }) {
    final wallNow = KemenagPrayerCalculator.wallClockNow(nowUtc, utcOffsetHours);
    final tomorrowWall = wallNow.add(const Duration(days: 1));

    final todaySchedule = KemenagPrayerCalculator.calculateDay(
      latitude: latitude,
      longitude: longitude,
      year: wallNow.year,
      month: wallNow.month,
      day: wallNow.day,
      utcOffsetHours: utcOffsetHours,
      settings: settings,
    );
    final tomorrowSchedule = KemenagPrayerCalculator.calculateDay(
      latitude: latitude,
      longitude: longitude,
      year: tomorrowWall.year,
      month: tomorrowWall.month,
      day: tomorrowWall.day,
      utcOffsetHours: utcOffsetHours,
      settings: settings,
    );

    final resolved = resolveTargetRamadhan(
      wallDate: wallNow,
      hijriDayOffset: settings.hijriDayOffset,
    );

    final RamadhanFastingPhase phase;
    final DateTime nextTime;
    if (wallNow.isBefore(todaySchedule.imsak)) {
      phase = RamadhanFastingPhase.beforeImsak;
      nextTime = todaySchedule.imsak;
    } else if (wallNow.isBefore(todaySchedule.maghrib)) {
      phase = RamadhanFastingPhase.fastingUntilMaghrib;
      nextTime = todaySchedule.maghrib;
    } else {
      phase = RamadhanFastingPhase.afterMaghrib;
      nextTime = tomorrowSchedule.imsak;
    }

    return RamadhanStatusSummary(
      targetHijriYear: resolved.hijriYear,
      isCurrentlyRamadhan: resolved.isCurrentlyRamadhan,
      currentRamadhanDay: resolved.currentRamadhanDay,
      daysUntilRamadhan: resolved.daysUntilRamadhan,
      ramadhanStartGregorian: resolved.startGregorian,
      phase: phase,
      nextMilestoneTime: nextTime,
      nextMilestoneRemaining: nextTime.difference(wallNow),
      todaySchedule: todaySchedule,
    );
  }

  /// Menghitung jadwal Imsakiyah lengkap 1–30 Ramadhan untuk lokasi aktif.
  static List<ImsakiyahDayEntry> calculateImsakiyah30Days({
    required DateTime ramadhanStartGregorian,
    required DateTime wallToday,
    required double latitude,
    required double longitude,
    required int utcOffsetHours,
    PrayerCalculationSettings settings = PrayerCalculationSettings.kemenagDefault,
  }) {
    final todayDateOnly =
        DateTime.utc(wallToday.year, wallToday.month, wallToday.day);
    final startDateOnly = DateTime.utc(
      ramadhanStartGregorian.year,
      ramadhanStartGregorian.month,
      ramadhanStartGregorian.day,
    );

    return [
      for (var day = 1; day <= totalImsakiyahDays; day++)
        () {
          final greg = startDateOnly.add(Duration(days: day - 1));
          final schedule = KemenagPrayerCalculator.calculateDay(
            latitude: latitude,
            longitude: longitude,
            year: greg.year,
            month: greg.month,
            day: greg.day,
            utcOffsetHours: utcOffsetHours,
            settings: settings,
          );
          return ImsakiyahDayEntry(
            ramadhanDay: day,
            gregorianDate: greg,
            schedule: schedule,
            isToday: greg == todayDateOnly,
          );
        }(),
    ];
  }
}
