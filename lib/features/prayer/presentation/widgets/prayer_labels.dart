import 'package:nurani/app/l10n.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';

String prayerSlotLabel(AppLocalizations l10n, PrayerTimeSlot slot) {
  return switch (slot) {
    PrayerTimeSlot.imsak => l10n.prayerImsak,
    PrayerTimeSlot.subuh => l10n.prayerSubuh,
    PrayerTimeSlot.terbit => l10n.prayerTerbit,
    PrayerTimeSlot.dhuha => l10n.prayerDhuha,
    PrayerTimeSlot.dzuhur => l10n.prayerDzuhur,
    PrayerTimeSlot.ashar => l10n.prayerAshar,
    PrayerTimeSlot.maghrib => l10n.prayerMaghrib,
    PrayerTimeSlot.isya => l10n.prayerIsya,
  };
}

String formatPrayerCountdown(AppLocalizations l10n, Duration remaining) {
  final totalMinutes = remaining.inMinutes;
  if (totalMinutes <= 0) {
    return l10n.countdownLessThanMinute;
  }
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) {
    return l10n.countdownMinutesOnly(minutes);
  }
  return l10n.countdownHoursMinutes(hours, minutes);
}

String formatSignedOffset(int value) {
  if (value > 0) return '+$value';
  return '$value';
}
