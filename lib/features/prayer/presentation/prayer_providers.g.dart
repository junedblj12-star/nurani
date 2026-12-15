// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(cityRepository)
final cityRepositoryProvider = CityRepositoryProvider._();

final class CityRepositoryProvider
    extends $FunctionalProvider<CityRepository, CityRepository, CityRepository>
    with $Provider<CityRepository> {
  CityRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cityRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cityRepositoryHash();

  @$internal
  @override
  $ProviderElement<CityRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CityRepository create(Ref ref) {
    return cityRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CityRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CityRepository>(value),
    );
  }
}

String _$cityRepositoryHash() => r'b0e4fd6b4c96d99c85740925fe3a6dcff13e2b7c';

@ProviderFor(locationService)
final locationServiceProvider = LocationServiceProvider._();

final class LocationServiceProvider
    extends
        $FunctionalProvider<LocationService, LocationService, LocationService>
    with $Provider<LocationService> {
  LocationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationServiceHash();

  @$internal
  @override
  $ProviderElement<LocationService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocationService create(Ref ref) {
    return locationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocationService>(value),
    );
  }
}

String _$locationServiceHash() => r'988bce809a5fd4ce416f26266d79743d8f622913';

@ProviderFor(indonesianCities)
final indonesianCitiesProvider = IndonesianCitiesProvider._();

final class IndonesianCitiesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<IndonesianCity>>,
          List<IndonesianCity>,
          FutureOr<List<IndonesianCity>>
        >
    with
        $FutureModifier<List<IndonesianCity>>,
        $FutureProvider<List<IndonesianCity>> {
  IndonesianCitiesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'indonesianCitiesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$indonesianCitiesHash();

  @$internal
  @override
  $FutureProviderElement<List<IndonesianCity>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<IndonesianCity>> create(Ref ref) {
    return indonesianCities(ref);
  }
}

String _$indonesianCitiesHash() => r'64f97c98ff4f020aa2f7fed0e57a4513666df88f';

/// Waktu UTC saat ini yang diperbarui tiap menit untuk hitung mundur Beranda (B-01).
/// Dapat di-override pada unit/widget test agar deterministik.

@ProviderFor(PrayerClock)
final prayerClockProvider = PrayerClockProvider._();

/// Waktu UTC saat ini yang diperbarui tiap menit untuk hitung mundur Beranda (B-01).
/// Dapat di-override pada unit/widget test agar deterministik.
final class PrayerClockProvider
    extends $NotifierProvider<PrayerClock, DateTime> {
  /// Waktu UTC saat ini yang diperbarui tiap menit untuk hitung mundur Beranda (B-01).
  /// Dapat di-override pada unit/widget test agar deterministik.
  PrayerClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerClockProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prayerClockHash();

  @$internal
  @override
  PrayerClock create() => PrayerClock();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$prayerClockHash() => r'09092056d1e1c40992bf07acfe7ba636c0d7f515';

/// Waktu UTC saat ini yang diperbarui tiap menit untuk hitung mundur Beranda (B-01).
/// Dapat di-override pada unit/widget test agar deterministik.

abstract class _$PrayerClock extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ActiveLocationController)
final activeLocationControllerProvider = ActiveLocationControllerProvider._();

final class ActiveLocationControllerProvider
    extends $NotifierProvider<ActiveLocationController, ActiveLocationState> {
  ActiveLocationControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeLocationControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeLocationControllerHash();

  @$internal
  @override
  ActiveLocationController create() => ActiveLocationController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ActiveLocationState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ActiveLocationState>(value),
    );
  }
}

String _$activeLocationControllerHash() =>
    r'f6f8e7506f8fcb5c9239bbbda51b30a5bafe0095';

abstract class _$ActiveLocationController
    extends $Notifier<ActiveLocationState> {
  ActiveLocationState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ActiveLocationState, ActiveLocationState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ActiveLocationState, ActiveLocationState>,
              ActiveLocationState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(PrayerSettingsController)
final prayerSettingsControllerProvider = PrayerSettingsControllerProvider._();

final class PrayerSettingsControllerProvider
    extends
        $NotifierProvider<PrayerSettingsController, PrayerCalculationSettings> {
  PrayerSettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerSettingsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prayerSettingsControllerHash();

  @$internal
  @override
  PrayerSettingsController create() => PrayerSettingsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrayerCalculationSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrayerCalculationSettings>(value),
    );
  }
}

String _$prayerSettingsControllerHash() =>
    r'0cec9363b16f9b860eb972ec0567347f9d0ded3f';

abstract class _$PrayerSettingsController
    extends $Notifier<PrayerCalculationSettings> {
  PrayerCalculationSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<PrayerCalculationSettings, PrayerCalculationSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PrayerCalculationSettings, PrayerCalculationSettings>,
              PrayerCalculationSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(todayPrayerSummary)
final todayPrayerSummaryProvider = TodayPrayerSummaryProvider._();

final class TodayPrayerSummaryProvider
    extends
        $FunctionalProvider<
          TodayPrayerSummary,
          TodayPrayerSummary,
          TodayPrayerSummary
        >
    with $Provider<TodayPrayerSummary> {
  TodayPrayerSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayPrayerSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayPrayerSummaryHash();

  @$internal
  @override
  $ProviderElement<TodayPrayerSummary> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TodayPrayerSummary create(Ref ref) {
    return todayPrayerSummary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TodayPrayerSummary value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TodayPrayerSummary>(value),
    );
  }
}

String _$todayPrayerSummaryHash() =>
    r'af949fb660de7618fe65753c7807bc9baf2e0618';
