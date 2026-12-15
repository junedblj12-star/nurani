import 'package:nurani/core/location/city_model.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';

/// ID channel Android terpisah per jenis suara (channel Android tidak bisa
/// mengubah suara setelah dibuat — PRD bagian Arsitektur Notifikasi).
abstract final class PrayerNotificationChannels {
  static const String silent = 'nurani_prayer_silent_v1';
  static const String defaultSound = 'nurani_prayer_default_v1';
  static const String adzan = 'nurani_prayer_adzan_v1';
  static const String adzanSubuh = 'nurani_prayer_adzan_subuh_v1';

  static const String stopActionId = 'stop_adzan';

  /// Diubah ke `true` setelah pemilik proyek menempatkan rekaman berlisensi
  /// jelas di `android/app/src/main/res/raw/adzan.ogg` dan `adzan_subuh.ogg`.
  static const bool hasBundledAdzanRawAudio = false;
}

/// Pilihan notifikasi per waktu sholat fardhu (S-04).
enum PrayerNotificationMode {
  off,
  silent,
  defaultSound,
  adzan;

  bool get isEnabled => this != off;
}

/// Daftar pengingat menit sebelum waktu sholat yang didukung (S-04).
const List<int> kSupportedLeadMinutes = [0, 5, 10, 15];

/// Rentang ID notifikasi terjadwal 7 hari (maks. 7 × 5 = 35 notifikasi).
const int kPrayerNotificationIdBase = 100;
const int kPrayerNotificationDaysAhead = 7;
const int kTestNotificationId = 999;

/// Pengaturan pengingat & adzan per waktu sholat fardhu.
class PrayerNotificationSettings {
  const PrayerNotificationSettings({
    this.subuh = PrayerNotificationMode.off,
    this.dzuhur = PrayerNotificationMode.off,
    this.ashar = PrayerNotificationMode.off,
    this.maghrib = PrayerNotificationMode.off,
    this.isya = PrayerNotificationMode.off,
    this.leadMinutes = 0,
  });

  final PrayerNotificationMode subuh;
  final PrayerNotificationMode dzuhur;
  final PrayerNotificationMode ashar;
  final PrayerNotificationMode maghrib;
  final PrayerNotificationMode isya;
  final int leadMinutes;

  static const List<PrayerTimeSlot> obligatorySlots = [
    PrayerTimeSlot.subuh,
    PrayerTimeSlot.dzuhur,
    PrayerTimeSlot.ashar,
    PrayerTimeSlot.maghrib,
    PrayerTimeSlot.isya,
  ];

  bool get hasAnyEnabled =>
      subuh.isEnabled ||
      dzuhur.isEnabled ||
      ashar.isEnabled ||
      maghrib.isEnabled ||
      isya.isEnabled;

  PrayerNotificationMode modeFor(PrayerTimeSlot slot) => switch (slot) {
        PrayerTimeSlot.subuh => subuh,
        PrayerTimeSlot.dzuhur => dzuhur,
        PrayerTimeSlot.ashar => ashar,
        PrayerTimeSlot.maghrib => maghrib,
        PrayerTimeSlot.isya => isya,
        _ => PrayerNotificationMode.off,
      };

  PrayerNotificationSettings withSlotMode(
    PrayerTimeSlot slot,
    PrayerNotificationMode mode,
  ) {
    return switch (slot) {
      PrayerTimeSlot.subuh => copyWith(subuh: mode),
      PrayerTimeSlot.dzuhur => copyWith(dzuhur: mode),
      PrayerTimeSlot.ashar => copyWith(ashar: mode),
      PrayerTimeSlot.maghrib => copyWith(maghrib: mode),
      PrayerTimeSlot.isya => copyWith(isya: mode),
      _ => this,
    };
  }

  PrayerNotificationSettings copyWith({
    PrayerNotificationMode? subuh,
    PrayerNotificationMode? dzuhur,
    PrayerNotificationMode? ashar,
    PrayerNotificationMode? maghrib,
    PrayerNotificationMode? isya,
    int? leadMinutes,
  }) {
    final validLead = (leadMinutes != null &&
            kSupportedLeadMinutes.contains(leadMinutes))
        ? leadMinutes
        : this.leadMinutes;
    return PrayerNotificationSettings(
      subuh: subuh ?? this.subuh,
      dzuhur: dzuhur ?? this.dzuhur,
      ashar: ashar ?? this.ashar,
      maghrib: maghrib ?? this.maghrib,
      isya: isya ?? this.isya,
      leadMinutes: validLead,
    );
  }

  Map<String, dynamic> toJson() => {
        'subuh': subuh.name,
        'dzuhur': dzuhur.name,
        'ashar': ashar.name,
        'maghrib': maghrib.name,
        'isya': isya.name,
        'leadMinutes': leadMinutes,
      };

  factory PrayerNotificationSettings.fromJson(Map<String, dynamic> json) {
    PrayerNotificationMode parseMode(Object? raw) {
      return PrayerNotificationMode.values.firstWhere(
        (m) => m.name == raw,
        orElse: () => PrayerNotificationMode.off,
      );
    }

    final rawLead = (json['leadMinutes'] as num?)?.toInt() ?? 0;
    return PrayerNotificationSettings(
      subuh: parseMode(json['subuh']),
      dzuhur: parseMode(json['dzuhur']),
      ashar: parseMode(json['ashar']),
      maghrib: parseMode(json['maghrib']),
      isya: parseMode(json['isya']),
      leadMinutes: kSupportedLeadMinutes.contains(rawLead) ? rawLead : 0,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PrayerNotificationSettings &&
        other.subuh == subuh &&
        other.dzuhur == dzuhur &&
        other.ashar == ashar &&
        other.maghrib == maghrib &&
        other.isya == isya &&
        other.leadMinutes == leadMinutes;
  }

  @override
  int get hashCode => Object.hash(subuh, dzuhur, ashar, maghrib, isya, leadMinutes);
}

/// Representasi satu jadwal notifikasi yang siap didaftarkan ke OS Android.
class ScheduledPrayerNotification {
  const ScheduledPrayerNotification({
    required this.id,
    required this.slot,
    required this.mode,
    required this.channelId,
    required this.scheduledUtc,
    required this.prayerWallTime,
    required this.leadMinutes,
    required this.title,
    required this.body,
    this.isTest = false,
  });

