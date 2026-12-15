import 'package:adhan/adhan.dart';

/// Jenis madzhab perhitungan Ashar (S-06).
enum AsrMadhabOption {
  syafii,
  hanafi;

  Madhab toAdhanMadhab() =>
      this == hanafi ? Madhab.hanafi : Madhab.shafi;
}

/// 8 waktu pada tampilan jadwal sholat harian (S-02).
enum PrayerTimeSlot {
  imsak,
  subuh,
  terbit,
  dhuha,
  dzuhur,
  ashar,
  maghrib,
  isya;

  bool get isObligatory =>
      this == subuh ||
      this == dzuhur ||
      this == ashar ||
      this == maghrib ||
      this == isya;
}

/// Koreksi manual per waktu (-10..+10 menit) & madzhab Ashar (S-06).
class PrayerCalculationSettings {
  const PrayerCalculationSettings({
    this.madhab = AsrMadhabOption.syafii,
    this.subuhOffset = 0,
    this.terbitOffset = 0,
    this.dzuhurOffset = 0,
    this.asharOffset = 0,
    this.maghribOffset = 0,
    this.isyaOffset = 0,
    this.hijriDayOffset = 0,
  });

  static const int minMinuteOffset = -10;
  static const int maxMinuteOffset = 10;
  static const int minHijriOffset = -2;
  static const int maxHijriOffset = 2;

  static const PrayerCalculationSettings kemenagDefault =
      PrayerCalculationSettings();

  final AsrMadhabOption madhab;
  final int subuhOffset;
  final int terbitOffset;
  final int dzuhurOffset;
  final int asharOffset;
  final int maghribOffset;
  final int isyaOffset;
  final int hijriDayOffset;

  bool get hasManualPrayerAdjustments =>
      madhab != AsrMadhabOption.syafii ||
      subuhOffset != 0 ||
      terbitOffset != 0 ||
      dzuhurOffset != 0 ||
      asharOffset != 0 ||
      maghribOffset != 0 ||
      isyaOffset != 0;

  PrayerCalculationSettings copyWith({
    AsrMadhabOption? madhab,
    int? subuhOffset,
    int? terbitOffset,
    int? dzuhurOffset,
    int? asharOffset,
    int? maghribOffset,
    int? isyaOffset,
    int? hijriDayOffset,
  }) {
    int clampMin(int v) => v.clamp(minMinuteOffset, maxMinuteOffset);
    int clampHijri(int v) => v.clamp(minHijriOffset, maxHijriOffset);
    return PrayerCalculationSettings(
      madhab: madhab ?? this.madhab,
      subuhOffset: clampMin(subuhOffset ?? this.subuhOffset),
      terbitOffset: clampMin(terbitOffset ?? this.terbitOffset),
      dzuhurOffset: clampMin(dzuhurOffset ?? this.dzuhurOffset),
      asharOffset: clampMin(asharOffset ?? this.asharOffset),
      maghribOffset: clampMin(maghribOffset ?? this.maghribOffset),
      isyaOffset: clampMin(isyaOffset ?? this.isyaOffset),
      hijriDayOffset: clampHijri(hijriDayOffset ?? this.hijriDayOffset),
    );
  }

  PrayerCalculationSettings resetPrayerToKemenagDefault() {
    return PrayerCalculationSettings(hijriDayOffset: hijriDayOffset);
  }

  Map<String, dynamic> toJson() => {
        'madhab': madhab.name,
        'subuhOffset': subuhOffset,
        'terbitOffset': terbitOffset,
        'dzuhurOffset': dzuhurOffset,
        'asharOffset': asharOffset,
        'maghribOffset': maghribOffset,
        'isyaOffset': isyaOffset,
        'hijriDayOffset': hijriDayOffset,
      };

