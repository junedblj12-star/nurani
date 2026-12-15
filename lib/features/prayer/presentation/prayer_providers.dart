import 'dart:async';

import 'package:nurani/core/location/city_model.dart';
import 'package:nurani/core/location/city_repository.dart';
import 'package:nurani/core/location/location_service.dart';
import 'package:nurani/features/prayer/domain/prayer_calculator.dart';
import 'package:nurani/features/settings/presentation/preferences_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'prayer_providers.g.dart';

@Riverpod(keepAlive: true)
CityRepository cityRepository(Ref ref) => CityRepository();

@Riverpod(keepAlive: true)
LocationService locationService(Ref ref) {
  return LocationService(ref.watch(cityRepositoryProvider));
}

@Riverpod(keepAlive: true)
Future<List<IndonesianCity>> indonesianCities(Ref ref) {
  return ref.watch(cityRepositoryProvider).getAllCities();
}

/// Waktu UTC saat ini yang diperbarui tiap menit untuk hitung mundur Beranda (B-01).
/// Dapat di-override pada unit/widget test agar deterministik.
@riverpod
class PrayerClock extends _$PrayerClock {
  @override
  DateTime build() {
    final timer = Timer.periodic(const Duration(minutes: 1), (_) {
      state = DateTime.now().toUtc();
    });
    ref.onDispose(timer.cancel);
    return DateTime.now().toUtc();
  }
}

class ActiveLocationState {
  const ActiveLocationState({
    required this.location,
    required this.hasUserConfigured,
    this.isUpdating = false,
  });

  final SavedLocation location;
  final bool hasUserConfigured;
  final bool isUpdating;

  ActiveLocationState copyWith({
    SavedLocation? location,
    bool? hasUserConfigured,
    bool? isUpdating,
  }) {
    return ActiveLocationState(
      location: location ?? this.location,
      hasUserConfigured: hasUserConfigured ?? this.hasUserConfigured,
      isUpdating: isUpdating ?? this.isUpdating,
    );
  }
}

@Riverpod(keepAlive: true)
class ActiveLocationController extends _$ActiveLocationController {
  @override
  ActiveLocationState build() {
    final repo = ref.watch(preferencesRepositoryProvider);
    final saved = repo?.loadSavedLocation();
    final promptSeen = repo?.loadLocationPromptSeen() ?? false;
    return ActiveLocationState(
      location: saved ?? SavedLocation.defaultJakarta,
      hasUserConfigured: saved != null || promptSeen,
    );
  }

  Future<void> selectCity(IndonesianCity city) async {
    final saved = SavedLocation.fromCity(city);
    state = ActiveLocationState(
      location: saved,
      hasUserConfigured: true,
    );
    await ref.read(preferencesRepositoryProvider)?.saveLocation(saved);
  }

  Future<void> markPromptDismissed() async {
    state = state.copyWith(hasUserConfigured: true);
    await ref.read(preferencesRepositoryProvider)?.markLocationPromptSeen();
  }

  /// Pembaruan lokasi manual lewat GPS coarse saat tombol ditekan (S-01).
  Future<LocationFetchResult> refreshFromGps() async {
    state = state.copyWith(isUpdating: true);
    final result = await ref.read(locationServiceProvider).fetchCurrentLocation();
    if (result.status == LocationFetchStatus.success &&
        result.location != null) {
      state = ActiveLocationState(
        location: result.location!,
        hasUserConfigured: true,
        isUpdating: false,
      );
      await ref
          .read(preferencesRepositoryProvider)
          ?.saveLocation(result.location!);
    } else {
      state = state.copyWith(isUpdating: false);
    }
    return result;
  }
}

@Riverpod(keepAlive: true)
class PrayerSettingsController extends _$PrayerSettingsController {
  @override
  PrayerCalculationSettings build() {
    final repo = ref.watch(preferencesRepositoryProvider);
    return repo?.loadPrayerSettings() ??
        PrayerCalculationSettings.kemenagDefault;
  }

  Future<void> update(PrayerCalculationSettings next) async {
    state = next;
    await ref.read(preferencesRepositoryProvider)?.savePrayerSettings(next);
  }

  Future<void> setMadhab(AsrMadhabOption madhab) {
    return update(state.copyWith(madhab: madhab));
  }

  Future<void> setSlotOffset(PrayerTimeSlot slot, int minutes) {
    final next = switch (slot) {
      PrayerTimeSlot.subuh => state.copyWith(subuhOffset: minutes),
      PrayerTimeSlot.terbit => state.copyWith(terbitOffset: minutes),
      PrayerTimeSlot.dzuhur => state.copyWith(dzuhurOffset: minutes),
      PrayerTimeSlot.ashar => state.copyWith(asharOffset: minutes),
      PrayerTimeSlot.maghrib => state.copyWith(maghribOffset: minutes),
      PrayerTimeSlot.isya => state.copyWith(isyaOffset: minutes),
      _ => state,
    };
    return update(next);
  }

  Future<void> setHijriDayOffset(int days) {
    return update(state.copyWith(hijriDayOffset: days));
  }

  Future<void> resetToKemenagDefault() {
    return update(state.resetPrayerToKemenagDefault());
  }
}

class TodayPrayerSummary {
  const TodayPrayerSummary({
    required this.location,
    required this.wallNow,
    required this.todaySchedule,
    required this.nextPrayer,
    required this.settings,
  });

  final SavedLocation location;
  final DateTime wallNow;
  final DailyPrayerSchedule todaySchedule;
  final NextPrayerInfo nextPrayer;
  final PrayerCalculationSettings settings;
}

@riverpod
TodayPrayerSummary todayPrayerSummary(Ref ref) {
  final locationState = ref.watch(activeLocationControllerProvider);
  final settings = ref.watch(prayerSettingsControllerProvider);
  final nowUtc = ref.watch(prayerClockProvider);
  final loc = locationState.location;

  final wallNow = KemenagPrayerCalculator.wallClockNow(
    nowUtc,
    loc.utcOffsetHours,
  );
  final tomorrowWall = wallNow.add(const Duration(days: 1));

  final today = KemenagPrayerCalculator.calculateDay(
    latitude: loc.latitude,
    longitude: loc.longitude,
    year: wallNow.year,
    month: wallNow.month,
    day: wallNow.day,
    utcOffsetHours: loc.utcOffsetHours,
    settings: settings,
  );
  final tomorrow = KemenagPrayerCalculator.calculateDay(
    latitude: loc.latitude,
    longitude: loc.longitude,
    year: tomorrowWall.year,
    month: tomorrowWall.month,
    day: tomorrowWall.day,
    utcOffsetHours: loc.utcOffsetHours,
    settings: settings,
  );
  final next = KemenagPrayerCalculator.findNextPrayer(
    nowUtc: nowUtc,
    today: today,
    tomorrow: tomorrow,
  );

  return TodayPrayerSummary(
    location: loc,
    wallNow: wallNow,
    todaySchedule: today,
    nextPrayer: next,
    settings: settings,
  );
}
