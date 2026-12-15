// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ramadhan_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ramadhanDoaRepository)
final ramadhanDoaRepositoryProvider = RamadhanDoaRepositoryProvider._();

final class RamadhanDoaRepositoryProvider
    extends
        $FunctionalProvider<
          RamadhanDoaRepository,
          RamadhanDoaRepository,
          RamadhanDoaRepository
        >
    with $Provider<RamadhanDoaRepository> {
  RamadhanDoaRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ramadhanDoaRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ramadhanDoaRepositoryHash();

  @$internal
  @override
  $ProviderElement<RamadhanDoaRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RamadhanDoaRepository create(Ref ref) {
    return ramadhanDoaRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RamadhanDoaRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RamadhanDoaRepository>(value),
    );
  }
}

String _$ramadhanDoaRepositoryHash() =>
    r'be90d26a1f834b6074f9416e168f4706b9a016c0';

@ProviderFor(ramadhanDoaDataset)
final ramadhanDoaDatasetProvider = RamadhanDoaDatasetProvider._();

final class RamadhanDoaDatasetProvider
    extends
        $FunctionalProvider<
          AsyncValue<RamadhanDoaDataset>,
          RamadhanDoaDataset,
          FutureOr<RamadhanDoaDataset>
        >
    with
        $FutureModifier<RamadhanDoaDataset>,
        $FutureProvider<RamadhanDoaDataset> {
  RamadhanDoaDatasetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ramadhanDoaDatasetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ramadhanDoaDatasetHash();

  @$internal
  @override
  $FutureProviderElement<RamadhanDoaDataset> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<RamadhanDoaDataset> create(Ref ref) {
    return ramadhanDoaDataset(ref);
  }
}

String _$ramadhanDoaDatasetHash() =>
    r'e58cc4c4b0a5a688351c93888df5dee81f6813cc';

@ProviderFor(RamadhanReminderSettingsController)
final ramadhanReminderSettingsControllerProvider =
    RamadhanReminderSettingsControllerProvider._();

final class RamadhanReminderSettingsControllerProvider
    extends
        $NotifierProvider<
          RamadhanReminderSettingsController,
          RamadhanReminderSettings
        > {
  RamadhanReminderSettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ramadhanReminderSettingsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$ramadhanReminderSettingsControllerHash();

  @$internal
  @override
  RamadhanReminderSettingsController create() =>
      RamadhanReminderSettingsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RamadhanReminderSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RamadhanReminderSettings>(value),
    );
  }
}

String _$ramadhanReminderSettingsControllerHash() =>
    r'f6b5f5339aeb43e0be2d08a108c4f540158f0dda';

abstract class _$RamadhanReminderSettingsController
    extends $Notifier<RamadhanReminderSettings> {
  RamadhanReminderSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<RamadhanReminderSettings, RamadhanReminderSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RamadhanReminderSettings, RamadhanReminderSettings>,
              RamadhanReminderSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ramadhanStatusSummary)
final ramadhanStatusSummaryProvider = RamadhanStatusSummaryProvider._();

final class RamadhanStatusSummaryProvider
    extends
        $FunctionalProvider<
          RamadhanStatusSummary,
          RamadhanStatusSummary,
          RamadhanStatusSummary
        >
    with $Provider<RamadhanStatusSummary> {
  RamadhanStatusSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ramadhanStatusSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ramadhanStatusSummaryHash();

  @$internal
  @override
  $ProviderElement<RamadhanStatusSummary> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RamadhanStatusSummary create(Ref ref) {
    return ramadhanStatusSummary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RamadhanStatusSummary value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RamadhanStatusSummary>(value),
    );
  }
}

String _$ramadhanStatusSummaryHash() =>
    r'97f2a3137afd71b00e7fb1e6724b57cb3bee4915';

@ProviderFor(ramadhanImsakiyah30Days)
final ramadhanImsakiyah30DaysProvider = RamadhanImsakiyah30DaysProvider._();

final class RamadhanImsakiyah30DaysProvider
    extends
        $FunctionalProvider<
          List<ImsakiyahDayEntry>,
          List<ImsakiyahDayEntry>,
          List<ImsakiyahDayEntry>
        >
    with $Provider<List<ImsakiyahDayEntry>> {
  RamadhanImsakiyah30DaysProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ramadhanImsakiyah30DaysProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ramadhanImsakiyah30DaysHash();

  @$internal
  @override
  $ProviderElement<List<ImsakiyahDayEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<ImsakiyahDayEntry> create(Ref ref) {
    return ramadhanImsakiyah30Days(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ImsakiyahDayEntry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ImsakiyahDayEntry>>(value),
    );
  }
}

String _$ramadhanImsakiyah30DaysHash() =>
    r'6065c2e3892f5e38ac4b022a5afd3fc9b9aa70fa';