  factory PrayerCalculationSettings.fromJson(Map<String, dynamic> json) {
    final madhabRaw = json['madhab'] as String?;
    return const PrayerCalculationSettings().copyWith(
      madhab: madhabRaw == 'hanafi'
          ? AsrMadhabOption.hanafi
          : AsrMadhabOption.syafii,
      subuhOffset: (json['subuhOffset'] as num?)?.toInt() ?? 0,
      terbitOffset: (json['terbitOffset'] as num?)?.toInt() ?? 0,
      dzuhurOffset: (json['dzuhurOffset'] as num?)?.toInt() ?? 0,
      asharOffset: (json['asharOffset'] as num?)?.toInt() ?? 0,
      maghribOffset: (json['maghribOffset'] as num?)?.toInt() ?? 0,
      isyaOffset: (json['isyaOffset'] as num?)?.toInt() ?? 0,
      hijriDayOffset: (json['hijriDayOffset'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PrayerCalculationSettings &&
        other.madhab == madhab &&
        other.subuhOffset == subuhOffset &&
        other.terbitOffset == terbitOffset &&
        other.dzuhurOffset == dzuhurOffset &&
        other.asharOffset == asharOffset &&
        other.maghribOffset == maghribOffset &&
        other.isyaOffset == isyaOffset &&
        other.hijriDayOffset == hijriDayOffset;
  }

  @override
  int get hashCode => Object.hash(
        madhab,
        subuhOffset,
        terbitOffset,
        dzuhurOffset,
        asharOffset,
        maghribOffset,
        isyaOffset,
        hijriDayOffset,
      );
}

/// Jadwal 8 waktu sholat harian dalam jam dinding lokasi target (UTC-tagged
/// agar deterministik dan bebas pengaruh zona waktu host/emulator).
class DailyPrayerSchedule {
  const DailyPrayerSchedule({
    required this.year,
    required this.month,
    required this.day,
    required this.utcOffsetHours,
    required this.imsak,
    required this.subuh,
    required this.terbit,
    required this.dhuha,
    required this.dzuhur,
    required this.ashar,
    required this.maghrib,
    required this.isya,
  });

  final int year;
  final int month;
  final int day;
  final int utcOffsetHours;

  /// Semua [DateTime] di bawah merepresentasikan jam dinding lokal kota
  /// yang disimpan dengan komponen UTC (year/month/day/hour/minute).
  final DateTime imsak;
  final DateTime subuh;
  final DateTime terbit;
  final DateTime dhuha;
  final DateTime dzuhur;
  final DateTime ashar;
  final DateTime maghrib;
  final DateTime isya;

  DateTime timeFor(PrayerTimeSlot slot) => switch (slot) {
        PrayerTimeSlot.imsak => imsak,
        PrayerTimeSlot.subuh => subuh,
        PrayerTimeSlot.terbit => terbit,
        PrayerTimeSlot.dhuha => dhuha,
        PrayerTimeSlot.dzuhur => dzuhur,
        PrayerTimeSlot.ashar => ashar,
        PrayerTimeSlot.maghrib => maghrib,
        PrayerTimeSlot.isya => isya,
      };

  static String formatHHmm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class NextPrayerInfo {
  const NextPrayerInfo({
    required this.slot,
    required this.scheduledWallTime,
    required this.remaining,
    required this.isTomorrow,
  });

  final PrayerTimeSlot slot;
  final DateTime scheduledWallTime;
  final Duration remaining;
  final bool isTomorrow;
}

/// Kalkulator jadwal sholat offline standar Kemenag RI (pure Dart).
///
/// Parameter sesuai PRD:
/// - Subuh: -20°, Isya: -18°
/// - Ashar: Syafi'i (bawaan) / Hanafi
/// - Ihtiyath: +2 menit (Subuh, Dzuhur, Ashar, Maghrib, Isya), Terbit -2 menit
/// - Pembulatan detik ke menit berikutnya
/// - Imsak = Subuh - 10 menit, Dhuha = Terbit + 15 menit
abstract final class KemenagPrayerCalculator {
  static const double kemenagFajrAngle = 20.0;
  static const double kemenagIshaAngle = 18.0;
  static const int ihtiyathPrayerMinutes = 2;
  static const int ihtiyathSunriseMinutes = -2;
  static const int imsakBeforeSubuhMinutes = 10;
  static const int dhuhaAfterTerbitMinutes = 15;

  static DailyPrayerSchedule calculateDay({
    required double latitude,
    required double longitude,
    required int year,
    required int month,
    required int day,
    required int utcOffsetHours,
    PrayerCalculationSettings settings = PrayerCalculationSettings.kemenagDefault,
  }) {
    final coordinates = Coordinates(latitude, longitude);
    final params = CalculationMethod.other.getParameters()
      ..fajrAngle = kemenagFajrAngle
      ..ishaAngle = kemenagIshaAngle
      ..madhab = settings.madhab.toAdhanMadhab();

    final dateComponents = DateComponents(year, month, day);
    final raw = PrayerTimes(
      coordinates,
      dateComponents,
      params,
      utcOffset: Duration(hours: utcOffsetHours),
    );

    DateTime adjust(DateTime rawTime, int ihtiyathMin, int manualMin) {
      // `adhan` dengan parameter `utcOffset` sudah mengembalikan jam dinding
      // kota (bertanda UTC); cukup bulatkan detik ke menit berikutnya.
      final rounded = _ceilToNextMinute(rawTime);
      return rounded.add(Duration(minutes: ihtiyathMin + manualMin));
    }

    final subuh = adjust(raw.fajr, ihtiyathPrayerMinutes, settings.subuhOffset);
    final terbit =
        adjust(raw.sunrise, ihtiyathSunriseMinutes, settings.terbitOffset);
    final dzuhur =
        adjust(raw.dhuhr, ihtiyathPrayerMinutes, settings.dzuhurOffset);
    final ashar = adjust(raw.asr, ihtiyathPrayerMinutes, settings.asharOffset);
    final maghrib =
        adjust(raw.maghrib, ihtiyathPrayerMinutes, settings.maghribOffset);
    final isya = adjust(raw.isha, ihtiyathPrayerMinutes, settings.isyaOffset);

    final imsak = subuh.subtract(const Duration(minutes: imsakBeforeSubuhMinutes));
    final dhuha = terbit.add(const Duration(minutes: dhuhaAfterTerbitMinutes));

    return DailyPrayerSchedule(
      year: year,
      month: month,
      day: day,
      utcOffsetHours: utcOffsetHours,
      imsak: imsak,
      subuh: subuh,
      terbit: terbit,
      dhuha: dhuha,
      dzuhur: dzuhur,
      ashar: ashar,
      maghrib: maghrib,
      isya: isya,
    );
  }

  /// Menghitung seluruh jadwal harian dalam satu bulan kalender (S-03).
  static List<DailyPrayerSchedule> calculateMonth({
    required double latitude,
    required double longitude,
    required int year,
    required int month,
    required int utcOffsetHours,
    PrayerCalculationSettings settings = PrayerCalculationSettings.kemenagDefault,
  }) {
    final daysInMonth = DateTime.utc(year, month + 1, 0).day;
    return [
      for (var d = 1; d <= daysInMonth; d++)
        calculateDay(
          latitude: latitude,
          longitude: longitude,
          year: year,
          month: month,
          day: d,
          utcOffsetHours: utcOffsetHours,
          settings: settings,
        ),
    ];
  }

  /// Menentukan waktu sholat fardhu berikutnya & sisa waktunya dari [nowUtc].
  static NextPrayerInfo findNextPrayer({
    required DateTime nowUtc,
    required DailyPrayerSchedule today,
    required DailyPrayerSchedule tomorrow,
  }) {
    final nowWall = nowUtc.toUtc().add(Duration(hours: today.utcOffsetHours));
    const slots = [
      PrayerTimeSlot.subuh,
      PrayerTimeSlot.dzuhur,
      PrayerTimeSlot.ashar,
      PrayerTimeSlot.maghrib,
      PrayerTimeSlot.isya,
    ];

    for (final slot in slots) {
      final target = today.timeFor(slot);
      if (target.isAfter(nowWall)) {
        return NextPrayerInfo(
          slot: slot,
          scheduledWallTime: target,
          remaining: target.difference(nowWall),
          isTomorrow: false,
        );
      }
    }

    final tomorrowSubuh = tomorrow.subuh;
    return NextPrayerInfo(
      slot: PrayerTimeSlot.subuh,
      scheduledWallTime: tomorrowSubuh,
      remaining: tomorrowSubuh.difference(nowWall),
      isTomorrow: true,
    );
  }

  /// Mengubah instant [nowUtc] menjadi jam dinding kota (UTC-tagged DateTime).
  static DateTime wallClockNow(DateTime nowUtc, int utcOffsetHours) {
    return nowUtc.toUtc().add(Duration(hours: utcOffsetHours));
  }

  static DateTime _ceilToNextMinute(DateTime wall) {
    final base = DateTime.utc(wall.year, wall.month, wall.day, wall.hour, wall.minute);
    if (wall.second > 0 || wall.millisecond > 0 || wall.microsecond > 0) {
      return base.add(const Duration(minutes: 1));
    }
    return base;
  }
}
