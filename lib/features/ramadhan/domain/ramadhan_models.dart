import 'package:nurani/features/prayer/domain/prayer_calculator.dart';

const List<int> kSupportedSahurLeadMinutes = [15, 30, 45, 60];
const List<int> kSupportedIftarLeadMinutes = [0, 5, 10];

/// Rentang ID notifikasi Ramadhan 7 hari (200..269), terpisah dari sholat (100..169).
const int kRamadhanNotificationIdBase = 200;

class RamadhanReminderSettings {
  const RamadhanReminderSettings({
    this.sahurEnabled = false,
    this.sahurMinutesBeforeImsak = 30,
    this.iftarEnabled = false,
    this.iftarMinutesBeforeMaghrib = 0,
  });

  final bool sahurEnabled;
  final int sahurMinutesBeforeImsak;
  final bool iftarEnabled;
  final int iftarMinutesBeforeMaghrib;

  bool get hasAnyEnabled => sahurEnabled || iftarEnabled;

  RamadhanReminderSettings copyWith({
    bool? sahurEnabled,
    int? sahurMinutesBeforeImsak,
    bool? iftarEnabled,
    int? iftarMinutesBeforeMaghrib,
  }) {
    final validSahur = (sahurMinutesBeforeImsak != null &&
            kSupportedSahurLeadMinutes.contains(sahurMinutesBeforeImsak))
        ? sahurMinutesBeforeImsak
        : this.sahurMinutesBeforeImsak;
    final validIftar = (iftarMinutesBeforeMaghrib != null &&
            kSupportedIftarLeadMinutes.contains(iftarMinutesBeforeMaghrib))
        ? iftarMinutesBeforeMaghrib
        : this.iftarMinutesBeforeMaghrib;

    return RamadhanReminderSettings(
      sahurEnabled: sahurEnabled ?? this.sahurEnabled,
      sahurMinutesBeforeImsak: validSahur,
      iftarEnabled: iftarEnabled ?? this.iftarEnabled,
      iftarMinutesBeforeMaghrib: validIftar,
    );
  }

  Map<String, dynamic> toJson() => {
        'sahurEnabled': sahurEnabled,
        'sahurMinutesBeforeImsak': sahurMinutesBeforeImsak,
        'iftarEnabled': iftarEnabled,
        'iftarMinutesBeforeMaghrib': iftarMinutesBeforeMaghrib,
      };

  factory RamadhanReminderSettings.fromJson(Map<String, dynamic> json) {
    final rawSahur = (json['sahurMinutesBeforeImsak'] as num?)?.toInt() ?? 30;
    final rawIftar = (json['iftarMinutesBeforeMaghrib'] as num?)?.toInt() ?? 0;
    return RamadhanReminderSettings(
      sahurEnabled: (json['sahurEnabled'] as bool?) ?? false,
      sahurMinutesBeforeImsak:
          kSupportedSahurLeadMinutes.contains(rawSahur) ? rawSahur : 30,
      iftarEnabled: (json['iftarEnabled'] as bool?) ?? false,
      iftarMinutesBeforeMaghrib:
          kSupportedIftarLeadMinutes.contains(rawIftar) ? rawIftar : 0,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RamadhanReminderSettings &&
        other.sahurEnabled == sahurEnabled &&
        other.sahurMinutesBeforeImsak == sahurMinutesBeforeImsak &&
        other.iftarEnabled == iftarEnabled &&
        other.iftarMinutesBeforeMaghrib == iftarMinutesBeforeMaghrib;
  }

  @override
  int get hashCode => Object.hash(
        sahurEnabled,
        sahurMinutesBeforeImsak,
        iftarEnabled,
        iftarMinutesBeforeMaghrib,
      );
}

enum RamadhanFastingPhase {
  /// Sebelum Imsak hari ini -> hitung mundur menuju Imsak.
  beforeImsak,

  /// Antara Imsak dan Maghrib -> hitung mundur menuju Buka Puasa (Maghrib).
  fastingUntilMaghrib,

  /// Setelah Maghrib -> hitung mundur menuju Imsak esok hari.
  afterMaghrib,
}

class RamadhanStatusSummary {
  const RamadhanStatusSummary({
    required this.targetHijriYear,
    required this.isCurrentlyRamadhan,
    required this.daysUntilRamadhan,
    required this.ramadhanStartGregorian,
    required this.phase,
    required this.nextMilestoneTime,
    required this.nextMilestoneRemaining,
    required this.todaySchedule,
    this.currentRamadhanDay,
  });

  final int targetHijriYear;
  final bool isCurrentlyRamadhan;
  final int? currentRamadhanDay;
  final int daysUntilRamadhan;
  final DateTime ramadhanStartGregorian;
  final RamadhanFastingPhase phase;
  final DateTime nextMilestoneTime;
  final Duration nextMilestoneRemaining;
  final DailyPrayerSchedule todaySchedule;
}

class ImsakiyahDayEntry {
  const ImsakiyahDayEntry({
    required this.ramadhanDay,
    required this.gregorianDate,
    required this.schedule,
    required this.isToday,
  });

  final int ramadhanDay;
  final DateTime gregorianDate;
  final DailyPrayerSchedule schedule;
  final bool isToday;
}

class RamadhanDoaEntry {
  const RamadhanDoaEntry({
    required this.id,
    required this.title,
    required this.arabic,
    required this.latin,
    required this.translationId,
    required this.source,
    required this.reviewedBy,
  });

  final String id;
  final String title;
  final String arabic;
  final String latin;
  final String translationId;
  final String source;
  final String reviewedBy;
}

class RamadhanDoaDataset {
  const RamadhanDoaDataset({
    required this.status,
    required this.items,
  });

  final String status;
  final List<RamadhanDoaEntry> items;

  bool get isEmpty => items.isEmpty;
}
