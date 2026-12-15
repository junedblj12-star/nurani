import 'package:nurani/core/notifications/notification_providers.dart';
import 'package:nurani/core/notifications/prayer_notification_service.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';
import 'package:nurani/features/ramadhan/data/ramadhan_doa_repository.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_calculator.dart';
import 'package:nurani/features/ramadhan/domain/ramadhan_models.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ramadhan_providers.g.dart';

@Riverpod(keepAlive: true)
RamadhanDoaRepository ramadhanDoaRepository(Ref ref) => RamadhanDoaRepository();

@Riverpod(keepAlive: true)
Future<RamadhanDoaDataset> ramadhanDoaDataset(Ref ref) {
  return ref.watch(ramadhanDoaRepositoryProvider).loadDataset();
}

@Riverpod(keepAlive: true)
class RamadhanReminderSettingsController
    extends _$RamadhanReminderSettingsController {
  @override
  RamadhanReminderSettings build() {
    final repo = ref.watch(preferencesRepositoryProvider);
    return repo?.loadRamadhanReminderSettings() ??
        const RamadhanReminderSettings();
  }

  Future<RescheduleSummary> _saveAndReschedule(
    RamadhanReminderSettings next,
  ) async {
    state = next;
    await ref
        .read(preferencesRepositoryProvider)
        ?.saveRamadhanReminderSettings(next);
    return rescheduleNow();
  }

  Future<RescheduleSummary> setSahurEnabled(bool enabled) {
    return _saveAndReschedule(state.copyWith(sahurEnabled: enabled));
  }

  Future<RescheduleSummary> setSahurMinutesBeforeImsak(int minutes) {
    return _saveAndReschedule(
      state.copyWith(sahurMinutesBeforeImsak: minutes),
    );
  }

  Future<RescheduleSummary> setIftarEnabled(bool enabled) {
    return _saveAndReschedule(state.copyWith(iftarEnabled: enabled));
  }

  Future<RescheduleSummary> setIftarMinutesBeforeMaghrib(int minutes) {
    return _saveAndReschedule(
      state.copyWith(iftarMinutesBeforeMaghrib: minutes),
    );
  }

  Future<RescheduleSummary> rescheduleNow({DateTime? nowUtc}) async {
    final service = ref.read(prayerNotificationServiceProvider);
    final location = ref.read(activeLocationControllerProvider).location;
    final calcSettings = ref.read(prayerSettingsControllerProvider);
    return service.rescheduleRamadhanNext7Days(
      nowUtc: nowUtc ?? DateTime.now().toUtc(),
      location: location,
      calcSettings: calcSettings,
      ramadhanSettings: state,
    );
  }
}

@riverpod
RamadhanStatusSummary ramadhanStatusSummary(Ref ref) {
  final summary = ref.watch(todayPrayerSummaryProvider);
  final nowUtc = ref.watch(prayerClockProvider);
  final loc = summary.location;

  return RamadhanCalculator.buildStatusSummary(
    nowUtc: nowUtc,
    latitude: loc.latitude,
    longitude: loc.longitude,
    utcOffsetHours: loc.utcOffsetHours,
    settings: summary.settings,
  );
}

@riverpod
List<ImsakiyahDayEntry> ramadhanImsakiyah30Days(Ref ref) {
  final summary = ref.watch(todayPrayerSummaryProvider);
  final ramadhan = ref.watch(ramadhanStatusSummaryProvider);
  final loc = summary.location;

  return RamadhanCalculator.calculateImsakiyah30Days(
    ramadhanStartGregorian: ramadhan.ramadhanStartGregorian,
    wallToday: summary.wallNow,
    latitude: loc.latitude,
    longitude: loc.longitude,
    utcOffsetHours: loc.utcOffsetHours,
    settings: summary.settings,
  );
}