  final int id;
  final PrayerTimeSlot slot;
  final PrayerNotificationMode mode;
  final String channelId;
  final DateTime scheduledUtc;
  final DateTime prayerWallTime;
  final int leadMinutes;
  final String title;
  final String body;
  final bool isTest;
}

/// Perencana jadwal notifikasi 7 hari ke depan (pure Dart, deterministik).
abstract final class PrayerNotificationPlanner {
  static String channelIdFor(
    PrayerTimeSlot slot,
    PrayerNotificationMode mode,
  ) {
    return switch (mode) {
      PrayerNotificationMode.silent => PrayerNotificationChannels.silent,
      PrayerNotificationMode.defaultSound =>
        PrayerNotificationChannels.defaultSound,
      PrayerNotificationMode.adzan => slot == PrayerTimeSlot.subuh
          ? PrayerNotificationChannels.adzanSubuh
          : PrayerNotificationChannels.adzan,
      PrayerNotificationMode.off => PrayerNotificationChannels.silent,
    };
  }

  static String slotDisplayNameId(PrayerTimeSlot slot) => switch (slot) {
        PrayerTimeSlot.imsak => 'Imsak',
        PrayerTimeSlot.subuh => 'Subuh',
        PrayerTimeSlot.terbit => 'Terbit',
        PrayerTimeSlot.dhuha => 'Dhuha',
        PrayerTimeSlot.dzuhur => 'Dzuhur',
        PrayerTimeSlot.ashar => 'Ashar',
        PrayerTimeSlot.maghrib => 'Maghrib',
        PrayerTimeSlot.isya => 'Isya',
      };

  static List<ScheduledPrayerNotification> planNext7Days({
    required DateTime nowUtc,
    required SavedLocation location,
    required PrayerCalculationSettings calcSettings,
    required PrayerNotificationSettings notifSettings,
    int daysAhead = kPrayerNotificationDaysAhead,
  }) {
    if (!notifSettings.hasAnyEnabled) return const [];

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

      for (var slotIdx = 0;
          slotIdx < PrayerNotificationSettings.obligatorySlots.length;
          slotIdx++) {
        final slot = PrayerNotificationSettings.obligatorySlots[slotIdx];
        final mode = notifSettings.modeFor(slot);
        if (!mode.isEnabled) continue;

        final wallPrayerTime = schedule.timeFor(slot);
        final prayerInstantUtc = wallPrayerTime.subtract(
          Duration(hours: location.utcOffsetHours),
        );
        final triggerUtc = prayerInstantUtc.subtract(
          Duration(minutes: notifSettings.leadMinutes),
        );

        if (!triggerUtc.isAfter(nowUtc)) continue;

        final prayerName = slotDisplayNameId(slot);
        final timeText = DailyPrayerSchedule.formatHHmm(wallPrayerTime);
        final title = notifSettings.leadMinutes == 0
            ? 'Waktu $prayerName'
            : '$prayerName dalam ${notifSettings.leadMinutes} menit';
        final body = notifSettings.leadMinutes == 0
            ? 'Masuk waktu $prayerName ($timeText ${location.tzLabel}) · ${location.name}'
            : 'Waktu $prayerName pukul $timeText ${location.tzLabel} · ${location.name}';

        planned.add(
          ScheduledPrayerNotification(
            id: kPrayerNotificationIdBase + (dayOffset * 10) + slotIdx,
            slot: slot,
            mode: mode,
            channelId: channelIdFor(slot, mode),
            scheduledUtc: triggerUtc,
            prayerWallTime: wallPrayerTime,
            leadMinutes: notifSettings.leadMinutes,
            title: title,
            body: body,
          ),
        );
      }
    }

    planned.sort((a, b) => a.scheduledUtc.compareTo(b.scheduledUtc));
    return planned;
  }

  /// Membuat jadwal "Tes notifikasi" 10 detik dari sekarang (S-04).
  static ScheduledPrayerNotification planTestNotification({
    required DateTime nowUtc,
    PrayerNotificationMode mode = PrayerNotificationMode.defaultSound,
    Duration delay = const Duration(seconds: 10),
  }) {
    final targetUtc = nowUtc.toUtc().add(delay);
    final effectiveMode =
        mode.isEnabled ? mode : PrayerNotificationMode.defaultSound;
    return ScheduledPrayerNotification(
      id: kTestNotificationId,
      slot: PrayerTimeSlot.dzuhur,
      mode: effectiveMode,
      channelId: channelIdFor(PrayerTimeSlot.dzuhur, effectiveMode),
      scheduledUtc: targetUtc,
      prayerWallTime: targetUtc,
      leadMinutes: 0,
      title: 'Tes pengingat sholat Nurani',
      body: 'Pengingat bekerja dengan baik. Tekan Stop untuk menghentikan.',
      isTest: true,
    );
  }
}
